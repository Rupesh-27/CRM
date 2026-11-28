package com.abctech.crm.service;

import com.abctech.crm.dto.FollowUpCreateRequest;
import com.abctech.crm.dto.FollowUpDto;
import com.abctech.crm.entity.*;
import com.abctech.crm.exception.ResourceNotFoundException;
import com.abctech.crm.repository.*;
import com.abctech.crm.security.UserPrincipal;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class FollowUpService {

    private final FollowUpRepository followUpRepository;
    private final LeadRepository leadRepository;
    private final CustomerRepository customerRepository;
    private final UserRepository userRepository;
    private final ActivityRepository activityRepository;

    public FollowUpService(FollowUpRepository followUpRepository,
                           LeadRepository leadRepository,
                           CustomerRepository customerRepository,
                           UserRepository userRepository,
                           ActivityRepository activityRepository) {
        this.followUpRepository = followUpRepository;
        this.leadRepository = leadRepository;
        this.customerRepository = customerRepository;
        this.userRepository = userRepository;
        this.activityRepository = activityRepository;
    }

    public List<FollowUpDto> getFollowUps(FollowUpStatus status, UserPrincipal currentUser) {
        Long filterAssignedTo = null;
        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec) {
            filterAssignedTo = currentUser.getId();
        }

        return followUpRepository.filterFollowUps(filterAssignedTo, status).stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    public List<FollowUpDto> getUpcomingFollowUps(UserPrincipal currentUser) {
        Long filterAssignedTo = null;
        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec) {
            filterAssignedTo = currentUser.getId();
        }

        return followUpRepository.findUpcomingFollowUps(filterAssignedTo, LocalDate.now()).stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    public List<FollowUpDto> getOverdueFollowUps(UserPrincipal currentUser) {
        Long filterAssignedTo = null;
        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec) {
            filterAssignedTo = currentUser.getId();
        }

        return followUpRepository.findOverdueFollowUps(filterAssignedTo, LocalDate.now()).stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    @Transactional
    public FollowUpDto createFollowUp(FollowUpCreateRequest request, UserPrincipal currentUser) {
        FollowUp followUp = new FollowUp();
        followUp.setTitle(request.getTitle());
        followUp.setScheduledDate(request.getScheduledDate());
        followUp.setScheduledTime(request.getScheduledTime());
        followUp.setNotes(request.getNotes());
        followUp.setStatus(FollowUpStatus.PENDING);

        if (request.getLeadId() != null) {
            Lead lead = leadRepository.findById(request.getLeadId()).orElse(null);
            followUp.setLead(lead);
            if (lead != null && followUp.getCustomer() == null) {
                followUp.setCustomer(lead.getCustomer());
            }
        }

        if (request.getCustomerId() != null) {
            Customer customer = customerRepository.findById(request.getCustomerId()).orElse(null);
            followUp.setCustomer(customer);
        }

        User assignedTo;
        if (request.getAssignedToId() != null) {
            assignedTo = userRepository.findById(request.getAssignedToId())
                    .orElseThrow(() -> new ResourceNotFoundException("Assigned user not found"));
        } else {
            assignedTo = userRepository.findById(currentUser.getId())
                    .orElseThrow(() -> new ResourceNotFoundException("User not found"));
        }
        followUp.setAssignedTo(assignedTo);

        followUp = followUpRepository.save(followUp);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("FOLLOWUP_SCHEDULED", "Follow-up scheduled: " + followUp.getTitle() + " for " + followUp.getScheduledDate(), followUp.getCustomer(), followUp.getLead(), performer));

        return mapToDto(followUp);
    }

    @Transactional
    public FollowUpDto updateFollowUp(Long id, FollowUpCreateRequest request, UserPrincipal currentUser) {
        FollowUp followUp = followUpRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Follow-up not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && !followUp.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to update this follow-up");
        }

        followUp.setTitle(request.getTitle());
        followUp.setScheduledDate(request.getScheduledDate());
        followUp.setScheduledTime(request.getScheduledTime());
        followUp.setNotes(request.getNotes());

        followUp = followUpRepository.save(followUp);
        return mapToDto(followUp);
    }

    @Transactional
    public FollowUpDto completeFollowUp(Long id, String notes, UserPrincipal currentUser) {
        FollowUp followUp = followUpRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Follow-up not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && !followUp.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to complete this follow-up");
        }

        followUp.setStatus(FollowUpStatus.COMPLETED);
        followUp.setCompletedAt(LocalDateTime.now());
        if (notes != null && !notes.isBlank()) {
            followUp.setNotes((followUp.getNotes() != null ? followUp.getNotes() + "\n" : "") + "[Completed] " + notes);
        }

        followUp = followUpRepository.save(followUp);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("FOLLOWUP_COMPLETED", "Follow-up marked completed: " + followUp.getTitle(), followUp.getCustomer(), followUp.getLead(), performer));

        return mapToDto(followUp);
    }

    public FollowUpDto mapToDto(FollowUp f) {
        FollowUpDto dto = new FollowUpDto();
        dto.setId(f.getId());
        dto.setTitle(f.getTitle());
        dto.setScheduledDate(f.getScheduledDate());
        dto.setScheduledTime(f.getScheduledTime());
        dto.setStatus(f.getStatus());
        dto.setNotes(f.getNotes());
        if (f.getLead() != null) {
            dto.setLeadId(f.getLead().getId());
            dto.setLeadTitle(f.getLead().getTitle());
        }
        if (f.getCustomer() != null) {
            dto.setCustomerId(f.getCustomer().getId());
            dto.setCustomerName(f.getCustomer().getFullName());
        }
        if (f.getAssignedTo() != null) {
            dto.setAssignedToId(f.getAssignedTo().getId());
            dto.setAssignedToName(f.getAssignedTo().getFullName());
        }
        dto.setCompletedAt(f.getCompletedAt());
        dto.setCreatedAt(f.getCreatedAt());
        return dto;
    }
}
