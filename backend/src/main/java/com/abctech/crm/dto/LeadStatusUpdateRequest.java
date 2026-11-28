package com.abctech.crm.dto;

import com.abctech.crm.entity.LeadStatus;
import jakarta.validation.constraints.NotNull;

public class LeadStatusUpdateRequest {

    @NotNull(message = "Status is required")
    private LeadStatus status;

    private String notes;

    public LeadStatusUpdateRequest() {}

    public LeadStatus getStatus() { return status; }
    public void setStatus(LeadStatus status) { this.status = status; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
}
