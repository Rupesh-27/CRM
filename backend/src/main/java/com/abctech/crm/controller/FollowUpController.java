package com.abctech.crm.controller;

import com.abctech.crm.dto.ApiResponse;
import com.abctech.crm.dto.FollowUpCreateRequest;
import com.abctech.crm.dto.FollowUpDto;
import com.abctech.crm.entity.FollowUpStatus;
import com.abctech.crm.security.UserPrincipal;
import com.abctech.crm.service.FollowUpService;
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
@RequestMapping("/api/v1/followups")
@Tag(name = "Follow-up Management", description = "Schedule, track and complete customer follow-ups")
public class FollowUpController {

    private final FollowUpService followUpService;

    public FollowUpController(FollowUpService followUpService) {
        this.followUpService = followUpService;
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get follow-ups with optional status filter")
    public ResponseEntity<ApiResponse<List<FollowUpDto>>> getFollowUps(
            @RequestParam(required = false) FollowUpStatus status,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        List<FollowUpDto> list = followUpService.getFollowUps(status, currentUser);
        return ResponseEntity.ok(ApiResponse.success(list));
    }

    @GetMapping("/upcoming")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get upcoming pending follow-ups")
    public ResponseEntity<ApiResponse<List<FollowUpDto>>> getUpcomingFollowUps(
            @AuthenticationPrincipal UserPrincipal currentUser) {
        List<FollowUpDto> list = followUpService.getUpcomingFollowUps(currentUser);
        return ResponseEntity.ok(ApiResponse.success(list));
    }

    @GetMapping("/overdue")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get overdue pending follow-ups")
    public ResponseEntity<ApiResponse<List<FollowUpDto>>> getOverdueFollowUps(
            @AuthenticationPrincipal UserPrincipal currentUser) {
        List<FollowUpDto> list = followUpService.getOverdueFollowUps(currentUser);
        return ResponseEntity.ok(ApiResponse.success(list));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Schedule a new follow-up")
    public ResponseEntity<ApiResponse<FollowUpDto>> createFollowUp(
            @Valid @RequestBody FollowUpCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        FollowUpDto created = followUpService.createFollowUp(request, currentUser);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Follow-up scheduled successfully", created));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Update scheduled follow-up")
    public ResponseEntity<ApiResponse<FollowUpDto>> updateFollowUp(
            @PathVariable Long id,
            @Valid @RequestBody FollowUpCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        FollowUpDto updated = followUpService.updateFollowUp(id, request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Follow-up updated", updated));
    }

    @PatchMapping("/{id}/complete")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Mark follow-up as completed with optional resolution notes")
    public ResponseEntity<ApiResponse<FollowUpDto>> completeFollowUp(
            @PathVariable Long id,
            @RequestParam(required = false) String notes,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        FollowUpDto completed = followUpService.completeFollowUp(id, notes, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Follow-up marked completed", completed));
    }
}
