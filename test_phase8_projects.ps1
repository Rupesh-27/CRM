$baseUrl = 'http://localhost:8080/api/v1'

function Run-ProjTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 8 - PROJECT MANAGEMENT AUTOMATION SUITE"
Write-Host "=========================================================="

# Authenticate tokens
$adminLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json"
$adminToken = $adminLogin.data.accessToken

$managerLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json) -ContentType "application/json"
$managerToken = $managerLogin.data.accessToken

$salesLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json"
$salesToken = $salesLogin.data.accessToken

# Customer 1 (Alice Smith / Acme Corp)
$custLogin1 = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body (@{ email = "client@acmecorp.com"; password = "client123" } | ConvertTo-Json) -ContentType "application/json"
$custToken1 = $custLogin1.data.accessToken

# Customer 2 (Register / Login second customer for cross-customer isolation test)
$custEmail2 = "project.test.customer@techflow.io"
$custPassword2 = "SecurePass123!"
try {
    $custReg = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body (@{
        fullName = "Daniel Cross"
        email = $custEmail2
        password = $custPassword2
        phone = "+1-555-909-1234"
        companyName = "Cross Techflow Ltd"
    } | ConvertTo-Json) -ContentType "application/json"
} catch {}

$custLogin2 = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body (@{ email = $custEmail2; password = $custPassword2 } | ConvertTo-Json) -ContentType "application/json"
$custToken2 = $custLogin2.data.accessToken

$results = @()
$script:testProjectId = $null
$script:otherCustProjectId = $null

# -------------------------------------------------------------
# 1. PROJECT CREATION & RBAC AUTHORIZATION
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Project Creation & RBAC ---"

