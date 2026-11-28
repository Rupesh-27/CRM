package com.abctech.crm.service;

import com.abctech.crm.dto.*;
import com.abctech.crm.entity.Customer;
import com.abctech.crm.entity.Lead;
import com.abctech.crm.entity.LeadStatus;
import com.abctech.crm.entity.Project;
import com.abctech.crm.exception.BadRequestException;
import com.abctech.crm.exception.ResourceNotFoundException;
import com.abctech.crm.repository.*;
import com.abctech.crm.security.UserPrincipal;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class CustomerPortalService {

    private final CustomerRepository customerRepository;
    private final LeadRepository leadRepository;
    private final ProjectRepository projectRepository;
    private final CustomerService customerService;
    private final LeadService leadService;
    private final ProjectService projectService;

    public CustomerPortalService(CustomerRepository customerRepository,
                                 LeadRepository leadRepository,
                                 ProjectRepository projectRepository,
                                 CustomerService customerService,
                                 LeadService leadService,
                                 ProjectService projectService) {
        this.customerRepository = customerRepository;
        this.leadRepository = leadRepository;
        this.projectRepository = projectRepository;
        this.customerService = customerService;
        this.leadService = leadService;
        this.projectService = projectService;
    }

    private Customer getCustomerForCurrentUser(UserPrincipal currentUser) {
        return customerRepository.findByUserAccountId(currentUser.getId())
                .orElseGet(() -> customerRepository.findByEmail(currentUser.getEmail())
                        .orElseThrow(() -> new ResourceNotFoundException("Customer profile not found for user")));
    }

    public CustomerDto getProfile(UserPrincipal currentUser) {
        Customer customer = getCustomerForCurrentUser(currentUser);
        return customerService.mapToDto(customer);
    }

    @Transactional
    public CustomerDto updateProfile(CustomerProfileUpdateRequest request, UserPrincipal currentUser) {
        Customer customer = getCustomerForCurrentUser(currentUser);
        customer.setFullName(request.getFullName().trim());
        customer.setPhone(request.getPhone());
        customer.setCompanyName(request.getCompanyName());
        customer.setAddress(request.getAddress());
        customer = customerRepository.save(customer);
        return customerService.mapToDto(customer);
    }

    public List<LeadDto> getEnquiries(UserPrincipal currentUser) {
        Customer customer = getCustomerForCurrentUser(currentUser);
        return leadRepository.findByCustomerId(customer.getId()).stream()
                .map(leadService::mapToDto)
                .collect(Collectors.toList());
    }

    @Transactional
    public LeadDto submitEnquiry(LeadCreateRequest request, UserPrincipal currentUser) {
        Customer customer = getCustomerForCurrentUser(currentUser);

        Lead lead = new Lead();
        lead.setTitle(request.getTitle());
        lead.setCustomer(customer);
        lead.setContactName(customer.getFullName());
        lead.setContactEmail(customer.getEmail());
        lead.setContactPhone(customer.getPhone());
        lead.setSource("Customer Portal");
        lead.setServiceRequired(request.getServiceRequired());
        lead.setEstimatedValue(request.getEstimatedValue() != null ? request.getEstimatedValue() : BigDecimal.ZERO);
        lead.setNotes(request.getNotes());
        lead.setStatus(LeadStatus.NEW);
        lead.setAssignedTo(customer.getAssignedTo());

        lead = leadRepository.save(lead);
        return leadService.mapToDto(lead);
    }

    public List<ProjectDto> getProjects(UserPrincipal currentUser) {
        Customer customer = getCustomerForCurrentUser(currentUser);
        return projectRepository.findByCustomerId(customer.getId()).stream()
                .map(projectService::mapToDto)
                .collect(Collectors.toList());
    }

    public ProjectDto getProjectById(Long projectId, UserPrincipal currentUser) {
        Customer customer = getCustomerForCurrentUser(currentUser);
        Project project = projectRepository.findById(projectId)
                .orElseThrow(() -> new ResourceNotFoundException("Project not found with id: " + projectId));

        if (!project.getCustomer().getId().equals(customer.getId())) {
            throw new AccessDeniedException("You are not authorized to view this project");
        }

        return projectService.mapToDto(project);
    }
}
