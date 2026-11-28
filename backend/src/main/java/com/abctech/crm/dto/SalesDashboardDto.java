package com.abctech.crm.dto;

import java.math.BigDecimal;
import java.util.List;

public class SalesDashboardDto {
    private long myAssignedCustomers;
    private long myAssignedLeads;
    private long newEnquiries;
    private long pendingFollowUps;
    private long convertedLeads;
    private BigDecimal personalSalesPerformance;
    private List<LeadDto> myLeads;
    private List<FollowUpDto> myUpcomingFollowUps;

    public SalesDashboardDto() {}

    public long getMyAssignedCustomers() { return myAssignedCustomers; }
    public void setMyAssignedCustomers(long myAssignedCustomers) { this.myAssignedCustomers = myAssignedCustomers; }

    public long getMyAssignedLeads() { return myAssignedLeads; }
    public void setMyAssignedLeads(long myAssignedLeads) { this.myAssignedLeads = myAssignedLeads; }

    public long getNewEnquiries() { return newEnquiries; }
    public void setNewEnquiries(long newEnquiries) { this.newEnquiries = newEnquiries; }

    public long getPendingFollowUps() { return pendingFollowUps; }
    public void setPendingFollowUps(long pendingFollowUps) { this.pendingFollowUps = pendingFollowUps; }

    public long getConvertedLeads() { return convertedLeads; }
    public void setConvertedLeads(long convertedLeads) { this.convertedLeads = convertedLeads; }

    public BigDecimal getPersonalSalesPerformance() { return personalSalesPerformance; }
    public void setPersonalSalesPerformance(BigDecimal personalSalesPerformance) { this.personalSalesPerformance = personalSalesPerformance; }

    public List<LeadDto> getMyLeads() { return myLeads; }
    public void setMyLeads(List<LeadDto> myLeads) { this.myLeads = myLeads; }

    public List<FollowUpDto> getMyUpcomingFollowUps() { return myUpcomingFollowUps; }
    public void setMyUpcomingFollowUps(List<FollowUpDto> myUpcomingFollowUps) { this.myUpcomingFollowUps = myUpcomingFollowUps; }
}
