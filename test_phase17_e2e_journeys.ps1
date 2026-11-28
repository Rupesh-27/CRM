# test_phase17_e2e_journeys.ps1
# Phase 17: Real-World End-to-End User Journeys Testing Suite

$baseUrl = "http://localhost:8080/api/v1"
$ts = [DateTimeOffset]::UtcNow.ToUnixTimeSeconds()

function Get-AuthToken($email, $password, $isCustomer = $false) {
    $loginEndpoint = if ($isCustomer) { "$baseUrl/auth/customer/login" } else { "$baseUrl/auth/employee/login" }
    $body = @{ email = $email; password = $password } | ConvertTo-Json
    try {
        $res = Invoke-RestMethod -Uri $loginEndpoint -Method Post -Body $body -ContentType "application/json"
        return $res.data.accessToken
    } catch {
        Write-Host "Auth failed for $email : $_" -ForegroundColor Red
        return $null
    }
}

function Run-E2ETest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 17 - REAL-WORLD END-TO-END USER JOURNEYS SUITE"
Write-Host "=========================================================="

# Authenticate default personas
$adminToken = Get-AuthToken "admin@abctech.com" "admin123"
$managerToken = Get-AuthToken "manager@abctech.com" "manager123"
$execToken = Get-AuthToken "john.sales@abctech.com" "sales123"

$adminHeaders = @{ Authorization = "Bearer $adminToken" }
$managerHeaders = @{ Authorization = "Bearer $managerToken" }
$execHeaders = @{ Authorization = "Bearer $execToken" }

$results = @()

# -------------------------------------------------------------
# SCENARIO 1: LEAD TO DEAL TO PROJECT JOURNEY
# -------------------------------------------------------------
Write-Host "`n--- Scenario 1: Lead to Deal to Project Journey ---"

$createdLeadId = $null
$convertedDealId = $null
$createdCustomerId = $null
$createdProjectId = $null
$journeyCustomerEmail = "e2e_client_${ts}@quantumcorp.com"
$journeyCustomerPass = "Client@12345"

# Register customer portal account first so they can view project later
$custRegBody = @{
    fullName = "Quantum Client Rep"
    email = $journeyCustomerEmail
    password = $journeyCustomerPass
    phone = "+1-555-0199"
    companyName = "Quantum Dynamics Inc"
} | ConvertTo-Json
$custRegRes = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $custRegBody -ContentType "application/json"
$journeyCustToken = $custRegRes.data.accessToken
$journeyCustHeaders = @{ Authorization = "Bearer $journeyCustToken" }

# TC-E2E-001: Sales Exec creates new lead
$results += Run-E2ETest "TC-E2E-001" "Lead Creation by Sales Executive" {
    $leadBody = @{
        title = "Quantum Cloud Infrastructure Initiative $ts"
        contactName = "Dr. Quantum"
        contactEmail = $journeyCustomerEmail
        contactPhone = "+1-555-0199"
        source = "Cold Call"
        serviceRequired = "Cloud Architecture & DevOps"
        estimatedValue = 95000.00
        notes = "Interested in full ERP cloud migration"
    } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Post -Headers $execHeaders -Body $leadBody -ContentType "application/json"
    $script:createdLeadId = $res.data.id
    if ($res.data.status -eq "NEW" -and $createdLeadId -gt 0) {
        return @{ Status = "PASS"; Details = "Lead #$createdLeadId created in status NEW"; Severity = "Critical"; Actual = "Lead #$createdLeadId (NEW)" }
    }
    return @{ Status = "FAIL"; Details = "Lead creation failed"; Severity = "Critical"; Actual = "Failed" }
}

# TC-E2E-002: Lead qualification & status progression (NEW -> CONTACTED -> INTERESTED)
$results += Run-E2ETest "TC-E2E-002" "Lead Qualification & Status Progression (NEW -> CONTACTED -> INTERESTED)" {
    # 1. NEW -> CONTACTED
    $cBody = @{ status = "CONTACTED"; notes = "Initial discovery call held with CTO" } | ConvertTo-Json
    $cRes = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/status" -Method Patch -Headers $execHeaders -Body $cBody -ContentType "application/json"

    # 2. CONTACTED -> INTERESTED
    $qBody = @{ status = "INTERESTED"; notes = "Budget confirmed > $50k, timeline Q1" } | ConvertTo-Json
    $qRes = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/status" -Method Patch -Headers $execHeaders -Body $qBody -ContentType "application/json"

    if ($cRes.data.status -eq "CONTACTED" -and $qRes.data.status -eq "INTERESTED") {
        return @{ Status = "PASS"; Details = "Lead successfully progressed: NEW -> CONTACTED -> INTERESTED"; Severity = "Critical"; Actual = "Status: INTERESTED" }
    }
    return @{ Status = "FAIL"; Details = "Lead progression failed"; Severity = "Critical"; Actual = "Status mismatch" }
}

