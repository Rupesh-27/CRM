package com.abctech.crm.controller;

import com.abctech.crm.dto.*;
import com.abctech.crm.security.UserPrincipal;
import com.abctech.crm.service.CustomerPortalService;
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
@RequestMapping("/api/v1/customer")
@PreAuthorize("hasRole('CUSTOMER')")
@Tag(name = "Customer Portal", description = "Customer self-service portal endpoints")
public class CustomerPortalController {

    private final CustomerPortalService customerPortalService;

    public CustomerPortalController(CustomerPortalService customerPortalService) {
        this.customerPortalService = customerPortalService;
    }

    @GetMapping("/profile")
    @Operation(summary = "Get current customer's profile")
    public ResponseEntity<ApiResponse<CustomerDto>> getProfile(@AuthenticationPrincipal UserPrincipal currentUser) {
        CustomerDto profile = customerPortalService.getProfile(currentUser);
        return ResponseEntity.ok(ApiResponse.success(profile));
    }

    @PutMapping("/profile")
    @Operation(summary = "Update permitted profile details")
    public ResponseEntity<ApiResponse<CustomerDto>> updateProfile(
            @Valid @RequestBody CustomerProfileUpdateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        CustomerDto updated = customerPortalService.updateProfile(request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Profile updated successfully", updated));
    }

    @GetMapping("/enquiries")
    @Operation(summary = "Get customer's enquiries")
    public ResponseEntity<ApiResponse<List<LeadDto>>> getEnquiries(@AuthenticationPrincipal UserPrincipal currentUser) {
        List<LeadDto> enquiries = customerPortalService.getEnquiries(currentUser);
        return ResponseEntity.ok(ApiResponse.success(enquiries));
    }

    @PostMapping("/enquiries")
    @Operation(summary = "Submit a new enquiry")
    public ResponseEntity<ApiResponse<LeadDto>> submitEnquiry(
            @Valid @RequestBody LeadCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        LeadDto created = customerPortalService.submitEnquiry(request, currentUser);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Enquiry submitted successfully", created));
    }

    @GetMapping("/projects")
    @Operation(summary = "Get customer's projects")
    public ResponseEntity<ApiResponse<List<ProjectDto>>> getProjects(@AuthenticationPrincipal UserPrincipal currentUser) {
        List<ProjectDto> projects = customerPortalService.getProjects(currentUser);
        return ResponseEntity.ok(ApiResponse.success(projects));
    }

    @GetMapping("/projects/{id}")
    @Operation(summary = "Get customer project details and updates")
    public ResponseEntity<ApiResponse<ProjectDto>> getProjectById(
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        ProjectDto project = customerPortalService.getProjectById(id, currentUser);
        return ResponseEntity.ok(ApiResponse.success(project));
    }
}
