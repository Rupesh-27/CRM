package com.abctech.crm.controller;

import com.abctech.crm.dto.ApiResponse;
import com.abctech.crm.dto.DealCreateRequest;
import com.abctech.crm.dto.DealDto;
import com.abctech.crm.entity.DealStatus;
import com.abctech.crm.security.UserPrincipal;
import com.abctech.crm.service.DealService;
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
@RequestMapping("/api/v1/deals")
@Tag(name = "Sales and Deals", description = "Track deals, values and customer conversions")
public class DealController {

    private final DealService dealService;

    public DealController(DealService dealService) {
        this.dealService = dealService;
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get deals with optional status filter (OPEN, WON, LOST)")
    public ResponseEntity<ApiResponse<List<DealDto>>> getDeals(
            @RequestParam(required = false) DealStatus status,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        List<DealDto> deals = dealService.getDeals(status, currentUser);
        return ResponseEntity.ok(ApiResponse.success(deals));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get deal by ID")
    public ResponseEntity<ApiResponse<DealDto>> getDealById(
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        DealDto deal = dealService.getDealById(id, currentUser);
        return ResponseEntity.ok(ApiResponse.success(deal));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Create a deal")
    public ResponseEntity<ApiResponse<DealDto>> createDeal(
            @Valid @RequestBody DealCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        DealDto created = dealService.createDeal(request, currentUser);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Deal created successfully", created));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Update deal details or status")
    public ResponseEntity<ApiResponse<DealDto>> updateDeal(
            @PathVariable Long id,
            @Valid @RequestBody DealCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        DealDto updated = dealService.updateDeal(id, request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Deal updated successfully", updated));
    }
}
