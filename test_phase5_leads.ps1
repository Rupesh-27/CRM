$baseUrl = 'http://localhost:8080/api/v1'

function Run-LeadTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 5 - LEAD MANAGEMENT AUTOMATION TEST SUITE"
Write-Host "=========================================================="

# Authenticate tokens
$adminToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken
$managerToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken
$salesToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken

$results = @()
$createdLeadId = $null

# -------------------------------------------------------------
# 1. LEAD CREATION TESTS
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Lead Creation & Validation ---"

# TC-LEAD-001: Valid Lead Creation
$results += Run-LeadTest "TC-LEAD-001" "Create Valid Lead (Manager)" {
    $body = @{
        title = "Enterprise Cloud Migration & Kubernetes Platform"
        contactName = "David Henderson"
        contactEmail = ("david.h." + (Get-Random -Minimum 1000 -Maximum 9999) + "@cloudvanguard.io").ToLower()
        contactPhone = "+1-650-555-1212"
        source = "Website Consultation Request"
        serviceRequired = "Cloud Architecture & DevOps"
        estimatedValue = 65000.00
        notes = "Client wants multi-region AWS setup with automated CI/CD"
        assignedToId = 3 # John Doe
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Post -Body $body -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id -and ($res.data.status -eq "NEW")) {
        $script:createdLeadId = $res.data.id
        return @{ Status = "PASS"; Details = "Lead #$($res.data.id) created with status '$($res.data.status)', Rep: $($res.data.assignedToName)"; Severity = "Critical"; Actual = "201 Created (ID $($res.data.id))" }
    }
    return @{ Status = "FAIL"; Details = "Lead creation failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-LEAD-002: Reject Lead with Blank Title
$results += Run-LeadTest "TC-LEAD-002" "Reject Lead with Blank Title" {
    $badBody = @{
        title = ""
        contactName = "Anonymous"
        estimatedValue = 10000.00
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Post -Body $badBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted blank lead title"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected blank title with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# TC-LEAD-003: Sales Executive Auto-Assignment on Lead Creation
$results += Run-LeadTest "TC-LEAD-003" "Sales Executive Auto-Assignment to Self" {
    $body = @{
        title = "Mobile POS App for Retailer"
        contactName = "Marcus Vance"
        contactEmail = "marcus@retailpos.com"
        estimatedValue = 25000.00
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Post -Body $body -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.assignedToId -eq 3)) {
        return @{ Status = "PASS"; Details = "Lead automatically assigned to creating sales executive (John Doe, ID 3)"; Severity = "High"; Actual = "Assigned to Self (ID 3)" }
    }
    return @{ Status = "FAIL"; Details = "Not assigned to self: Rep ID is $($res.data.assignedToId)"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# 2. LEAD ASSIGNMENT & REASSIGNMENT TESTS
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Lead Assignment & Reassignment ---"

# TC-LEAD-004: Manager Reassigns Lead to Another Executive
$results += Run-LeadTest "TC-LEAD-004" "Manager Reassigns Lead" {
    $assignBody = @{ salesExecutiveId = 4 } | ConvertTo-Json # Reassign to Emily Watson

    $res = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/assign" -Method Patch -Body $assignBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.assignedToId -eq 4)) {
        return @{ Status = "PASS"; Details = "Lead reassigned to Emily Watson (ID 4)"; Severity = "Critical"; Actual = "Assigned to ID 4" }
    }
    return @{ Status = "FAIL"; Details = "Reassignment failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-LEAD-005: Sales Executive Blocked from Reassigning Lead
$results += Run-LeadTest "TC-LEAD-005" "Sales Exec Blocked from Assigning Lead" {
    $assignBody = @{ salesExecutiveId = 3 } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/assign" -Method Patch -Body $assignBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Sales executive was allowed to reassign lead!"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked unauthorized assignment with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 3. LEAD LIFECYCLE & STATUS PROGRESSION TESTS
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Lead Lifecycle & Status Transitions ---"

# Reassign back to John Doe (ID 3) for status testing
$reassignBack = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/assign" -Method Patch -Body (@{ salesExecutiveId = 3 } | ConvertTo-Json) -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"

# TC-LEAD-006: Update Status to CONTACTED
$results += Run-LeadTest "TC-LEAD-006" "Transition Status: NEW -> CONTACTED" {
    $statusBody = @{ status = "CONTACTED"; notes = "Initial discovery call held with David Henderson" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/status" -Method Patch -Body $statusBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.status -eq "CONTACTED")) {
        return @{ Status = "PASS"; Details = "Status updated to CONTACTED with call notes appended"; Severity = "Critical"; Actual = "Status CONTACTED" }
    }
    return @{ Status = "FAIL"; Details = "Status update failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-LEAD-007: Transition Status: CONTACTED -> INTERESTED
$results += Run-LeadTest "TC-LEAD-007" "Transition Status: CONTACTED -> INTERESTED" {
    $statusBody = @{ status = "INTERESTED"; notes = "Client requested formal RFP and architectural proposal" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/status" -Method Patch -Body $statusBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.status -eq "INTERESTED")) {
        return @{ Status = "PASS"; Details = "Status updated to INTERESTED"; Severity = "Critical"; Actual = "Status INTERESTED" }
    }
    return @{ Status = "FAIL"; Details = "Status update failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-LEAD-008: Transition Status to LOST
$results += Run-LeadTest "TC-LEAD-008" "Mark Lead as LOST" {
    # Create temporary lead to test LOST status
    $lostBody = @{
        title = "Competitor Win Test Lead"
        contactName = "Lost Client"
        estimatedValue = 15000.00
        assignedToId = 3
    } | ConvertTo-Json
    $lostLead = (Invoke-RestMethod -Uri "$baseUrl/leads" -Method Post -Body $lostBody -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json").data

    $updateLost = @{ status = "LOST"; notes = "Client chose in-house development" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/leads/$($lostLead.id)/status" -Method Patch -Body $updateLost -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.status -eq "LOST")) {
        return @{ Status = "PASS"; Details = "Lead #$($lostLead.id) successfully marked LOST"; Severity = "Critical"; Actual = "Status LOST" }
    }
    return @{ Status = "FAIL"; Details = "Could not mark lead as LOST"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# 4. LEAD SEARCH & FILTERING TESTS
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing Lead Search & Filtering ---"

# TC-LEAD-009: Admin Views All Leads
$results += Run-LeadTest "TC-LEAD-009" "Admin Views All Leads" {
    $res = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    if ($res.success -and ($res.data.Count -gt 0)) {
        return @{ Status = "PASS"; Details = "Admin retrieved all $($res.data.Count) company leads"; Severity = "Critical"; Actual = "Count: $($res.data.Count)" }
    }
    return @{ Status = "FAIL"; Details = "Admin lead retrieval failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-LEAD-010: Sales Executive Lead Isolation (Filtered View)
$results += Run-LeadTest "TC-LEAD-010" "Sales Executive Filtered Lead View" {
    $res = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
    $unauthorized = @($res.data | Where-Object { $_.assignedToId -ne 3 })
    if ($res.success -and ($unauthorized.Count -eq 0)) {
        return @{ Status = "PASS"; Details = "Sales Exec received only $($res.data.Count) assigned leads (0 unauthorized)"; Severity = "Critical"; Actual = "Filtered $($res.data.Count) leads" }
    }
    return @{ Status = "FAIL"; Details = "Sales Exec received $($unauthorized.Count) unauthorized leads belonging to others!"; Severity = "Critical"; Actual = "Data Leak" }
}

# TC-LEAD-011: Search Leads by Title
$results += Run-LeadTest "TC-LEAD-011" "Search Leads by Title" {
    $res = Invoke-RestMethod -Uri "$baseUrl/leads?search=Enterprise+Cloud" -Method Get -Headers @{ Authorization = "Bearer $managerToken" }
    $matching = @($res.data | Where-Object { $_.title -like "*Enterprise Cloud*" })
    if ($res.success -and ($matching.Count -ge 1)) {
        return @{ Status = "PASS"; Details = "Search for 'Enterprise Cloud' returned $($matching.Count) match (Title: '$($matching[0].title)')"; Severity = "High"; Actual = "Found $($matching[0].title)" }
    }
    return @{ Status = "FAIL"; Details = "Title search failed"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-LEAD-012: Filter Leads by Status (INTERESTED)
$results += Run-LeadTest "TC-LEAD-012" "Filter Leads by Status (INTERESTED)" {
    $res = Invoke-RestMethod -Uri "$baseUrl/leads?status=INTERESTED" -Method Get -Headers @{ Authorization = "Bearer $managerToken" }
    $nonInterested = @($res.data | Where-Object { $_.status -ne "INTERESTED" })
    if ($res.success -and ($nonInterested.Count -eq 0) -and ($res.data.Count -ge 1)) {
        return @{ Status = "PASS"; Details = "Retrieved $($res.data.Count) INTERESTED leads with 0 incorrect statuses"; Severity = "High"; Actual = "All INTERESTED" }
    }
    return @{ Status = "FAIL"; Details = "Status filter returned incorrect records"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-LEAD-013: Sales Executive Blocked from Accessing Other Rep's Lead by ID
$results += Run-LeadTest "TC-LEAD-013" "Sales Exec Blocked from Viewing Other Rep's Lead" {
    # Lead 2 is assigned to Emily Watson (ID 4)
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/leads/2" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
        return @{ Status = "FAIL"; Details = "Sales Exec viewed another rep's lead!"; Severity = "Critical"; Actual = "200 OK (Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked access with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 5. LEAD CONVERSION & DUPLICATE CONVERSION PROTECTION
# -------------------------------------------------------------
Write-Host "`n--- 5. Testing Lead Conversion to Won Deal ---"

# TC-LEAD-014: Convert Lead to Deal
$convertedDealId = $null
$results += Run-LeadTest "TC-LEAD-014" "Convert Lead into Won Deal" {
    $res = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/convert" -Method Post -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id -and ($res.data.status -eq "WON")) {
        $script:convertedDealId = $res.data.id
        # Verify lead status changed to CONVERTED
        $checkLead = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
        if ($checkLead.data.status -eq "CONVERTED") {
            return @{ Status = "PASS"; Details = "Lead converted to Deal #$($res.data.id) (Status: WON, Value: `$$($res.data.dealValue)); Lead status updated to CONVERTED"; Severity = "Critical"; Actual = "Deal WON, Lead CONVERTED" }
        }
    }
    return @{ Status = "FAIL"; Details = "Conversion failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-LEAD-015: Duplicate Lead Conversion Protection
$results += Run-LeadTest "TC-LEAD-015" "Duplicate Lead Conversion Protection" {
    # Attempt to convert the same lead a second time
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/leads/$createdLeadId/convert" -Method Post -Headers @{ Authorization = "Bearer $salesToken" } -ContentType "application/json"
        # If it returned 200, check if a second deal was created
        if ($res.data.id -ne $script:convertedDealId) {
            return @{ Status = "FAIL"; Details = "Server created DUPLICATE deal #$($res.data.id) for already-converted lead!"; Severity = "Critical"; Actual = "Duplicate Deal Created" }
        }
        return @{ Status = "PASS"; Details = "Server returned existing deal without creating duplicates"; Severity = "Critical"; Actual = "Idempotent response" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected duplicate conversion with HTTP 400 Bad Request"; Severity = "Critical"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-LEAD-016: Activity History Logging
$results += Run-LeadTest "TC-LEAD-016" "Lead Activity History Audit Trail" {
    [Environment]::SetEnvironmentVariable('PGPASSWORD', 'root')
    $activities = (& 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -U postgres -d crm_db -A -t -c "SELECT action FROM activities WHERE lead_id = $createdLeadId ORDER BY id ASC;").Split([Environment]::NewLine, [StringSplitOptions]::RemoveEmptyEntries)
    
    $hasCreate = $activities -contains "LEAD_CREATED"
    $hasAssign = $activities -contains "LEAD_ASSIGNED"
    $hasStatus = $activities -contains "LEAD_STATUS_UPDATED"
    $hasConvert = $activities -contains "LEAD_CONVERTED"

    if ($hasCreate -and $hasStatus -and $hasConvert) {
        return @{ Status = "PASS"; Details = "Audit trail verified: $($activities.Count) logged actions ($( $activities -join ' -> ' ))"; Severity = "High"; Actual = "Complete History Preserved" }
    }
    return @{ Status = "FAIL"; Details = "Audit activities missing! Found: $( $activities -join ', ' )"; Severity = "High"; Actual = "Incomplete audit" }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 5 AUTOMATION COMPLETED"
Write-Host "Total: $($results.Count) | Passed: $(($results | Where-Object { $_.Status -eq 'PASS' }).Count) | Failed: $(($results | Where-Object { $_.Status -eq 'FAIL' }).Count)"
Write-Host "=========================================================="