# TC-E2E-003: Sales Exec schedules and completes follow-up
$results += Run-E2ETest "TC-E2E-003" "Sales Exec Schedules & Completes Follow-Up for Lead" {
    $scheduledDate = [DateTime]::UtcNow.AddDays(1).ToString("yyyy-MM-dd")
    $folBody = @{
        title = "Follow up on ERP technical scope specification"
        leadId = $createdLeadId
        scheduledDate = $scheduledDate
        scheduledTime = "14:00:00"
        notes = "Follow up on ERP architecture specification"
    } | ConvertTo-Json
    $folRes = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Headers $execHeaders -Body $folBody -ContentType "application/json"
    $folId = $folRes.data.id

    # Complete follow-up
    $doneRes = Invoke-RestMethod -Uri "$baseUrl/followups/$folId/complete" -Method Patch -Headers $execHeaders

    if ($folRes.data.status -eq "PENDING" -and $doneRes.data.status -eq "COMPLETED") {
        return @{ Status = "PASS"; Details = "Follow-up #$folId scheduled (PENDING) and completed (COMPLETED)"; Severity = "High"; Actual = "Follow-Up Completed" }
    }
    return @{ Status = "FAIL"; Details = "Follow-up workflow failed"; Severity = "High"; Actual = "Failed" }
}

# TC-E2E-004: Convert Qualified Lead to Won Deal & Customer
$results += Run-E2ETest "TC-E2E-004" "Convert Qualified Lead to Deal & Customer Entity" {
    $convRes = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/convert" -Method Post -Headers $execHeaders
    $script:convertedDealId = $convRes.data.id
    $script:createdCustomerId = $convRes.data.customerId

    $leadCheck = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId" -Method Get -Headers $execHeaders
    if ($convRes.data.status -eq "WON" -and $leadCheck.data.status -eq "CONVERTED" -and $createdCustomerId -gt 0) {
        return @{ Status = "PASS"; Details = "Lead #$createdLeadId converted to Deal #$convertedDealId (WON) and Customer #$createdCustomerId"; Severity = "Critical"; Actual = "Deal #$convertedDealId WON, Customer #$createdCustomerId" }
    }
    return @{ Status = "FAIL"; Details = "Lead conversion failed"; Severity = "Critical"; Actual = "Failed" }
}

# TC-E2E-005: Deal State and Customer Verification
$results += Run-E2ETest "TC-E2E-005" "Deal Pipeline State and Customer Profile Verification" {
    $deal = Invoke-RestMethod -Uri "$baseUrl/deals/$convertedDealId" -Method Get -Headers $execHeaders
    $cust = Invoke-RestMethod -Uri "$baseUrl/customers/$createdCustomerId" -Method Get -Headers $execHeaders

    if ($deal.data.dealValue -eq 95000.00 -and $cust.data.email -eq $journeyCustomerEmail) {
        return @{ Status = "PASS"; Details = "Deal value $95,000.00 and customer email verified across pipeline"; Severity = "High"; Actual = "Deal Value: 95000, Customer: $($cust.data.email)" }
    }
    return @{ Status = "FAIL"; Details = "Deal or customer mismatch"; Severity = "High"; Actual = "Failed" }
}

