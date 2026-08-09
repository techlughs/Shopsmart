package com.shopsmart.api.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;
import java.math.BigDecimal;

@Entity
@Table(name = "Payments")
@Getter
@Setter
public class Payment {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "PaymentId")
    private Integer paymentId;

    @Column(name = "OrderId", nullable = false)
    private Integer orderId;

    @Column(name = "Amount", nullable = false)
    private BigDecimal amount;

    @Column(name = "Method", nullable = false)
    private String method;

    @Column(name = "Status", nullable = false)
    private String status = "PENDING";

    @Column(name = "TransactionRef")
    private String transactionRef;

    @Column(name = "ProcessedAt")
    private java.time.LocalDateTime processedAt;
}