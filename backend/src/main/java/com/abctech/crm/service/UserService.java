package com.abctech.crm.service;

import com.abctech.crm.dto.AdminResetPasswordRequest;
import com.abctech.crm.dto.CreateEmployeeRequest;
import com.abctech.crm.dto.UserSummaryDto;
import com.abctech.crm.entity.Role;
import com.abctech.crm.entity.RoleName;
import com.abctech.crm.entity.User;
import com.abctech.crm.exception.BadRequestException;
import com.abctech.crm.exception.ResourceNotFoundException;
import com.abctech.crm.repository.RoleRepository;
import com.abctech.crm.repository.UserRepository;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.Arrays;
import java.util.List;
import java.util.stream.Collectors;

@Service
public class UserService {

    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final PasswordEncoder passwordEncoder;

    public UserService(UserRepository userRepository,
                       RoleRepository roleRepository,
                       PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.passwordEncoder = passwordEncoder;
    }

    public List<UserSummaryDto> getAllEmployees() {
        List<RoleName> employeeRoles = Arrays.asList(
                RoleName.ROLE_ADMIN,
                RoleName.ROLE_MANAGER,
                RoleName.ROLE_SALES_EXECUTIVE
        );
        return userRepository.findEmployeesByRoles(employeeRoles).stream()
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    public List<UserSummaryDto> getSalesExecutives() {
        List<RoleName> repRoles = Arrays.asList(RoleName.ROLE_MANAGER, RoleName.ROLE_SALES_EXECUTIVE);
        return userRepository.findEmployeesByRoles(repRoles).stream()
                .filter(User::isActive)
                .map(this::mapToDto)
                .collect(Collectors.toList());
    }

    @Transactional
    public UserSummaryDto createEmployee(CreateEmployeeRequest request) {
        if (userRepository.existsByEmail(request.getEmail().trim())) {
            throw new BadRequestException("User with this email already exists");
        }

        RoleName roleName;
        try {
            roleName = RoleName.valueOf(request.getRole().trim());
        } catch (IllegalArgumentException e) {
            throw new BadRequestException("Invalid role specified: " + request.getRole());
        }

        if (roleName == RoleName.ROLE_CUSTOMER) {
            throw new BadRequestException("Cannot create customer accounts from employee administration");
        }

        Role role = roleRepository.findByName(roleName)
                .orElseThrow(() -> new ResourceNotFoundException("Role not found: " + roleName));

        User user = new User(
                request.getFullName().trim(),
                request.getEmail().trim().toLowerCase(),
                passwordEncoder.encode(request.getPassword()),
                request.getPhone(),
                role
        );
        user = userRepository.save(user);

        return mapToDto(user);
    }

    @Transactional
    public UserSummaryDto toggleUserStatus(Long id, boolean active) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        user.setActive(active);
        user = userRepository.save(user);
        return mapToDto(user);
    }

    @Transactional
    public UserSummaryDto resetEmployeePassword(Long id, AdminResetPasswordRequest request) {
        User user = userRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("User not found with id: " + id));
        if (user.getRole().getName() == RoleName.ROLE_CUSTOMER) {
            throw new BadRequestException("Cannot reset customer portal password from employee administration");
        }
        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        user = userRepository.save(user);
        return mapToDto(user);
    }

    public UserSummaryDto mapToDto(User user) {
        UserSummaryDto dto = new UserSummaryDto();
        dto.setId(user.getId());
        dto.setFullName(user.getFullName());
        dto.setEmail(user.getEmail());
        dto.setPhone(user.getPhone());
        dto.setRole(user.getRole().getName().name());
        dto.setActive(user.isActive());
        dto.setCreatedAt(user.getCreatedAt());
        return dto;
    }
}