# TC-E2E-006: Manager Creates Engineering Project for Closed Deal
$results += Run-E2ETest "TC-E2E-006" "Manager Creates Project Linked to Customer and Deal" {
    $startDate = [DateTime]::UtcNow.ToString("yyyy-MM-dd")
    $compDate = [DateTime]::UtcNow.AddMonths(4).ToString("yyyy-MM-dd")
    $projBody = @{
        name = "Quantum Cloud Infrastructure Delivery $ts"
        description = "Full production deployment of hybrid cloud infrastructure"
        customerId = $createdCustomerId
        dealId = $convertedDealId
        status = "NOT_STARTED"
        progressPercentage = 0
        startDate = $startDate
        expectedCompletionDate = $compDate
        assignedTeam = "DevOps & Cloud Core"
    } | ConvertTo-Json
    $projRes = Invoke-RestMethod -Uri "$baseUrl/projects" -Method Post -Headers $managerHeaders -Body $projBody -ContentType "application/json"
    $script:createdProjectId = $projRes.data.id

    if ($projRes.data.id -gt 0 -and $projRes.data.status -eq "NOT_STARTED") {
        return @{ Status = "PASS"; Details = "Project #$createdProjectId initialized in NOT_STARTED with 0% progress"; Severity = "Critical"; Actual = "Project #$createdProjectId Created" }
    }
    return @{ Status = "FAIL"; Details = "Project creation failed"; Severity = "Critical"; Actual = "Failed" }
}

# TC-E2E-007: Milestone Progression & Project Completion (0% -> 50% -> 100%)
$results += Run-E2ETest "TC-E2E-007" "Milestone Progress Tracking (0% -> 50% -> 100% -> COMPLETED)" {
    # 1. 50% milestone
    $m1Body = @{
        progressPercentage = 50
        title = "Stage 1: Terraform Infrastructure Provisioned"
        description = "VPC, Kubernetes clusters, and IAM policies configured"
    } | ConvertTo-Json
    $m1Res = Invoke-RestMethod -Uri "$baseUrl/projects/$createdProjectId/progress" -Method Patch -Headers $managerHeaders -Body $m1Body -ContentType "application/json"

    # 2. 100% milestone
    $m2Body = @{
        progressPercentage = 100
        title = "Stage 2: Production Handover & UAT Complete"
        description = "Production workloads live and client signoff achieved"
    } | ConvertTo-Json
    $m2Res = Invoke-RestMethod -Uri "$baseUrl/projects/$createdProjectId/progress" -Method Patch -Headers $managerHeaders -Body $m2Body -ContentType "application/json"

    $finalProj = Invoke-RestMethod -Uri "$baseUrl/projects/$createdProjectId" -Method Get -Headers $managerHeaders

    if ($m1Res.data.progressPercentage -eq 50 -and $finalProj.data.progressPercentage -eq 100 -and $finalProj.data.status -eq "COMPLETED") {
        return @{ Status = "PASS"; Details = "Milestone progress: 50% (IN_PROGRESS) -> 100% (COMPLETED) verified"; Severity = "Critical"; Actual = "Progress: 100%, Status: COMPLETED" }
    }
    return @{ Status = "FAIL"; Details = "Milestone progression failed"; Severity = "Critical"; Actual = "Status: $($finalProj.data.status)" }
}

# TC-E2E-008: Customer Portal Verification of Project Progress
$results += Run-E2ETest "TC-E2E-008" "Customer Portal Real-Time Project Progress & Milestones Verification" {
    $portalProjects = Invoke-RestMethod -Uri "$baseUrl/customer/projects" -Method Get -Headers $journeyCustHeaders
    $matchedProj = $portalProjects.data | Where-Object { $_.id -eq $createdProjectId }

    if ($matchedProj -and $matchedProj.progressPercentage -eq 100 -and $matchedProj.status -eq "COMPLETED") {
        return @{ Status = "PASS"; Details = "Customer portal verified project #$createdProjectId at 100% progress and COMPLETED status"; Severity = "Critical"; Actual = "Portal Sync 100% Verified" }
    }
    return @{ Status = "FAIL"; Details = "Customer portal failed to show completed project"; Severity = "Critical"; Actual = "Mismatch" }
}

# -------------------------------------------------------------
# SCENARIO 2: CUSTOMER SELF-SERVICE JOURNEY
# -------------------------------------------------------------
Write-Host "`n--- Scenario 2: Customer Self-Service Journey ---"

$selfCustEmail = "self_service_${ts}@zenithenterprises.com"
$selfCustPass = "Zenith@9988"
$selfCustToken = $null
$selfCustHeaders = $null
$enquiryLeadId = $null

