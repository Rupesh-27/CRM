package com.abctech.crm.repository;

import com.abctech.crm.entity.Deal;
import com.abctech.crm.entity.DealStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.util.List;

@Repository
public interface DealRepository extends JpaRepository<Deal, Long> {
    List<Deal> findByCustomerId(Long customerId);
    List<Deal> findByAssignedToId(Long salesExecutiveId);

    @Query("SELECT d FROM Deal d WHERE " +
           "(:assignedToId IS NULL OR d.assignedTo.id = :assignedToId) " +
           "AND (:status IS NULL OR d.status = :status) " +
           "ORDER BY d.createdAt DESC")
    List<Deal> filterDeals(@Param("assignedToId") Long assignedToId,
                           @Param("status") DealStatus status);

    long countByStatus(DealStatus status);
    long countByAssignedToId(Long assignedToId);
    long countByAssignedToIdAndStatus(Long assignedToId, DealStatus status);

    @Query("SELECT COALESCE(SUM(d.dealValue), 0) FROM Deal d WHERE d.status = 'WON'")
    BigDecimal calculateTotalWonDealValue();

    @Query("SELECT COALESCE(SUM(d.dealValue), 0) FROM Deal d WHERE d.status = 'WON' AND d.assignedTo.id = :assignedToId")
    BigDecimal calculateTotalWonDealValueByAssignedTo(@Param("assignedToId") Long assignedToId);
}
