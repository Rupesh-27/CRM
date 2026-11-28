package com.abctech.crm.controller;

import com.abctech.crm.dto.ApiResponse;
import com.abctech.crm.dto.CustomerCreateRequest;
import com.abctech.crm.dto.CustomerDto;
import com.abctech.crm.entity.CustomerStatus;
import com.abctech.crm.security.UserPrincipal;
import com.abctech.crm.service.CustomerService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/customers")
@Tag(name = "Customer Management", description = "Internal customer CRUD and search endpoints")
public class CustomerController {

    private final CustomerService customerService;

    public CustomerController(CustomerService customerService) {
        this.customerService = customerService;
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get customers with optional search and status filter")
    public ResponseEntity<ApiResponse<List<CustomerDto>>> getCustomers(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) CustomerStatus status,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        List<CustomerDto> customers = customerService.getAllCustomers(search, status, currentUser);
        return ResponseEntity.ok(ApiResponse.success(customers));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get single customer by ID")
    public ResponseEntity<ApiResponse<CustomerDto>> getCustomerById(
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        CustomerDto customer = customerService.getCustomerById(id, currentUser);
        return ResponseEntity.ok(ApiResponse.success(customer));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Create a customer record")
    public ResponseEntity<ApiResponse<CustomerDto>> createCustomer(
            @Valid @RequestBody CustomerCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        CustomerDto customer = customerService.createCustomer(request, currentUser);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Customer created successfully", customer));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Update customer details")
    public ResponseEntity<ApiResponse<CustomerDto>> updateCustomer(
            @PathVariable Long id,
            @Valid @RequestBody CustomerCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        CustomerDto updated = customerService.updateCustomer(id, request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Customer updated successfully", updated));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Deactivate/delete a customer (Admin only)")
    public ResponseEntity<ApiResponse<Void>> deleteCustomer(
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        customerService.deleteCustomer(id, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Customer deactivated successfully", null));
    }
}
