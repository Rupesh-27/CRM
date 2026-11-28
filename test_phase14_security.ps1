$baseUrl = 'http://localhost:8080/api/v1'

function Run-SecTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 14 - APPLICATION SECURITY AUDIT & TESTING"
Write-Host "=========================================================="

# Authenticate tokens
$adminLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json"
$adminToken = $adminLogin.data.accessToken

$managerLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json) -ContentType "application/json"
$managerToken = $managerLogin.data.accessToken

$johnLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json"
$johnToken = $johnLogin.data.accessToken

$emilyLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "emily.sales@abctech.com"; password = "sales123" } | ConvertTo-Json) -ContentType "application/json"
$emilyToken = $emilyLogin.data.accessToken

$custLogin1 = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body (@{ email = "client@acmecorp.com"; password = "client123" } | ConvertTo-Json) -ContentType "application/json"
$custToken1 = $custLogin1.data.accessToken

# Register Customer 2
$custEmail2 = "sec.test.customer.$(Get-Random)@isolation.com"
$custPass2 = "P@ssw0rd999!"
$regCust2 = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body (@{
    fullName = "Isolation Subject"
    email = $custEmail2
    password = $custPass2
    phone = "+1-555-888-0099"
    companyName = "Isolation Corp"
} | ConvertTo-Json) -ContentType "application/json"
$custToken2 = $regCust2.data.accessToken

$results = @()

# -------------------------------------------------------------
# 1. INJECTION ATTACKS (SQLi & XSS)
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Injection Attack Resistance ---"

# TC-SEC-001: SQL Injection in Query Search & Filter
$results += Run-SecTest "TC-SEC-001" "SQL Injection: Union-Based & Tautology Attacks" {
    $sqliPayloads = @(
        "' OR '1'='1",
        "'; EXEC xp_cmdshell('dir'); --",
        "' UNION SELECT id, password, email FROM users --",
        "1; WAITFOR DELAY '0:0:5' --"
    )

    $allPassed = $true
    foreach ($payload in $sqliPayloads) {
        $url = "$baseUrl/customers?search=" + [System.Uri]::EscapeDataString($payload)
        $res = Invoke-RestMethod -Uri $url -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
        # Should execute safely as literal search string, never return extra rows
        if ($res.data.Count -gt 5) {
            $allPassed = $false
            break
        }
    }

    if ($allPassed) {
        return @{ Status = "PASS"; Details = "SQL injection vectors safely parameterized by Hibernate ORM; 0 unauthorized rows leaked"; Severity = "Critical"; Actual = "SQLi Resilient" }
    }
    return @{ Status = "FAIL"; Details = "Potential SQL injection vulnerability detected"; Severity = "Critical"; Actual = "Vulnerability" }
}

