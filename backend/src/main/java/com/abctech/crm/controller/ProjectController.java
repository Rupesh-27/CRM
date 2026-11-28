package com.abctech.crm.controller;

import com.abctech.crm.dto.ApiResponse;
import com.abctech.crm.dto.ProjectCreateRequest;
import com.abctech.crm.dto.ProjectDto;
import com.abctech.crm.dto.ProjectProgressUpdateRequest;
import com.abctech.crm.entity.ProjectStatus;
import com.abctech.crm.security.UserPrincipal;
import com.abctech.crm.service.ProjectService;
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
@RequestMapping("/api/v1/projects")
@Tag(name = "Project Tracking", description = "Manage projects, milestones, progress and status")
public class ProjectController {

    private final ProjectService projectService;

    public ProjectController(ProjectService projectService) {
        this.projectService = projectService;
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get projects with optional status and customer filters")
    public ResponseEntity<ApiResponse<List<ProjectDto>>> getProjects(
            @RequestParam(required = false) ProjectStatus status,
            @RequestParam(required = false) Long customerId,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        List<ProjectDto> projects = projectService.getProjects(status, customerId, currentUser);
        return ResponseEntity.ok(ApiResponse.success(projects));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Get project details and update history by ID")
    public ResponseEntity<ApiResponse<ProjectDto>> getProjectById(
            @PathVariable Long id,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        ProjectDto project = projectService.getProjectById(id, currentUser);
        return ResponseEntity.ok(ApiResponse.success(project));
    }

    @PostMapping
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER')")
    @Operation(summary = "Create a customer project (Admin/Manager)")
    public ResponseEntity<ApiResponse<ProjectDto>> createProject(
            @Valid @RequestBody ProjectCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        ProjectDto created = projectService.createProject(request, currentUser);
        return ResponseEntity.status(HttpStatus.CREATED)
                .body(ApiResponse.success("Project created successfully", created));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER')")
    @Operation(summary = "Update project information (Admin/Manager)")
    public ResponseEntity<ApiResponse<ProjectDto>> updateProject(
            @PathVariable Long id,
            @Valid @RequestBody ProjectCreateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        ProjectDto updated = projectService.updateProject(id, request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Project updated successfully", updated));
    }

    @PatchMapping("/{id}/progress")
    @PreAuthorize("hasAnyRole('ADMIN', 'MANAGER', 'SALES_EXECUTIVE')")
    @Operation(summary = "Post a progress update to a project")
    public ResponseEntity<ApiResponse<ProjectDto>> updateProgress(
            @PathVariable Long id,
            @Valid @RequestBody ProjectProgressUpdateRequest request,
            @AuthenticationPrincipal UserPrincipal currentUser) {
        ProjectDto updated = projectService.addProjectProgressUpdate(id, request, currentUser);
        return ResponseEntity.ok(ApiResponse.success("Project progress updated", updated));
    }
}
