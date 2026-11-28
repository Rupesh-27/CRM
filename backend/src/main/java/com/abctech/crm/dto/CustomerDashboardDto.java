package com.abctech.crm.dto;

import java.util.List;

public class CustomerDashboardDto {
    private String welcomeMessage;
    private CustomerDto profileSummary;
    private long totalEnquiries;
    private long totalProjects;
    private long inProgressProjects;
    private String assignedSalesExecutiveName;
    private String assignedSalesExecutiveEmail;
    private String assignedSalesExecutivePhone;
    private List<LeadDto> recentEnquiries;
    private List<ProjectDto> currentProjects;

    public CustomerDashboardDto() {}

    public String getWelcomeMessage() { return welcomeMessage; }
    public void setWelcomeMessage(String welcomeMessage) { this.welcomeMessage = welcomeMessage; }

    public CustomerDto getProfileSummary() { return profileSummary; }
    public void setProfileSummary(CustomerDto profileSummary) { this.profileSummary = profileSummary; }

    public long getTotalEnquiries() { return totalEnquiries; }
    public void setTotalEnquiries(long totalEnquiries) { this.totalEnquiries = totalEnquiries; }

    public long getTotalProjects() { return totalProjects; }
    public void setTotalProjects(long totalProjects) { this.totalProjects = totalProjects; }

    public long getInProgressProjects() { return inProgressProjects; }
    public void setInProgressProjects(long inProgressProjects) { this.inProgressProjects = inProgressProjects; }

    public String getAssignedSalesExecutiveName() { return assignedSalesExecutiveName; }
    public void setAssignedSalesExecutiveName(String assignedSalesExecutiveName) { this.assignedSalesExecutiveName = assignedSalesExecutiveName; }

    public String getAssignedSalesExecutiveEmail() { return assignedSalesExecutiveEmail; }
    public void setAssignedSalesExecutiveEmail(String assignedSalesExecutiveEmail) { this.assignedSalesExecutiveEmail = assignedSalesExecutiveEmail; }

    public String getAssignedSalesExecutivePhone() { return assignedSalesExecutivePhone; }
    public void setAssignedSalesExecutivePhone(String assignedSalesExecutivePhone) { this.assignedSalesExecutivePhone = assignedSalesExecutivePhone; }

    public List<LeadDto> getRecentEnquiries() { return recentEnquiries; }
    public void setRecentEnquiries(List<LeadDto> recentEnquiries) { this.recentEnquiries = recentEnquiries; }

    public List<ProjectDto> getCurrentProjects() { return currentProjects; }
    public void setCurrentProjects(List<ProjectDto> currentProjects) { this.currentProjects = currentProjects; }
}
