package com.abctech.crm.service;

import com.abctech.crm.dto.ProjectCreateRequest;
import com.abctech.crm.dto.ProjectDto;
import com.abctech.crm.dto.ProjectProgressUpdateRequest;
import com.abctech.crm.dto.ProjectUpdateDto;
import com.abctech.crm.entity.*;
import com.abctech.crm.exception.ResourceNotFoundException;
import com.abctech.crm.repository.*;
import com.abctech.crm.security.UserPrincipal;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class ProjectService {

    private final ProjectRepository projectRepository;
    private final CustomerRepository customerRepository;
    private final DealRepository dealRepository;
    private final UserRepository userRepository;
    private final ProjectUpdateRepository projectUpdateRepository;
    private final ActivityRepository activityRepository;

    public ProjectService(ProjectRepository projectRepository,
                          CustomerRepository customerRepository,
                          DealRepository dealRepository,
                          UserRepository userRepository,
                          ProjectUpdateRepository projectUpdateRepository,
                          ActivityRepository activityRepository) {
        this.projectRepository = projectRepository;
        this.customerRepository = customerRepository;
        this.dealRepository = dealRepository;
        this.userRepository = userRepository;
        this.projectUpdateRepository = projectUpdateRepository;
        this.activityRepository = activityRepository;
    }

    public List<ProjectDto> getProjects(ProjectStatus status, Long customerId, UserPrincipal currentUser) {
        return projectRepository.filterProjects(customerId, status).stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    public ProjectDto getProjectById(Long id, UserPrincipal currentUser) {
        Project project = projectRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Project not found with id: " + id));
        return mapToDto(project);
    }

    @Transactional
    public ProjectDto createProject(ProjectCreateRequest request, UserPrincipal currentUser) {
        Customer customer = customerRepository.findById(request.getCustomerId())
                .orElseThrow(() -> new ResourceNotFoundException("Customer not found with id: " + request.getCustomerId()));

        Project project = new Project();
        project.setName(request.getName());
        project.setDescription(request.getDescription());
        project.setCustomer(customer);
        project.setStatus(request.getStatus() != null ? request.getStatus() : ProjectStatus.NOT_STARTED);
        project.setProgressPercentage(request.getProgressPercentage() != null ? request.getProgressPercentage() : 0);
        project.setStartDate(request.getStartDate());
        project.setExpectedCompletionDate(request.getExpectedCompletionDate());
        project.setAssignedTeam(request.getAssignedTeam());

        if (request.getDealId() != null) {
            Deal deal = dealRepository.findById(request.getDealId()).orElse(null);
            project.setDeal(deal);
        }

        project = projectRepository.save(project);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("PROJECT_CREATED", "Project created: " + project.getName(), customer, null, performer));

        return mapToDto(project);
    }

    @Transactional
    public ProjectDto updateProject(Long id, ProjectCreateRequest request, UserPrincipal currentUser) {
        Project project = projectRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Project not found with id: " + id));

        project.setName(request.getName());
        project.setDescription(request.getDescription());
        project.setStatus(request.getStatus());
        project.setProgressPercentage(request.getProgressPercentage());
        project.setStartDate(request.getStartDate());
        project.setExpectedCompletionDate(request.getExpectedCompletionDate());
        project.setAssignedTeam(request.getAssignedTeam());

        project = projectRepository.save(project);
        return mapToDto(project);
    }

    @Transactional
    public ProjectDto addProjectProgressUpdate(Long id, ProjectProgressUpdateRequest request, UserPrincipal currentUser) {
        Project project = projectRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Project not found with id: " + id));

        User user = userRepository.findById(currentUser.getId()).orElse(null);

        project.setProgressPercentage(request.getProgressPercentage());
        if (request.getProgressPercentage() == 100) {
            project.setStatus(ProjectStatus.COMPLETED);
        } else if (project.getStatus() == ProjectStatus.NOT_STARTED && request.getProgressPercentage() > 0) {
            project.setStatus(ProjectStatus.IN_PROGRESS);
        }

        ProjectUpdate update = new ProjectUpdate(
                project,
                request.getTitle(),
                request.getDescription(),
                request.getProgressPercentage(),
                user
        );
        projectUpdateRepository.save(update);

        project = projectRepository.save(project);

        activityRepository.save(new Activity("PROJECT_PROGRESS_UPDATED", "Project progress updated to " + request.getProgressPercentage() + "%: " + project.getName(), project.getCustomer(), null, user));

        return mapToDto(project);
    }

    public ProjectDto mapToDto(Project p) {
        ProjectDto dto = new ProjectDto();
        dto.setId(p.getId());
        dto.setName(p.getName());
        dto.setDescription(p.getDescription());
        if (p.getCustomer() != null) {
            dto.setCustomerId(p.getCustomer().getId());
            dto.setCustomerName(p.getCustomer().getFullName());
        }
        if (p.getDeal() != null) {
            dto.setDealId(p.getDeal().getId());
        }
        dto.setStatus(p.getStatus());
        dto.setProgressPercentage(p.getProgressPercentage());
        dto.setStartDate(p.getStartDate());
        dto.setExpectedCompletionDate(p.getExpectedCompletionDate());
        dto.setAssignedTeam(p.getAssignedTeam());

        List<ProjectUpdateDto> updateDtos = projectUpdateRepository.findByProjectIdOrderByCreatedAtDesc(p.getId()).stream()
                .map(u -> {
                    ProjectUpdateDto ud = new ProjectUpdateDto();
                    ud.setId(u.getId());
                    ud.setProjectId(p.getId());
                    ud.setTitle(u.getTitle());
                    ud.setDescription(u.getDescription());
                    ud.setProgressPercentage(u.getProgressPercentage());
                    if (u.getUpdatedBy() != null) {
                        ud.setUpdatedByName(u.getUpdatedBy().getFullName());
                    }
                    ud.setCreatedAt(u.getCreatedAt());
                    return ud;
                }).collect(Collectors.toList());

        dto.setUpdates(updateDtos);
        dto.setCreatedAt(p.getCreatedAt());
        dto.setUpdatedAt(p.getUpdatedAt());
        return dto;
    }
}
