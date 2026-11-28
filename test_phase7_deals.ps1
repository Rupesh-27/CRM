$baseUrl = 'http://localhost:8080/api/v1'

function Run-DealTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 7 - DEAL AND SALES MANAGEMENT AUTOMATION SUITE"
Write-Host "=========================================================="

# Authenticate tokens
$adminLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json"
$adminToken = $adminLogin.data.accessToken

$managerLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json) -ContentType "application/json"
$managerToken = $managerLogin.data.accessToken

$salesLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json"
$salesToken = $salesLogin.data.accessToken

$results = @()
$script:testDealId = $null
$script:emilyDealId = $null

# -------------------------------------------------------------
# 1. DEAL CREATION & VALIDATION TESTS
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Deal Creation & Validation ---"

# TC-DEAL-001: Create Deal with Valid Customer and Lead
$results += Run-DealTest "TC-DEAL-001" "Create Deal with Valid Customer and Lead" {
    $body = @{
        title = "Enterprise Cloud Migration Deal"
        customerId = 1
        leadId = 1
        dealValue = 45000.00
        status = "OPEN"
        notes = "Initial migration proposal for Q1"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id) {
        $script:testDealId = $res.data.id
        return @{ Status = "PASS"; Details = "Deal #$($res.data.id) created with Value $($res.data.dealValue), Status $($res.data.status)"; Severity = "Critical"; Actual = "201 Created (ID $($res.data.id))" }
    }
    return @{ Status = "FAIL"; Details = "Could not create deal"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-DEAL-002: Create Deal without Lead (Standalone Deal)
$results += Run-DealTest "TC-DEAL-002" "Create Deal without Lead" {
    $body = @{
        title = "Annual Maintenance Contract Deal"
        customerId = 2
        dealValue = 12000.00
        status = "OPEN"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id) {
        return @{ Status = "PASS"; Details = "Standalone deal #$($res.data.id) created successfully without lead"; Severity = "High"; Actual = "201 Created" }
    }
    return @{ Status = "FAIL"; Details = "Creation without lead failed"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-DEAL-003: Reject Invalid Customer ID
$results += Run-DealTest "TC-DEAL-003" "Reject Deal with Invalid Customer ID" {
    $body = @{
        title = "Orphan Deal"
        customerId = 99999
        dealValue = 5000.00
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted non-existent customer ID"; Severity = "Critical"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 404) {
            return @{ Status = "PASS"; Details = "Server rejected invalid customer ID with HTTP 404 Not Found"; Severity = "Critical"; Actual = "404 Not Found" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-DEAL-004: Reject Missing Mandatory Title
$results += Run-DealTest "TC-DEAL-004" "Reject Missing Deal Title" {
    $body = @{
        title = ""
        customerId = 1
        dealValue = 10000.00
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted blank deal title"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected blank title with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-DEAL-005: Reject Missing Customer ID
$results += Run-DealTest "TC-DEAL-005" "Reject Missing Customer ID" {
    $body = @{
        title = "Missing Customer Deal"
        customerId = $null
        dealValue = 10000.00
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted null customer ID"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected missing customerId with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-DEAL-006: Reject Missing Deal Value
$results += Run-DealTest "TC-DEAL-006" "Reject Missing Deal Value" {
    $body = @{
        title = "Missing Value Deal"
        customerId = 1
        dealValue = $null
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted null deal value"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected missing dealValue with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 2. VALUE BOUNDARY TESTS
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Deal Value Boundaries ---"

# TC-DEAL-007: Value Boundary Test - Zero (0.00)
$results += Run-DealTest "TC-DEAL-007" "Value Boundary: Zero Value (0.00)" {
    $body = @{
        title = "Zero Dollar Pilot Deal"
        customerId = 1
        dealValue = 0.00
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id) {
        return @{ Status = "PASS"; Details = "Zero-value deal created successfully (ID $($res.data.id))"; Severity = "Medium"; Actual = "201 Created (dealValue: $($res.data.dealValue))" }
    }
    return @{ Status = "FAIL"; Details = "Failed to handle zero-value deal"; Severity = "Medium"; Actual = ($res | ConvertTo-Json) }
}

# TC-DEAL-008: Value Boundary Test - Minimum Fraction (0.01)
$results += Run-DealTest "TC-DEAL-008" "Value Boundary: Minimum Fraction (0.01)" {
    $body = @{
        title = "One Cent Verification Deal"
        customerId = 1
        dealValue = 0.01
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.dealValue -eq 0.01)) {
        return @{ Status = "PASS"; Details = "Minimum fraction (0.01) persisted accurately"; Severity = "Medium"; Actual = "dealValue: $($res.data.dealValue)" }
    }
    return @{ Status = "FAIL"; Details = "Precision error on minimum fraction"; Severity = "Medium"; Actual = ($res | ConvertTo-Json) }
}

# TC-DEAL-009: Value Boundary Test - High Enterprise Value (1,000,000.00)
$results += Run-DealTest "TC-DEAL-009" "Value Boundary: Large Enterprise Value (1,000,000.00)" {
    $body = @{
        title = "Multi-Year Transformation Deal"
        customerId = 1
        dealValue = 1000000.00
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.dealValue -eq 1000000.00)) {
        return @{ Status = "PASS"; Details = "Large enterprise value (1,000,000.00) handled without overflow"; Severity = "Medium"; Actual = "dealValue: $($res.data.dealValue)" }
    }
    return @{ Status = "FAIL"; Details = "Large value handling failed"; Severity = "Medium"; Actual = ($res | ConvertTo-Json) }
}

# TC-DEAL-010: Value Boundary Test - Negative Deal Value (-500.00)
$results += Run-DealTest "TC-DEAL-010" "Value Boundary: Negative Value (-500.00)" {
    $body = @{
        title = "Negative Value Deal"
        customerId = 1
        dealValue = -500.00
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        # Check if negative value is accepted or rejected
        return @{ Status = "FAIL"; Details = "Server accepted negative deal value (-$500.00) without validation"; Severity = "Medium"; Actual = "201 Created (ID $($res.data.id))" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected negative deal value with HTTP 400 Bad Request"; Severity = "Medium"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Medium"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 3. OWNERSHIP & ROLE ISOLATION TESTS
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Ownership & Role Boundaries ---"

# TC-DEAL-011: Admin Views All Deals
$results += Run-DealTest "TC-DEAL-011" "Admin Views All Deals Across Company" {
    $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    if ($res.success -and ($res.data.Count -gt 0)) {
        return @{ Status = "PASS"; Details = "Admin retrieved all $($res.data.Count) deals in system"; Severity = "Critical"; Actual = "Count: $($res.data.Count)" }
    }
    return @{ Status = "FAIL"; Details = "Admin deal retrieval failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-DEAL-012: Sales Executive Sees Only Assigned Deals
$results += Run-DealTest "TC-DEAL-012" "Sales Exec Sees Only Assigned Deals" {
    $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
    $unassigned = @($res.data | Where-Object { $_.assignedToId -ne 3 })
    if ($res.success -and ($unassigned.Count -eq 0)) {
        return @{ Status = "PASS"; Details = "Sales Exec received only $($res.data.Count) assigned deals (0 unauthorized records)"; Severity = "Critical"; Actual = "Isolation verified ($($res.data.Count) records)" }
    }
    return @{ Status = "FAIL"; Details = "Sales Exec received $($unassigned.Count) deals belonging to other reps!"; Severity = "Critical"; Actual = "Data Leak" }
}

# TC-DEAL-013: Sales Exec Blocked from Cross-Rep Deal Access & Modification
$results += Run-DealTest "TC-DEAL-013" "Sales Exec Blocked from Other Rep's Deal" {
    # Manager creates deal assigned to Emily Watson (Rep 4)
    $emilyDealBody = @{
        title = "Emily Watson Private Deal"
        customerId = 1
        dealValue = 75000.00
        assignedToId = 4
    } | ConvertTo-Json

    $createRes = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $emilyDealBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    $script:emilyDealId = $createRes.data.id

    try {
        # John (Rep 3) tries to view Emily's deal
        $res = Invoke-RestMethod -Uri "$baseUrl/deals/$script:emilyDealId" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
        return @{ Status = "FAIL"; Details = "Sales exec accessed another rep's deal!"; Severity = "Critical"; Actual = "200 OK (Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked unauthorized deal access with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 4. DEAL PIPELINE (WON / LOST) & REVENUE IMPACT
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing Deal Pipeline Flow & Revenue Impact ---"

# Baseline dashboard revenue
$initialAdminDash = Invoke-RestMethod -Uri "$baseUrl/dashboard/admin" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
$initialRevenue = [decimal]$initialAdminDash.data.totalSalesValue

# TC-DEAL-014: Update Deal Status to WON
$dealWonValue = 50000.00
$results += Run-DealTest "TC-DEAL-014" "Update Deal Status to WON" {
    $wonBody = @{
        title = "Enterprise Cloud Migration Deal"
        customerId = 1
        dealValue = $dealWonValue
        status = "WON"
        closedDate = (Get-Date).ToString("yyyy-MM-dd")
        notes = "Contract signed and countersigned"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/deals/$script:testDealId" -Method Put -Body $wonBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.status -eq "WON")) {
        return @{ Status = "PASS"; Details = "Deal #$script:testDealId updated to WON with value `$$dealWonValue"; Severity = "Critical"; Actual = "Status: WON" }
    }
    return @{ Status = "FAIL"; Details = "Failed to update deal to WON"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-DEAL-015: Verify WON Deal Reflects in Dashboard Revenue
$results += Run-DealTest "TC-DEAL-015" "Verify WON Deal Reflects in Dashboard Revenue" {
    $postWonDash = Invoke-RestMethod -Uri "$baseUrl/dashboard/admin" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $newRevenue = [decimal]$postWonDash.data.totalSalesValue
    $expectedRevenue = $initialRevenue + $dealWonValue

    if ($newRevenue -eq $expectedRevenue) {
        return @{ Status = "PASS"; Details = "Dashboard revenue increased by exactly `$$dealWonValue (Initial: `$$initialRevenue, New: `$$newRevenue)"; Severity = "Critical"; Actual = "Revenue Verified" }
    }
    return @{ Status = "FAIL"; Details = "Revenue mismatch! Initial: $initialRevenue, Expected: $expectedRevenue, Actual: $newRevenue"; Severity = "Critical"; Actual = "Mismatch ($newRevenue)" }
}

# TC-DEAL-016: Update Deal Status to LOST
$lostDealId = $null
$results += Run-DealTest "TC-DEAL-016" "Update Deal Status to LOST" {
    # Create an open deal first
    $tempBody = @{
        title = "Lost Opportunity Test Deal"
        customerId = 1
        dealValue = 30000.00
        status = "OPEN"
    } | ConvertTo-Json
    $tempRes = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $tempBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    $script:lostDealId = $tempRes.data.id

    $lostBody = @{
        title = "Lost Opportunity Test Deal"
        customerId = 1
        dealValue = 30000.00
        status = "LOST"
        closedDate = (Get-Date).ToString("yyyy-MM-dd")
        notes = "Client selected alternate vendor"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/deals/$script:lostDealId" -Method Put -Body $lostBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.status -eq "LOST")) {
        return @{ Status = "PASS"; Details = "Deal #$script:lostDealId marked as LOST"; Severity = "Critical"; Actual = "Status: LOST" }
    }
    return @{ Status = "FAIL"; Details = "Failed to update deal to LOST"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-DEAL-017: Verify LOST Deals Do NOT Count as Revenue
$results += Run-DealTest "TC-DEAL-017" "Verify LOST Deal Does NOT Count as Revenue" {
    $postLostDash = Invoke-RestMethod -Uri "$baseUrl/dashboard/admin" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $currentRevenue = [decimal]$postLostDash.data.totalSalesValue
    $expectedRevenue = $initialRevenue + $dealWonValue # unchanged by LOST deal

    if ($currentRevenue -eq $expectedRevenue) {
        return @{ Status = "PASS"; Details = "Dashboard revenue remains strictly `$$expectedRevenue (LOST deal value `$30000 excluded)"; Severity = "Critical"; Actual = "Revenue Excluded" }
    }
    return @{ Status = "FAIL"; Details = "LOST deal incorrectly altered dashboard revenue! Actual: $currentRevenue"; Severity = "Critical"; Actual = "Revenue Altered" }
}

# TC-DEAL-018: Verify Activity Log for Deals
$results += Run-DealTest "TC-DEAL-018" "Verify Activity Log Records Deal Operations" {
    [Environment]::SetEnvironmentVariable('PGPASSWORD', 'root')
    $activities = (& 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -U postgres -d crm_db -A -t -c "SELECT action FROM activities WHERE action LIKE 'DEAL%' ORDER BY id DESC LIMIT 5;").Split([Environment]::NewLine, [StringSplitOptions]::RemoveEmptyEntries)

    if (($activities -contains "DEAL_CREATED") -and (($activities -contains "DEAL_WON") -or ($activities -contains "DEAL_LOST") -or ($activities -contains "DEAL_UPDATED"))) {
        return @{ Status = "PASS"; Details = "Audit trail verified: Logged actions ($( $activities -join ', ' ))"; Severity = "High"; Actual = "Audit Verified" }
    }
    return @{ Status = "FAIL"; Details = "No DEAL activities found in database"; Severity = "High"; Actual = "Missing Audit" }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 7 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
