package com.abctech.crm.dto;

import java.util.Map;

public class CustomerReportDto {
    private long totalCustomers;
    private long activeCustomers;
    private long inactiveCustomers;
    private Map<String, Long> customersByAssignedExecutive;

    public CustomerReportDto() {}

    public long getTotalCustomers() { return totalCustomers; }
    public void setTotalCustomers(long totalCustomers) { this.totalCustomers = totalCustomers; }

    public long getActiveCustomers() { return activeCustomers; }
    public void setActiveCustomers(long activeCustomers) { this.activeCustomers = activeCustomers; }

    public long getInactiveCustomers() { return inactiveCustomers; }
    public void setInactiveCustomers(long inactiveCustomers) { this.inactiveCustomers = inactiveCustomers; }

    public Map<String, Long> getCustomersByAssignedExecutive() { return customersByAssignedExecutive; }
    public void setCustomersByAssignedExecutive(Map<String, Long> customersByAssignedExecutive) { this.customersByAssignedExecutive = customersByAssignedExecutive; }
}
