package com.abctech.crm.config;

import com.abctech.crm.entity.*;
import com.abctech.crm.repository.*;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.boot.CommandLineRunner;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Component;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalTime;
import java.util.Map;

@Component
public class DataInitializer implements CommandLineRunner {

    private static final Logger logger = LoggerFactory.getLogger(DataInitializer.class);

    private final RoleRepository roleRepository;
    private final UserRepository userRepository;
    private final CustomerRepository customerRepository;
    private final LeadRepository leadRepository;
    private final FollowUpRepository followUpRepository;
    private final DealRepository dealRepository;
    private final ProjectRepository projectRepository;
    private final ProjectUpdateRepository projectUpdateRepository;
    private final ActivityRepository activityRepository;
    private final PasswordEncoder passwordEncoder;

    public DataInitializer(RoleRepository roleRepository,
                           UserRepository userRepository,
                           CustomerRepository customerRepository,
                           LeadRepository leadRepository,
                           FollowUpRepository followUpRepository,
                           DealRepository dealRepository,
                           ProjectRepository projectRepository,
                           ProjectUpdateRepository projectUpdateRepository,
                           ActivityRepository activityRepository,
                           PasswordEncoder passwordEncoder) {
        this.roleRepository = roleRepository;
        this.userRepository = userRepository;
        this.customerRepository = customerRepository;
        this.leadRepository = leadRepository;
        this.followUpRepository = followUpRepository;
        this.dealRepository = dealRepository;
        this.projectRepository = projectRepository;
        this.projectUpdateRepository = projectUpdateRepository;
        this.activityRepository = activityRepository;
        this.passwordEncoder = passwordEncoder;
    }

    @Override
    public void run(String... args) {
        seedRoles();
        migrateLegacyDemoEmails();
        seedUsersAndCRMData();
    }

    private void migrateLegacyDemoEmails() {
        Map<String, String> emailMigrations = Map.of(
                "admin@abctech.com", "admin@inzovate.com",
                "manager@abctech.com", "manager@inzovate.com",
                "john.sales@abctech.com", "john.sales@inzovate.com",
                "emily.sales@abctech.com", "emily.sales@inzovate.com"
        );
        emailMigrations.forEach((oldEmail, newEmail) ->
                userRepository.findByEmail(oldEmail).ifPresent(user -> {
                    if (!userRepository.existsByEmail(newEmail)) {
                        user.setEmail(newEmail);
                        userRepository.save(user);
                        logger.info("Migrated employee login email: {} -> {}", oldEmail, newEmail);
                    }
                })
        );
    }

    private void seedRoles() {
        for (RoleName roleName : RoleName.values()) {
            roleRepository.findByName(roleName).orElseGet(() -> {
                String description = switch (roleName) {
                    case ROLE_ADMIN -> "Administrator with full system privileges";
                    case ROLE_MANAGER -> "Sales Manager overseeing team and leads";
                    case ROLE_SALES_EXECUTIVE -> "Sales Executive managing assigned leads and clients";
                    case ROLE_CUSTOMER -> "External customer accessing customer portal";
                };
                return roleRepository.save(new Role(roleName, description));
            });
        }
    }

