package com.abctech.crm.dto;

import java.math.BigDecimal;
import java.util.List;

public class AdminDashboardDto {
    private long totalCustomers;
    private long totalEmployees;
    private long totalLeads;
    private long newLeads;
    private long convertedLeads;
    private long lostLeads;
    private long totalFollowUps;
    private long pendingFollowUps;
    private BigDecimal totalSalesValue;
    private long totalProjects;
    private List<LeadDto> recentLeads;
    private List<FollowUpDto> upcomingFollowUps;

    public AdminDashboardDto() {}

    public long getTotalCustomers() { return totalCustomers; }
    public void setTotalCustomers(long totalCustomers) { this.totalCustomers = totalCustomers; }

    public long getTotalEmployees() { return totalEmployees; }
    public void setTotalEmployees(long totalEmployees) { this.totalEmployees = totalEmployees; }

    public long getTotalLeads() { return totalLeads; }
    public void setTotalLeads(long totalLeads) { this.totalLeads = totalLeads; }

    public long getNewLeads() { return newLeads; }
    public void setNewLeads(long newLeads) { this.newLeads = newLeads; }

    public long getConvertedLeads() { return convertedLeads; }
    public void setConvertedLeads(long convertedLeads) { this.convertedLeads = convertedLeads; }

    public long getLostLeads() { return lostLeads; }
    public void setLostLeads(long lostLeads) { this.lostLeads = lostLeads; }

    public long getTotalFollowUps() { return totalFollowUps; }
    public void setTotalFollowUps(long totalFollowUps) { this.totalFollowUps = totalFollowUps; }

    public long getPendingFollowUps() { return pendingFollowUps; }
    public void setPendingFollowUps(long pendingFollowUps) { this.pendingFollowUps = pendingFollowUps; }

    public BigDecimal getTotalSalesValue() { return totalSalesValue; }
    public void setTotalSalesValue(BigDecimal totalSalesValue) { this.totalSalesValue = totalSalesValue; }

    public long getTotalProjects() { return totalProjects; }
    public void setTotalProjects(long totalProjects) { this.totalProjects = totalProjects; }

    public List<LeadDto> getRecentLeads() { return recentLeads; }
    public void setRecentLeads(List<LeadDto> recentLeads) { this.recentLeads = recentLeads; }

    public List<FollowUpDto> getUpcomingFollowUps() { return upcomingFollowUps; }
    public void setUpcomingFollowUps(List<FollowUpDto> upcomingFollowUps) { this.upcomingFollowUps = upcomingFollowUps; }
}
