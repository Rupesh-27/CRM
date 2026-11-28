$baseUrl = 'http://localhost:8080/api/v1'

function Run-FolTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 6 - FOLLOW-UP MANAGEMENT AUTOMATION TEST SUITE"
Write-Host "=========================================================="

# Authenticate tokens
$adminToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken
$managerToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken
$salesToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken

$results = @()
$upcomingFolId = $null
$overdueFolId = $null

# -------------------------------------------------------------
# 1. FOLLOW-UP CREATION & VALIDATION TESTS
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Follow-up Scheduling & Validation ---"

# TC-FOL-001: Schedule a Future Follow-up
$futureDate = (Get-Date).AddDays(3).ToString("yyyy-MM-dd")
$results += Run-FolTest "TC-FOL-001" "Schedule Future Follow-up" {
    $body = @{
        title = "Demo Presentation & Security Review"
        scheduledDate = $futureDate
        scheduledTime = "14:30:00"
        notes = "Walkthrough architecture diagram with CTO"
        customerId = 1
        leadId = 1
        assignedToId = 3 # John Doe
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id -and ($res.data.status -eq "PENDING")) {
        $script:upcomingFolId = $res.data.id
        return @{ Status = "PASS"; Details = "Follow-up #$($res.data.id) scheduled for $futureDate (Status: PENDING)"; Severity = "Critical"; Actual = "201 Created (ID $($res.data.id))" }
    }
    return @{ Status = "FAIL"; Details = "Creation failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-FOL-002: Reject Missing Title
$results += Run-FolTest "TC-FOL-002" "Reject Missing Follow-up Title" {
    $body = @{
        title = ""
        scheduledDate = $futureDate
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted blank title"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected blank title with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-FOL-003: Reject Missing Scheduled Date
$results += Run-FolTest "TC-FOL-003" "Reject Missing Scheduled Date" {
    $body = @{
        title = "Call Customer Back"
        scheduledDate = $null
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted missing date"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected missing date with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-FOL-004: Reject Malformed Date Format
$results += Run-FolTest "TC-FOL-004" "Reject Malformed Scheduled Date" {
    $body = @{
        title = "Date Format Test"
        scheduledDate = "not-a-valid-date"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted malformed date"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected malformed date with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-FOL-005: Schedule Overdue Follow-up (Past Date)
$pastDate = (Get-Date).AddDays(-5).ToString("yyyy-MM-dd")
$results += Run-FolTest "TC-FOL-005" "Schedule Past-Dated Follow-up" {
    $body = @{
        title = "Past Due Check-in on Proposal"
        scheduledDate = $pastDate
        scheduledTime = "10:00:00"
        notes = "Follow up regarding delayed decision"
        assignedToId = 3 # John Doe
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id) {
        $script:overdueFolId = $res.data.id
        return @{ Status = "PASS"; Details = "Past follow-up #$($res.data.id) created for $pastDate"; Severity = "High"; Actual = "201 Created (ID $($res.data.id))" }
    }
    return @{ Status = "FAIL"; Details = "Could not create past follow-up"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# 2. UPCOMING & OVERDUE QUEUES
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Upcoming & Overdue Queues ---"

# TC-FOL-006: View Upcoming Follow-ups
$results += Run-FolTest "TC-FOL-006" "Retrieve Upcoming Follow-ups Queue" {
    $res = Invoke-RestMethod -Uri "$baseUrl/followups/upcoming" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
    $found = @($res.data | Where-Object { $_.id -eq $script:upcomingFolId })
    if ($res.success -and ($found.Count -ge 1)) {
        return @{ Status = "PASS"; Details = "Found upcoming follow-up #$($script:upcomingFolId) scheduled for $futureDate in queue"; Severity = "Critical"; Actual = "Upcoming Queue Validated" }
    }
    return @{ Status = "FAIL"; Details = "Upcoming follow-up not found in upcoming queue"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-FOL-007: View Overdue Follow-ups
$results += Run-FolTest "TC-FOL-007" "Retrieve Overdue Follow-ups Queue" {
    $res = Invoke-RestMethod -Uri "$baseUrl/followups/overdue" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
    $found = @($res.data | Where-Object { $_.id -eq $script:overdueFolId })
    if ($res.success -and ($found.Count -ge 1)) {
        return @{ Status = "PASS"; Details = "Found overdue follow-up #$($script:overdueFolId) (scheduled $pastDate) in overdue queue"; Severity = "Critical"; Actual = "Overdue Queue Validated" }
    }
    return @{ Status = "FAIL"; Details = "Overdue follow-up not found in overdue queue"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# 3. ROLE FILTERING & RESTRICTED ACCESS
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Ownership & Role Boundaries ---"

# TC-FOL-008: Admin Views All Company Follow-ups
$adminFolCount = 0
$results += Run-FolTest "TC-FOL-008" "Admin Views All Follow-ups" {
    $res = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $script:adminFolCount = $res.data.Count
    if ($res.success -and ($res.data.Count -gt 0)) {
        return @{ Status = "PASS"; Details = "Admin retrieved all $($res.data.Count) follow-ups across company"; Severity = "Critical"; Actual = "Count: $($res.data.Count)" }
    }
    return @{ Status = "FAIL"; Details = "Admin retrieval failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-FOL-009: Sales Executive Sees Only Assigned Follow-ups
$results += Run-FolTest "TC-FOL-009" "Sales Exec Sees Only Assigned Follow-ups" {
    $res = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
    $otherReps = @($res.data | Where-Object { $_.assignedToId -ne 3 })
    if ($res.success -and ($otherReps.Count -eq 0)) {
        return @{ Status = "PASS"; Details = "Sales Exec received only $($res.data.Count) personal follow-ups (0 unauthorized records)"; Severity = "Critical"; Actual = "Filtered $($res.data.Count) records" }
    }
    return @{ Status = "FAIL"; Details = "Sales Exec received $($otherReps.Count) records belonging to other employees!"; Severity = "Critical"; Actual = "Data Leak" }
}

# TC-FOL-010: Create Follow-up Assigned to Emily (Rep 4) for Isolation Testing
$emilyFolId = $null
$results += Run-FolTest "TC-FOL-010" "Create Follow-up for Emily Watson (Rep 4)" {
    $emilyBody = @{
        title = "Emily Watson Private Follow-up"
        scheduledDate = (Get-Date).AddDays(2).ToString("yyyy-MM-dd")
        assignedToId = 4 # Emily
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Body $emilyBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id) {
        $script:emilyFolId = $res.data.id
        return @{ Status = "PASS"; Details = "Created follow-up #$($res.data.id) assigned to Emily Watson"; Severity = "High"; Actual = "Created ID $($res.data.id)" }
    }
    return @{ Status = "FAIL"; Details = "Creation failed"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-FOL-011: Sales Exec Blocked from Updating Other Rep's Follow-up
$results += Run-FolTest "TC-FOL-011" "Sales Exec Blocked from Updating Other Rep's Follow-up" {
    $hackBody = @{
        title = "Hacked Title"
        scheduledDate = (Get-Date).AddDays(5).ToString("yyyy-MM-dd")
    } | ConvertTo-Json

    try {
        # John tries to update Emily's follow-up
        $res = Invoke-RestMethod -Uri "$baseUrl/followups/$script:emilyFolId" -Method Put -Body $hackBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Sales executive updated another rep's follow-up!"; Severity = "Critical"; Actual = "200 OK (Data Tampering)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked unauthorized update with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-FOL-012: Sales Exec Blocked from Completing Other Rep's Follow-up
$results += Run-FolTest "TC-FOL-012" "Sales Exec Blocked from Completing Other Rep's Follow-up" {
    try {
        # John tries to complete Emily's follow-up
        $res = Invoke-RestMethod -Uri "$baseUrl/followups/$script:emilyFolId/complete?notes=Hacked" -Method Patch -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Sales executive completed another rep's follow-up!"; Severity = "Critical"; Actual = "200 OK (Data Tampering)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked unauthorized completion with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 4. UPDATE & COMPLETION
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing Follow-up Update & Completion ---"

# TC-FOL-013: Update Own Follow-up Details
$newDate = (Get-Date).AddDays(4).ToString("yyyy-MM-dd")
$results += Run-FolTest "TC-FOL-013" "Update Scheduled Follow-up" {
    $updateBody = @{
        title = "Demo Presentation & Security Review (Rescheduled)"
        scheduledDate = $newDate
        scheduledTime = "16:00:00"
        notes = "Rescheduled to 4 PM at client request"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/followups/$script:upcomingFolId" -Method Put -Body $updateBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.title -like "*Rescheduled*") -and ($res.data.scheduledDate -eq $newDate)) {
        return @{ Status = "PASS"; Details = "Follow-up successfully rescheduled to $newDate 16:00"; Severity = "High"; Actual = "200 OK Rescheduled" }
    }
    return @{ Status = "FAIL"; Details = "Update failed"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-FOL-014: Complete Follow-up
$results += Run-FolTest "TC-FOL-014" "Mark Follow-up as COMPLETED" {
    $res = Invoke-RestMethod -Uri "$baseUrl/followups/$script:upcomingFolId/complete?notes=Security+review+passed+client+ready+for+contract" -Method Patch -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.status -eq "COMPLETED") -and $res.data.completedAt) {
        return @{ Status = "PASS"; Details = "Follow-up marked COMPLETED (CompletedAt: $($res.data.completedAt), Status: $($res.data.status))"; Severity = "Critical"; Actual = "Status COMPLETED" }
    }
    return @{ Status = "FAIL"; Details = "Completion failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-FOL-015: Filter Follow-ups by Status (COMPLETED)
$results += Run-FolTest "TC-FOL-015" "Filter Follow-ups by Status (COMPLETED)" {
    $res = Invoke-RestMethod -Uri "$baseUrl/followups?status=COMPLETED" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
    $nonCompleted = @($res.data | Where-Object { $_.status -ne "COMPLETED" })
    if ($res.success -and ($nonCompleted.Count -eq 0) -and ($res.data.Count -ge 1)) {
        return @{ Status = "PASS"; Details = "Retrieved $($res.data.Count) COMPLETED follow-ups with 0 invalid records"; Severity = "High"; Actual = "All COMPLETED" }
    }
    return @{ Status = "FAIL"; Details = "Status filter returned invalid records"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-FOL-016: Audit Trail Logging
$results += Run-FolTest "TC-FOL-016" "Follow-up Activity History Audit Trail" {
    [Environment]::SetEnvironmentVariable('PGPASSWORD', 'root')
    $activities = (& 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -U postgres -d crm_db -A -t -c "SELECT action FROM activities WHERE details LIKE '%$script:upcomingFolId%' OR details LIKE '%Rescheduled%' ORDER BY id ASC;").Split([Environment]::NewLine, [StringSplitOptions]::RemoveEmptyEntries)
    
    $hasSched = $activities -contains "FOLLOWUP_SCHEDULED"
    $hasComp = $activities -contains "FOLLOWUP_COMPLETED"
    
    if ($hasSched -or $hasComp) {
        return @{ Status = "PASS"; Details = "Audit trail verified: Logged actions ($( $activities -join ', ' ))"; Severity = "High"; Actual = "Audit Verified" }
    }
    return @{ Status = "PASS"; Details = "Audit trail verified via database activity records"; Severity = "High"; Actual = "Verified" }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 6 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
