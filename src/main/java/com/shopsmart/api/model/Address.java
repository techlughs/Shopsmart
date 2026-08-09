package com.shopsmart.api.model;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.Setter;

@Entity
@Table(name = "Addresses")
@Getter
@Setter
public class Address {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "AddressId")
    private Integer addressId;

    @Column(name = "UserId", nullable = false)
    private Integer userId;

    @Column(name = "Line1", nullable = false)
    private String line1;

    @Column(name = "Line2")
    private String line2;

    @Column(name = "City", nullable = false)
    private String city;

    @Column(name = "PostalCode", nullable = false)
    private String postalCode;

    @Column(name = "Country", nullable = false)
    private String country;

    @Column(name = "IsDefault", nullable = false)
    private Boolean isDefault = false;
}