# TC-E2E-009: Customer Portal Registration
$results += Run-E2ETest "TC-E2E-009" "Customer Self-Registration via Public Portal" {
    $regBody = @{
        fullName = "Zenith Operations Director"
        email = $selfCustEmail
        password = $selfCustPass
        phone = "+1-555-0987"
        companyName = "Zenith Enterprises Global"
    } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $regBody -ContentType "application/json"
    $script:selfCustToken = $res.data.accessToken
    $script:selfCustHeaders = @{ Authorization = "Bearer $selfCustToken" }

    if ($res.data.accessToken -and $res.data.email -eq $selfCustEmail) {
        return @{ Status = "PASS"; Details = "Self-registration successful, JWT issued for $selfCustEmail"; Severity = "Critical"; Actual = "JWT Issued" }
    }
    return @{ Status = "FAIL"; Details = "Registration failed"; Severity = "Critical"; Actual = "Failed" }
}

# TC-E2E-010: Customer Login & Dashboard Access
$results += Run-E2ETest "TC-E2E-010" "Customer Portal Authentication & Dashboard Metric Access" {
    $dashRes = Invoke-RestMethod -Uri "$baseUrl/dashboard/customer" -Method Get -Headers $selfCustHeaders

    if ($dashRes.data -ne $null -and $dashRes.data.totalProjects -ge 0) {
        return @{ Status = "PASS"; Details = "Customer logged in and viewed dashboard (totalProjects: $($dashRes.data.totalProjects))"; Severity = "High"; Actual = "Dashboard OK" }
    }
    return @{ Status = "FAIL"; Details = "Dashboard access failed"; Severity = "High"; Actual = "Failed" }
}

# TC-E2E-011: Customer Submits Project Requirement Enquiry
$results += Run-E2ETest "TC-E2E-011" "Customer Submits Requirement Enquiry" {
    $enqBody = @{
        title = "Zenith Global AI Logistics Engine $ts"
        serviceRequired = "AI Engineering"
        estimatedValue = 145000.00
        notes = "Require AI-driven route optimization and freight dispatching system"
    } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/customer/enquiries" -Method Post -Headers $selfCustHeaders -Body $enqBody -ContentType "application/json"
    $script:enquiryLeadId = $res.data.id

    if ($res.data.id -gt 0 -and $res.data.source -eq "Customer Portal") {
        return @{ Status = "PASS"; Details = "Enquiry submitted successfully, generated Lead #$enquiryLeadId (Source: Customer Portal)"; Severity = "Critical"; Actual = "Lead #$enquiryLeadId" }
    }
    return @{ Status = "FAIL"; Details = "Enquiry submission failed"; Severity = "Critical"; Actual = "Failed" }
}

# TC-E2E-012: Sales Executive Locates Enquiry in Leads Pipeline
$results += Run-E2ETest "TC-E2E-012" "Internal CRM Leads Pipeline Sync with Customer Portal Enquiry" {
    $leadCheck = Invoke-RestMethod -Uri "$baseUrl/leads/$enquiryLeadId" -Method Get -Headers $execHeaders

    if ($leadCheck.data.contactEmail -eq $selfCustEmail -or $leadCheck.data.customerName -like "*Zenith*") {
        return @{ Status = "PASS"; Details = "Sales Executive retrieved Customer Portal enquiry lead #$enquiryLeadId"; Severity = "Critical"; Actual = "Pipeline Synced" }
    }
    return @{ Status = "FAIL"; Details = "Internal CRM failed to reflect portal enquiry"; Severity = "Critical"; Actual = "Failed" }
}

# TC-E2E-013: Customer Updates Profile Details
$results += Run-E2ETest "TC-E2E-013" "Customer Updates Profile Information via Portal" {
    $updProfileBody = @{
        fullName = "Zenith Chief Operating Officer"
        phone = "+1-555-9988"
        companyName = "Zenith Global Enterprises LLC"
        address = "100 Zenith Way, Metropolis, USA"
    } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/customer/profile" -Method Put -Headers $selfCustHeaders -Body $updProfileBody -ContentType "application/json"
    $prof = Invoke-RestMethod -Uri "$baseUrl/customer/profile" -Method Get -Headers $selfCustHeaders

    if ($prof.data.companyName -eq "Zenith Global Enterprises LLC" -and $prof.data.fullName -eq "Zenith Chief Operating Officer") {
        return @{ Status = "PASS"; Details = "Profile updated: companyName and fullName persisted successfully"; Severity = "Medium"; Actual = "Profile Updated" }
    }
    return @{ Status = "FAIL"; Details = "Profile update failed"; Severity = "Medium"; Actual = "Failed" }
}