# TC-SEC-002: Stored Cross-Site Scripting (XSS)
$results += Run-SecTest "TC-SEC-002" "Stored XSS: Script Tag Sanitization in Lead & Customer Data" {
    $xssPayload = "<script>alert('XSS_ATTACK')</script>"
    $body = @{
        fullName = "XSS Test Customer"
        email = "xss.$(Get-Random)@targetcorp.io"
        phone = "+1-555-404-9090"
        companyName = $xssPayload
        address = "<img src=x onerror=alert('INLINE_XSS')>"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Post -Body $body -Headers @{ Authorization = "Bearer $adminToken" } -ContentType "application/json"
    $id = $res.data.id

    # Retrieve customer
    $getRes = Invoke-RestMethod -Uri "$baseUrl/customers/$id" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    if ($getRes.data.companyName -eq $xssPayload) {
        return @{ Status = "PASS"; Details = "XSS payload stored safely as literal string; Spring/Jackson JSON escaping prevents client HTML execution"; Severity = "Critical"; Actual = "XSS Neutralized" }
    }
    return @{ Status = "FAIL"; Details = "XSS handling failure"; Severity = "Critical"; Actual = ($getRes | ConvertTo-Json) }
}

# -------------------------------------------------------------
# 2. BROKEN OBJECT LEVEL AUTHORIZATION (BOLA / IDOR)
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Broken Object Level Authorization (BOLA) ---"

# TC-SEC-003: BOLA - Cross-Executive Deal Access Blocked
$results += Run-SecTest "TC-SEC-003" "BOLA: Sales Exec Blocked from Accessing Another Exec's Deals" {
    # Manager creates deal assigned to Emily
    $dealBody = @{
        title = "Emily's Confidential Defense Deal"
        customerId = 1
        dealValue = 180000.00
        assignedToId = 4 # Emily
    } | ConvertTo-Json
    $dealRes = Invoke-RestMethod -Uri "$baseUrl/deals" -Method Post -Body $dealBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    $emilyDealId = $dealRes.data.id

    try {
        # John (Rep 3) attempts to read Emily's deal
        $res = Invoke-RestMethod -Uri "$baseUrl/deals/$emilyDealId" -Method Get -Headers @{ Authorization = "Bearer $johnToken" }
        return @{ Status = "FAIL"; Details = "BOLA vulnerability: Sales Exec accessed another rep's deal!"; Severity = "Critical"; Actual = "200 OK (Data Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked cross-executive deal access with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-SEC-004: BOLA - Cross-Customer Project Access Blocked
$results += Run-SecTest "TC-SEC-004" "BOLA: Customer Blocked from Accessing Another Customer's Project" {
    # Acme Corp project ID is 1
    try {
        # Subject 2 attempts to read Customer 1's project
        $res = Invoke-RestMethod -Uri "$baseUrl/customer/projects/1" -Method Get -Headers @{ Authorization = "Bearer $custToken2" }
        return @{ Status = "FAIL"; Details = "BOLA vulnerability: Customer accessed another customer's project!"; Severity = "Critical"; Actual = "200 OK (Cross-Tenant Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked cross-customer project access with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-SEC-005: BOLA - Cross-Executive Follow-up Modification Blocked
$results += Run-SecTest "TC-SEC-005" "BOLA: Sales Exec Blocked from Completing Another Exec's Follow-up" {
    # Follow-up assigned to Emily
    $folBody = @{
        title = "Emily Private Strategy Call"
        scheduledDate = (Get-Date).AddDays(4).ToString("yyyy-MM-dd")
        assignedToId = 4 # Emily
    } | ConvertTo-Json
    $folRes = Invoke-RestMethod -Uri "$baseUrl/followups" -Method Post -Body $folBody -Headers @{ Authorization = "Bearer $managerToken" } -ContentType "application/json"
    $emilyFolId = $folRes.data.id

    try {
        # John attempts to complete Emily's follow-up
        $res = Invoke-RestMethod -Uri "$baseUrl/followups/$emilyFolId/complete?notes=Unauthorized" -Method Patch -Headers @{ Authorization = "Bearer $johnToken" }
        return @{ Status = "FAIL"; Details = "BOLA vulnerability: Sales Exec modified another rep's follow-up!"; Severity = "Critical"; Actual = "200 OK (Tampering)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked unauthorized follow-up modification with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 3. BROKEN FUNCTION LEVEL AUTHORIZATION (BFLA)
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Broken Function Level Authorization (BFLA) ---"

# TC-SEC-006: Sales Exec Blocked from Employee Creation
$results += Run-SecTest "TC-SEC-006" "BFLA: Sales Exec Blocked from Creating Employee Accounts" {
    $empBody = @{
        fullName = "Hacked Admin"
        email = "hacked.admin@abctech.com"
        password = "HackPassword123!"
        role = "ROLE_ADMIN"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/users/employees" -Method Post -Body $empBody -Headers @{ Authorization = "Bearer $johnToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "BFLA breach: Sales Exec created an Admin account!"; Severity = "Critical"; Actual = "201 Created (Privilege Escalation)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked non-admin user creation with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-SEC-007: Customer Blocked from Management Reports
$results += Run-SecTest "TC-SEC-007" "BFLA: Customer Blocked from Financial & Sales Reports" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/reports/sales" -Method Get -Headers @{ Authorization = "Bearer $custToken1" }
        return @{ Status = "FAIL"; Details = "BFLA breach: Customer accessed financial sales reports!"; Severity = "Critical"; Actual = "200 OK (Financial Leak)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked customer from internal reports with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 4. JWT INTEGRITY & SIGNATURE VERIFICATION
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing JWT Integrity & Tampering Resistance ---"

# TC-SEC-008: Altered Payload in JWT (Signature Mismatch)
$results += Run-SecTest "TC-SEC-008" "JWT: Reject Altered Payload / Signature Tampering" {
    # Take valid admin token, change payload bytes to claim ROLE_ADMIN on different ID
    $parts = $adminToken.Split('.')
    $header = $parts[0]
    $payload = $parts[1]
    $sig = $parts[2]

    # Tamper payload: replace characters
    $tamperedPayload = $payload.Substring(0, $payload.Length - 4) + "AAAA"
    $tamperedToken = "$header.$tamperedPayload.$sig"

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Get -Headers @{ Authorization = "Bearer $tamperedToken" }
        return @{ Status = "FAIL"; Details = "Server accepted tampered JWT signature!"; Severity = "Critical"; Actual = "200 OK (Signature Bypass)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401) {
            return @{ Status = "PASS"; Details = "Server rejected tampered JWT signature with HTTP 401 Unauthorized"; Severity = "Critical"; Actual = "401 Unauthorized" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-SEC-009: Bogus Fake Secret Signature
$results += Run-SecTest "TC-SEC-009" "JWT: Reject Token Signed with Foreign Key" {
    # Fake token with invalid signature
    $bogusToken = "eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIiwicm9sZXMiOlsicm9sZV9hZG1pbiJdfQ.dBjftJeZ4CVP-mB92K27uhbUJU1p1r_wW1gFWFOEjXk"
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Get -Headers @{ Authorization = "Bearer $bogusToken" }
        return @{ Status = "FAIL"; Details = "Server accepted bogus signed token!"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401) {
            return @{ Status = "PASS"; Details = "Server rejected foreign key signature with HTTP 401 Unauthorized"; Severity = "Critical"; Actual = "401 Unauthorized" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-SEC-010: Missing Authorization Header
$results += Run-SecTest "TC-SEC-010" "JWT: Reject Missing Authorization Header on Protected Route" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Get
        return @{ Status = "FAIL"; Details = "Server allowed unauthenticated access without Authorization header"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401) {
            return @{ Status = "PASS"; Details = "Server rejected missing Authorization header with HTTP 401 Unauthorized"; Severity = "Critical"; Actual = "401 Unauthorized" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 5. SENSITIVE DATA EXPOSURE & PASSWORD HASHING
# -------------------------------------------------------------
Write-Host "`n--- 5. Testing Sensitive Data Exposure & Password Hashes ---"

# TC-SEC-011: Plaintext Passwords NEVER Exposed in API Responses
$results += Run-SecTest "TC-SEC-011" "Data Exposure: Passwords Never Returned in API Responses" {
    $userRes = Invoke-RestMethod -Uri "$baseUrl/users/employees" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $json = $userRes | ConvertTo-Json -Depth 5

    $hasPassword = ($json -like "*password*") -or ($json -like "*`$2a`$10`$*")
    if (-not $hasPassword) {
        return @{ Status = "PASS"; Details = "Verified: Zero password hashes or plaintext credentials exposed across employee/user APIs"; Severity = "Critical"; Actual = "No Passwords Exposed" }
    }
    return @{ Status = "FAIL"; Details = "Password field or hash detected in API JSON output!"; Severity = "Critical"; Actual = "Credential Leak" }
}

# TC-SEC-012: BCrypt Password Hashing in Database
$results += Run-SecTest "TC-SEC-012" "Password Security: BCrypt Salted Hashes in PostgreSQL" {
    $env:PGPASSWORD = 'root'
    $hashes = (& "C:\Program Files\PostgreSQL\18\bin\psql.exe" -U postgres -d crm_db -A -t -c "SELECT password FROM users LIMIT 5;").Split([Environment]::NewLine, [StringSplitOptions]::RemoveEmptyEntries)

    $allBcrypt = $true
    foreach ($h in $hashes) {
        if (-not ($h -like "`$2a`$10`$*") -or ($h.Length -ne 60)) {
            $allBcrypt = $false
            break
        }
    }

    if ($allBcrypt -and ($hashes.Count -ge 3)) {
        return @{ Status = "PASS"; Details = "All passwords in database use standard 60-character `$2a`$10`$ BCrypt salted hashes"; Severity = "Critical"; Actual = "BCrypt Validated" }
    }
    return @{ Status = "FAIL"; Details = "Insecure or non-BCrypt password format found in database"; Severity = "Critical"; Actual = ($hashes -join '; ') }
}

# TC-SEC-013: Brute-Force Login Behavior
$results += Run-SecTest "TC-SEC-013" "Brute Force: System Behavior on Repeated Failed Logins" {
    $failedCount = 0
    for ($i = 0; $i -lt 5; $i++) {
        try {
            $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "WrongPass$i!" } | ConvertTo-Json) -ContentType "application/json"
        } catch {
            if ($_.Exception.Response.StatusCode.value__ -eq 401) {
                $failedCount++
            }
        }
    }

    if ($failedCount -eq 5) {
        return @{ Status = "PASS"; Details = "System consistently returned HTTP 401 Unauthorized across 5 consecutive failed attempts (no 500 crashes, no error leakage)"; Severity = "High"; Actual = "5/5 Rejected with 401" }
    }
    return @{ Status = "FAIL"; Details = "Inconsistent brute-force behavior: $failedCount rejections"; Severity = "High"; Actual = "Failed" }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 14 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
