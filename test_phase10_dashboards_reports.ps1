$baseUrl = 'http://localhost:8080/api/v1'

function Run-DashTest($id, $scenario, $scriptBlock) {
    try {
        $result = & $scriptBlock
        $color = if ($result.Status -eq "PASS") { "Green" } else { "Red" }
        Write-Host "[$($result.Status)] $id - $($scenario) - $($result.Details)" -ForegroundColor $color
        return @{
            Id = $id
            Scenario = $scenario
            Status = $result.Status
            Details = $result.Details
            Severity = $result.Severity
            Actual = $result.Actual
        }
    } catch {
        Write-Host "[FAIL] $id - $($scenario) - $($_.Exception.Message)" -ForegroundColor Red
        return @{
            Id = $id
            Scenario = $scenario
            Status = "FAIL"
            Details = $_.Exception.Message
            Severity = "Critical"
            Actual = $_.Exception.Message
        }
    }
}

Write-Host "=========================================================="
Write-Host "PHASE 10 - DASHBOARD & REPORTS AUTOMATION SUITE"
Write-Host "=========================================================="

# Authenticate tokens
$adminLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json"
$adminToken = $adminLogin.data.accessToken

$managerLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json) -ContentType "application/json"
$managerToken = $managerLogin.data.accessToken

$salesLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json"
$salesToken = $salesLogin.data.accessToken

$custLogin = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body (@{ email = "client@acmecorp.com"; password = "client123" } | ConvertTo-Json) -ContentType "application/json"
$custToken = $custLogin.data.accessToken

$results = @()

# Database query helper
function Query-Db($sql) {
    $env:PGPASSWORD = 'root'
    $out = (& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -d crm_db -A -t -c $sql)
    return $out.Trim()
}

# -------------------------------------------------------------
# 1. ADMIN DASHBOARD TESTS
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Admin Dashboard Accuracy Against Database ---"

$adminDash = (Invoke-RestMethod -Uri "$baseUrl/dashboard/admin" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }).data

# TC-DASH-001: Admin Total Customers
$results += Run-DashTest "TC-DASH-001" "Admin Dashboard: Total Customers Count" {
    $dbCount = [int](Query-Db "SELECT COUNT(*) FROM customers;")
    if ($adminDash.totalCustomers -eq $dbCount) {
        return @{ Status = "PASS"; Details = "Total customers matches DB: $($adminDash.totalCustomers)"; Severity = "Critical"; Actual = $adminDash.totalCustomers }
    }
    return @{ Status = "FAIL"; Details = "Mismatch! Dashboard: $($adminDash.totalCustomers), DB: $dbCount"; Severity = "Critical"; Actual = "Mismatch" }
}

# TC-DASH-002: Admin Total Leads
$results += Run-DashTest "TC-DASH-002" "Admin Dashboard: Total Leads Count" {
    $dbCount = [int](Query-Db "SELECT COUNT(*) FROM leads;")
    if ($adminDash.totalLeads -eq $dbCount) {
        return @{ Status = "PASS"; Details = "Total leads matches DB: $($adminDash.totalLeads)"; Severity = "Critical"; Actual = $adminDash.totalLeads }
    }
    return @{ Status = "FAIL"; Details = "Mismatch! Dashboard: $($adminDash.totalLeads), DB: $dbCount"; Severity = "Critical"; Actual = "Mismatch" }
}

# TC-DASH-003: Admin Total Revenue (WON Deals)
$results += Run-DashTest "TC-DASH-003" "Admin Dashboard: Total Revenue Matches WON Deals Sum" {
    $dbSum = [decimal](Query-Db "SELECT COALESCE(SUM(deal_value), 0) FROM deals WHERE status = 'WON';")
    $dashSum = [decimal]$adminDash.totalSalesValue
    if ($dashSum -eq $dbSum) {
        return @{ Status = "PASS"; Details = "Total sales value matches DB: `$$dashSum"; Severity = "Critical"; Actual = "`$$dashSum" }
    }
    return @{ Status = "FAIL"; Details = "Mismatch! Dashboard: `$$dashSum, DB: `$$dbSum"; Severity = "Critical"; Actual = "Mismatch" }
}

