/* =====================================================================
   ShopSmart API — Database Schema
   Run this against SQL Server after connecting.
   ===================================================================== */

IF DB_ID('ShopSmartDb') IS NULL
BEGIN
    CREATE DATABASE ShopSmartDb;
END
GO

USE ShopSmartDb;
GO

CREATE TABLE Users (
    UserId          INT             IDENTITY(1,1) PRIMARY KEY,
    Email           NVARCHAR(255)   NOT NULL,
    PasswordHash    NVARCHAR(255)   NOT NULL,
    FirstName       NVARCHAR(100)   NOT NULL,
    LastName        NVARCHAR(100)   NOT NULL,
    Role            NVARCHAR(20)    NOT NULL DEFAULT 'CUSTOMER',
    CreatedAt       DATETIME2       NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_Users_Email UNIQUE (Email)
);
GO

CREATE TABLE Addresses (
    AddressId       INT             IDENTITY(1,1) PRIMARY KEY,
    UserId          INT             NOT NULL,
    Line1           NVARCHAR(255)   NOT NULL,
    Line2           NVARCHAR(255)   NULL,
    City            NVARCHAR(100)   NOT NULL,
    PostalCode      NVARCHAR(20)    NOT NULL,
    Country         NVARCHAR(100)   NOT NULL,
    IsDefault       BIT             NOT NULL DEFAULT 0,
    CONSTRAINT FK_Addresses_Users FOREIGN KEY (UserId)
        REFERENCES Users (UserId) ON DELETE CASCADE
);
GO

CREATE TABLE Categories (
    CategoryId          INT             IDENTITY(1,1) PRIMARY KEY,
    ParentCategoryId    INT             NULL,
    Name                NVARCHAR(150)   NOT NULL,
    CONSTRAINT FK_Categories_Parent FOREIGN KEY (ParentCategoryId)
        REFERENCES Categories (CategoryId)
);
GO

CREATE TABLE Products (
    ProductId       INT             IDENTITY(1,1) PRIMARY KEY,
    Sku             NVARCHAR(50)    NOT NULL,
    Name            NVARCHAR(255)   NOT NULL,
    Description     NVARCHAR(MAX)   NULL,
    Price           DECIMAL(10,2)   NOT NULL,
    CategoryId      INT             NOT NULL,
    StockQuantity   INT             NOT NULL DEFAULT 0,
    CreatedAt       DATETIME2       NOT NULL DEFAULT SYSUTCDATETIME(),
    UpdatedAt       DATETIME2       NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT UQ_Products_Sku UNIQUE (Sku),
    CONSTRAINT FK_Products_Categories FOREIGN KEY (CategoryId)
        REFERENCES Categories (CategoryId)
);
GO

CREATE TABLE Orders (
    OrderId             INT             IDENTITY(1,1) PRIMARY KEY,
    UserId              INT             NOT NULL,
    ShippingAddressId   INT             NOT NULL,
    Status              NVARCHAR(20)    NOT NULL DEFAULT 'PENDING',
    TotalAmount         DECIMAL(10,2)   NOT NULL DEFAULT 0,
    CreatedAt           DATETIME2       NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_Orders_Users FOREIGN KEY (UserId)
        REFERENCES Users (UserId),
    CONSTRAINT FK_Orders_Addresses FOREIGN KEY (ShippingAddressId)
        REFERENCES Addresses (AddressId)
);
GO

CREATE TABLE OrderItems (
    OrderItemId     INT             IDENTITY(1,1) PRIMARY KEY,
    OrderId         INT             NOT NULL,
    ProductId       INT             NOT NULL,
    Quantity        INT             NOT NULL CHECK (Quantity > 0),
    UnitPrice       DECIMAL(10,2)   NOT NULL,
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderId)
        REFERENCES Orders (OrderId) ON DELETE CASCADE,
    CONSTRAINT FK_OrderItems_Products FOREIGN KEY (ProductId)
        REFERENCES Products (ProductId)
);
GO

CREATE TABLE Payments (
    PaymentId       INT             IDENTITY(1,1) PRIMARY KEY,
    OrderId         INT             NOT NULL,
    Amount          DECIMAL(10,2)   NOT NULL,
    Method          NVARCHAR(30)    NOT NULL,
    Status          NVARCHAR(20)    NOT NULL DEFAULT 'PENDING',
    TransactionRef  NVARCHAR(100)   NULL,
    ProcessedAt     DATETIME2       NULL,
    CONSTRAINT FK_Payments_Orders FOREIGN KEY (OrderId)
        REFERENCES Orders (OrderId)
);
GO

CREATE TABLE ProductFeedImports (
    ImportId        INT             IDENTITY(1,1) PRIMARY KEY,
    ImportedAt      DATETIME2       NOT NULL DEFAULT SYSUTCDATETIME(),
    SourceFile      NVARCHAR(255)   NOT NULL,
    Status          NVARCHAR(20)    NOT NULL DEFAULT 'RUNNING',
    RecordsProcessed INT            NOT NULL DEFAULT 0
);
GO

CREATE TABLE InventoryLogs (
    LogId           INT             IDENTITY(1,1) PRIMARY KEY,
    ProductId       INT             NOT NULL,
    ImportId        INT             NULL,
    QuantityDelta   INT             NOT NULL,
    Reason          NVARCHAR(50)    NOT NULL DEFAULT 'ORDER',
    ChangedAt       DATETIME2       NOT NULL DEFAULT SYSUTCDATETIME(),
    CONSTRAINT FK_InventoryLogs_Products FOREIGN KEY (ProductId)
        REFERENCES Products (ProductId),
    CONSTRAINT FK_InventoryLogs_Imports FOREIGN KEY (ImportId)
        REFERENCES ProductFeedImports (ImportId)
);
GO

CREATE UNIQUE INDEX IX_Products_Sku ON Products (Sku);
CREATE INDEX IX_Orders_UserId_CreatedAt ON Orders (UserId, CreatedAt DESC);
CREATE INDEX IX_OrderItems_OrderId ON OrderItems (OrderId);
CREATE INDEX IX_InventoryLogs_ProductId_ChangedAt ON InventoryLogs (ProductId, ChangedAt DESC);
CREATE INDEX IX_Payments_OrderId ON Payments (OrderId);
CREATE INDEX IX_Products_CategoryId ON Products (CategoryId);
GO

PRINT 'ShopSmart schema created successfully.';