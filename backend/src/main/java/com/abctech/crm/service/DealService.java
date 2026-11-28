package com.abctech.crm.service;

import com.abctech.crm.dto.DealCreateRequest;
import com.abctech.crm.dto.DealDto;
import com.abctech.crm.entity.*;
import com.abctech.crm.exception.ResourceNotFoundException;
import com.abctech.crm.repository.*;
import com.abctech.crm.security.UserPrincipal;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class DealService {

    private final DealRepository dealRepository;
    private final CustomerRepository customerRepository;
    private final LeadRepository leadRepository;
    private final UserRepository userRepository;
    private final ActivityRepository activityRepository;

    public DealService(DealRepository dealRepository,
                       CustomerRepository customerRepository,
                       LeadRepository leadRepository,
                       UserRepository userRepository,
                       ActivityRepository activityRepository) {
        this.dealRepository = dealRepository;
        this.customerRepository = customerRepository;
        this.leadRepository = leadRepository;
        this.userRepository = userRepository;
        this.activityRepository = activityRepository;
    }

    public List<DealDto> getDeals(DealStatus status, UserPrincipal currentUser) {
        Long filterAssignedTo = null;
        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec) {
            filterAssignedTo = currentUser.getId();
        }

        return dealRepository.filterDeals(filterAssignedTo, status).stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    public DealDto getDealById(Long id, UserPrincipal currentUser) {
        Deal deal = dealRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Deal not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && !deal.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to view this deal");
        }

        return mapToDto(deal);
    }

    @Transactional
    public DealDto createDeal(DealCreateRequest request, UserPrincipal currentUser) {
        Customer customer = customerRepository.findById(request.getCustomerId())
                .orElseThrow(() -> new ResourceNotFoundException("Customer not found with id: " + request.getCustomerId()));

        Deal deal = new Deal();
        deal.setTitle(request.getTitle());
        deal.setCustomer(customer);
        deal.setDealValue(request.getDealValue());
        deal.setStatus(request.getStatus() != null ? request.getStatus() : DealStatus.OPEN);
        deal.setClosedDate(request.getClosedDate());
        deal.setNotes(request.getNotes());

        if (request.getLeadId() != null) {
            Lead lead = leadRepository.findById(request.getLeadId()).orElse(null);
            deal.setLead(lead);
        }

        User assignedTo;
        if (request.getAssignedToId() != null) {
            assignedTo = userRepository.findById(request.getAssignedToId())
                    .orElseThrow(() -> new ResourceNotFoundException("Assigned user not found"));
        } else {
            assignedTo = userRepository.findById(currentUser.getId()).orElseThrow();
        }
        deal.setAssignedTo(assignedTo);

        deal = dealRepository.save(deal);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("DEAL_CREATED", "Deal created: " + deal.getTitle() + " ($" + deal.getDealValue() + ")", customer, deal.getLead(), performer));

        return mapToDto(deal);
    }

    @Transactional
    public DealDto updateDeal(Long id, DealCreateRequest request, UserPrincipal currentUser) {
        Deal deal = dealRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Deal not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && !deal.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to update this deal");
        }

        deal.setTitle(request.getTitle());
        deal.setDealValue(request.getDealValue());
        deal.setStatus(request.getStatus());
        deal.setClosedDate(request.getClosedDate());
        deal.setNotes(request.getNotes());

        if (request.getCustomerId() != null) {
            Customer customer = customerRepository.findById(request.getCustomerId()).orElse(null);
            deal.setCustomer(customer);
        }

        if (request.getAssignedToId() != null && !isSalesExec) {
            User assignedTo = userRepository.findById(request.getAssignedToId()).orElse(null);
            deal.setAssignedTo(assignedTo);
        }

        deal = dealRepository.save(deal);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        String action = (deal.getStatus() == DealStatus.WON) ? "DEAL_WON" : (deal.getStatus() == DealStatus.LOST) ? "DEAL_LOST" : "DEAL_UPDATED";
        activityRepository.save(new Activity(action, "Deal updated: " + deal.getTitle() + " (Status: " + deal.getStatus() + ", Value: $" + deal.getDealValue() + ")", deal.getCustomer(), deal.getLead(), performer));

        return mapToDto(deal);
    }

    public DealDto mapToDto(Deal deal) {
        DealDto dto = new DealDto();
        dto.setId(deal.getId());
        dto.setTitle(deal.getTitle());
        if (deal.getCustomer() != null) {
            dto.setCustomerId(deal.getCustomer().getId());
            dto.setCustomerName(deal.getCustomer().getFullName());
        }
        if (deal.getLead() != null) {
            dto.setLeadId(deal.getLead().getId());
            dto.setLeadTitle(deal.getLead().getTitle());
        }
        dto.setDealValue(deal.getDealValue());
        dto.setStatus(deal.getStatus());
        dto.setClosedDate(deal.getClosedDate());
        if (deal.getAssignedTo() != null) {
            dto.setAssignedToId(deal.getAssignedTo().getId());
            dto.setAssignedToName(deal.getAssignedTo().getFullName());
        }
        dto.setNotes(deal.getNotes());
        dto.setCreatedAt(deal.getCreatedAt());
        dto.setUpdatedAt(deal.getUpdatedAt());
        return dto;
    }
}
