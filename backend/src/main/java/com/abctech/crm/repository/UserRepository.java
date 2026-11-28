package com.abctech.crm.repository;

import com.abctech.crm.entity.RoleName;
import com.abctech.crm.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
    boolean existsByEmail(String email);
    List<User> findByRoleName(RoleName roleName);
    
    @Query("SELECT u FROM User u WHERE u.role.name IN :roleNames ORDER BY u.fullName ASC")
    List<User> findEmployeesByRoles(@Param("roleNames") List<RoleName> roleNames);
    
    long countByRoleName(RoleName roleName);
}
