package com.abctech.crm.repository;

import com.abctech.crm.entity.FollowUp;
import com.abctech.crm.entity.FollowUpStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;

@Repository
public interface FollowUpRepository extends JpaRepository<FollowUp, Long> {
    List<FollowUp> findByAssignedToId(Long userId);
    List<FollowUp> findByCustomerId(Long customerId);
    List<FollowUp> findByLeadId(Long leadId);

    @Query("SELECT f FROM FollowUp f WHERE " +
           "(:assignedToId IS NULL OR f.assignedTo.id = :assignedToId) " +
           "AND (:status IS NULL OR f.status = :status) " +
           "ORDER BY f.scheduledDate ASC, f.scheduledTime ASC")
    List<FollowUp> filterFollowUps(@Param("assignedToId") Long assignedToId,
                                   @Param("status") FollowUpStatus status);

    @Query("SELECT f FROM FollowUp f WHERE " +
           "(:assignedToId IS NULL OR f.assignedTo.id = :assignedToId) " +
           "AND f.status = 'PENDING' " +
           "AND f.scheduledDate >= :today " +
           "ORDER BY f.scheduledDate ASC, f.scheduledTime ASC")
    List<FollowUp> findUpcomingFollowUps(@Param("assignedToId") Long assignedToId,
                                         @Param("today") LocalDate today);

    @Query("SELECT f FROM FollowUp f WHERE " +
           "(:assignedToId IS NULL OR f.assignedTo.id = :assignedToId) " +
           "AND f.status = 'PENDING' " +
           "AND f.scheduledDate < :today " +
           "ORDER BY f.scheduledDate ASC")
    List<FollowUp> findOverdueFollowUps(@Param("assignedToId") Long assignedToId,
                                        @Param("today") LocalDate today);

    long countByStatus(FollowUpStatus status);
    long countByAssignedToIdAndStatus(Long assignedToId, FollowUpStatus status);
}
