package com.abctech.crm.controller;

import com.abctech.crm.dto.*;
import com.abctech.crm.entity.LeadStatus;
import com.abctech.crm.security.UserPrincipal;
import com.abctech.crm.service.LeadService;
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
@RequestMapping("/api/v1/leads")
@Tag(name = "Lead Management", description = "Lead lifecycle, assignment and conversion endpoints")
public class LeadController {

    private final LeadService leadService;

    public LeadController(LeadService leadService) {
        this.leadService = leadService;
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get leads with search and status filters")
    public ResponseEntity<ApiResponse<List<LeadDto>>> getLeads(
            @RequestParam(required = false) String search,
            @RequestParam(required = false) LeadStatus status,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        List<LeadDto> leads = leadService.getAllLeads(search, status, currentUser);
        return ResponseEntity.ok(ApiResponse.success(leads));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get lead by ID")
    public ResponseEntity<ApiResponse<LeadDto>> getLeadById(
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        LeadDto lead = leadService.getLeadById(id, currentUser);
        return ResponseEntity.ok(ApiResponse.success(lead));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Create a new lead")
    public ResponseEntity<ApiResponse<LeadDto>> createLead(
            @Valid @RequestBody LeadCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        LeadDto created = leadService.createLead(request, currentUser);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Lead created successfully", created));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Update lead information")
    public ResponseEntity<ApiResponse<LeadDto>> updateLead(
            @PathVariable Long id,
            @Valid @RequestBody LeadCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        LeadDto updated = leadService.updateLead(id, request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Lead updated successfully", updated));
    }

    @PatchMapping("/{id}/status")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Update lead status (NEW, CONTACTED, INTERESTED, CONVERTED, LOST)")
    public ResponseEntity<ApiResponse<LeadDto>> updateStatus(
            @PathVariable Long id,
            @Valid @RequestBody LeadStatusUpdateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        LeadDto updated = leadService.updateLeadStatus(id, request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Lead status updated", updated));
    }

    @PatchMapping("/{id}/assign")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER')")
    @Operation(summary = "Assign lead to sales executive (Admin/Manager only)")
    public ResponseEntity<ApiResponse<LeadDto>> assignLead(
            @PathVariable Long id,
            @Valid @RequestBody LeadAssignRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        LeadDto updated = leadService.assignLead(id, request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Lead assigned successfully", updated));
    }

    @PostMapping("/{id}/convert")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Convert lead into a customer and won deal")
    public ResponseEntity<ApiResponse<DealDto>> convertLead(
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        DealDto deal = leadService.convertLeadToDeal(id, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Lead successfully converted to won deal", deal));
    }
}
