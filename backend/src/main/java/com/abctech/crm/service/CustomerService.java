package com.abctech.crm.service;

import com.abctech.crm.dto.CustomerCreateRequest;
import com.abctech.crm.dto.CustomerDto;
import com.abctech.crm.entity.Activity;
import com.abctech.crm.entity.Customer;
import com.abctech.crm.entity.CustomerStatus;
import com.abctech.crm.entity.User;
import com.abctech.crm.exception.BadRequestException;
import com.abctech.crm.exception.ResourceNotFoundException;
import com.abctech.crm.repository.ActivityRepository;
import com.abctech.crm.repository.CustomerRepository;
import com.abctech.crm.repository.UserRepository;
import com.abctech.crm.security.UserPrincipal;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
public class CustomerService {

    private final CustomerRepository customerRepository;
    private final UserRepository userRepository;
    private final ActivityRepository activityRepository;

    public CustomerService(CustomerRepository customerRepository,
                           UserRepository userRepository,
                           ActivityRepository activityRepository) {
        this.customerRepository = customerRepository;
        this.userRepository = userRepository;
        this.activityRepository = activityRepository;
    }

    public List<CustomerDto> getAllCustomers(String search, CustomerStatus status, UserPrincipal currentUser) {
        Long filterAssignedTo = null;
        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec) {
            filterAssignedTo = currentUser.getId();
        }

        List<Customer> list;
        if (search != null && !search.trim().isEmpty()) {
            list = customerRepository.searchCustomers(search.trim(), status, filterAssignedTo);
        } else {
            list = customerRepository.filterCustomers(status, filterAssignedTo);
        }

        return list.stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    public CustomerDto getCustomerById(Long id, UserPrincipal currentUser) {
        Customer customer = customerRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Customer not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && customer.getAssignedTo() != null && !customer.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to view this customer");
        }

        return mapToDto(customer);
    }

    @Transactional
    public CustomerDto createCustomer(CustomerCreateRequest request, UserPrincipal currentUser) {
        if (customerRepository.existsByEmail(request.getEmail().trim())) {
            throw new BadRequestException("Customer with this email already exists");
        }

        User assignedTo = null;
        if (request.getAssignedToId() != null) {
            assignedTo = userRepository.findById(request.getAssignedToId())
                    .orElseThrow(() -> new ResourceNotFoundException("Assigned user not found"));
        } else {
            // If created by a sales executive, default assign to self
            boolean isSalesExec = currentUser.getAuthorities().stream()
                    .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));
            if (isSalesExec) {
                assignedTo = userRepository.findById(currentUser.getId()).orElse(null);
            }
        }

        Customer customer = new Customer(
                request.getFullName().trim(),
                request.getEmail().trim().toLowerCase(),
                request.getPhone(),
                request.getCompanyName(),
                request.getAddress(),
                assignedTo
        );
        customer = customerRepository.save(customer);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("CUSTOMER_CREATED", "Customer record created for " + customer.getFullName(), customer, null, performer));

        return mapToDto(customer);
    }

    @Transactional
    public CustomerDto updateCustomer(Long id, CustomerCreateRequest request, UserPrincipal currentUser) {
        Customer customer = customerRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Customer not found with id: " + id));

        boolean isSalesExec = currentUser.getAuthorities().stream()
                .anyMatch(a -> a.getAuthority().equals("ROLE_SALES_EXECUTIVE"));

        if (isSalesExec && customer.getAssignedTo() != null && !customer.getAssignedTo().getId().equals(currentUser.getId())) {
            throw new AccessDeniedException("You are not authorized to update this customer");
        }

        customer.setFullName(request.getFullName().trim());
        customer.setPhone(request.getPhone());
        customer.setCompanyName(request.getCompanyName());
        customer.setAddress(request.getAddress());

        if (request.getAssignedToId() != null && !isSalesExec) {
            User assignedTo = userRepository.findById(request.getAssignedToId())
                    .orElseThrow(() -> new ResourceNotFoundException("Assigned user not found"));
            customer.setAssignedTo(assignedTo);
        }

        customer = customerRepository.save(customer);
        return mapToDto(customer);
    }

    @Transactional
    public void deleteCustomer(Long id, UserPrincipal currentUser) {
        Customer customer = customerRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Customer not found with id: " + id));

        // Soft delete / deactivate or remove
        customer.setStatus(CustomerStatus.INACTIVE);
        customerRepository.save(customer);

        User performer = userRepository.findById(currentUser.getId()).orElse(null);
        activityRepository.save(new Activity("CUSTOMER_DEACTIVATED", "Customer marked inactive: " + customer.getFullName(), customer, null, performer));
    }

    public CustomerDto mapToDto(Customer c) {
        CustomerDto dto = new CustomerDto();
        dto.setId(c.getId());
        dto.setFullName(c.getFullName());
        dto.setEmail(c.getEmail());
        dto.setPhone(c.getPhone());
        dto.setCompanyName(c.getCompanyName());
        dto.setAddress(c.getAddress());
        dto.setStatus(c.getStatus());
        if (c.getAssignedTo() != null) {
            dto.setAssignedToId(c.getAssignedTo().getId());
            dto.setAssignedToName(c.getAssignedTo().getFullName());
        }
        if (c.getUserAccount() != null) {
            dto.setUserAccountId(c.getUserAccount().getId());
        }
        dto.setCreatedAt(c.getCreatedAt());
        dto.setUpdatedAt(c.getUpdatedAt());
        return dto;
    }
}
