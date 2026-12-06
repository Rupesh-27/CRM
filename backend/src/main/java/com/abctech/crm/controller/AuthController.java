package com.abctech.crm.controller;

import com.abctech.crm.dto.*;
import com.abctech.crm.security.UserPrincipal;
import com.abctech.crm.service.AuthService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/auth")
@Tag(name = "Authentication", description = "Authentication and registration endpoints")
public class AuthController {

    private final AuthService authService;

    public AuthController(AuthService authService) {
        this.authService = authService;
    }

    @PostMapping("/employee/login")
    @Operation(summary = "Internal Employee login (Admin, Manager, Sales Executive)")
    public ResponseEntity<ApiResponse<JwtAuthResponse>> loginEmployee(@Valid @RequestBody LoginRequest request) {
        JwtAuthResponse response = authService.loginEmployee(request);
        return ResponseEntity.ok(ApiResponse.success("Employee authenticated successfully", response));
    }

    @PostMapping("/customer/login")
    @Operation(summary = "External Customer login")
    public ResponseEntity<ApiResponse<JwtAuthResponse>> loginCustomer(@Valid @RequestBody LoginRequest request) {
        JwtAuthResponse response = authService.loginCustomer(request);
        return ResponseEntity.ok(ApiResponse.success("Customer authenticated successfully", response));
    }

    @PostMapping("/customer/register")
    @Operation(summary = "Customer self-registration")
    public ResponseEntity<ApiResponse<JwtAuthResponse>> registerCustomer(@Valid @RequestBody CustomerRegisterRequest request) {
        JwtAuthResponse response = authService.registerCustomer(request);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Customer registered successfully", response));
    }

    @PostMapping("/logout")
    @Operation(summary = "Logout")
    public ResponseEntity<ApiResponse<String>> logout() {
        // Stateless JWT logout - frontend discards token
        return ResponseEntity.ok(ApiResponse.success("Successfully logged out", "Token invalidated"));
    }

    @GetMapping("/me")
    @Operation(summary = "Get current authenticated user identity")
    public ResponseEntity<ApiResponse<UserSummaryDto>> getCurrentUser(@AuthenticationPrincipal UserPrincipal userPrincipal) {
        UserSummaryDto user = authService.getCurrentUser(userPrincipal);
        return ResponseEntity.ok(ApiResponse.success(user));
    }

    @PostMapping("/change-password")
    @Operation(summary = "Change password for currently authenticated user")
    public ResponseEntity<ApiResponse<String>> changePassword(
            @AuthenticationPrincipal UserPrincipal userPrincipal,
            @Valid @RequestBody ChangePasswordRequest request) {
        authService.changePassword(userPrincipal, request);
        return ResponseEntity.ok(ApiResponse.success("Password updated successfully", "Password changed"));
    }
}
