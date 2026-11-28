package com.abctech.crm.repository;

import com.abctech.crm.entity.Project;
import com.abctech.crm.entity.ProjectStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ProjectRepository extends JpaRepository<Project, Long> {
    List<Project> findByCustomerId(Long customerId);

    @Query("SELECT p FROM Project p WHERE " +
           "(:customerId IS NULL OR p.customer.id = :customerId) " +
           "AND (:status IS NULL OR p.status = :status) " +
           "ORDER BY p.createdAt DESC")
    List<Project> filterProjects(@Param("customerId") Long customerId,
                                 @Param("status") ProjectStatus status);

    long countByStatus(ProjectStatus status);
    long countByCustomerId(Long customerId);
}
