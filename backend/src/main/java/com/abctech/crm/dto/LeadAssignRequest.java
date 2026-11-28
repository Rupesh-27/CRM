package com.abctech.crm.dto;

import jakarta.validation.constraints.NotNull;

public class LeadAssignRequest {

    @NotNull(message = "Sales executive ID is required")
    private Long salesExecutiveId;

    public LeadAssignRequest() {}

    public Long getSalesExecutiveId() { return salesExecutiveId; }
    public void setSalesExecutiveId(Long salesExecutiveId) { this.salesExecutiveId = salesExecutiveId; }
}
