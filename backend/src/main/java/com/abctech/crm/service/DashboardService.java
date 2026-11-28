package com.abctech.crm.service;

import com.abctech.crm.dto.*;
import com.abctech.crm.entity.*;
import com.abctech.crm.repository.*;
import com.abctech.crm.security.UserPrincipal;
import org.springframework.stereotype.Service;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class DashboardService {

    private final CustomerRepository customerRepository;
    private final UserRepository userRepository;
    private final LeadRepository leadRepository;
    private final FollowUpRepository followUpRepository;
    private final DealRepository dealRepository;
    private final ProjectRepository projectRepository;
    private final LeadService leadService;
    private final FollowUpService followUpService;
    private final CustomerService customerService;
    private final ProjectService projectService;

    public DashboardService(CustomerRepository customerRepository,
                            UserRepository userRepository,
                            LeadRepository leadRepository,
                            FollowUpRepository followUpRepository,
                            DealRepository dealRepository,
                            ProjectRepository projectRepository,
                            LeadService leadService,
                            FollowUpService followUpService,
                            CustomerService customerService,
                            ProjectService projectService) {
        this.customerRepository = customerRepository;
        this.userRepository = userRepository;
        this.leadRepository = leadRepository;
        this.followUpRepository = followUpRepository;
        this.dealRepository = dealRepository;
        this.projectRepository = projectRepository;
        this.leadService = leadService;
        this.followUpService = followUpService;
        this.customerService = customerService;
        this.projectService = projectService;
    }

    public AdminDashboardDto getAdminDashboard() {
        AdminDashboardDto dto = new AdminDashboardDto();
        dto.setTotalCustomers(customerRepository.count());
        dto.setTotalEmployees(userRepository.countByRoleName(RoleName.ROLE_MANAGER)
                + userRepository.countByRoleName(RoleName.ROLE_SALES_EXECUTIVE)
                + userRepository.countByRoleName(RoleName.ROLE_ADMIN));
        dto.setTotalLeads(leadRepository.count());
        dto.setNewLeads(leadRepository.countByStatus(LeadStatus.NEW));
        dto.setConvertedLeads(leadRepository.countByStatus(LeadStatus.CONVERTED));
        dto.setLostLeads(leadRepository.countByStatus(LeadStatus.LOST));
        dto.setTotalFollowUps(followUpRepository.count());
        dto.setPendingFollowUps(followUpRepository.countByStatus(FollowUpStatus.PENDING));
        dto.setTotalSalesValue(dealRepository.calculateTotalWonDealValue());
        dto.setTotalProjects(projectRepository.count());

        List<LeadDto> recentLeads = leadRepository.findAll().stream()
                .sorted((a, b) -> b.getCreatedAt().compareTo(a.getCreatedAt()))
                .limit(5)
                .map(leadService::mapToDto)
                .collect(Collectors.toList());
        dto.setRecentLeads(recentLeads);

        List<FollowUpDto> upcoming = followUpRepository.findUpcomingFollowUps(null, LocalDate.now()).stream()
                .limit(5)
                .map(followUpService::mapToDto)
                .collect(Collectors.toList());
        dto.setUpcomingFollowUps(upcoming);

        return dto;
    }

    public ManagerDashboardDto getManagerDashboard(UserPrincipal currentUser) {
        ManagerDashboardDto dto = new ManagerDashboardDto();
        dto.setTotalTeamMembers(userRepository.countByRoleName(RoleName.ROLE_SALES_EXECUTIVE));
        dto.setTotalCustomers(customerRepository.count());
        dto.setTotalTeamLeads(leadRepository.count());
        dto.setConvertedLeads(leadRepository.countByStatus(LeadStatus.CONVERTED));
        dto.setPendingFollowUps(followUpRepository.countByStatus(FollowUpStatus.PENDING));
        dto.setTeamSalesPerformance(dealRepository.calculateTotalWonDealValue());

        List<LeadDto> recentLeads = leadRepository.findAll().stream()
                .sorted((a, b) -> b.getCreatedAt().compareTo(a.getCreatedAt()))
                .limit(5)
                .map(leadService::mapToDto)
                .collect(Collectors.toList());
        dto.setRecentLeads(recentLeads);

        List<FollowUpDto> upcoming = followUpRepository.findUpcomingFollowUps(null, LocalDate.now()).stream()
                .limit(5)
                .map(followUpService::mapToDto)
                .collect(Collectors.toList());
        dto.setUpcomingFollowUps(upcoming);

        return dto;
    }

    public SalesDashboardDto getSalesDashboard(UserPrincipal currentUser) {
        Long userId = currentUser.getId();
        SalesDashboardDto dto = new SalesDashboardDto();
        dto.setMyAssignedCustomers(customerRepository.countByAssignedToId(userId));
        dto.setMyAssignedLeads(leadRepository.countByAssignedToId(userId));
        dto.setNewEnquiries(leadRepository.countByAssignedToIdAndStatus(userId, LeadStatus.NEW));
        dto.setPendingFollowUps(followUpRepository.countByAssignedToIdAndStatus(userId, FollowUpStatus.PENDING));
        dto.setConvertedLeads(leadRepository.countByAssignedToIdAndStatus(userId, LeadStatus.CONVERTED));
        dto.setPersonalSalesPerformance(dealRepository.calculateTotalWonDealValueByAssignedTo(userId));

        List<LeadDto> myLeads = leadRepository.findByAssignedToId(userId).stream()
                .sorted((a, b) -> b.getCreatedAt().compareTo(a.getCreatedAt()))
                .limit(5)
                .map(leadService::mapToDto)
                .collect(Collectors.toList());
        dto.setMyLeads(myLeads);

        List<FollowUpDto> myUpcoming = followUpRepository.findUpcomingFollowUps(userId, LocalDate.now()).stream()
                .limit(5)
                .map(followUpService::mapToDto)
                .collect(Collectors.toList());
        dto.setMyUpcomingFollowUps(myUpcoming);

        return dto;
    }

    public CustomerDashboardDto getCustomerDashboard(UserPrincipal currentUser) {
        Customer customer = customerRepository.findByUserAccountId(currentUser.getId())
                .orElseGet(() -> customerRepository.findByEmail(currentUser.getEmail())
                        .orElse(null));

        CustomerDashboardDto dto = new CustomerDashboardDto();
        if (customer == null) {
            dto.setWelcomeMessage("Welcome to Inzovate Technologies Customer Portal");
            return dto;
        }

        dto.setWelcomeMessage("Welcome back, " + customer.getFullName());
        dto.setProfileSummary(customerService.mapToDto(customer));

        List<Lead> enquiries = leadRepository.findByCustomerId(customer.getId());
        dto.setTotalEnquiries(enquiries.size());

        List<Project> projects = projectRepository.findByCustomerId(customer.getId());
        dto.setTotalProjects(projects.size());
        dto.setInProgressProjects(projects.stream().filter(p -> p.getStatus() == ProjectStatus.IN_PROGRESS).count());

        if (customer.getAssignedTo() != null) {
            dto.setAssignedSalesExecutiveName(customer.getAssignedTo().getFullName());
            dto.setAssignedSalesExecutiveEmail(customer.getAssignedTo().getEmail());
            dto.setAssignedSalesExecutivePhone(customer.getAssignedTo().getPhone());
        }

        dto.setRecentEnquiries(enquiries.stream()
                .sorted((a, b) -> b.getCreatedAt().compareTo(a.getCreatedAt()))
                .limit(5)
                .map(leadService::mapToDto)
                .collect(Collectors.toList()));

        dto.setCurrentProjects(projects.stream()
                .map(projectService::mapToDto)
                .collect(Collectors.toList()));

        return dto;
    }
}
