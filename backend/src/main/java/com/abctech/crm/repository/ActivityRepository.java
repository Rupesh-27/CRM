package com.abctech.crm.repository;

import com.abctech.crm.entity.Activity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface ActivityRepository extends JpaRepository<Activity, Long> {
    List<Activity> findTop20ByOrderByCreatedAtDesc();
    List<Activity> findByCustomerIdOrderByCreatedAtDesc(Long customerId);
    List<Activity> findByLeadIdOrderByCreatedAtDesc(Long leadId);
}
