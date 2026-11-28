package com.abctech.crm.service;

import com.abctech.crm.dto.CustomerReportDto;
import com.abctech.crm.dto.LeadReportDto;
import com.abctech.crm.dto.SalesReportDto;
import com.abctech.crm.entity.*;
import com.abctech.crm.repository.CustomerRepository;
import com.abctech.crm.repository.DealRepository;
import com.abctech.crm.repository.LeadRepository;
import com.lowagie.text.*;
import com.lowagie.text.pdf.*;
import org.springframework.stereotype.Service;

import java.awt.Color;
import java.io.ByteArrayOutputStream;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@Service
public class ReportService {

    private final DealRepository dealRepository;
    private final LeadRepository leadRepository;
    private final CustomerRepository customerRepository;

    public ReportService(DealRepository dealRepository,
                         LeadRepository leadRepository,
                         CustomerRepository customerRepository) {
        this.dealRepository = dealRepository;
        this.leadRepository = leadRepository;
        this.customerRepository = customerRepository;
    }

    public SalesReportDto getSalesReport() {
        SalesReportDto dto = new SalesReportDto();
        dto.setTotalSalesWon(dealRepository.calculateTotalWonDealValue());
        dto.setTotalWonDeals(dealRepository.countByStatus(DealStatus.WON));
        dto.setTotalLostDeals(dealRepository.countByStatus(DealStatus.LOST));
        dto.setTotalOpenDeals(dealRepository.countByStatus(DealStatus.OPEN));

        List<Deal> deals = dealRepository.findAll();

        Map<String, BigDecimal> salesByExec = new HashMap<>();
        for (Deal d : deals) {
            if (d.getStatus() == DealStatus.WON && d.getAssignedTo() != null) {
                String name = d.getAssignedTo().getFullName();
                salesByExec.put(name, salesByExec.getOrDefault(name, BigDecimal.ZERO).add(d.getDealValue()));
            }
        }
        dto.setSalesByExecutive(salesByExec);

        DateTimeFormatter monthYearFormat = DateTimeFormatter.ofPattern("MMM yyyy");
        Map<String, BigDecimal> salesByMonth = new HashMap<>();
        for (Deal d : deals) {
            if (d.getStatus() == DealStatus.WON && d.getClosedDate() != null) {
                String monthKey = d.getClosedDate().format(monthYearFormat);
                salesByMonth.put(monthKey, salesByMonth.getOrDefault(monthKey, BigDecimal.ZERO).add(d.getDealValue()));
            }
        }
        dto.setSalesByMonth(salesByMonth);

        return dto;
    }

    public LeadReportDto getLeadReport() {
        LeadReportDto dto = new LeadReportDto();
        long total = leadRepository.count();
        long converted = leadRepository.countByStatus(LeadStatus.CONVERTED);

        dto.setTotalLeads(total);
        dto.setNewLeads(leadRepository.countByStatus(LeadStatus.NEW));
        dto.setContactedLeads(leadRepository.countByStatus(LeadStatus.CONTACTED));
        dto.setInterestedLeads(leadRepository.countByStatus(LeadStatus.INTERESTED));
        dto.setConvertedLeads(converted);
        dto.setLostLeads(leadRepository.countByStatus(LeadStatus.LOST));
        dto.setConversionRate(total > 0 ? ((double) converted / total) * 100.0 : 0.0);

        List<Lead> leads = leadRepository.findAll();

        Map<String, Long> bySource = leads.stream()
                .filter(l -> l.getSource() != null)
                .collect(Collectors.groupingBy(Lead::getSource, Collectors.counting()));
        dto.setLeadsBySource(bySource);

        Map<String, Long> byService = leads.stream()
                .filter(l -> l.getServiceRequired() != null)
                .collect(Collectors.groupingBy(Lead::getServiceRequired, Collectors.counting()));
        dto.setLeadsByService(byService);

        return dto;
    }