# TC-PROJ-001: Manager Creates Project for Customer 1
$results += Run-ProjTest "TC-PROJ-001" "Create Project for Customer as Manager" {
    $body = @{
        name = "CRM Cloud Infrastructure Migration"
        description = "Full microservices and database migration to Kubernetes"
        customerId = 1
        status = "NOT_STARTED"
        progressPercentage = 0
        startDate = (Get-Date).ToString("yyyy-MM-dd")
        expectedCompletionDate = (Get-Date).AddMonths(3).ToString("yyyy-MM-dd")
        assignedTeam = "DevOps Alpha Squad"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/projects" -Method Post -Body $body -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id) {
        $script:testProjectId = $res.data.id
        return @{ Status = "PASS"; Details = "Project #$($res.data.id) created successfully (Status: $($res.data.status), Team: $($res.data.assignedTeam))"; Severity = "Critical"; Actual = "201 Created (ID $($res.data.id))" }
    }
    return @{ Status = "FAIL"; Details = "Failed to create project"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PROJ-002: Sales Executive Blocked from Creating Projects
$results += Run-ProjTest "TC-PROJ-002" "Sales Executive Blocked from Creating Projects" {
    $body = @{
        name = "Unauthorized Sales Exec Project"
        customerId = 1
        status = "NOT_STARTED"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/projects" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Sales Executive was permitted to create project!"; Severity = "Critical"; Actual = "201 Created (Privilege Escalation)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked unauthorized creation with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-PROJ-003: Reject Blank Project Name
$results += Run-ProjTest "TC-PROJ-003" "Reject Blank Project Name" {
    $body = @{
        name = ""
        customerId = 1
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/projects" -Method Post -Body $body -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted blank project name"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected blank name with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-PROJ-004: Reject Invalid Customer ID
$results += Run-ProjTest "TC-PROJ-004" "Reject Invalid Customer ID" {
    $body = @{
        name = "Orphan Project"
        customerId = 99999
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/projects" -Method Post -Body $body -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted non-existent customer ID"; Severity = "Critical"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 404) {
            return @{ Status = "PASS"; Details = "Server rejected invalid customer ID with HTTP 404 Not Found"; Severity = "Critical"; Actual = "404 Not Found" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 2. FULL PROJECT UPDATE & RBAC RESTRICTIONS
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Project Updates & Role Boundaries ---"

# TC-PROJ-005: Update Project Details as Manager
$results += Run-ProjTest "TC-PROJ-005" "Update Project Details as Manager" {
    $updateBody = @{
        name = "CRM Cloud Infrastructure Migration (Phase 1)"
        description = "Updated scope: AWS to GCP Hybrid Migration"
        customerId = 1
        status = "NOT_STARTED"
        progressPercentage = 0
        startDate = (Get-Date).ToString("yyyy-MM-dd")
        expectedCompletionDate = (Get-Date).AddMonths(4).ToString("yyyy-MM-dd")
        assignedTeam = "DevOps Senior Strike Team"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId" -Method Put -Body $updateBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.name -eq "CRM Cloud Infrastructure Migration (Phase 1)")) {
        return @{ Status = "PASS"; Details = "Project details updated successfully by Manager"; Severity = "High"; Actual = "200 OK" }
    }
    return @{ Status = "FAIL"; Details = "Manager update failed"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-PROJ-006: Sales Executive Blocked from Modifying Full Project Setup
$results += Run-ProjTest "TC-PROJ-006" "Sales Executive Blocked from Updating Full Project" {
    $hackBody = @{
        name = "Sales Exec Renamed Project"
        customerId = 1
        status = "COMPLETED"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId" -Method Put -Body $hackBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Sales Executive updated full project!"; Severity = "Critical"; Actual = "200 OK (Privilege Escalation)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked unauthorized update with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 3. MILESTONE PROGRESS UPDATES & BOUNDARIES
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Milestone Updates & Progress Boundaries ---"

# TC-PROJ-007: Add Milestone Progress Update (25%)
$results += Run-ProjTest "TC-PROJ-007" "Add Milestone Progress Update (25%)" {
    $progBody = @{
        progressPercentage = 25
        title = "Architecture & VPC Setup Completed"
        description = "Terraform scripts executed, private VPC, subnets, and peering established"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId/progress" -Method Patch -Body $progBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.progressPercentage -eq 25)) {
        return @{ Status = "PASS"; Details = "Milestone update logged; Progress updated to 25%"; Severity = "Critical"; Actual = "Progress: 25%" }
    }
    return @{ Status = "FAIL"; Details = "Progress update failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PROJ-008: Automatic Status Transition: NOT_STARTED -> IN_PROGRESS on progress > 0
$results += Run-ProjTest "TC-PROJ-008" "Automatic Status Transition (IN_PROGRESS)" {
    $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
    if ($res.success -and ($res.data.status -eq "IN_PROGRESS")) {
        return @{ Status = "PASS"; Details = "Project status automatically transitioned to IN_PROGRESS"; Severity = "High"; Actual = "Status: IN_PROGRESS" }
    }
    return @{ Status = "FAIL"; Details = "Status did not transition to IN_PROGRESS (Actual: $($res.data.status))"; Severity = "High"; Actual = "Status: $($res.data.status)" }
}

# TC-PROJ-009: Reject Progress Percentage < 0%
$results += Run-ProjTest "TC-PROJ-009" "Reject Progress Percentage < 0%" {
    $progBody = @{
        progressPercentage = -15
        title = "Negative Progress"
        description = "Invalid test progress"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId/progress" -Method Patch -Body $progBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted negative progress (-15%)"; Severity = "High"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected negative progress with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-PROJ-010: Reject Progress Percentage > 100%
$results += Run-ProjTest "TC-PROJ-010" "Reject Progress Percentage > 100%" {
    $progBody = @{
        progressPercentage = 135
        title = "Overflow Progress"
        description = "Invalid test progress exceeding 100"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId/progress" -Method Patch -Body $progBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted progress > 100% (135%)"; Severity = "High"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected progress > 100% with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-PROJ-011: Reject Missing Milestone Title or Description
$results += Run-ProjTest "TC-PROJ-011" "Reject Blank Milestone Title/Description" {
    $progBody = @{
        progressPercentage = 50
        title = ""
        description = ""
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId/progress" -Method Patch -Body $progBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted blank milestone details"; Severity = "Medium"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected blank milestone details with HTTP 400 Bad Request"; Severity = "Medium"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Medium"; Actual = "HTTP $status" }
    }
}

# TC-PROJ-012: Add Milestone Update (75%)
$results += Run-ProjTest "TC-PROJ-012" "Add Mid-Flight Milestone (75%)" {
    $progBody = @{
        progressPercentage = 75
        title = "Database Migration & Data Validation Passed"
        description = "PostgreSQL replicas synchronized with zero data loss"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId/progress" -Method Patch -Body $progBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.progressPercentage -eq 75)) {
        return @{ Status = "PASS"; Details = "Progress updated to 75% with milestone log"; Severity = "High"; Actual = "Progress: 75%" }
    }
    return @{ Status = "FAIL"; Details = "Failed to update progress to 75%"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-PROJ-013: Milestone Completion (100%) Triggers Automatic COMPLETED Status
$results += Run-ProjTest "TC-PROJ-013" "Milestone at 100% Triggers Automatic COMPLETED" {
    $progBody = @{
        progressPercentage = 100
        title = "Production Cutover & Signoff"
        description = "DNS switched, load balancer verified, client approved cutover"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId/progress" -Method Patch -Body $progBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.progressPercentage -eq 100) -and ($res.data.status -eq "COMPLETED")) {
        return @{ Status = "PASS"; Details = "Progress 100% automatically marked project status as COMPLETED"; Severity = "Critical"; Actual = "Progress: 100%, Status: COMPLETED" }
    }
    return @{ Status = "FAIL"; Details = "Status did not change to COMPLETED (Actual: $($res.data.status))"; Severity = "Critical"; Actual = "Status: $($res.data.status)" }
}

# TC-PROJ-014: Status Enum Validation: UNDER_REVIEW & ON_HOLD
$results += Run-ProjTest "TC-PROJ-014" "Update Project Status to UNDER_REVIEW and ON_HOLD" {
    $bodyReview = @{
        name = "CRM Cloud Infrastructure Migration (Phase 1)"
        customerId = 1
        status = "UNDER_REVIEW"
        progressPercentage = 100
    } | ConvertTo-Json
    $resReview = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId" -Method Put -Body $bodyReview -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"

    $bodyHold = @{
        name = "CRM Cloud Infrastructure Migration (Phase 1)"
        customerId = 1
        status = "ON_HOLD"
        progressPercentage = 100
    } | ConvertTo-Json
    $resHold = Invoke-RestMethod -Uri "$baseUrl/projects/$script:testProjectId" -Method Put -Body $bodyHold -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"

    if (($resReview.data.status -eq "UNDER_REVIEW") -and ($resHold.data.status -eq "ON_HOLD")) {
        return @{ Status = "PASS"; Details = "Project verified in UNDER_REVIEW and ON_HOLD lifecycle states"; Severity = "High"; Actual = "Status Transitions Validated" }
    }
    return @{ Status = "FAIL"; Details = "Failed status enum transitions"; Severity = "High"; Actual = "Review: $($resReview.data.status), Hold: $($resHold.data.status)" }
}

# -------------------------------------------------------------
# 4. CUSTOMER PORTAL COLLABORATION & ISOLATION
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing Customer Portal Collaboration & Isolation ---"

# TC-PROJ-015: Customer Views Their Own Projects via Customer Portal
$results += Run-ProjTest "TC-PROJ-015" "Customer Views Own Projects in Customer Portal" {
    $res = Invoke-RestMethod -Uri "$baseUrl/customer/projects" -Method Get -Headers @{ Authorization = "Bearer $custToken1" }
    $found = @($res.data | Where-Object { $_.id -eq $script:testProjectId })
    if ($res.success -and ($found.Count -eq 1)) {
        return @{ Status = "PASS"; Details = "Customer 1 retrieved own project #$script:testProjectId with all milestone updates"; Severity = "Critical"; Actual = "Project Accessible in Portal" }
    }
    return @{ Status = "FAIL"; Details = "Customer could not view own project"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PROJ-016: Customer Views Own Project Milestone Updates
$results += Run-ProjTest "TC-PROJ-016" "Customer Views Specific Project Milestones" {
    $res = Invoke-RestMethod -Uri "$baseUrl/customer/projects/$script:testProjectId" -Method Get -Headers @{ Authorization = "Bearer $custToken1" }
    if ($res.success -and ($res.data.updates.Count -ge 3)) {
        return @{ Status = "PASS"; Details = "Customer retrieved $($res.data.updates.Count) milestone updates with descriptions"; Severity = "High"; Actual = "$($res.data.updates.Count) updates visible" }
    }
    return @{ Status = "FAIL"; Details = "Milestone updates missing for customer"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-PROJ-017: Customer 2 is BLOCKED from Viewing Customer 1's Project (Cross-Customer Isolation)
$results += Run-ProjTest "TC-PROJ-017" "Customer 2 Blocked from Customer 1's Project" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customer/projects/$script:testProjectId" -Method Get -Headers @{ Authorization = "Bearer $custToken2" }
        return @{ Status = "FAIL"; Details = "Customer 2 was able to view Customer 1's private project!"; Severity = "Critical"; Actual = "200 OK (Cross-Tenant Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked cross-customer access with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-PROJ-018: Audit Trail Verification for Projects
$results += Run-ProjTest "TC-PROJ-018" "Verify Activity Log Records Project Operations" {
    [Environment]::SetEnvironmentVariable('PGPASSWORD', 'root')
    $activities = (& 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -U postgres -d crm_db -A -t -c "SELECT action FROM activities WHERE action LIKE 'PROJECT%' ORDER BY id DESC LIMIT 5;").Split([Environment]::NewLine, [StringSplitOptions]::RemoveEmptyEntries)

    $hasCreated = $activities -contains "PROJECT_CREATED"
    $hasProgress = $activities -contains "PROJECT_PROGRESS_UPDATED"

    if ($hasCreated -and $hasProgress) {
        return @{ Status = "PASS"; Details = "Audit trail verified: Logged actions ($( $activities -join ', ' ))"; Severity = "High"; Actual = "Audit Verified" }
    }
    return @{ Status = "FAIL"; Details = "Project activities missing from database audit table"; Severity = "High"; Actual = ($activities -join ', ') }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 8 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
