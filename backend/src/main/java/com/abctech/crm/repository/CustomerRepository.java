package com.abctech.crm.repository;

import com.abctech.crm.entity.Customer;
import com.abctech.crm.entity.CustomerStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CustomerRepository extends JpaRepository<Customer, Long> {
    Optional<Customer> findByEmail(String email);
    Optional<Customer> findByUserAccountId(Long userAccountId);
    boolean existsByEmail(String email);
    
    List<Customer> findByAssignedToId(Long salesExecutiveId);
    
    @Query("SELECT c FROM Customer c WHERE " +
           "(:status IS NULL OR c.status = :status) " +
           "AND (:assignedToId IS NULL OR c.assignedTo.id = :assignedToId) " +
           "ORDER BY c.createdAt DESC")
    List<Customer> filterCustomers(@Param("status") CustomerStatus status,
                                   @Param("assignedToId") Long assignedToId);

    @Query("SELECT c FROM Customer c WHERE " +
           "(LOWER(c.fullName) LIKE LOWER(CONCAT('%', :search, '%')) " +
           "OR LOWER(c.email) LIKE LOWER(CONCAT('%', :search, '%')) " +
           "OR LOWER(c.companyName) LIKE LOWER(CONCAT('%', :search, '%'))) " +
           "AND (:status IS NULL OR c.status = :status) " +
           "AND (:assignedToId IS NULL OR c.assignedTo.id = :assignedToId) " +
           "ORDER BY c.createdAt DESC")
    List<Customer> searchCustomers(@Param("search") String search,
                                   @Param("status") CustomerStatus status,
                                   @Param("assignedToId") Long assignedToId);
                                  
    long countByStatus(CustomerStatus status);
    long countByAssignedToId(Long assignedToId);
}