    public CustomerReportDto getCustomerReport() {
        CustomerReportDto dto = new CustomerReportDto();
        dto.setTotalCustomers(customerRepository.count());
        dto.setActiveCustomers(customerRepository.countByStatus(CustomerStatus.ACTIVE));
        dto.setInactiveCustomers(customerRepository.countByStatus(CustomerStatus.INACTIVE));

        List<Customer> customers = customerRepository.findAll();
        Map<String, Long> byExec = new HashMap<>();
        for (Customer c : customers) {
            String name = c.getAssignedTo() != null ? c.getAssignedTo().getFullName() : "Unassigned";
            byExec.put(name, byExec.getOrDefault(name, 0L) + 1);
        }
        dto.setCustomersByAssignedExecutive(byExec);

        return dto;
    }

    public byte[] generateSalesReportPdf() {
        ByteArrayOutputStream baos = new ByteArrayOutputStream();
        Document document = new Document(PageSize.A4, 36, 36, 40, 40);

        try {
            PdfWriter.getInstance(document, baos);
            document.open();

            // Styling colors matching Inzovate Technologies logo
            Color brandPrimary = new Color(2, 132, 199);     // Inzovate Azure (#0284c7)
            Color textDark = new Color(15, 23, 42);          // Slate-900
            Color textMuted = new Color(100, 116, 139);      // Slate-500
            Color headerBg = new Color(240, 249, 255);       // Inzovate Ice Blue (#f0f9ff)
            Color borderColor = new Color(224, 242, 254);    // Soft Azure Border (#e0f2fe)

            // Fonts
            Font brandFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 20, brandPrimary);
            Font subtitleFont = FontFactory.getFont(FontFactory.HELVETICA, 10, textMuted);
            Font sectionHeadingFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, textDark);
            Font bodyFont = FontFactory.getFont(FontFactory.HELVETICA, 9, textDark);
            Font thFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 9, textDark);
            Font kpiValFont = FontFactory.getFont(FontFactory.HELVETICA_BOLD, 14, brandPrimary);
            Font kpiLabelFont = FontFactory.getFont(FontFactory.HELVETICA, 8, textMuted);

            // Document Header with Logo
            PdfPTable headerTable = new PdfPTable(new float[]{12f, 88f});
            headerTable.setWidthPercentage(100);
            headerTable.setSpacingAfter(15);

            PdfPCell logoCell = new PdfPCell();
            logoCell.setBorder(Rectangle.NO_BORDER);
            logoCell.setVerticalAlignment(Element.ALIGN_MIDDLE);
            try {
                var logoStream = getClass().getResourceAsStream("/logo.jpg");
                if (logoStream != null) {
                    Image logoImg = Image.getInstance(logoStream.readAllBytes());
                    logoImg.scaleToFit(44, 44);
                    logoCell.addElement(logoImg);
                }
            } catch (Exception ignored) {}
            headerTable.addCell(logoCell);

            PdfPCell titleCell = new PdfPCell();
            titleCell.setBorder(Rectangle.NO_BORDER);
            titleCell.setVerticalAlignment(Element.ALIGN_MIDDLE);
            Paragraph brandPara = new Paragraph("INZOVATE TECHNOLOGIES", brandFont);
            titleCell.addElement(brandPara);
            Paragraph reportTitle = new Paragraph("Monthly Sales Performance & Revenue Report", FontFactory.getFont(FontFactory.HELVETICA_BOLD, 12, textDark));
            reportTitle.setSpacingBefore(1);
            titleCell.addElement(reportTitle);
            String timestamp = LocalDateTime.now().format(DateTimeFormatter.ofPattern("dd MMMM yyyy, HH:mm"));
            Paragraph metaPara = new Paragraph("Report Generated: " + timestamp + " | Environment: Production CRM System", subtitleFont);
            metaPara.setSpacingBefore(2);
            titleCell.addElement(metaPara);
            headerTable.addCell(titleCell);

            document.add(headerTable);

            // Fetch live data
            SalesReportDto salesData = getSalesReport();
            List<Deal> deals = dealRepository.findAll();

            // 1. KPI Summary Cards Table (4 columns)
            PdfPTable kpiTable = new PdfPTable(4);
            kpiTable.setWidthPercentage(100);
            kpiTable.setSpacingAfter(20);

            addKpiCell(kpiTable, "TOTAL REVENUE WON", "$" + (salesData.getTotalSalesWon() != null ? salesData.getTotalSalesWon().toPlainString() : "0.00"), kpiLabelFont, kpiValFont, headerBg, borderColor);
            addKpiCell(kpiTable, "CLOSED WON DEALS", String.valueOf(salesData.getTotalWonDeals()), kpiLabelFont, kpiValFont, headerBg, borderColor);
            addKpiCell(kpiTable, "ACTIVE OPEN DEALS", String.valueOf(salesData.getTotalOpenDeals()), kpiLabelFont, kpiValFont, headerBg, borderColor);
            addKpiCell(kpiTable, "LOST DEALS", String.valueOf(salesData.getTotalLostDeals()), kpiLabelFont, kpiValFont, headerBg, borderColor);

            document.add(kpiTable);

            // 2. Section: Sales by Executive
            Paragraph sec1 = new Paragraph("1. Sales Representative Performance", sectionHeadingFont);
            sec1.setSpacingAfter(8);
            document.add(sec1);

            PdfPTable execTable = new PdfPTable(new float[]{45f, 35f, 20f});
            execTable.setWidthPercentage(100);
            execTable.setSpacingAfter(20);

            addHeaderCell(execTable, "Sales Executive", thFont, headerBg, borderColor);
            addHeaderCell(execTable, "Revenue Won ($)", thFont, headerBg, borderColor);
            addHeaderCell(execTable, "Contribution (%)", thFont, headerBg, borderColor);

            BigDecimal totalWon = salesData.getTotalSalesWon() != null && salesData.getTotalSalesWon().compareTo(BigDecimal.ZERO) > 0
                    ? salesData.getTotalSalesWon() : BigDecimal.ONE;

            if (salesData.getSalesByExecutive() != null && !salesData.getSalesByExecutive().isEmpty()) {
                for (Map.Entry<String, BigDecimal> entry : salesData.getSalesByExecutive().entrySet()) {
                    double pct = entry.getValue().multiply(BigDecimal.valueOf(100)).divide(totalWon, 1, java.math.RoundingMode.HALF_UP).doubleValue();
                    addBodyCell(execTable, entry.getKey(), bodyFont, borderColor);
                    addBodyCell(execTable, "$" + entry.getValue().toPlainString(), bodyFont, borderColor);
                    addBodyCell(execTable, pct + "%", bodyFont, borderColor);
                }
            } else {
                PdfPCell emptyCell = new PdfPCell(new Phrase("No closed won deals recorded yet.", bodyFont));
                emptyCell.setColspan(3);
                emptyCell.setPadding(8);
                emptyCell.setHorizontalAlignment(Element.ALIGN_CENTER);
                execTable.addCell(emptyCell);
            }
            document.add(execTable);

            // 3. Section: Monthly Breakdown
            Paragraph sec2 = new Paragraph("2. Monthly Sales Closed Won Summary", sectionHeadingFont);
            sec2.setSpacingAfter(8);
            document.add(sec2);

            PdfPTable monthTable = new PdfPTable(new float[]{50f, 50f});
            monthTable.setWidthPercentage(100);
            monthTable.setSpacingAfter(20);

            addHeaderCell(monthTable, "Month / Year", thFont, headerBg, borderColor);
            addHeaderCell(monthTable, "Closed Won Amount ($)", thFont, headerBg, borderColor);

            if (salesData.getSalesByMonth() != null && !salesData.getSalesByMonth().isEmpty()) {
                for (Map.Entry<String, BigDecimal> entry : salesData.getSalesByMonth().entrySet()) {
                    addBodyCell(monthTable, entry.getKey(), bodyFont, borderColor);
                    addBodyCell(monthTable, "$" + entry.getValue().toPlainString(), bodyFont, borderColor);
                }
            } else {
                PdfPCell emptyCell = new PdfPCell(new Phrase("No monthly revenue records available.", bodyFont));
                emptyCell.setColspan(2);
                emptyCell.setPadding(8);
                emptyCell.setHorizontalAlignment(Element.ALIGN_CENTER);
                monthTable.addCell(emptyCell);
            }
            document.add(monthTable);

            // 4. Section: Deals Detail
            Paragraph sec3 = new Paragraph("3. Deals Log & Customer Assignments", sectionHeadingFont);
            sec3.setSpacingAfter(8);
            document.add(sec3);

            PdfPTable dealsTable = new PdfPTable(new float[]{28f, 22f, 20f, 15f, 15f});
            dealsTable.setWidthPercentage(100);
            dealsTable.setSpacingAfter(25);

            addHeaderCell(dealsTable, "Deal Title", thFont, headerBg, borderColor);
            addHeaderCell(dealsTable, "Customer", thFont, headerBg, borderColor);
            addHeaderCell(dealsTable, "Assigned Rep", thFont, headerBg, borderColor);
            addHeaderCell(dealsTable, "Value ($)", thFont, headerBg, borderColor);
            addHeaderCell(dealsTable, "Status", thFont, headerBg, borderColor);

            for (Deal d : deals) {
                String custName = d.getCustomer() != null ? d.getCustomer().getFullName() : "-";
                String repName = d.getAssignedTo() != null ? d.getAssignedTo().getFullName() : "Unassigned";
                addBodyCell(dealsTable, d.getTitle(), bodyFont, borderColor);
                addBodyCell(dealsTable, custName, bodyFont, borderColor);
                addBodyCell(dealsTable, repName, bodyFont, borderColor);
                addBodyCell(dealsTable, "$" + d.getDealValue().toPlainString(), bodyFont, borderColor);
                addBodyCell(dealsTable, d.getStatus().name(), bodyFont, borderColor);
            }
            document.add(dealsTable);

            // Footer note
            Paragraph footer = new Paragraph("CONFIDENTIAL - INZOVATE TECHNOLOGIES INTERNAL CRM REPORT | GENERATED FOR MANAGEMENT REVIEW", subtitleFont);
            footer.setAlignment(Element.ALIGN_CENTER);
            document.add(footer);

            document.close();
        } catch (Exception e) {
            throw new RuntimeException("Failed to generate PDF sales report: " + e.getMessage(), e);
        }

        return baos.toByteArray();
    }

    private void addKpiCell(PdfPTable table, String label, String value, Font labelFont, Font valFont, Color bg, Color border) {
        PdfPCell cell = new PdfPCell();
        cell.setBackgroundColor(bg);
        cell.setBorderColor(border);
        cell.setPadding(10);
        cell.addElement(new Paragraph(label, labelFont));
        Paragraph valPara = new Paragraph(value, valFont);
        valPara.setSpacingBefore(3);
        cell.addElement(valPara);
        table.addCell(cell);
    }

    private void addHeaderCell(PdfPTable table, String text, Font font, Color bg, Color border) {
        PdfPCell cell = new PdfPCell(new Phrase(text, font));
        cell.setBackgroundColor(bg);
        cell.setBorderColor(border);
        cell.setPadding(8);
        table.addCell(cell);
    }

    private void addBodyCell(PdfPTable table, String text, Font font, Color border) {
        PdfPCell cell = new PdfPCell(new Phrase(text != null ? text : "-", font));
        cell.setBorderColor(border);
        cell.setPadding(7);
        table.addCell(cell);
    }
}