    private void seedUsersAndCRMData() {
        if (userRepository.count() > 0) {
            logger.info("Database already seeded. Skipping initial data creation.");
            return;
        }

        Role adminRole = roleRepository.findByName(RoleName.ROLE_ADMIN).orElseThrow();
        Role managerRole = roleRepository.findByName(RoleName.ROLE_MANAGER).orElseThrow();
        Role salesRole = roleRepository.findByName(RoleName.ROLE_SALES_EXECUTIVE).orElseThrow();
        Role customerRole = roleRepository.findByName(RoleName.ROLE_CUSTOMER).orElseThrow();

        // 1. Employees
        User admin = userRepository.save(new User(
                "System Administrator",
                "admin@inzovate.com",
                passwordEncoder.encode("admin123"),
                "+1-800-555-0101",
                adminRole
        ));

        User manager = userRepository.save(new User(
                "Sarah Jenkins",
                "manager@inzovate.com",
                passwordEncoder.encode("manager123"),
                "+1-800-555-0102",
                managerRole
        ));

        User salesExec1 = userRepository.save(new User(
                "John Doe",
                "john.sales@inzovate.com",
                passwordEncoder.encode("sales123"),
                "+1-800-555-0103",
                salesRole
        ));

        User salesExec2 = userRepository.save(new User(
                "Emily Watson",
                "emily.sales@inzovate.com",
                passwordEncoder.encode("sales123"),
                "+1-800-555-0104",
                salesRole
        ));

        // 2. Customers
        User customerUser1 = userRepository.save(new User(
                "Alice Smith",
                "client@acmecorp.com",
                passwordEncoder.encode("client123"),
                "+1-415-555-2671",
                customerRole
        ));

        Customer customer1 = new Customer(
                "Alice Smith",
                "client@acmecorp.com",
                "+1-415-555-2671",
                "Acme Corporation",
                "100 Market Street, Suite 400, San Francisco, CA",
                salesExec1
        );
        customer1.setUserAccount(customerUser1);
        customer1 = customerRepository.save(customer1);

        Customer customer2 = new Customer(
                "Robert Johnson",
                "robert@nexusretail.com",
                "+1-312-555-7890",
                "Nexus Retail Group",
                "500 Michigan Ave, Chicago, IL",
                salesExec2
        );
        customer2 = customerRepository.save(customer2);

        Customer customer3 = new Customer(
                "Elena Rostova",
                "elena@fintechpro.io",
                "+1-212-555-4321",
                "FinTech Pro Solutions",
                "350 5th Avenue, New York, NY",
                salesExec1
        );
        customer3 = customerRepository.save(customer3);

        // 3. Leads
        Lead lead1 = new Lead();
        lead1.setTitle("Enterprise Cloud Migration");
        lead1.setCustomer(customer1);
        lead1.setContactName("Alice Smith");
        lead1.setContactEmail("client@acmecorp.com");
        lead1.setContactPhone("+1-415-555-2671");
        lead1.setSource("Website Enquiry");
        lead1.setServiceRequired("Cloud Architecture & DevOps");
        lead1.setEstimatedValue(BigDecimal.valueOf(45000));
        lead1.setStatus(LeadStatus.CONVERTED);
        lead1.setNotes("Client requested multi-region AWS and Kubernetes setup.");
        lead1.setAssignedTo(salesExec1);
        leadRepository.save(lead1);

        Lead lead2 = new Lead();
        lead2.setTitle("Mobile App for Loyalty Program");
        lead2.setCustomer(customer2);
        lead2.setContactName("Robert Johnson");
        lead2.setContactEmail("robert@nexusretail.com");
        lead2.setContactPhone("+1-312-555-7890");
        lead2.setSource("Referral");
        lead2.setServiceRequired("React Native iOS/Android App");
        lead2.setEstimatedValue(BigDecimal.valueOf(28000));
        lead2.setStatus(LeadStatus.INTERESTED);
        lead2.setNotes("Demo completed. Budget approved by board, awaiting SOW signature.");
        lead2.setAssignedTo(salesExec2);
        leadRepository.save(lead2);

        Lead lead3 = new Lead();
        lead3.setTitle("AI Analytics Microservice");
        lead3.setCustomer(customer3);
        lead3.setContactName("Elena Rostova");
        lead3.setContactEmail("elena@fintechpro.io");
        lead3.setContactPhone("+1-212-555-4321");
        lead3.setSource("LinkedIn Campaign");
        lead3.setServiceRequired("Spring Boot & LLM Integration");
        lead3.setEstimatedValue(BigDecimal.valueOf(62000));
        lead3.setStatus(LeadStatus.CONTACTED);
        lead3.setNotes("Introductory call scheduled for this Friday.");
        lead3.setAssignedTo(salesExec1);
        leadRepository.save(lead3);

        Lead lead4 = new Lead();
        lead4.setTitle("Legacy Monolith Refactoring");
        lead4.setContactName("David Miller");
        lead4.setContactEmail("david@millerlogistics.com");
        lead4.setContactPhone("+1-206-555-9012");
        lead4.setSource("Cold Outreach");
        lead4.setServiceRequired("Java Microservices Modernization");
        lead4.setEstimatedValue(BigDecimal.valueOf(35000));
        lead4.setStatus(LeadStatus.NEW);
        lead4.setNotes("New inbound lead from web contact form.");
        lead4.setAssignedTo(salesExec2);
        leadRepository.save(lead4);

        // 4. Follow-ups
        FollowUp followUp1 = new FollowUp();
        followUp1.setTitle("Review Cloud Architecture Proposal");
        followUp1.setScheduledDate(LocalDate.now().plusDays(2));
        followUp1.setScheduledTime(LocalTime.of(14, 0));
        followUp1.setStatus(FollowUpStatus.PENDING);
        followUp1.setNotes("Walk through Terraform scripts and security compliance checklist.");
        followUp1.setLead(lead1);
        followUp1.setCustomer(customer1);
        followUp1.setAssignedTo(salesExec1);
        followUpRepository.save(followUp1);

        FollowUp followUp2 = new FollowUp();
        followUp2.setTitle("Contract Signing Followup");
        followUp2.setScheduledDate(LocalDate.now().plusDays(1));
        followUp2.setScheduledTime(LocalTime.of(11, 30));
        followUp2.setStatus(FollowUpStatus.PENDING);
        followUp2.setNotes("Check if legal team reviewed the NDA and Master Services Agreement.");
        followUp2.setLead(lead2);
        followUp2.setCustomer(customer2);
        followUp2.setAssignedTo(salesExec2);
        followUpRepository.save(followUp2);

        FollowUp followUp3 = new FollowUp();
        followUp3.setTitle("Intro Discovery Call");
        followUp3.setScheduledDate(LocalDate.now().minusDays(3));
        followUp3.setScheduledTime(LocalTime.of(10, 0));
        followUp3.setStatus(FollowUpStatus.COMPLETED);
        followUp3.setCompletedAt(LocalDate.now().minusDays(3).atTime(10, 45));
        followUp3.setNotes("Completed discovery. Elena is happy to proceed to technical scope.");
        followUp3.setLead(lead3);
        followUp3.setCustomer(customer3);
        followUp3.setAssignedTo(salesExec1);
        followUpRepository.save(followUp3);

        // 5. Deals
        Deal deal1 = new Deal();
        deal1.setTitle("Acme Corp - Cloud Modernization");
        deal1.setCustomer(customer1);
        deal1.setLead(lead1);
        deal1.setDealValue(BigDecimal.valueOf(45000));
        deal1.setStatus(DealStatus.WON);
        deal1.setClosedDate(LocalDate.now().minusDays(10));
        deal1.setAssignedTo(salesExec1);
        deal1.setNotes("Deal closed and kickoff scheduled.");
        dealRepository.save(deal1);

        Deal deal2 = new Deal();
        deal2.setTitle("Nexus Retail - Mobile App Build");
        deal2.setCustomer(customer2);
        deal2.setLead(lead2);
        deal2.setDealValue(BigDecimal.valueOf(28000));
        deal2.setStatus(DealStatus.OPEN);
        deal2.setAssignedTo(salesExec2);
        deal2.setNotes("In final contract review stage.");
        dealRepository.save(deal2);

        // 6. Projects & Project Updates
        Project project1 = new Project();
        project1.setName("Acme Cloud Migration & Kubernetes Setup");
        project1.setDescription("Production migration of 12 internal microservices to AWS EKS with CI/CD.");
        project1.setCustomer(customer1);
        project1.setDeal(deal1);
        project1.setStatus(ProjectStatus.IN_PROGRESS);
        project1.setProgressPercentage(65);
        project1.setStartDate(LocalDate.now().minusDays(20));
        project1.setExpectedCompletionDate(LocalDate.now().plusDays(40));
        project1.setAssignedTeam("Cloud Architecture & DevOps Team Alpha");
        project1 = projectRepository.save(project1);

        ProjectUpdate update1 = new ProjectUpdate(
                project1,
                "Infrastructure Provisioned via Terraform",
                "VPC, subnets, NAT gateways, and basic EKS cluster nodes have been successfully deployed.",
                35,
                admin
        );
        projectUpdateRepository.save(update1);

        ProjectUpdate update2 = new ProjectUpdate(
                project1,
                "Microservice Helm Charts & CI Pipelines Ready",
                "Automated GitHub Actions pipelines configured for container staging and testing.",
                65,
                admin
        );
        projectUpdateRepository.save(update2);

        // 7. Activity History
        activityRepository.save(new Activity("CUSTOMER_CREATED", "New customer Acme Corporation registered.", customer1, null, salesExec1));
        activityRepository.save(new Activity("LEAD_CONVERTED", "Lead Enterprise Cloud Migration converted to won deal.", customer1, lead1, salesExec1));
        activityRepository.save(new Activity("PROJECT_UPDATED", "Project progress updated to 65%.", customer1, null, admin));

        logger.info("Successfully seeded demo users, customers, leads, follow-ups, deals, and projects.");
    }
}
