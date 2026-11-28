$proxyUrl = 'http://localhost:3000/api/v1'

function Run-FlowTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 13 - FRONTEND-BACKEND INTEGRATION FLOWS SUITE"
Write-Host "Testing via Vite Proxy: $proxyUrl"
Write-Host "=========================================================="

$results = @()
$uniqueId = Get-Random
$flowCustomerEmail = "flow.customer.$uniqueId@auroratech.io"
$flowCustomerPass = "Aur0raSecur3Pass!"
$script:custToken = $null
$script:adminToken = $null
$script:salesToken = $null
$script:managerToken = $null
$script:customerId = $null
$script:leadId = $null
$script:dealId = $null
$script:projectId = $null

# -------------------------------------------------------------
# FLOW 1: Customer Registration -> Appears in Employee CRM
# -------------------------------------------------------------
Write-Host "`n--- FLOW 1: Customer Registration -> Employee CRM Visibility ---"

$results += Run-FlowTest "FLOW-1.1" "Customer Registers via Frontend Proxy" {
    $body = @{
        fullName = "Elena Vance"
        email = $flowCustomerEmail
        password = $flowCustomerPass
        phone = "+1-555-707-8899"
        companyName = "Aurora Robotics Inc"
        address = "1400 Tech Boulevard, Austin, TX"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$proxyUrl/auth/customer/register" -Method Post -Body $body -ContentType "application/json"
    if ($res.success -and $res.data.accessToken) {
        $script:custToken = $res.data.accessToken
        return @{ Status = "PASS"; Details = "Customer registered via Vite proxy; JWT received"; Severity = "Critical"; Actual = "201 Created (Token Issued)" }
    }
    return @{ Status = "FAIL"; Details = "Registration via proxy failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

$results += Run-FlowTest "FLOW-1.2" "Employee Portal Sees New Customer in Directory" {
    $adminLogin = Invoke-RestMethod -Uri "$proxyUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json"
    $script:adminToken = $adminLogin.data.accessToken

    $custRes = Invoke-RestMethod -Uri "$proxyUrl/customers?search=Aurora" -Method Get -Headers @{ Authorization = "Bearer $script:adminToken" }
    $found = @($custRes.data | Where-Object { $_.email -eq $flowCustomerEmail })

    if ($custRes.success -and ($found.Count -eq 1)) {
        $script:customerId = $found[0].id
        return @{ Status = "PASS"; Details = "Employee CRM retrieved customer #$($found[0].id) (Company: $($found[0].companyName), Status: $($found[0].status))"; Severity = "Critical"; Actual = "Customer Visible in CRM" }
    }
    return @{ Status = "FAIL"; Details = "Customer not found in employee CRM directory"; Severity = "Critical"; Actual = ($custRes | ConvertTo-Json) }
}

# -------------------------------------------------------------
# FLOW 2: Customer Enquiry -> Sales Executive Notification
# -------------------------------------------------------------
Write-Host "`n--- FLOW 2: Customer Enquiry -> Sales Executive Leads Pipeline ---"

$results += Run-FlowTest "FLOW-2.1" "Customer Submits Requirement Enquiry via Portal" {
    $enquiryBody = @{
        title = "Autonomous Drone Fleet Telemetry System"
        serviceRequired = "Cloud Edge Computing"
        estimatedValue = 85000.00
        notes = "Edge AI processing for real-time video feeds"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$proxyUrl/customer/enquiries" -Method Post -Body $enquiryBody -Headers @{ Authorization = "Bearer $script:custToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id) {
        $script:leadId = $res.data.id
        return @{ Status = "PASS"; Details = "Requirement enquiry #$($res.data.id) submitted via portal (Status: $($res.data.status))"; Severity = "Critical"; Actual = "201 Created (ID $($res.data.id))" }
    }
    return @{ Status = "FAIL"; Details = "Failed to submit enquiry"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

$results += Run-FlowTest "FLOW-2.2" "Sales Executive Receives Enquiry in Leads Pipeline" {
    $salesLogin = Invoke-RestMethod -Uri "$proxyUrl/auth/employee/login" -Method Post -Body (@{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json"
    $script:salesToken = $salesLogin.data.accessToken

    $leadRes = Invoke-RestMethod -Uri "$proxyUrl/leads/$script:leadId" -Method Get -Headers @{ Authorization = "Bearer $script:salesToken" }
    if ($leadRes.success -and ($leadRes.data.source -eq "Customer Portal") -and ($leadRes.data.status -eq "NEW")) {
        return @{ Status = "PASS"; Details = "Sales Executive received enquiry #$script:leadId (Source: 'Customer Portal', Value: `$$($leadRes.data.estimatedValue))"; Severity = "Critical"; Actual = "Enquiry Received in CRM" }
    }
    return @{ Status = "FAIL"; Details = "Lead not found or attributes mismatch"; Severity = "Critical"; Actual = ($leadRes | ConvertTo-Json) }
}

# -------------------------------------------------------------
# FLOW 3: Sales Executive Converts Lead -> Deal in Pipeline
# -------------------------------------------------------------
Write-Host "`n--- FLOW 3: Lead Conversion -> Deal Pipeline Reflection ---"

$results += Run-FlowTest "FLOW-3.1" "Sales Executive Converts Lead to Deal" {
    $convertRes = Invoke-RestMethod -Uri "$proxyUrl/leads/$script:leadId/convert" -Method Post -Headers @{ Authorization = "Bearer $script:salesToken" }
    if ($convertRes.success -and $convertRes.data.id -and ($convertRes.data.status -eq "WON")) {
        $script:dealId = $convertRes.data.id

        # Verify lead status is now CONVERTED
        $leadCheck = Invoke-RestMethod -Uri "$proxyUrl/leads/$script:leadId" -Method Get -Headers @{ Authorization = "Bearer $script:salesToken" }
        if ($leadCheck.data.status -eq "CONVERTED") {
            return @{ Status = "PASS"; Details = "Lead #$script:leadId converted to Deal #$script:dealId (Deal Status: WON, Value: `$$($convertRes.data.dealValue))"; Severity = "Critical"; Actual = "Deal Created in Pipeline" }
        }
    }
    return @{ Status = "FAIL"; Details = "Lead conversion failed"; Severity = "Critical"; Actual = ($convertRes | ConvertTo-Json) }
}

# -------------------------------------------------------------
# FLOW 4: Deal Won -> Revenue Updated across Dashboards
# -------------------------------------------------------------
Write-Host "`n--- FLOW 4: Deal Won -> Real-time Revenue Synchronization ---"

$results += Run-FlowTest "FLOW-4.1" "Sales Executive Marks Deal as WON with Value Update" {
    $mgrLogin = Invoke-RestMethod -Uri "$proxyUrl/auth/employee/login" -Method Post -Body (@{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json) -ContentType "application/json"
    $script:managerToken = $mgrLogin.data.accessToken

    $initialAdmin = (Invoke-RestMethod -Uri "$proxyUrl/dashboard/admin" -Method Get -Headers @{ Authorization = "Bearer $script:adminToken" }).data
    $initialRev = [decimal]$initialAdmin.totalSalesValue

    # Update deal value
    $additionalValue = 25000.00
    $newDealValue = 85000.00 + $additionalValue # 110000.00
    $wonBody = @{
        title = "Autonomous Drone Fleet Telemetry System"
        customerId = $script:customerId
        leadId = $script:leadId
        dealValue = $newDealValue
        status = "WON"
        closedDate = (Get-Date).ToString("yyyy-MM-dd")
        notes = "Master services agreement amended with expanded edge nodes"
    } | ConvertTo-Json

    $updateRes = Invoke-RestMethod -Uri "$proxyUrl/deals/$script:dealId" -Method Put -Body $wonBody -Headers @{ Authorization = "Bearer $script:salesToken" } -ContentType "application/json"

    # Verify Dashboards reflect increased revenue
    $postAdmin = (Invoke-RestMethod -Uri "$proxyUrl/dashboard/admin" -Method Get -Headers @{ Authorization = "Bearer $script:adminToken" }).data
    $postMgr = (Invoke-RestMethod -Uri "$proxyUrl/dashboard/manager" -Method Get -Headers @{ Authorization = "Bearer $script:managerToken" }).data

    $expectedRev = $initialRev + $additionalValue
    $adminMatch = ([decimal]$postAdmin.totalSalesValue -eq $expectedRev)
    $mgrMatch = ([decimal]$postMgr.teamSalesPerformance -eq $expectedRev)

    if ($updateRes.success -and $adminMatch -and $mgrMatch) {
        return @{ Status = "PASS"; Details = "Deal updated to `$$newDealValue; Admin & Manager dashboards synced to `$$expectedRev (+`$$additionalValue)"; Severity = "Critical"; Actual = "Revenue Synced Across Portals" }
    }
    return @{ Status = "FAIL"; Details = "Dashboard revenue sync mismatch (Admin: $($postAdmin.totalSalesValue), Expected: $expectedRev)"; Severity = "Critical"; Actual = "Sync Failed" }
}

# -------------------------------------------------------------
# FLOW 5: Admin Project -> Milestones -> Customer Portal
# -------------------------------------------------------------
Write-Host "`n--- FLOW 5: Project Creation -> Milestone Updates -> Customer View ---"

$results += Run-FlowTest "FLOW-5.1" "Admin Creates Project for Customer" {
    $projBody = @{
        name = "Autonomous Drone Fleet Deployment"
        description = "Production Kubernetes edge cluster deployment"
        customerId = $script:customerId
        dealId = $script:dealId
        status = "NOT_STARTED"
        progressPercentage = 0
        startDate = (Get-Date).ToString("yyyy-MM-dd")
        expectedCompletionDate = (Get-Date).AddMonths(3).ToString("yyyy-MM-dd")
        assignedTeam = "Aerospace Squad Bravo"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$proxyUrl/projects" -Method Post -Body $projBody -Headers @{ Authorization = "Bearer $script:adminToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id) {
        $script:projectId = $res.data.id
        return @{ Status = "PASS"; Details = "Project #$($res.data.id) created for customer #$script:customerId"; Severity = "Critical"; Actual = "201 Created (ID $($res.data.id))" }
    }
    return @{ Status = "FAIL"; Details = "Project creation failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

$results += Run-FlowTest "FLOW-5.2" "Sales Executive Posts Milestone Update" {
    $milestoneBody = @{
        progressPercentage = 60
        title = "Edge Compute Nodes Provisioned & Validated"
        description = "Hardware acceptance testing complete; 24 nodes operational"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$proxyUrl/projects/$script:projectId/progress" -Method Patch -Body $milestoneBody -Headers @{ Authorization = "Bearer $script:salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.progressPercentage -eq 60) -and ($res.data.status -eq "IN_PROGRESS")) {
        return @{ Status = "PASS"; Details = "Milestone logged; Progress updated to 60%, Status auto-transitioned to IN_PROGRESS"; Severity = "Critical"; Actual = "Milestone Logged" }
    }
    return @{ Status = "FAIL"; Details = "Milestone update failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

$results += Run-FlowTest "FLOW-5.3" "Customer Views Project & Milestones in Portal" {
    $custProjRes = Invoke-RestMethod -Uri "$proxyUrl/customer/projects/$script:projectId" -Method Get -Headers @{ Authorization = "Bearer $script:custToken" }
    $hasUpdate = @($custProjRes.data.updates | Where-Object { $_.title -like "*Edge Compute Nodes*" })

    if ($custProjRes.success -and ($custProjRes.data.progressPercentage -eq 60) -and ($hasUpdate.Count -eq 1)) {
        return @{ Status = "PASS"; Details = "Customer viewed project in portal: Progress=60%, Milestone verified ('$($hasUpdate[0].title)')"; Severity = "Critical"; Actual = "Portal Collaboration Verified" }
    }
    return @{ Status = "FAIL"; Details = "Customer project view mismatch"; Severity = "Critical"; Actual = ($custProjRes | ConvertTo-Json) }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 13 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
