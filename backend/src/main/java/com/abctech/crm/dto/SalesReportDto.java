package com.abctech.crm.dto;

import java.math.BigDecimal;
import java.util.Map;

public class SalesReportDto {
    private BigDecimal totalSalesWon;
    private long totalWonDeals;
    private long totalLostDeals;
    private long totalOpenDeals;
    private Map<String, BigDecimal> salesByExecutive;
    private Map<String, BigDecimal> salesByMonth;

    public SalesReportDto() {}

    public BigDecimal getTotalSalesWon() { return totalSalesWon; }
    public void setTotalSalesWon(BigDecimal totalSalesWon) { this.totalSalesWon = totalSalesWon; }

    public long getTotalWonDeals() { return totalWonDeals; }
    public void setTotalWonDeals(long totalWonDeals) { this.totalWonDeals = totalWonDeals; }

    public long getTotalLostDeals() { return totalLostDeals; }
    public void setTotalLostDeals(long totalLostDeals) { this.totalLostDeals = totalLostDeals; }

    public long getTotalOpenDeals() { return totalOpenDeals; }
    public void setTotalOpenDeals(long totalOpenDeals) { this.totalOpenDeals = totalOpenDeals; }

    public Map<String, BigDecimal> getSalesByExecutive() { return salesByExecutive; }
    public void setSalesByExecutive(Map<String, BigDecimal> salesByExecutive) { this.salesByExecutive = salesByExecutive; }

    public Map<String, BigDecimal> getSalesByMonth() { return salesByMonth; }
    public void setSalesByMonth(Map<String, BigDecimal> salesByMonth) { this.salesByMonth = salesByMonth; }
}
