USE ShopSmartDb;
GO

CREATE OR ALTER PROCEDURE sp_PlaceOrder
    @UserId INT,
    @ShippingAddressId INT,
    @Items NVARCHAR(MAX),
    @NewOrderId INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRANSACTION;

    BEGIN TRY
        DECLARE @ParsedItems TABLE (ProductId INT, Quantity INT);
        INSERT INTO @ParsedItems (ProductId, Quantity)
        SELECT ProductId, Quantity
        FROM OPENJSON(@Items)
        WITH (ProductId INT '$.productId', Quantity INT '$.quantity');

        IF EXISTS (
            SELECT 1
            FROM @ParsedItems pi
            JOIN Products p ON p.ProductId = pi.ProductId
            WHERE p.StockQuantity < pi.Quantity
        )
        BEGIN
            THROW 50001, 'Insufficient stock for one or more products.', 1;
        END

        INSERT INTO Orders (UserId, ShippingAddressId, Status, TotalAmount)
        VALUES (@UserId, @ShippingAddressId, 'PENDING', 0);

        SET @NewOrderId = SCOPE_IDENTITY();

        INSERT INTO OrderItems (OrderId, ProductId, Quantity, UnitPrice)
        SELECT @NewOrderId, pi.ProductId, pi.Quantity, p.Price
        FROM @ParsedItems pi
        JOIN Products p ON p.ProductId = pi.ProductId;

        UPDATE Orders
        SET TotalAmount = (
            SELECT SUM(Quantity * UnitPrice)
            FROM OrderItems
            WHERE OrderId = @NewOrderId
        )
        WHERE OrderId = @NewOrderId;

        UPDATE p
        SET p.StockQuantity = p.StockQuantity - pi.Quantity,
            p.UpdatedAt = SYSUTCDATETIME()
        FROM Products p
        JOIN @ParsedItems pi ON pi.ProductId = p.ProductId;

        INSERT INTO InventoryLogs (ProductId, QuantityDelta, Reason)
        SELECT ProductId, -Quantity, 'ORDER'
        FROM @ParsedItems;

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

CREATE OR ALTER PROCEDURE sp_GetSalesSummary
    @StartDate DATE,
    @EndDate DATE
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        p.ProductId,
        p.Name,
        SUM(oi.Quantity)                    AS UnitsSold,
        SUM(oi.Quantity * oi.UnitPrice)     AS Revenue,
        COUNT(DISTINCT o.OrderId)           AS OrderCount
    FROM OrderItems oi
    JOIN Orders o   ON o.OrderId = oi.OrderId
    JOIN Products p ON p.ProductId = oi.ProductId
    WHERE o.CreatedAt >= @StartDate
      AND o.CreatedAt < DATEADD(DAY, 1, @EndDate)
      AND o.Status <> 'CANCELLED'
    GROUP BY p.ProductId, p.Name
    ORDER BY Revenue DESC;
END
GO

PRINT 'Stored procedures created successfully.';