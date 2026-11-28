package com.abctech.crm.dto;

import java.util.Map;

public class LeadReportDto {
    private long totalLeads;
    private long newLeads;
    private long contactedLeads;
    private long interestedLeads;
    private long convertedLeads;
    private long lostLeads;
    private double conversionRate;
    private Map<String, Long> leadsBySource;
    private Map<String, Long> leadsByService;

    public LeadReportDto() {}

    public long getTotalLeads() { return totalLeads; }
    public void setTotalLeads(long totalLeads) { this.totalLeads = totalLeads; }

    public long getNewLeads() { return newLeads; }
    public void setNewLeads(long newLeads) { this.newLeads = newLeads; }

    public long getContactedLeads() { return contactedLeads; }
    public void setContactedLeads(long contactedLeads) { this.contactedLeads = contactedLeads; }

    public long getInterestedLeads() { return interestedLeads; }
    public void setInterestedLeads(long interestedLeads) { this.interestedLeads = interestedLeads; }

    public long getConvertedLeads() { return convertedLeads; }
    public void setConvertedLeads(long convertedLeads) { this.convertedLeads = convertedLeads; }

    public long getLostLeads() { return lostLeads; }
    public void setLostLeads(long lostLeads) { this.lostLeads = lostLeads; }

    public double getConversionRate() { return conversionRate; }
    public void setConversionRate(double conversionRate) { this.conversionRate = conversionRate; }

    public Map<String, Long> getLeadsBySource() { return leadsBySource; }
    public void setLeadsBySource(Map<String, Long> leadsBySource) { this.leadsBySource = leadsBySource; }

    public Map<String, Long> getLeadsByService() { return leadsByService; }
    public void setLeadsByService(Map<String, Long> leadsByService) { this.leadsByService = leadsByService; }
}