# TC-DASH-004: Admin Total Employees
$results += Run-DashTest "TC-DASH-004" "Admin Dashboard: Total Employees Count" {
    $dbCount = [int](Query-Db "SELECT COUNT(*) FROM users u JOIN roles r ON u.role_id = r.id WHERE r.name IN ('ROLE_ADMIN', 'ROLE_MANAGER', 'ROLE_SALES_EXECUTIVE');")
    if ($adminDash.totalEmployees -eq $dbCount) {
        return @{ Status = "PASS"; Details = "Total employees matches DB: $($adminDash.totalEmployees)"; Severity = "High"; Actual = $adminDash.totalEmployees }
    }
    return @{ Status = "FAIL"; Details = "Mismatch! Dashboard: $($adminDash.totalEmployees), DB: $dbCount"; Severity = "High"; Actual = "Mismatch" }
}

# -------------------------------------------------------------
# 2. MANAGER DASHBOARD TESTS
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Manager Dashboard Accuracy ---"

$mgrDash = (Invoke-RestMethod -Uri "$baseUrl/dashboard/manager" -Method Get -Headers @{ Authorization = "Bearer $managerToken" }).data

# TC-DASH-005: Manager Team Members Count
$results += Run-DashTest "TC-DASH-005" "Manager Dashboard: Sales Executive Team Members Count" {
    $dbCount = [int](Query-Db "SELECT COUNT(*) FROM users u JOIN roles r ON u.role_id = r.id WHERE r.name = 'ROLE_SALES_EXECUTIVE';")
    if ($mgrDash.totalTeamMembers -eq $dbCount) {
        return @{ Status = "PASS"; Details = "Team members count matches DB: $($mgrDash.totalTeamMembers)"; Severity = "High"; Actual = $mgrDash.totalTeamMembers }
    }
    return @{ Status = "FAIL"; Details = "Mismatch! Dashboard: $($mgrDash.totalTeamMembers), DB: $dbCount"; Severity = "High"; Actual = "Mismatch" }
}

# TC-DASH-006: Manager Team Sales Performance
$results += Run-DashTest "TC-DASH-006" "Manager Dashboard: Team Sales Performance" {
    $dbSum = [decimal](Query-Db "SELECT COALESCE(SUM(deal_value), 0) FROM deals WHERE status = 'WON';")
    $dashSum = [decimal]$mgrDash.teamSalesPerformance
    if ($dashSum -eq $dbSum) {
        return @{ Status = "PASS"; Details = "Team sales performance matches DB: `$$dashSum"; Severity = "Critical"; Actual = "`$$dashSum" }
    }
    return @{ Status = "FAIL"; Details = "Mismatch! Dashboard: `$$dashSum, DB: `$$dbSum"; Severity = "Critical"; Actual = "Mismatch" }
}

# -------------------------------------------------------------
# 3. SALES EXECUTIVE DASHBOARD TESTS
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Sales Executive Dashboard Accuracy ---"

$salesDash = (Invoke-RestMethod -Uri "$baseUrl/dashboard/sales" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }).data

# TC-DASH-007: Sales Assigned Leads Count
$results += Run-DashTest "TC-DASH-007" "Sales Dashboard: Assigned Leads Count" {
    $dbCount = [int](Query-Db "SELECT COUNT(*) FROM leads WHERE assigned_to_user_id = 3;")
    if ($salesDash.myAssignedLeads -eq $dbCount) {
        return @{ Status = "PASS"; Details = "Assigned leads count matches DB: $($salesDash.myAssignedLeads)"; Severity = "Critical"; Actual = $salesDash.myAssignedLeads }
    }
    return @{ Status = "FAIL"; Details = "Mismatch! Dashboard: $($salesDash.myAssignedLeads), DB: $dbCount"; Severity = "Critical"; Actual = "Mismatch" }
}

