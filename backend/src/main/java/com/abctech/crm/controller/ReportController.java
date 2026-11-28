package com.abctech.crm.controller;

import com.abctech.crm.dto.*;
import com.abctech.crm.service.ReportService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/reports")
@PreAuthorize("hasAnyRole('ADMIN', 'MANAGER')")
@Tag(name = "Reports & Analytics", description = "Performance and conversion reports (Admin/Manager)")
public class ReportController {

    private final ReportService reportService;

    public ReportController(ReportService reportService) {
        this.reportService = reportService;
    }

    @GetMapping("/sales")
    @Operation(summary = "Get comprehensive sales and deals report")
    public ResponseEntity<ApiResponse<SalesReportDto>> getSalesReport() {
        SalesReportDto report = reportService.getSalesReport();
        return ResponseEntity.ok(ApiResponse.success(report));
    }

    @GetMapping(value = "/sales/pdf", produces = MediaType.APPLICATION_PDF_VALUE)
    @Operation(summary = "Export monthly sales performance report as PDF")
    public ResponseEntity<byte[]> exportSalesReportPdf() {
        byte[] pdfBytes = reportService.generateSalesReportPdf();
        return ResponseEntity.ok()
                .header(HttpHeaders.CONTENT_DISPOSITION, "attachment; filename=\"Inzovate_Sales_Report.pdf\"")
                .contentType(MediaType.APPLICATION_PDF)
                .body(pdfBytes);
    }

    @GetMapping("/leads")
    @Operation(summary = "Get leads conversion and source report")
    public ResponseEntity<ApiResponse<LeadReportDto>> getLeadReport() {
        LeadReportDto report = reportService.getLeadReport();
        return ResponseEntity.ok(ApiResponse.success(report));
    }

    @GetMapping("/customers")
    @Operation(summary = "Get customer distribution and account report")
    public ResponseEntity<ApiResponse<CustomerReportDto>> getCustomerReport() {
        CustomerReportDto report = reportService.getCustomerReport();
        return ResponseEntity.ok(ApiResponse.success(report));
    }
}
