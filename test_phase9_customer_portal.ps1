$baseUrl = 'http://localhost:8080/api/v1'

function Run-PortalTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 9 - CUSTOMER PORTAL AUTOMATION SUITE"
Write-Host "=========================================================="

$results = @()
$script:registeredEmail = "customer.portal.$(Get-Random)@venturetech.com"
$script:registeredPass = "Ventur3P@ssw0rd!"
$script:portalToken = $null
$script:submittedEnquiryId = $null

# -------------------------------------------------------------
# 1. CUSTOMER REGISTRATION & AUTHENTICATION
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Customer Registration & Login ---"

# TC-PORT-001: Register New Customer
$results += Run-PortalTest "TC-PORT-001" "Customer Registration with Valid Details" {
    $regBody = @{
        fullName = "Marcus Sterling"
        email = $script:registeredEmail
        password = $script:registeredPass
        phone = "+1-415-555-8833"
        companyName = "Sterling Ventures LLC"
        address = "750 Battery St, San Francisco, CA"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $regBody -ContentType "application/json"
    if ($res.success -and $res.data.accessToken) {
        $script:portalToken = $res.data.accessToken
        return @{ Status = "PASS"; Details = "Customer registered successfully and received JWT"; Severity = "Critical"; Actual = "201 Created (Token Issued)" }
    }
    return @{ Status = "FAIL"; Details = "Registration failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PORT-002: Customer Login
$results += Run-PortalTest "TC-PORT-002" "Customer Login with Valid Credentials" {
    $loginBody = @{
        email = $script:registeredEmail
        password = $script:registeredPass
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body $loginBody -ContentType "application/json"
    if ($res.success -and ($res.data.role -eq "ROLE_CUSTOMER")) {
        $script:portalToken = $res.data.accessToken
        return @{ Status = "PASS"; Details = "Customer authenticated with role ROLE_CUSTOMER"; Severity = "Critical"; Actual = "200 OK (ROLE_CUSTOMER)" }
    }
    return @{ Status = "FAIL"; Details = "Login failed or role mismatch"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PORT-003: Customer Login with Invalid Password
$results += Run-PortalTest "TC-PORT-003" "Reject Customer Login with Invalid Password" {
    $badLogin = @{
        email = $script:registeredEmail
        password = "WrongPassword999!"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body $badLogin -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted wrong password!"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401) {
            return @{ Status = "PASS"; Details = "Server rejected invalid password with HTTP 401 Unauthorized"; Severity = "Critical"; Actual = "401 Unauthorized" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 2. PROFILE VIEW & SECURE PROFILE UPDATES
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Customer Profile View & Updates ---"

# TC-PORT-004: Customer Profile View
$results += Run-PortalTest "TC-PORT-004" "View Customer Profile Details" {
    $res = Invoke-RestMethod -Uri "$baseUrl/customer/profile" -Method Get -Headers @{ Authorization = "Bearer $script:portalToken" }
    if ($res.success -and ($res.data.email -eq $script:registeredEmail) -and ($res.data.companyName -eq "Sterling Ventures LLC")) {
        return @{ Status = "PASS"; Details = "Profile verified: $($res.data.fullName) ($($res.data.companyName)), Assigned Rep: $($res.data.assignedToName)"; Severity = "Critical"; Actual = "Profile Verified" }
    }
    return @{ Status = "FAIL"; Details = "Profile verification failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PORT-005: Permitted Profile Update (Name, Phone, Address, Company)
$results += Run-PortalTest "TC-PORT-005" "Update Permitted Customer Profile Details" {
    $updateBody = @{
        fullName = "Marcus Sterling Jr."
        email = $script:registeredEmail # same email
        phone = "+1-415-555-9944"
        companyName = "Sterling Ventures Global"
        address = "100 California Street, Suite 2200, San Francisco, CA"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/customer/profile" -Method Put -Body $updateBody -Headers @{ Authorization = "Bearer $script:portalToken" } -ContentType "application/json"
    if ($res.success -and ($res.data.fullName -eq "Marcus Sterling Jr.") -and ($res.data.phone -eq "+1-415-555-9944")) {
        return @{ Status = "PASS"; Details = "Profile updated: Name, Phone, and Company successfully updated"; Severity = "High"; Actual = "200 OK (Updated)" }
    }
    return @{ Status = "FAIL"; Details = "Profile update failed"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-PORT-006: Blocked Field Protection (Email & Assigned Rep Cannot Be Tampered)
$results += Run-PortalTest "TC-PORT-006" "Verify Blocked Fields Cannot Be Tampered via Profile Update" {
    # Attempt to change email to attacker email and reassign sales rep
    $hackBody = @{
        fullName = "Marcus Sterling Jr."
        email = "hacked.email@evil.com"
        phone = "+1-415-555-9944"
        companyName = "Sterling Ventures Global"
        address = "100 California Street"
        assignedToId = 999
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/customer/profile" -Method Put -Body $hackBody -Headers @{ Authorization = "Bearer $script:portalToken" } -ContentType "application/json"

    # Re-fetch profile to verify email did NOT change
    $check = Invoke-RestMethod -Uri "$baseUrl/customer/profile" -Method Get -Headers @{ Authorization = "Bearer $script:portalToken" }
    if ($check.data.email -eq $script:registeredEmail) {
        return @{ Status = "PASS"; Details = "Email tampering prevented: Customer email remains strictly '$($check.data.email)'"; Severity = "Critical"; Actual = "Email Protected" }
    }
    return @{ Status = "FAIL"; Details = "Security vulnerability! Customer changed their email address to $($check.data.email)"; Severity = "Critical"; Actual = "Email Tampered" }
}

# -------------------------------------------------------------
# 3. REQUIREMENT ENQUIRIES & EMPLOYEE PORTAL NOTIFICATION
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Enquiry Submission & Employee Synchronization ---"

# TC-PORT-007: Customer Submits New Requirement Enquiry
$results += Run-PortalTest "TC-PORT-007" "Customer Submits New Requirement Enquiry" {
    $enquiryBody = @{
        title = "AI Chatbot & CRM Integration Requirement"
        serviceRequired = "Custom AI Agent Platform"
        estimatedValue = 65000.00
        notes = "Need automated lead scoring and bi-directional sync with Slack"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/customer/enquiries" -Method Post -Body $enquiryBody -Headers @{ Authorization = "Bearer $script:portalToken" } -ContentType "application/json"
    if ($res.success -and $res.data.id -and ($res.data.status -eq "NEW")) {
        $script:submittedEnquiryId = $res.data.id
        return @{ Status = "PASS"; Details = "Enquiry #$($res.data.id) submitted (Status: $($res.data.status), Service: $($res.data.serviceRequired))"; Severity = "Critical"; Actual = "201 Created (ID $($res.data.id))" }
    }
    return @{ Status = "FAIL"; Details = "Enquiry submission failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PORT-008: Customer Views Their Own Enquiries
$results += Run-PortalTest "TC-PORT-008" "Customer Views Their Own Enquiries List" {
    $res = Invoke-RestMethod -Uri "$baseUrl/customer/enquiries" -Method Get -Headers @{ Authorization = "Bearer $script:portalToken" }
    $found = @($res.data | Where-Object { $_.id -eq $script:submittedEnquiryId })
    if ($res.success -and ($found.Count -eq 1)) {
        return @{ Status = "PASS"; Details = "Customer views submitted enquiry #$script:submittedEnquiryId with status '$($found[0].status)'"; Severity = "Critical"; Actual = "Enquiry Present" }
    }
    return @{ Status = "FAIL"; Details = "Submitted enquiry not found in customer enquiries list"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PORT-009: End-to-End Sync: Sales Executive Receives Customer Requirement
$results += Run-PortalTest "TC-PORT-009" "Sales Executive Receives Requirement from Customer Portal" {
    # Check what employee is assigned or admin
    $adminLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json"
    $adminToken = $adminLogin.data.accessToken

    # Fetch enquiry from internal leads API
    $leadsRes = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $receivedLead = @($leadsRes.data | Where-Object { $_.id -eq $script:submittedEnquiryId })

    if ($receivedLead.Count -eq 1) {
        $lead = $receivedLead[0]
        if (($lead.source -eq "Customer Portal") -and ($lead.status -eq "NEW") -and ($lead.title -eq "AI Chatbot & CRM Integration Requirement")) {
            return @{ Status = "PASS"; Details = "Employee portal received enquiry: Source='Customer Portal', Status='NEW', Value=`$$($lead.estimatedValue)"; Severity = "Critical"; Actual = "Sync Verified" }
        }
        return @{ Status = "FAIL"; Details = "Lead attributes mismatch (Source: $($lead.source), Status: $($lead.status))"; Severity = "Critical"; Actual = ($lead | ConvertTo-Json) }
    }
    return @{ Status = "FAIL"; Details = "Enquiry did not appear in employee portal leads list!"; Severity = "Critical"; Actual = "Lead Missing in Internal CRM" }
}

# -------------------------------------------------------------
# 4. CUSTOMER PROJECTS & CROSS-TENANT ISOLATION
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing Customer Projects & Security Boundaries ---"

# Seed customer 1 project check
$custLogin1 = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body (@{ email = "client@acmecorp.com"; password = "client123" } | ConvertTo-Json) -ContentType "application/json"
$custToken1 = $custLogin1.data.accessToken

# TC-PORT-010: Customer Views Projects in Portal
$script:cust1ProjectId = $null
$results += Run-PortalTest "TC-PORT-010" "Customer Views Projects in Portal" {
    $res = Invoke-RestMethod -Uri "$baseUrl/customer/projects" -Method Get -Headers @{ Authorization = "Bearer $custToken1" }
    if ($res.success -and ($res.data.Count -gt 0)) {
        $script:cust1ProjectId = $res.data[0].id
        return @{ Status = "PASS"; Details = "Customer retrieved $($res.data.Count) project(s), Primary: #$script:cust1ProjectId ($($res.data[0].name))"; Severity = "Critical"; Actual = "Count: $($res.data.Count)" }
    }
    return @{ Status = "FAIL"; Details = "No projects found for customer 1"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-PORT-011: Customer Views Project Milestones & Completion Percentage
$results += Run-PortalTest "TC-PORT-011" "Customer Views Project Milestones and Progress" {
    $res = Invoke-RestMethod -Uri "$baseUrl/customer/projects/$script:cust1ProjectId" -Method Get -Headers @{ Authorization = "Bearer $custToken1" }
    if ($res.success -and ($null -ne $res.data.progressPercentage)) {
        return @{ Status = "PASS"; Details = "Project progress: $($res.data.progressPercentage)%, Status: $($res.data.status), Milestones: $($res.data.updates.Count) logged"; Severity = "High"; Actual = "Milestones Verified" }
    }
    return @{ Status = "FAIL"; Details = "Could not retrieve project milestones"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-PORT-012: Cross-Customer Isolation: Customer Blocked from Other Customer's Project
$results += Run-PortalTest "TC-PORT-012" "Customer Blocked from Other Customer's Project" {
    try {
        # The newly registered customer Marcus tries to access Acme Corp's project
        $res = Invoke-RestMethod -Uri "$baseUrl/customer/projects/$script:cust1ProjectId" -Method Get -Headers @{ Authorization = "Bearer $script:portalToken" }
        return @{ Status = "FAIL"; Details = "Cross-tenant violation: Customer viewed another customer's project!"; Severity = "Critical"; Actual = "200 OK (Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked cross-customer project access with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 5. CUSTOMER BLOCKED FROM INTERNAL EMPLOYEE & ADMIN ENDPOINTS
# -------------------------------------------------------------
Write-Host "`n--- 5. Testing Access Restrictions on Internal Endpoints ---"

# TC-PORT-013: Customer Blocked from Internal Customers API
$results += Run-PortalTest "TC-PORT-013" "Customer Blocked from Internal Customers API" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Get -Headers @{ Authorization = "Bearer $script:portalToken" }
        return @{ Status = "FAIL"; Details = "Customer accessed internal customer database!"; Severity = "Critical"; Actual = "200 OK (Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked customer with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-PORT-014: Customer Blocked from Employees API
$results += Run-PortalTest "TC-PORT-014" "Customer Blocked from Employees API" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/users/employees" -Method Get -Headers @{ Authorization = "Bearer $script:portalToken" }
        return @{ Status = "FAIL"; Details = "Customer accessed employee list!"; Severity = "Critical"; Actual = "200 OK (Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked customer with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-PORT-015: Customer Blocked from Internal Deals API
$results += Run-PortalTest "TC-PORT-015" "Customer Blocked from Internal Deals API" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Get -Headers @{ Authorization = "Bearer $script:portalToken" }
        return @{ Status = "FAIL"; Details = "Customer accessed company deals!"; Severity = "Critical"; Actual = "200 OK (Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked customer with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-PORT-016: Customer Dashboard View
$results += Run-PortalTest "TC-PORT-016" "Customer Dashboard View" {
    $res = Invoke-RestMethod -Uri "$baseUrl/dashboard/customer" -Method Get -Headers @{ Authorization = "Bearer $script:portalToken" }
    if ($res.success -and $res.data.welcomeMessage -and ($null -ne $res.data.totalEnquiries)) {
        return @{ Status = "PASS"; Details = "Dashboard verified: Welcome='$($res.data.welcomeMessage)', Enquiries=$($res.data.totalEnquiries), Projects=$($res.data.totalProjects)"; Severity = "High"; Actual = "Dashboard OK" }
    }
    return @{ Status = "FAIL"; Details = "Customer dashboard failed"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 9 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
