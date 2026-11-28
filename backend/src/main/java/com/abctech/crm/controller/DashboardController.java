package com.abctech.crm.controller;

import com.abctech.crm.dto.*;
import com.abctech.crm.security.UserPrincipal;
import com.abctech.crm.service.DashboardService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/dashboard")
@Tag(name = "Dashboards", description = "Role-based database-driven dashboard statistics")
public class DashboardController {

    private final DashboardService dashboardService;

    public DashboardController(DashboardService dashboardService) {
        this.dashboardService = dashboardService;
    }

    @GetMapping("/admin")
    @PreAuthorize("hasRole('ADMIN')")
    @Operation(summary = "Get Admin metrics and overview")
    public ResponseEntity<ApiResponse<AdminDashboardDto>> getAdminDashboard() {
        AdminDashboardDto data = dashboardService.getAdminDashboard();
        return ResponseEntity.ok(ApiResponse.success(data));
    }

    @GetMapping("/manager")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER')")
    @Operation(summary = "Get Sales Manager metrics and team overview")
    public ResponseEntity<ApiResponse<ManagerDashboardDto>> getManagerDashboard(@AuthenticationPrincipal UserPrincipal currentUser) {
        ManagerDashboardDto data = dashboardService.getManagerDashboard(currentUser);
        return ResponseEntity.ok(ApiResponse.success(data));
    }

    @GetMapping("/sales")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get Sales Executive personal metrics and leads")
    public ResponseEntity<ApiResponse<SalesDashboardDto>> getSalesDashboard(@AuthenticationPrincipal UserPrincipal currentUser) {
        SalesDashboardDto data = dashboardService.getSalesDashboard(currentUser);
        return ResponseEntity.ok(ApiResponse.success(data));
    }

    @GetMapping("/customer")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "Get Customer Dashboard metrics, enquiries and projects")
    public ResponseEntity<ApiResponse<CustomerDashboardDto>> getCustomerDashboard(@AuthenticationPrincipal UserPrincipal currentUser) {
        CustomerDashboardDto data = dashboardService.getCustomerDashboard(currentUser);
        return ResponseEntity.ok(ApiResponse.success(data));
    }
}
