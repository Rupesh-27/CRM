package com.abctech.crm.dto;

import com.abctech.crm.entity.DealStatus;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import java.math.BigDecimal;
import java.time.LocalDate;

public class DealCreateRequest {

    @NotBlank(message = "Title is required")
    private String title;

    @NotNull(message = "Customer ID is required")
    private Long customerId;

    private Long leadId;

    @NotNull(message = "Deal value is required")
    @DecimalMin(value = "0.0", inclusive = true, message = "Deal value cannot be negative")
    private BigDecimal dealValue;

    private DealStatus status = DealStatus.OPEN;
    private LocalDate closedDate;
    private Long assignedToId;
    private String notes;

    public DealCreateRequest() {}

    public String getTitle() { return title; }
    public void setTitle(String title) { this.title = title; }

    public Long getCustomerId() { return customerId; }
    public void setCustomerId(Long customerId) { this.customerId = customerId; }

    public Long getLeadId() { return leadId; }
    public void setLeadId(Long leadId) { this.leadId = leadId; }

    public BigDecimal getDealValue() { return dealValue; }
    public void setDealValue(BigDecimal dealValue) { this.dealValue = dealValue; }

    public DealStatus getStatus() { return status; }
    public void setStatus(DealStatus status) { this.status = status; }

    public LocalDate getClosedDate() { return closedDate; }
    public void setClosedDate(LocalDate closedDate) { this.closedDate = closedDate; }

    public Long getAssignedToId() { return assignedToId; }
    public void setAssignedToId(Long assignedToId) { this.assignedToId = assignedToId; }

    public String getNotes() { return notes; }
    public void setNotes(String notes) { this.notes = notes; }
}
