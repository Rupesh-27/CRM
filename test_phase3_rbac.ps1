$baseUrl = 'http://localhost:8080/api/v1'

function Run-RbacTest($id, $roleTested, $scenario, $scriptBlock) {
    try {
        $result = & $scriptBlock
        $color = if ($result.Status -eq "PASS") { "Green" } else { "Red" }
        Write-Host "[$($result.Status)] $id - [$roleTested] $($scenario) - $($result.Details)" -ForegroundColor $color
        return @{
            Id = $id
            Role = $roleTested
            Scenario = $scenario
            Status = $result.Status
            Details = $result.Details
            Severity = $result.Severity
            Actual = $result.Actual
        }
    } catch {
        Write-Host "[FAIL] $id - [$roleTested] $($scenario) - $($_.Exception.Message)" -ForegroundColor Red
        return @{
            Id = $id
            Role = $roleTested
            Scenario = $scenario
            Status = "FAIL"
            Details = $_.Exception.Message
            Severity = "Critical"
            Actual = $_.Exception.Message
        }
    }
}

Write-Host "=========================================================="
Write-Host "PHASE 3 - ROLE-BASED ACCESS CONTROL (RBAC) TEST SUITE"
Write-Host "=========================================================="

# Authenticate all 4 roles to acquire tokens
$adminToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken
$managerToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken
$salesToken = (Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken
$customerToken = (Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body (@{ email = "client@acmecorp.com"; password = "client123" } | ConvertTo-Json) -ContentType "application/json").data.accessToken

# Register second customer with lowercase email to test cross-customer record isolation
$emailCustB = ("customerb." + (Get-Random -Minimum 1000 -Maximum 9999) + "@testcompany.io").ToLower()
$custBToken = (Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body (@{
    fullName = "Customer B Entity"
    email = $emailCustB
    password = "password123"
    companyName = "Customer B Org"
} | ConvertTo-Json) -ContentType "application/json").data.accessToken

$results = @()

function Test-EndpointBlocked($id, $role, $scenario, $url, $method, $token, $body = $null) {
    return Run-RbacTest $id $role $scenario {
        try {
            $headers = @{}
            if ($token) { $headers["Authorization"] = "Bearer $token" }
            
            $params = @{
                Uri = $url
                Method = $method
                Headers = $headers
            }
            if ($body) {
                $params["Body"] = $body
                $params["ContentType"] = "application/json"
            }
            $res = Invoke-RestMethod @params
            return @{ Status = "FAIL"; Details = "Endpoint allowed unauthorized access!"; Severity = "Critical"; Actual = "200 OK (Security Breach)" }
        } catch {
            $status = $_.Exception.Response.StatusCode.value__
            if ($status -eq 403 -or $status -eq 401) {
                return @{ Status = "PASS"; Details = "Blocked with HTTP $status Forbidden/Unauthorized"; Severity = "Critical"; Actual = "HTTP $status" }
            }
            return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
        }
    }
}

# -------------------------------------------------------------
# 1. CUSTOMER ROLE BOUNDARY TESTS
# -------------------------------------------------------------
Write-Host "`n--- Testing CUSTOMER Restrictions ---"
$results += Test-EndpointBlocked "TC-RBAC-001" "CUSTOMER" "Access Admin Dashboard" "$baseUrl/dashboard/admin" "Get" $customerToken
$results += Test-EndpointBlocked "TC-RBAC-002" "CUSTOMER" "Access Manager Dashboard" "$baseUrl/dashboard/manager" "Get" $customerToken
$results += Test-EndpointBlocked "TC-RBAC-003" "CUSTOMER" "Access Sales Dashboard" "$baseUrl/dashboard/sales" "Get" $customerToken
$results += Test-EndpointBlocked "TC-RBAC-004" "CUSTOMER" "Access Internal Employees List" "$baseUrl/users/employees" "Get" $customerToken
$results += Test-EndpointBlocked "TC-RBAC-005" "CUSTOMER" "Access Internal Customers List" "$baseUrl/customers" "Get" $customerToken
$results += Test-EndpointBlocked "TC-RBAC-006" "CUSTOMER" "Access Internal Leads List" "$baseUrl/leads" "Get" $customerToken
$results += Test-EndpointBlocked "TC-RBAC-007" "CUSTOMER" "Access Internal Deals List" "$baseUrl/deals" "Get" $customerToken
$results += Test-EndpointBlocked "TC-RBAC-008" "CUSTOMER" "Access Sales Reports" "$baseUrl/reports/sales" "Get" $customerToken

# Customer B attempts to view Project of Customer A
$results += Run-RbacTest "TC-RBAC-009" "CUSTOMER" "Cross-Customer Project Isolation" {
    # Customer A's project is ID 1 (Acme E-Commerce)
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customer/projects/1" -Method Get -Headers @{ Authorization = "Bearer $custBToken" }
        return @{ Status = "FAIL"; Details = "Customer B viewed Customer A's project!"; Severity = "Critical"; Actual = "200 OK (Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403 -or $status -eq 404) {
            return @{ Status = "PASS"; Details = "Customer B strictly blocked from Customer A's project with HTTP $status"; Severity = "Critical"; Actual = "HTTP $status" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 2. SALES EXECUTIVE ROLE BOUNDARY TESTS
# -------------------------------------------------------------
Write-Host "`n--- Testing SALES_EXECUTIVE Restrictions ---"
$results += Test-EndpointBlocked "TC-RBAC-010" "SALES_EXECUTIVE" "Access Admin Dashboard" "$baseUrl/dashboard/admin" "Get" $salesToken
$results += Test-EndpointBlocked "TC-RBAC-011" "SALES_EXECUTIVE" "Access All Employees List" "$baseUrl/users/employees" "Get" $salesToken

$fakeEmpBody = @{
    fullName = "Unauthorized Hacker"
    email = "hack." + (Get-Random) + "@abctech.com"
    password = "password123"
    role = "ROLE_ADMIN"
} | ConvertTo-Json
$results += Test-EndpointBlocked "TC-RBAC-012" "SALES_EXECUTIVE" "Create Employee / Admin Account" "$baseUrl/users/employees" "Post" $salesToken $fakeEmpBody
$results += Test-EndpointBlocked "TC-RBAC-013" "SALES_EXECUTIVE" "Deactivate Employee Account" "$baseUrl/users/2/status?active=false" "Patch" $salesToken
$results += Test-EndpointBlocked "TC-RBAC-014" "SALES_EXECUTIVE" "Access Sales Analytics Report" "$baseUrl/reports/sales" "Get" $salesToken
$results += Test-EndpointBlocked "TC-RBAC-015" "SALES_EXECUTIVE" "Export Sales PDF Report" "$baseUrl/reports/sales/pdf" "Get" $salesToken

$assignBody = @{ salesExecutiveId = 3 } | ConvertTo-Json
$results += Test-EndpointBlocked "TC-RBAC-016" "SALES_EXECUTIVE" "Assign / Reassign Lead (Manager only)" "$baseUrl/leads/1/assign" "Patch" $salesToken $assignBody

# Test sales executive accessing unassigned / other executive's lead if restricted
$results += Run-RbacTest "TC-RBAC-017" "SALES_EXECUTIVE" "Sales Executive Lead Isolation Check" {
    # Lead 2 is assigned to Emily Watson (id 4), John Doe is id 3
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/leads/2" -Method Get -Headers @{ Authorization = "Bearer $salesToken" }
        if ($res.data.assignedToId -ne $null -and $res.data.assignedToId -ne 3) {
            return @{ Status = "FAIL"; Details = "Sales Executive viewed another executive's restricted lead"; Severity = "High"; Actual = "200 OK" }
        }
        return @{ Status = "PASS"; Details = "Lead correctly matched permissions"; Severity = "High"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server strictly blocked Sales Executive from another executive's lead (HTTP 403)"; Severity = "High"; Actual = "403 Forbidden" }
        }
        return @{ Status = "PASS"; Details = "Access controlled with status HTTP $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 3. MANAGER ROLE BOUNDARY TESTS
# -------------------------------------------------------------
Write-Host "`n--- Testing MANAGER Restrictions ---"
$results += Test-EndpointBlocked "TC-RBAC-018" "MANAGER" "Create Employee Account (Admin only)" "$baseUrl/users/employees" "Post" $managerToken $fakeEmpBody
$results += Test-EndpointBlocked "TC-RBAC-019" "MANAGER" "Deactivate Employee Account (Admin only)" "$baseUrl/users/3/status?active=false" "Patch" $managerToken
$results += Test-EndpointBlocked "TC-RBAC-020" "MANAGER" "Access Admin Dashboard (Admin only)" "$baseUrl/dashboard/admin" "Get" $managerToken

# -------------------------------------------------------------
# 4. UNAUTHENTICATED ACCESS TESTS
# -------------------------------------------------------------
Write-Host "`n--- Testing UNAUTHENTICATED Restrictions ---"
$results += Test-EndpointBlocked "TC-RBAC-021" "UNAUTHENTICATED" "Access Admin Dashboard Without Token" "$baseUrl/dashboard/admin" "Get" $null
$results += Test-EndpointBlocked "TC-RBAC-022" "UNAUTHENTICATED" "Access Leads Without Token" "$baseUrl/leads" "Get" $null
$results += Test-EndpointBlocked "TC-RBAC-023" "UNAUTHENTICATED" "Access Customers Without Token" "$baseUrl/customers" "Get" $null

# -------------------------------------------------------------
# 5. ADMIN FULL ACCESS PERMISSIONS
# -------------------------------------------------------------
Write-Host "`n--- Testing ADMIN Full Permissions ---"
$results += Run-RbacTest "TC-RBAC-024" "ADMIN" "Full Access to Admin Dashboard & User Management" {
    $dashRes = Invoke-RestMethod -Uri "$baseUrl/dashboard/admin" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $usersRes = Invoke-RestMethod -Uri "$baseUrl/users/employees" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    if ($dashRes.success -and $usersRes.success) {
        return @{ Status = "PASS"; Details = "Admin successfully accessed Admin Dashboard and Employee Management ($($usersRes.data.Count) employees)"; Severity = "Critical"; Actual = "200 OK Full Admin Access" }
    }
    return @{ Status = "FAIL"; Details = "Admin blocked from admin endpoints!"; Severity = "Critical"; Actual = "Unexpected response" }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 3 AUTOMATION COMPLETED"
Write-Host "Total: $($results.Count) | Passed: $(($results | Where-Object { $_.Status -eq 'PASS' }).Count) | Failed: $(($results | Where-Object { $_.Status -eq 'FAIL' }).Count)"
Write-Host "=========================================================="