# TC-DASH-008: Sales Personal Performance
$results += Run-DashTest "TC-DASH-008" "Sales Dashboard: Personal Sales Performance" {
    $dbSum = [decimal](Query-Db "SELECT COALESCE(SUM(deal_value), 0) FROM deals WHERE status = 'WON' AND assigned_to_user_id = 3;")
    $dashSum = [decimal]$salesDash.personalSalesPerformance
    if ($dashSum -eq $dbSum) {
        return @{ Status = "PASS"; Details = "Personal sales performance matches DB: `$$dashSum"; Severity = "Critical"; Actual = "`$$dashSum" }
    }
    return @{ Status = "FAIL"; Details = "Mismatch! Dashboard: `$$dashSum, DB: `$$dbSum"; Severity = "Critical"; Actual = "Mismatch" }
}

# -------------------------------------------------------------
# 4. CUSTOMER DASHBOARD TESTS
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing Customer Dashboard Accuracy ---"

$custDash = (Invoke-RestMethod -Uri "$baseUrl/dashboard/customer" -Method Get -Headers @{ Authorization = "Bearer $custToken" }).data

# TC-DASH-009: Customer Dashboard Profile & Metrics
$results += Run-DashTest "TC-DASH-009" "Customer Dashboard: Welcome Message and Counts" {
    $dbEnquiries = [int](Query-Db "SELECT COUNT(*) FROM leads WHERE customer_id = 1;")
    $dbProjects = [int](Query-Db "SELECT COUNT(*) FROM projects WHERE customer_id = 1;")

    if (($custDash.welcomeMessage -like "*Alice Smith*") -and ($custDash.totalEnquiries -eq $dbEnquiries) -and ($custDash.totalProjects -eq $dbProjects)) {
        return @{ Status = "PASS"; Details = "Customer dashboard verified: Enquiries=$($custDash.totalEnquiries), Projects=$($custDash.totalProjects), Welcome='$($custDash.welcomeMessage)'"; Severity = "High"; Actual = "Dashboard Verified" }
    }
    return @{ Status = "FAIL"; Details = "Customer dashboard metrics mismatch"; Severity = "High"; Actual = ($custDash | ConvertTo-Json) }
}

# -------------------------------------------------------------
# 5. REPORTS GENERATION & DATA ACCURACY
# -------------------------------------------------------------
Write-Host "`n--- 5. Testing Analytical Reports & PDF Export ---"

