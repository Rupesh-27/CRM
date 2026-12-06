package com.abctech.crm.controller;

import com.abctech.crm.dto.AdminResetPasswordRequest;
import com.abctech.crm.dto.ApiResponse;
import com.abctech.crm.dto.CreateEmployeeRequest;
import com.abctech.crm.dto.UserSummaryDto;
import com.abctech.crm.service.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/v1/users")
@Tag(name = "Employee Management", description = "Admin employee management endpoints")
public class UserController {

    private final UserService userService;

    public UserController(UserService userService) {
        this.userService = userService;
    }

    @GetMapping("/employees")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "List all internal employees (Admin only)")
    public ResponseEntity<ApiResponse<List<UserSummaryDto>>> getAllEmployees() {
        List<UserSummaryDto> employees = userService.getAllEmployees();
        return ResponseEntity.ok(ApiResponse.success(employees));
    }

    @GetMapping("/sales-executives")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "List active sales executives for assignment")
    public ResponseEntity<ApiResponse<List<UserSummaryDto>>> getSalesExecutives() {
        List<UserSummaryDto> salesExecs = userService.getSalesExecutives();
        return ResponseEntity.ok(ApiResponse.success(salesExecs));
    }

    @PostMapping("/employees")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Create a new employee account (Admin only)")
    public ResponseEntity<ApiResponse<UserSummaryDto>> createEmployee(@Valid @RequestBody CreateEmployeeRequest request) {
        UserSummaryDto created = userService.createEmployee(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Employee created successfully", created));
    }

    @PatchMapping("/{id}/status")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Activate or deactivate an employee account (Admin only)")
    public ResponseEntity<ApiResponse<UserSummaryDto>> toggleStatus(@PathVariable Long id, @RequestParam boolean active) {
        UserSummaryDto updated = userService.toggleUserStatus(id, active);
        return ResponseEntity.ok(ApiResponse.success("Employee status updated", updated));
    }

    @PatchMapping("/{id}/password")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Reset an employee password (Admin only)")
    public ResponseEntity<ApiResponse<UserSummaryDto>> resetEmployeePassword(
            @PathVariable Long id,
            @Valid @RequestBody AdminResetPasswordRequest request) {
        UserSummaryDto updated = userService.resetEmployeePassword(id, request);
        return ResponseEntity.ok(ApiResponse.success("Employee password reset successfully", updated));
    }
}
