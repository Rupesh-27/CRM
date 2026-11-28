package com.abctech.crm.dto;

import java.math.BigDecimal;
import java.util.List;

public class ManagerDashboardDto {
    private long totalTeamMembers;
    private long totalCustomers;
    private long totalTeamLeads;
    private long convertedLeads;
    private long pendingFollowUps;
    private BigDecimal teamSalesPerformance;
    private List<LeadDto> recentLeads;
    private List<FollowUpDto> upcomingFollowUps;

    public ManagerDashboardDto() {}

    public long getTotalTeamMembers() { return totalTeamMembers; }
    public void setTotalTeamMembers(long totalTeamMembers) { this.totalTeamMembers = totalTeamMembers; }

    public long getTotalCustomers() { return totalCustomers; }
    public void setTotalCustomers(long totalCustomers) { this.totalCustomers = totalCustomers; }

    public long getTotalTeamLeads() { return totalTeamLeads; }
    public void setTotalTeamLeads(long totalTeamLeads) { this.totalTeamLeads = totalTeamLeads; }

    public long getConvertedLeads() { return convertedLeads; }
    public void setConvertedLeads(long convertedLeads) { this.convertedLeads = convertedLeads; }

    public long getPendingFollowUps() { return pendingFollowUps; }
    public void setPendingFollowUps(long pendingFollowUps) { this.pendingFollowUps = pendingFollowUps; }

    public BigDecimal getTeamSalesPerformance() { return teamSalesPerformance; }
    public void setTeamSalesPerformance(BigDecimal teamSalesPerformance) { this.teamSalesPerformance = teamSalesPerformance; }

    public List<LeadDto> getRecentLeads() { return recentLeads; }
    public void setRecentLeads(List<LeadDto> recentLeads) { this.recentLeads = recentLeads; }

    public List<FollowUpDto> getUpcomingFollowUps() { return upcomingFollowUps; }
    public void setUpcomingFollowUps(List<FollowUpDto> upcomingFollowUps) { this.upcomingFollowUps = upcomingFollowUps; }
}