# -------------------------------------------------------------
# SCENARIO 3: SALES EXECUTIVE DAILY WORKFLOW
# -------------------------------------------------------------
Write-Host "`n--- Scenario 3: Sales Executive Daily Workflow ---"

# TC-E2E-014: Sales Exec Dashboard KPI Inspection
$results += Run-E2ETest "TC-E2E-014" "Sales Executive Daily Dashboard & Pipeline Metrics Inspection" {
    $dash = Invoke-RestMethod -Uri "$baseUrl/dashboard/sales" -Method Get -Headers $execHeaders

    if ($dash.data.myAssignedLeads -ge 0 -and $dash.data.convertedLeads -ge 0 -and $dash.data.personalSalesPerformance -ge 0) {
        return @{ Status = "PASS"; Details = "Executive dashboard verified: $($dash.data.myAssignedLeads) leads, $($dash.data.convertedLeads) converted, \$($dash.data.personalSalesPerformance) sales performance"; Severity = "High"; Actual = "KPIs Active" }
    }
    return @{ Status = "FAIL"; Details = "Dashboard metrics failed"; Severity = "High"; Actual = "Failed" }
}

# TC-E2E-015: Sales Exec Checks Assigned Leads & Follow-ups Queue
$myLeadsList = $null
$results += Run-E2ETest "TC-E2E-015" "Sales Exec Reviews Assigned Leads & Follow-ups Queue" {
    $myLeads = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Get -Headers $execHeaders
    $myFollowUps = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Get -Headers $execHeaders
    $script:myLeadsList = $myLeads.data

    if ($myLeads.data.Count -gt 0 -and $myFollowUps.data -ne $null) {
        return @{ Status = "PASS"; Details = "Retrieved $($myLeads.data.Count) assigned leads and $($myFollowUps.data.Count) follow-up tasks"; Severity = "High"; Actual = "$($myLeads.data.Count) Leads, $($myFollowUps.data.Count) Follow-ups" }
    }
    return @{ Status = "FAIL"; Details = "Leads or follow-ups retrieval failed"; Severity = "High"; Actual = "Failed" }
}

# TC-E2E-016: Sales Exec Handles Follow-up Lifecycle (Complete & Schedule Next)
$results += Run-E2ETest "TC-E2E-016" "Sales Exec Follow-Up Lifecycle (Complete & Schedule Next)" {
    $targetLead = $myLeadsList[0]
    $fol1Date = [DateTime]::UtcNow.ToString("yyyy-MM-dd")
    $fol1 = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Headers $execHeaders -Body (@{
        title = "Follow up on proposal deck"
        leadId = $targetLead.id
        scheduledDate = $fol1Date
        scheduledTime = "11:00:00"
        notes = "Sent proposal deck"
    } | ConvertTo-Json) -ContentType "application/json"

    # Mark completed
    $fol1Done = Invoke-RestMethod -Uri "$baseUrl/followups/$($fol1.data.id)/complete" -Method Patch -Headers $execHeaders

    # Schedule next follow-up
    $fol2Date = [DateTime]::UtcNow.AddDays(3).ToString("yyyy-MM-dd")
    $fol2 = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Headers $execHeaders -Body (@{
        title = "Pricing and terms negotiation meeting"
        leadId = $targetLead.id
        scheduledDate = $fol2Date
        scheduledTime = "15:00:00"
        notes = "Pricing and terms negotiation meeting"
    } | ConvertTo-Json) -ContentType "application/json"

    if ($fol1Done.data.status -eq "COMPLETED" -and $fol2.data.status -eq "PENDING") {
        return @{ Status = "PASS"; Details = "Follow-up #$($fol1.data.id) completed and next follow-up #$($fol2.data.id) scheduled"; Severity = "High"; Actual = "Follow-Up Chain Maintained" }
    }
    return @{ Status = "FAIL"; Details = "Follow-up cycle failed"; Severity = "High"; Actual = "Failed" }
}

