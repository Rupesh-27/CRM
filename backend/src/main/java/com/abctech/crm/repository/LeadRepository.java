package com.abctech.crm.repository;

import com.abctech.crm.entity.Lead;
import com.abctech.crm.entity.LeadStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;

@Repository
public interface LeadRepository extends JpaRepository<Lead, Long> {
    List<Lead> findByCustomerId(Long customerId);
    List<Lead> findByAssignedToId(Long salesExecutiveId);
    
    @Query("SELECT l FROM Lead l WHERE " +
           "(:status IS NULL OR l.status = :status) " +
           "AND (:assignedToId IS NULL OR l.assignedTo.id = :assignedToId) " +
           "ORDER BY l.createdAt DESC")
    List<Lead> filterLeads(@Param("status") LeadStatus status,
                           @Param("assignedToId") Long assignedToId);

    @Query("SELECT l FROM Lead l WHERE " +
           "(LOWER(l.title) LIKE LOWER(CONCAT('%', :search, '%')) " +
           "OR LOWER(l.contactName) LIKE LOWER(CONCAT('%', :search, '%')) " +
           "OR LOWER(l.contactEmail) LIKE LOWER(CONCAT('%', :search, '%'))) " +
           "AND (:status IS NULL OR l.status = :status) " +
           "AND (:assignedToId IS NULL OR l.assignedTo.id = :assignedToId) " +
           "ORDER BY l.createdAt DESC")
    List<Lead> searchLeads(@Param("search") String search,
                           @Param("status") LeadStatus status,
                           @Param("assignedToId") Long assignedToId);

    long countByStatus(LeadStatus status);
    long countByAssignedToId(Long assignedToId);
    long countByAssignedToIdAndStatus(Long assignedToId, LeadStatus status);
    
    @Query("SELECT COALESCE(SUM(l.estimatedValue), 0) FROM Lead l WHERE l.status = 'CONVERTED'")
    BigDecimal calculateTotalConvertedValue();
}
