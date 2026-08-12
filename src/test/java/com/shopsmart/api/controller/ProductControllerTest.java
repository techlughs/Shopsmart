package com.shopsmart.api.controller;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.shopsmart.api.model.Product;
import com.shopsmart.api.repository.ProductRepository;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.webmvc.test.autoconfigure.WebMvcTest;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;

import java.math.BigDecimal;
import java.util.List;
import java.util.Optional;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(ProductController.class)
class ProductControllerTest {

    @Autowired
    private MockMvc mockMvc;

    private final ObjectMapper objectMapper = new ObjectMapper();

    @MockitoBean
    private ProductRepository productRepository;

    @Test
    void getAllProducts_returnsProductList() throws Exception {
        Product product = new Product();
        product.setProductId(1);
        product.setSku("SKU-001");
        product.setName("Test Product");
        product.setPrice(new BigDecimal("9.99"));
        product.setCategoryId(1);
        product.setStockQuantity(10);

        when(productRepository.findAll()).thenReturn(List.of(product));

        mockMvc.perform(get("/api/products"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].sku").value("SKU-001"));
    }

    @Test
    void getProductById_whenNotFound_returns404() throws Exception {
        when(productRepository.findById(999)).thenReturn(Optional.empty());

        mockMvc.perform(get("/api/products/999"))
                .andExpect(status().isNotFound());
    }

    @Test
    void createProduct_withNegativePrice_returns400WithValidationMessage() throws Exception {
        Product invalid = new Product();
        invalid.setSku("SKU-BAD");
        invalid.setName("Bad Product");
        invalid.setPrice(new BigDecimal("-5.00"));
        invalid.setCategoryId(1);
        invalid.setStockQuantity(10);

        mockMvc.perform(post("/api/products")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalid)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.price").value("Price must be greater than zero"));
    }

    @Test
    void createProduct_withBlankSku_returns400() throws Exception {
        Product invalid = new Product();
        invalid.setSku("");
        invalid.setName("Valid Name");
        invalid.setPrice(new BigDecimal("9.99"));
        invalid.setCategoryId(1);
        invalid.setStockQuantity(10);

        mockMvc.perform(post("/api/products")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(invalid)))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.sku").value("SKU is required"));
    }

    @Test
    void createProduct_withValidData_returns201() throws Exception {
        Product valid = new Product();
        valid.setProductId(5);
        valid.setSku("SKU-GOOD");
        valid.setName("Good Product");
        valid.setPrice(new BigDecimal("19.99"));
        valid.setCategoryId(1);
        valid.setStockQuantity(10);

        when(productRepository.save(org.mockito.ArgumentMatchers.any(Product.class)))
                .thenReturn(valid);

        mockMvc.perform(post("/api/products")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(valid)))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.sku").value("SKU-GOOD"));
    }
}