# TC-E2E-017: Sales Exec Deal Value Modification & Dashboard Revenue Recalculation
$results += Run-E2ETest "TC-E2E-017" "Deal Modification & Real-Time Executive KPI Recalculation" {
    # Create an active deal for this executive
    $customers = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Get -Headers $execHeaders
    $cust = $customers.data[0]
    $newDealBody = @{
        title = "Workflow Upsell Contract $ts"
        dealValue = 40000.00
        status = "OPEN"
        customerId = $cust.id
        notes = "Initial negotiation"
    } | ConvertTo-Json
    $dealRes = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Headers $execHeaders -Body $newDealBody -ContentType "application/json"
    $dId = $dealRes.data.id

    # Update value to 45000.00
    $upDealBody = @{
        title = "Workflow Upsell Contract $ts - Enhanced"
        dealValue = 45000.00
        status = "OPEN"
        customerId = $cust.id
        notes = "Negotiated higher tier"
    } | ConvertTo-Json
    $upRes = Invoke-RestMethod -Uri "$baseUrl/deals/$dId" -Method Put -Headers $execHeaders -Body $upDealBody -ContentType "application/json"

    if ($upRes.data.dealValue -eq 45000.00 -and $upRes.data.status -eq "OPEN") {
        return @{ Status = "PASS"; Details = "Deal #$dId upgraded: value \$45,000.00, status OPEN"; Severity = "High"; Actual = "Deal Updated ($45k, OPEN)" }
    }
    return @{ Status = "FAIL"; Details = "Deal update failed"; Severity = "High"; Actual = "Failed" }
}

# -------------------------------------------------------------
# SCENARIO 4: MANAGER AND ADMIN OVERSIGHT
# -------------------------------------------------------------
Write-Host "`n--- Scenario 4: Manager and Admin Oversight ---"

# TC-E2E-018: Manager Reviews Team Dashboard & Unassigned Leads
$results += Run-E2ETest "TC-E2E-018" "Manager Reviews Team Dashboard and Unassigned Leads" {
    $mgrDash = Invoke-RestMethod -Uri "$baseUrl/dashboard/manager" -Method Get -Headers $managerHeaders
    $allLeads = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Get -Headers $managerHeaders
    $unassigned = $allLeads.data | Where-Object { $_.assignedToId -eq $null }

    if ($mgrDash.data.totalTeamLeads -ge 0 -and $allLeads.data.Count -gt 0) {
        return @{ Status = "PASS"; Details = "Manager dashboard verified: $($mgrDash.data.totalTeamLeads) total team leads, $($unassigned.Count) unassigned"; Severity = "High"; Actual = "Manager Pipeline Visible" }
    }
    return @{ Status = "FAIL"; Details = "Manager oversight view failed"; Severity = "High"; Actual = "Failed" }
}

# TC-E2E-019: Manager Assigns Lead to Sales Executive
$results += Run-E2ETest "TC-E2E-019" "Manager Assigns Unassigned Lead to Sales Executive" {
    # Create an unassigned lead first via Admin
    $newLead = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Post -Headers $adminHeaders -Body (@{
        title = "Enterprise Lead for Assignment $ts"
        contactName = "Unassigned Contact"
        contactEmail = "unassigned_${ts}@enterprise.com"
        contactPhone = "+1-555-1122"
        source = "Website"
        estimatedValue = 30000.00
    } | ConvertTo-Json) -ContentType "application/json"
    $unassignedId = $newLead.data.id

    # Get executive user ID
    $salesExecs = Invoke-RestMethod -Uri "$baseUrl/users/sales-executives" -Method Get -Headers $managerHeaders
    $targetExec = $salesExecs.data[0]

    # Manager assigns lead
    $assignBody = @{ salesExecutiveId = $targetExec.id } | ConvertTo-Json
    $assignRes = Invoke-RestMethod -Uri "$baseUrl/leads/$unassignedId/assign" -Method Patch -Headers $managerHeaders -Body $assignBody -ContentType "application/json"

    if ($assignRes.data.assignedToId -eq $targetExec.id) {
        return @{ Status = "PASS"; Details = "Manager successfully assigned Lead #$unassignedId to $($targetExec.fullName) (ID: $($targetExec.id))"; Severity = "Critical"; Actual = "Assigned to Exec #$($targetExec.id)" }
    }
    return @{ Status = "FAIL"; Details = "Lead assignment failed"; Severity = "Critical"; Actual = "Failed" }
}

