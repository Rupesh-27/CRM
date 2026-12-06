package com.abctech.crm.service;

import com.abctech.crm.dto.*;
import com.abctech.crm.entity.*;
import com.abctech.crm.exception.BadRequestException;
import com.abctech.crm.exception.ResourceNotFoundException;
import com.abctech.crm.repository.CustomerRepository;
import com.abctech.crm.repository.RoleRepository;
import com.abctech.crm.repository.UserRepository;
import com.abctech.crm.security.JwtTokenProvider;
import com.abctech.crm.security.UserPrincipal;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class AuthService {

    private final AuthenticationManager authenticationManager;
    private final UserRepository userRepository;
    private final RoleRepository roleRepository;
    private final CustomerRepository customerRepository;
    private final PasswordEncoder passwordEncoder;
    private final JwtTokenProvider tokenProvider;

    public AuthService(AuthenticationManager authenticationManager,
                       UserRepository userRepository,
                       RoleRepository roleRepository,
                       CustomerRepository customerRepository,
                       PasswordEncoder passwordEncoder,
                       JwtTokenProvider tokenProvider) {
        this.authenticationManager = authenticationManager;
        this.userRepository = userRepository;
        this.roleRepository = roleRepository;
        this.customerRepository = customerRepository;
        this.passwordEncoder = passwordEncoder;
        this.tokenProvider = tokenProvider;
    }

    public JwtAuthResponse loginEmployee(LoginRequest loginRequest) {
        return authenticateWithRoleCheck(loginRequest, false);
    }

    public JwtAuthResponse loginCustomer(LoginRequest loginRequest) {
        return authenticateWithRoleCheck(loginRequest, true);
    }

    private JwtAuthResponse authenticateWithRoleCheck(LoginRequest loginRequest, boolean requireCustomer) {
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(
                        loginRequest.getEmail().trim(),
                        loginRequest.getPassword()
                )
        );

        UserPrincipal userPrincipal = (UserPrincipal) authentication.getPrincipal();
        User user = userRepository.findByEmail(userPrincipal.getEmail())
                .orElseThrow(() -> new ResourceNotFoundException(requireCustomer ? "Customer account not found" : "User not found"));

        boolean isCustomerAccount = user.getRole().getName() == RoleName.ROLE_CUSTOMER;
        if (requireCustomer && !isCustomerAccount) {
            throw new BadRequestException("Employee accounts must log in via internal employee login");
        }
        if (!requireCustomer && isCustomerAccount) {
            throw new BadRequestException("Customers must log in via the customer portal login");
        }

        SecurityContextHolder.getContext().setAuthentication(authentication);
        String jwt = tokenProvider.generateToken(authentication, loginRequest.isRememberMe());

        return new JwtAuthResponse(
                jwt,
                user.getId(),
                user.getFullName(),
                user.getEmail(),
                user.getRole().getName().name()
        );
    }

    @Transactional
    public JwtAuthResponse registerCustomer(CustomerRegisterRequest request) {
        if (userRepository.existsByEmail(request.getEmail().trim())) {
            throw new BadRequestException("An account with this email address already exists");
        }

        Role customerRole = roleRepository.findByName(RoleName.ROLE_CUSTOMER)
                .orElseThrow(() -> new ResourceNotFoundException("ROLE_CUSTOMER role not configured"));

        // 1. Create User
        User user = new User(
                request.getFullName().trim(),
                request.getEmail().trim().toLowerCase(),
                passwordEncoder.encode(request.getPassword()),
                request.getPhone(),
                customerRole
        );
        user = userRepository.save(user);

        // 2. Create or link Customer record
        Customer customer = customerRepository.findByEmail(request.getEmail().trim().toLowerCase())
                .orElse(new Customer());

        customer.setFullName(request.getFullName().trim());
        customer.setEmail(request.getEmail().trim().toLowerCase());
        customer.setPhone(request.getPhone());
        customer.setCompanyName(request.getCompanyName());
        customer.setAddress(request.getAddress());
        customer.setStatus(CustomerStatus.ACTIVE);
        customer.setUserAccount(user);
        customerRepository.save(customer);

        // Authenticate & generate token
        Authentication authentication = authenticationManager.authenticate(
                new UsernamePasswordAuthenticationToken(request.getEmail().trim(), request.getPassword())
        );
        SecurityContextHolder.getContext().setAuthentication(authentication);
        String jwt = tokenProvider.generateToken(authentication);

        return new JwtAuthResponse(
                jwt,
                user.getId(),
                user.getFullName(),
                user.getEmail(),
                customerRole.getName().name()
        );
    }

    public UserSummaryDto getCurrentUser(UserPrincipal userPrincipal) {
        if (userPrincipal == null) {
            throw new BadRequestException("Full authentication is required to access user profile");
        }
        User user = userRepository.findById(userPrincipal.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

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

    @Transactional
    public void changePassword(UserPrincipal userPrincipal, ChangePasswordRequest request) {
        if (userPrincipal == null) {
            throw new BadRequestException("Full authentication is required to change password");
        }
        User user = userRepository.findById(userPrincipal.getId())
                .orElseThrow(() -> new ResourceNotFoundException("User not found"));

        if (!passwordEncoder.matches(request.getCurrentPassword(), user.getPassword())) {
            throw new BadRequestException("Current password is incorrect");
        }

        user.setPassword(passwordEncoder.encode(request.getNewPassword()));
        userRepository.save(user);
    }
}
