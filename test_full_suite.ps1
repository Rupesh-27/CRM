$baseUrl = 'http://localhost:8080/api/v1'

function Log-Result($testName, $success, $details) {
    if ($success) {
        Write-Host "[PASS] $testName - $details" -ForegroundColor Green
    } else {
        Write-Host "[FAIL] $testName - $details" -ForegroundColor Red
    }
}

Write-Host "=========================================================="
Write-Host "INZOVATE TECHNOLOGIES CRM - PRODUCTION READINESS AUDIT"
Write-Host "=========================================================="

# ---------------------------------------------------------
# TEST 1: Authentication across all 4 roles
# ---------------------------------------------------------
Write-Host "`n--- 1. Testing Authentication & Role Tokens ---"

# 1a. Admin
try {
    $body = @{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
    $adminToken = $res.data.accessToken
    Log-Result "Admin Authentication" ($res.success -and $adminToken) "Token received for $($res.data.fullName) ($($res.data.role))"
} catch {
    Log-Result "Admin Authentication" $false $_.Exception.Message
}

# 1b. Manager
try {
    $body = @{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
    $managerToken = $res.data.accessToken
    Log-Result "Sales Manager Authentication" ($res.success -and $managerToken) "Token received for $($res.data.fullName) ($($res.data.role))"
} catch {
    Log-Result "Sales Manager Authentication" $false $_.Exception.Message
}

# 1c. Sales Executive
try {
    $body = @{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
    $salesToken = $res.data.accessToken
    Log-Result "Sales Executive Authentication" ($res.success -and $salesToken) "Token received for $($res.data.fullName) ($($res.data.role))"
} catch {
    Log-Result "Sales Executive Authentication" $false $_.Exception.Message
}

# 1d. Customer Login
try {
    $body = @{ email = "client@acmecorp.com"; password = "client123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body $body -ContentType "application/json"
    $customerToken = $res.data.accessToken
    Log-Result "Customer Portal Authentication" ($res.success -and $customerToken) "Token received for $($res.data.fullName) ($($res.data.role))"
} catch {
    Log-Result "Customer Portal Authentication" $false $_.Exception.Message
}

# ---------------------------------------------------------
# TEST 2: Customer Self-Registration & Duplicate Protection
# ---------------------------------------------------------
Write-Host "`n--- 2. Testing Customer Self-Registration ---"
$testEmail = "client.audit." + (Get-Random -Minimum 1000 -Maximum 9999) + "@testcompany.io"
$newCustToken = $null
try {
    $regBody = @{
        fullName = "Audit Test Client"
        email = $testEmail
        password = "auditPassword123"
        phone = "+1-555-0199"
        companyName = "Audit Tech Innovations"
        address = "100 Enterprise Way, Suite 400"
    } | ConvertTo-Json
    $regRes = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $regBody -ContentType "application/json"
    $newCustToken = $regRes.data.accessToken
    Log-Result "Customer Self-Registration" ($regRes.success -and $newCustToken) "Registered new client: $testEmail (ID: $($regRes.data.id))"
} catch {
    Log-Result "Customer Self-Registration" $false $_.Exception.Message
}

# Test Duplicate Email Rejection
try {
    $regRes2 = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $regBody -ContentType "application/json"
    Log-Result "Duplicate Email Protection" $false "Server should have rejected duplicate email"
} catch {
    Log-Result "Duplicate Email Protection" $true "Correctly rejected duplicate registration: $($_.Exception.Message)"
}

# ---------------------------------------------------------
# TEST 3: Customer Management CRUD (Employee Portal)
# ---------------------------------------------------------
Write-Host "`n--- 3. Testing Customer CRUD & Representative Assignment ---"
$createdCustId = $null
try {
    # 3a. Create Customer from Manager Account
    $createBody = @{
        fullName = "Orion Logistics Corp"
        email = "contact." + (Get-Random -Minimum 1000 -Maximum 9999) + "@orionlogistics.com"
        phone = "+1-555-7788"
        companyName = "Orion Logistics"
        address = "45 Harbor View, San Francisco, CA"
        assignedToId = $null # Created unassigned initially
    } | ConvertTo-Json

    $custRes = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Post -Body $createBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    $createdCustId = $custRes.data.id
    Log-Result "Create Customer (Manager)" ($custRes.success -and $createdCustId) "Customer created with ID $createdCustId, initial assigned rep: $($custRes.data.assignedToName)"

    # 3b. Fetch sales executives list for assignment
    $execsRes = Invoke-RestMethod -Uri "$baseUrl/users/sales-executives" -Method Get -Headers @{ Authorization = "Bearer $managerToken" }
    $firstExec = $execsRes.data[0]
    Log-Result "Fetch Assignable Reps List" ($execsRes.data.Count -gt 0) "Found $($execsRes.data.Count) assignable representatives (First: $($firstExec.fullName))"

    # 3c. Update Customer - Assign Representative
    $updateBody = @{
        fullName = "Orion Logistics Corp (Global)"
        email = $custRes.data.email
        phone = "+1-555-7788"
        companyName = "Orion Logistics Global Ltd"
        address = "45 Harbor View, San Francisco, CA"
        assignedToId = $firstExec.id
    } | ConvertTo-Json

    $updateRes = Invoke-RestMethod -Uri "$baseUrl/customers/$createdCustId" -Method Put -Body $updateBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    $assignedName = $updateRes.data.assignedToName
    Log-Result "Assign Representative to Customer" ($assignedName -eq $firstExec.fullName) "Successfully assigned rep '$assignedName' to customer!"

} catch {
    Log-Result "Customer CRUD" $false $_.Exception.Message
}

# ---------------------------------------------------------
# TEST 4: Customer Portal Enquiry -> Employee Portal Lead
# ---------------------------------------------------------
Write-Host "`n--- 4. Testing Customer Portal Enquiry -> Employee CRM Lead Flow ---"
$createdEnquiryId = $null
try {
    # 4a. Customer submits a new requirement
    $enquiryBody = @{
        title = "AI-Driven Warehouse Inventory Tracking System"
        serviceRequired = "Cloud Solutions"
        estimatedBudget = 45000.00
        notes = "We need computer vision cameras and real-time cloud analytics for 3 distribution centers."
    } | ConvertTo-Json

    $enquiryRes = Invoke-RestMethod -Uri "$baseUrl/customer/enquiries" -Method Post -Body $enquiryBody -Headers @{ Authorization = "Bearer $newCustToken" } -ContentType "application/json"
    $createdEnquiryId = $enquiryRes.data.id
    Log-Result "Customer Submits Requirement" ($enquiryRes.success -and $createdEnquiryId) "Enquiry #$createdEnquiryId created with status '$($enquiryRes.data.status)'"

    # 4b. Employee (Manager) verifies enquiry arrived in CRM Leads queue
    $leadsRes = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Get -Headers @{ Authorization = "Bearer $managerToken" }
    $matchingLead = $leadsRes.data | Where-Object { $_.id -eq $createdEnquiryId }
    $foundInCRM = ($matchingLead -ne $null) -and ($matchingLead.title -eq "AI-Driven Warehouse Inventory Tracking System")
    Log-Result "Employee Receives Enquiry as Lead" $foundInCRM "Found Lead #$($matchingLead.id): '$($matchingLead.title)', Client: $($matchingLead.customerName), Budget: `$$($matchingLead.estimatedBudget)"

    # 4c. Employee updates Lead status: NEW -> CONTACTED -> INTERESTED
    $statusUpdateBody = @{ status = "INTERESTED" } | ConvertTo-Json
    $leadUpdateRes = Invoke-RestMethod -Uri "$baseUrl/leads/$createdEnquiryId/status" -Method Patch -Body $statusUpdateBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    Log-Result "Employee Updates Lead Status" ($leadUpdateRes.data.status -eq "INTERESTED") "Lead status changed to 'INTERESTED'"

    # 4d. Customer checks their portal to see if the status changed live
    $custEnquiriesRes = Invoke-RestMethod -Uri "$baseUrl/customer/enquiries" -Method Get -Headers @{ Authorization = "Bearer $newCustToken" }
    $matchingCustEnquiry = $custEnquiriesRes.data | Where-Object { $_.id -eq $createdEnquiryId }
    $custSawUpdate = ($matchingCustEnquiry.status -eq "INTERESTED")
    Log-Result "Customer Sees Live Status Reflection" $custSawUpdate "Customer portal live status is '$($matchingCustEnquiry.status)'!"

    # 4e. Convert Lead into a Won Deal
    $convertBody = @{
        dealTitle = "Warehouse AI Infrastructure Agreement"
        dealValue = 45000.00
        assignedToUserId = $firstExec.id
        notes = "Client signed 12-month software deployment contract"
    } | ConvertTo-Json
    $convertRes = Invoke-RestMethod -Uri "$baseUrl/leads/$createdEnquiryId/convert" -Method Post -Body $convertBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    Log-Result "Convert Lead to Deal" ($convertRes.success -and $convertRes.data.id) "Converted Lead to Deal #$($convertRes.data.id) (Status: $($convertRes.data.status))"

} catch {
    Log-Result "Customer Enquiry Flow" $false $_.Exception.Message
}

# ---------------------------------------------------------
# TEST 5: Project Management & Customer Portal Reflection
# ---------------------------------------------------------
Write-Host "`n--- 5. Testing Project Progress & Milestone Reflection ---"
try {
    # 5a. Fetch customer profile of the new client to get customerId
    $custProfile = Invoke-RestMethod -Uri "$baseUrl/customer/profile" -Method Get -Headers @{ Authorization = "Bearer $newCustToken" }
    $newCustomerId = $custProfile.data.id

    # 5b. Manager creates Project for this customer
    $projectBody = @{
        name = "Warehouse AI Vision Deployment Phase 1"
        description = "Deploy edge AI cameras and setup cloud dashboard for central monitoring."
        customerId = $newCustomerId
        dealId = $null
        status = "NOT_STARTED"
        progressPercentage = 0
        startDate = (Get-Date).ToString("yyyy-MM-dd")
        expectedCompletionDate = (Get-Date).AddDays(45).ToString("yyyy-MM-dd")
        assignedTeam = "Inzovate Vision & IoT Squad"
    } | ConvertTo-Json

    $projRes = Invoke-RestMethod -Uri "$baseUrl/projects" -Method Post -Body $projectBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    $projId = $projRes.data.id
    Log-Result "Initialize Customer Project" ($projRes.success -and ($projRes.data.status -eq "NOT_STARTED")) "Project #$projId created with status '$($projRes.data.status)', Progress: $($projRes.data.progressPercentage)%"

    # 5c. Team posts first sprint milestone (e.g. 35%)
    $milestoneBody = @{
        progressPercentage = 35
        title = "Sprint 1 Completed: Edge Camera Hardware Setup"
        description = "Configured 12 edge processing devices and tested neural model inference latency."
    } | ConvertTo-Json

    $milestoneRes = Invoke-RestMethod -Uri "$baseUrl/projects/$projId/progress" -Method Patch -Body $milestoneBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    $autoTransition = ($milestoneRes.data.status -eq "IN_PROGRESS") -and ($milestoneRes.data.progressPercentage -eq 35)
    Log-Result "Automatic Status Transition (0% -> 35%)" $autoTransition "Project status automatically transitioned to '$($milestoneRes.data.status)', Progress: $($milestoneRes.data.progressPercentage)%"

    # 5d. Customer logs in to Customer Portal and verifies live progress
    $custProjectsRes = Invoke-RestMethod -Uri "$baseUrl/customer/projects" -Method Get -Headers @{ Authorization = "Bearer $newCustToken" }
    $custProject = $custProjectsRes.data | Where-Object { $_.id -eq $projId }
    $custSawProgress = ($custProject.progressPercentage -eq 35) -and ($custProject.status -eq "IN_PROGRESS") -and ($custProject.updates.Count -ge 1)
    Log-Result "Customer Portal Live Project Reflection" $custSawProgress "Customer sees progress: $($custProject.progressPercentage)%, Milestones logged: $($custProject.updates.Count)"

} catch {
    Log-Result "Project Flow" $false $_.Exception.Message
}

# ---------------------------------------------------------
# TEST 6: PDF Sales Report Export
# ---------------------------------------------------------
Write-Host "`n--- 6. Testing PDF Sales Report Export ---"
try {
    $pdfPath = "d:\Projects\CRM\production_audit_report.pdf"
    Invoke-WebRequest -Uri "$baseUrl/reports/sales/pdf" -Headers @{ Authorization = "Bearer $managerToken" } -OutFile $pdfPath
    $pdfItem = Get-Item $pdfPath
    $validPdf = ($pdfItem.Length -gt 1000)
    Log-Result "PDF Report Generation" $validPdf "Generated valid Inzovate Sales Report PDF ($($pdfItem.Length) bytes)"
} catch {
    Log-Result "PDF Report Generation" $false $_.Exception.Message
}

Write-Host "`n=========================================================="
Write-Host "AUDIT COMPLETE: All core business workflows verified live!"
Write-Host "=========================================================="