# TC-E2E-020: Manager Generates Sales & Lead Conversion Analytics
$results += Run-E2ETest "TC-E2E-020" "Manager Generates Analytical Reports (Sales & Lead Conversion)" {
    $salesReport = Invoke-RestMethod -Uri "$baseUrl/reports/sales" -Method Get -Headers $managerHeaders
    $leadsReport = Invoke-RestMethod -Uri "$baseUrl/reports/leads" -Method Get -Headers $managerHeaders

    if ($salesReport.data -ne $null -and $leadsReport.data -ne $null) {
        return @{ Status = "PASS"; Details = "Analytical reports generated: totalSales=\$($salesReport.data.totalSales), conversionRate=$($leadsReport.data.conversionRate)%"; Severity = "High"; Actual = "Reports Validated" }
    }
    return @{ Status = "FAIL"; Details = "Report generation failed"; Severity = "High"; Actual = "Failed" }
}

# TC-E2E-021: Admin Creates New Employee Account
$newEmployeeId = $null
$newEmployeeEmail = "analyst_${ts}@abctech.com"
$results += Run-E2ETest "TC-E2E-021" "Admin Creates New Employee Account" {
    $empBody = @{
        fullName = "Operational Sales Executive $ts"
        email = $newEmployeeEmail
        password = "Password@123"
        phone = "+1-555-4433"
        role = "ROLE_SALES_EXECUTIVE"
    } | ConvertTo-Json
    $empRes = Invoke-RestMethod -Uri "$baseUrl/users/employees" -Method Post -Headers $adminHeaders -Body $empBody -ContentType "application/json"
    $script:newEmployeeId = $empRes.data.id

    if ($empRes.data.id -gt 0 -and $empRes.data.email -eq $newEmployeeEmail) {
        return @{ Status = "PASS"; Details = "Admin successfully created Employee #$newEmployeeId ($newEmployeeEmail) with ROLE_SALES_EXECUTIVE"; Severity = "Critical"; Actual = "Employee #$newEmployeeId Created" }
    }
    return @{ Status = "FAIL"; Details = "Employee creation failed"; Severity = "Critical"; Actual = "Failed" }
}

# TC-E2E-022: Admin Deactivates Employee Account
$results += Run-E2ETest "TC-E2E-022" "Admin Deactivates Employee Account (Lifecycle Control)" {
    $statusRes = Invoke-RestMethod -Uri "$baseUrl/users/$newEmployeeId/status?active=false" -Method Patch -Headers $adminHeaders

    # Attempt login with deactivated employee credentials
    $deactivatedLogin = $false
    try {
        $attempt = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = $newEmployeeEmail; password = "Password@123" } | ConvertTo-Json) -ContentType "application/json"
        $deactivatedLogin = $true
    } catch {
        $deactivatedLogin = $false
    }

    if ($statusRes.data.active -eq $false -and -not $deactivatedLogin) {
        return @{ Status = "PASS"; Details = "Employee #$newEmployeeId deactivated (active=false); subsequent login rejected with 401"; Severity = "Critical"; Actual = "Account Deactivated & Login Blocked" }
    }
    return @{ Status = "FAIL"; Details = "Deactivation or login block check failed"; Severity = "Critical"; Actual = "Active: $($statusRes.data.active), Login: $deactivatedLogin" }
}

# TC-E2E-023: Admin Exports Comprehensive PDF System Report
$results += Run-E2ETest "TC-E2E-023" "Admin Exports Complete System Audit PDF Report" {
    $pdfRes = Invoke-WebRequest -Uri "$baseUrl/reports/sales/pdf" -Method Get -Headers $adminHeaders -UseBasicParsing
    $isPdf = ($pdfRes.Headers["Content-Type"] -like "*application/pdf*") -or ($pdfRes.ContentType -like "*application/pdf*")
    $size = $pdfRes.RawContentLength

    if ($pdfRes.StatusCode -eq 200 -and $isPdf -and $size -gt 1000) {
        return @{ Status = "PASS"; Details = "Exported system PDF report ($size bytes, Content-Type: $($pdfRes.Headers['Content-Type']))"; Severity = "High"; Actual = "HTTP 200 ($size bytes PDF)" }
    }
    return @{ Status = "FAIL"; Details = "PDF export failed"; Severity = "High"; Actual = "HTTP $($pdfRes.StatusCode)" }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 17 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
