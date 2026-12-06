package com.abctech.crm.service;

import com.abctech.crm.dto.*;
import com.abctech.crm.entity.*;
import com.abctech.crm.exception.BadRequestException;
import com.abctech.crm.exception.ResourceNotFoundException;
import com.abctech.crm.repository.*;
import com.abctech.crm.security.UserPrincipal;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class LeadService {

    private final LeadRepository leadRepository;
    private final CustomerRepository customerRepository;
    private final UserRepository userRepository;
    private final DealRepository dealRepository;
    private final ActivityRepository activityRepository;

    public LeadService(LeadRepository leadRepository,
                       CustomerRepository customerRepository,
                       UserRepository userRepository,
                       DealRepository dealRepository,
                       ActivityRepository activityRepository) {
        this.leadRepository = leadRepository;
        this.customerRepository = customerRepository;
        this.userRepository = userRepository;
        this.dealRepository = dealRepository;
        this.activityRepository = activityRepository;
    }

    public List<LeadDto> getAllLeads(String search, LeadStatus status, UserPrincipal currentUser) {
        Long filterAssignedTo = null;
        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec) {
            filterAssignedTo = currentUser.getId();
        }

        List<Lead> list;
        if (search != null && !search.trim().isEmpty()) {
            list = leadRepository.searchLeads(search.trim(), status, filterAssignedTo);
        } else {
            list = leadRepository.filterLeads(status, filterAssignedTo);
        }

        return list.stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    public LeadDto getLeadById(Long id, UserPrincipal currentUser) {
        Lead lead = leadRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Lead not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && lead.getAssignedTo() != null && !lead.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to view this lead");
        }

        return mapToDto(lead);
    }

    @Transactional
    public LeadDto createLead(LeadCreateRequest request, UserPrincipal currentUser) {
        Lead lead = new Lead();
        lead.setTitle(request.getTitle());
        lead.setContactName(request.getContactName());
        lead.setContactEmail(request.getContactEmail());
        lead.setContactPhone(request.getContactPhone());
        lead.setSource(request.getSource() != null ? request.getSource() : "Manual Entry");
        lead.setServiceRequired(request.getServiceRequired());
        lead.setEstimatedValue(request.getEstimatedValue() != null ? request.getEstimatedValue() : BigDecimal.ZERO);
        lead.setNotes(request.getNotes());
        lead.setStatus(LeadStatus.NEW);

        if (request.getCustomerId() != null) {
            Customer customer = customerRepository.findById(request.getCustomerId())
                    .orElseThrow(() -> new ResourceNotFoundException("Customer not found"));
            lead.setCustomer(customer);
            if (lead.getContactName() == null) lead.setContactName(customer.getFullName());
            if (lead.getContactEmail() == null) lead.setContactEmail(customer.getEmail());
            if (lead.getContactPhone() == null) lead.setContactPhone(customer.getPhone());
        }

        User assignedTo = null;
        if (request.getAssignedToId() != null) {
            assignedTo = userRepository.findById(request.getAssignedToId())
                    .orElseThrow(() -> new ResourceNotFoundException("Assigned user not found"));
        } else {
            boolean isSalesExec = currentUser.getAuthorities().stream()
                    .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));
            if (isSalesExec) {
                assignedTo = userRepository.findById(currentUser.getId()).orElse(null);
            }
        }
        lead.setAssignedTo(assignedTo);

        lead = leadRepository.save(lead);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("LEAD_CREATED", "Lead created: " + lead.getTitle(), lead.getCustomer(), lead, performer));

        return mapToDto(lead);
    }

    @Transactional
    public LeadDto updateLead(Long id, LeadCreateRequest request, UserPrincipal currentUser) {
        Lead lead = leadRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Lead not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && lead.getAssignedTo() != null && !lead.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to update this lead");
        }

        lead.setTitle(request.getTitle());
        lead.setContactName(request.getContactName());
        lead.setContactEmail(request.getContactEmail());
        lead.setContactPhone(request.getContactPhone());
        lead.setSource(request.getSource());
        lead.setServiceRequired(request.getServiceRequired());
        lead.setEstimatedValue(request.getEstimatedValue());
        lead.setNotes(request.getNotes());

        if (request.getCustomerId() != null) {
            Customer customer = customerRepository.findById(request.getCustomerId()).orElse(null);
            lead.setCustomer(customer);
        }

        if (request.getAssignedToId() != null && !isSalesExec) {
            User assignedTo = userRepository.findById(request.getAssignedToId()).orElse(null);
            lead.setAssignedTo(assignedTo);
        }

        lead = leadRepository.save(lead);
        return mapToDto(lead);
    }

    @Transactional
    public LeadDto updateLeadStatus(Long id, LeadStatusUpdateRequest request, UserPrincipal currentUser) {
        Lead lead = leadRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Lead not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && lead.getAssignedTo() != null && !lead.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to update status for this lead");
        }

        lead.setStatus(request.getStatus());
        if (request.getNotes() != null && !request.getNotes().isBlank()) {
            lead.setNotes((lead.getNotes() != null ? lead.getNotes() + "\n" : "") + "[" + LocalDate.now() + "] " + request.getNotes());
        }
        lead = leadRepository.save(lead);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("LEAD_STATUS_UPDATED", "Status updated to " + request.getStatus() + " for lead: " + lead.getTitle(), lead.getCustomer(), lead, performer));

        return mapToDto(lead);
    }

    @Transactional
    public LeadDto assignLead(Long id, LeadAssignRequest request, UserPrincipal currentUser) {
        Lead lead = leadRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Lead not found with id: " + id));

        User salesExec = userRepository.findById(request.getSalesExecutiveId())
                .orElseThrow(() -> new ResourceNotFoundException("Sales executive not found with id: " + request.getSalesExecutiveId()));

        lead.setAssignedTo(salesExec);
        lead = leadRepository.save(lead);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("LEAD_ASSIGNED", "Lead assigned to " + salesExec.getFullName(), lead.getCustomer(), lead, performer));

        return mapToDto(lead);
    }

    @Transactional
    public DealDto convertLeadToDeal(Long id, UserPrincipal currentUser) {
        Lead lead = leadRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Lead not found with id: " + id));

        if (lead.getStatus() == LeadStatus.CONVERTED) {
            throw new BadRequestException("This lead has already been converted into a deal");
        }

        lead.setStatus(LeadStatus.CONVERTED);
        leadRepository.save(lead);

        Customer customer = lead.getCustomer();
        if (customer == null && lead.getContactEmail() != null && !lead.getContactEmail().isBlank()) {
            customer = customerRepository.findByEmail(lead.getContactEmail().trim().toLowerCase()).orElse(null);
        }
        if (customer == null) {
            customer = new Customer(
                    lead.getContactName() != null ? lead.getContactName() : lead.getTitle(),
                    lead.getContactEmail() != null ? lead.getContactEmail().trim().toLowerCase() : "customer_" + System.currentTimeMillis() + "@inzovate.com",
                    lead.getContactPhone(),
                    "ABC Client",
                    "",
                    lead.getAssignedTo()
            );
            customer = customerRepository.save(customer);
        }
        lead.setCustomer(customer);
        leadRepository.save(lead);

        User assignedUser = lead.getAssignedTo() != null ? lead.getAssignedTo() :
                userRepository.findById(currentUser.getId()).orElseThrow();

        Deal deal = new Deal();
        deal.setTitle("Deal: " + lead.getTitle());
        deal.setCustomer(customer);
        deal.setLead(lead);
        deal.setDealValue(lead.getEstimatedValue() != null ? lead.getEstimatedValue() : BigDecimal.ZERO);
        deal.setStatus(DealStatus.WON);
        deal.setClosedDate(LocalDate.now());
        deal.setAssignedTo(assignedUser);
        deal.setNotes("Automatically created upon lead conversion.");
        deal = dealRepository.save(deal);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("LEAD_CONVERTED", "Lead converted to won deal: " + deal.getTitle(), customer, lead, performer));

        DealDto dto = new DealDto();
        dto.setId(deal.getId());
        dto.setTitle(deal.getTitle());
        dto.setCustomerId(customer.getId());
        dto.setCustomerName(customer.getFullName());
        dto.setLeadId(lead.getId());
        dto.setLeadTitle(lead.getTitle());
        dto.setDealValue(deal.getDealValue());
        dto.setStatus(deal.getStatus());
        dto.setClosedDate(deal.getClosedDate());
        dto.setAssignedToId(assignedUser.getId());
        dto.setAssignedToName(assignedUser.getFullName());
        dto.setNotes(deal.getNotes());
        dto.setCreatedAt(deal.getCreatedAt());
        dto.setUpdatedAt(deal.getUpdatedAt());
        return dto;
    }

    public LeadDto mapToDto(Lead lead) {
        LeadDto dto = new LeadDto();
        dto.setId(lead.getId());
        dto.setTitle(lead.getTitle());
        if (lead.getCustomer() != null) {
            dto.setCustomerId(lead.getCustomer().getId());
            dto.setCustomerName(lead.getCustomer().getFullName());
        }
        dto.setContactName(lead.getContactName());
        dto.setContactEmail(lead.getContactEmail());
        dto.setContactPhone(lead.getContactPhone());
        dto.setSource(lead.getSource());
        dto.setServiceRequired(lead.getServiceRequired());
        dto.setEstimatedValue(lead.getEstimatedValue());
        dto.setStatus(lead.getStatus());
        dto.setNotes(lead.getNotes());
        if (lead.getAssignedTo() != null) {
            dto.setAssignedToId(lead.getAssignedTo().getId());
            dto.setAssignedToName(lead.getAssignedTo().getFullName());
        }
        dto.setCreatedAt(lead.getCreatedAt());
        dto.setUpdatedAt(lead.getUpdatedAt());
        return dto;
    }
}