# TC-DASH-010: Sales Performance Report
$results += Run-DashTest "TC-DASH-010" "Generate Sales Performance Report" {
    $res = Invoke-RestMethod -Uri "$baseUrl/reports/sales" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $dbWon = [decimal](Query-Db "SELECT COALESCE(SUM(deal_value), 0) FROM deals WHERE status = 'WON';")
    $repWon = [decimal]$res.data.totalSalesWon
    $execCount = @($res.data.salesByExecutive.psobject.properties).Count

    if ($res.success -and ($repWon -eq $dbWon) -and ($execCount -ge 1)) {
        return @{ Status = "PASS"; Details = "Sales report verified: Total Won `$$repWon across $execCount executive(s)"; Severity = "Critical"; Actual = "Report Accurate (`$$repWon)" }
    }
    return @{ Status = "FAIL"; Details = "Sales report mismatch! repWon: $repWon, dbWon: $dbWon, execCount: $execCount"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-DASH-011: Lead Conversion Report
$results += Run-DashTest "TC-DASH-011" "Generate Lead Conversion Report" {
    $res = Invoke-RestMethod -Uri "$baseUrl/reports/leads" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $dbTotal = [int](Query-Db "SELECT COUNT(*) FROM leads;")
    $dbConverted = [int](Query-Db "SELECT COUNT(*) FROM leads WHERE status = 'CONVERTED';")
    $expectedRate = if ($dbTotal -gt 0) { [Math]::Round(([double]$dbConverted / $dbTotal) * 100.0, 2) } else { 0.0 }
    $actualRate = [Math]::Round([double]$res.data.conversionRate, 2)

    if ($res.success -and ($res.data.totalLeads -eq $dbTotal) -and ($res.data.convertedLeads -eq $dbConverted) -and ($actualRate -eq $expectedRate)) {
        return @{ Status = "PASS"; Details = "Lead report verified: Total=$dbTotal, Converted=$dbConverted, Rate=$actualRate%"; Severity = "Critical"; Actual = "Conversion Rate Accurate ($actualRate%)" }
    }
    return @{ Status = "FAIL"; Details = "Lead conversion report calculation error"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-DASH-012: Customer Distribution Report
$results += Run-DashTest "TC-DASH-012" "Generate Customer Distribution Report" {
    $res = Invoke-RestMethod -Uri "$baseUrl/reports/customers" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $dbTotal = [int](Query-Db "SELECT COUNT(*) FROM customers;")
    $dbActive = [int](Query-Db "SELECT COUNT(*) FROM customers WHERE status = 'ACTIVE';")

    if ($res.success -and ($res.data.totalCustomers -eq $dbTotal) -and ($res.data.activeCustomers -eq $dbActive)) {
        return @{ Status = "PASS"; Details = "Customer report verified: Total=$dbTotal, Active=$dbActive"; Severity = "High"; Actual = "Report Accurate" }
    }
    return @{ Status = "FAIL"; Details = "Customer distribution report mismatch"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-DASH-013: PDF Export Functionality
$results += Run-DashTest "TC-DASH-013" "Export Sales Performance Report as PDF" {
    $pdfPath = "$PSScriptRoot\test_sales_report.pdf"
    Invoke-WebRequest -Uri "$baseUrl/reports/sales/pdf" -Headers @{ Authorization = "Bearer $adminToken" } -OutFile $pdfPath

    if (Test-Path $pdfPath) {
        $fileInfo = Get-Item $pdfPath
        $bytes = [System.IO.File]::ReadAllBytes($pdfPath)
        $isPdf = ($bytes[0] -eq 0x25) -and ($bytes[1] -eq 0x50) -and ($bytes[2] -eq 0x44) -and ($bytes[3] -eq 0x46) # %PDF

        if ($isPdf -and ($fileInfo.Length -gt 1000)) {
            Remove-Item -Force $pdfPath
            return @{ Status = "PASS"; Details = "Sales Report PDF exported successfully ($($fileInfo.Length) bytes, Valid PDF magic header)"; Severity = "Critical"; Actual = "Valid PDF ($($fileInfo.Length) bytes)" }
        }
    }
    return @{ Status = "FAIL"; Details = "PDF export failed or corrupt file"; Severity = "Critical"; Actual = "Export Failed" }
}

# -------------------------------------------------------------
# 6. ROLE ACCESS CONTROL ON DASHBOARDS & REPORTS
# -------------------------------------------------------------
Write-Host "`n--- 6. Testing RBAC on Dashboards & Reports ---"

# TC-DASH-014: Customer Blocked from Admin Dashboard
$results += Run-DashTest "TC-DASH-014" "Customer Blocked from Admin Dashboard" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/dashboard/admin" -Method Get -Headers @{ Authorization = "Bearer $custToken" }
        return @{ Status = "FAIL"; Details = "Customer accessed Admin Dashboard!"; Severity = "Critical"; Actual = "200 OK (Security Breach)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked customer with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-DASH-015: Customer Blocked from Reports
$results += Run-DashTest "TC-DASH-015" "Customer Blocked from Sales Reports" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/reports/sales" -Method Get -Headers @{ Authorization = "Bearer $custToken" }
        return @{ Status = "FAIL"; Details = "Customer accessed Sales Report!"; Severity = "Critical"; Actual = "200 OK (Security Breach)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked customer with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-DASH-016: Sales Executive Blocked from Reports
$results += Run-DashTest "TC-DASH-016" "Sales Executive Blocked from Reports" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/reports/sales" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
        return @{ Status = "FAIL"; Details = "Sales Executive accessed company Reports!"; Severity = "Critical"; Actual = "200 OK (Security Breach)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked Sales Executive with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 10 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
