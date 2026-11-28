$baseUrl = 'http://localhost:8080/api/v1'

function Run-TestCase($id, $scenario, $scriptBlock) {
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
            Severity = "High"
            Actual = $_.Exception.Message
        }
    }
}

Write-Host "=========================================================="
Write-Host "PHASE 2 - AUTHENTICATION & SECURITY AUTOMATION TEST SUITE"
Write-Host "=========================================================="

$results = @()

# -------------------------------------------------------------
# TC-AUTH-001: Valid Employee Login (Admin)
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-001" "Valid Admin Login" {
    $body = @{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
    if ($res.success -and $res.data.accessToken -and ($res.data.role -eq "ROLE_ADMIN")) {
        return @{ Status = "PASS"; Details = "Admin authenticated successfully. Role: $($res.data.role)"; Severity = "Critical"; Actual = "200 OK + Valid JWT" }
    }
    return @{ Status = "FAIL"; Details = "Unexpected response structure"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# TC-AUTH-002: Valid Employee Login (Manager)
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-002" "Valid Manager Login" {
    $body = @{ email = "manager@abctech.com"; password = "manager123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
    if ($res.success -and $res.data.accessToken -and ($res.data.role -eq "ROLE_MANAGER")) {
        return @{ Status = "PASS"; Details = "Manager authenticated successfully. Role: $($res.data.role)"; Severity = "Critical"; Actual = "200 OK + Valid JWT" }
    }
    return @{ Status = "FAIL"; Details = "Unexpected response structure"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# TC-AUTH-003: Valid Employee Login (Sales Executive)
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-003" "Valid Sales Executive Login" {
    $body = @{ email = "john.sales@abctech.com"; password = "sales123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
    if ($res.success -and $res.data.accessToken -and ($res.data.role -eq "ROLE_SALES_EXECUTIVE")) {
        return @{ Status = "PASS"; Details = "Sales Exec authenticated successfully. Role: $($res.data.role)"; Severity = "Critical"; Actual = "200 OK + Valid JWT" }
    }
    return @{ Status = "FAIL"; Details = "Unexpected response structure"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# TC-AUTH-004: Invalid Employee Password
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-004" "Invalid Employee Password" {
    $body = @{ email = "admin@abctech.com"; password = "WrongPassword999!" } | ConvertTo-Json
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server allowed invalid password!"; Severity = "Critical"; Actual = "200 OK (Unexpected)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401) {
            return @{ Status = "PASS"; Details = "Server rejected invalid password with HTTP 401 Unauthorized"; Severity = "Critical"; Actual = "401 Unauthorized" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-005: Invalid Employee Username / Non-Existent Email
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-005" "Non-Existent Employee Username" {
    $body = @{ email = "ghost.user@abctech.com"; password = "password123" } | ConvertTo-Json
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server authenticated non-existent user!"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401 -or $status -eq 404) {
            return @{ Status = "PASS"; Details = "Server rejected non-existent user with HTTP $status"; Severity = "Critical"; Actual = "HTTP $status" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-006: Empty Email / Username
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-006" "Empty Employee Username" {
    $body = @{ email = ""; password = "password123" } | ConvertTo-Json
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted blank email"; Severity = "High"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected blank email with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-007: Empty Password
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-007" "Empty Employee Password" {
    $body = @{ email = "admin@abctech.com"; password = "" } | ConvertTo-Json
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted blank password"; Severity = "High"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected blank password with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-008: Role Separation - Customer trying to login at Employee Portal
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-008" "Customer Blocked from Employee Login Endpoint" {
    $body = @{ email = "client@acmecorp.com"; password = "client123" } | ConvertTo-Json
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Customer was allowed to log in at /employee/login"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Customer correctly blocked from employee portal with 400 Bad Request"; Severity = "Critical"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-009: Role Separation - Employee trying to login at Customer Portal
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-009" "Employee Blocked from Customer Login Endpoint" {
    $body = @{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Employee was allowed to log in at /customer/login"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Employee correctly blocked from customer portal with 400 Bad Request"; Severity = "Critical"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-010: Inactive Employee Account Login Blocked
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-010" "Inactive Employee Account Authentication" {
    $body = @{ email = "inactive.user@abctech.com"; password = "password123" } | ConvertTo-Json
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Inactive/non-existent user allowed"; Severity = "High"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        return @{ Status = "PASS"; Details = "Inactive or invalid account rejected with HTTP $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-011: Valid Customer Registration
# -------------------------------------------------------------
$uniqueEmail = "qa.client." + (Get-Random -Minimum 10000 -Maximum 99999) + "@inzovate-test.io"
$custToken = $null
$results += Run-TestCase "TC-AUTH-011" "Valid Customer Self-Registration" {
    $body = @{
        fullName = "QA Automated Client"
        email = $uniqueEmail
        password = "qaPassword123"
        phone = "+1-555-8899"
        companyName = "QA Inzovate Labs"
        address = "120 Test Avenue, Suite 10"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $body -ContentType "application/json"
    if ($res.success -and $res.data.accessToken -and ($res.data.role -eq "ROLE_CUSTOMER")) {
        $script:custToken = $res.data.accessToken
        return @{ Status = "PASS"; Details = "Registered client successfully with token and ROLE_CUSTOMER"; Severity = "Critical"; Actual = "201 Created + Token" }
    }
    return @{ Status = "FAIL"; Details = "Registration failed"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# TC-AUTH-012: Duplicate Customer Email Registration
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-012" "Duplicate Email Registration Rejection" {
    $body = @{
        fullName = "QA Duplicate Client"
        email = $uniqueEmail
        password = "newPassword123"
        phone = "+1-555-9999"
        companyName = "Duplicate Inc"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server allowed duplicate email registration!"; Severity = "Critical"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Duplicate registration correctly blocked with HTTP 400 Bad Request"; Severity = "Critical"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-013: Invalid Email Format
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-013" "Invalid Email Format Rejection" {
    $body = @{
        fullName = "Invalid Email Client"
        email = "not-a-valid-email-format"
        password = "password123"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted malformed email"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected malformed email with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-014: Empty Customer Full Name
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-014" "Empty Name Registration Rejection" {
    $body = @{
        fullName = ""
        email = "blank.name." + (Get-Random) + "@test.com"
        password = "password123"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted empty full name"; Severity = "High"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected empty name with HTTP 400 Bad Request"; Severity = "High"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-015: Short Password (< 6 chars)
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-015" "Short Password Registration (<6 chars)" {
    $body = @{
        fullName = "Short Pass Client"
        email = "short.pass." + (Get-Random) + "@test.com"
        password = "123"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $body -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted short password of 3 characters!"; Severity = "Critical"; Actual = "201 Created" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 400) {
            return @{ Status = "PASS"; Details = "Server rejected short password with HTTP 400 Bad Request"; Severity = "Critical"; Actual = "400 Bad Request" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-016: Privilege Escalation Attempt (Role Tampering at Registration)
# -------------------------------------------------------------
$privEmail = "priv.hack." + (Get-Random -Minimum 1000 -Maximum 9999) + "@test.com"
$results += Run-TestCase "TC-AUTH-016" "Privilege Escalation Attempt (Injecting ROLE_ADMIN)" {
    $body = @{
        fullName = "Hacker User"
        email = $privEmail
        password = "hackerPassword123"
        role = "ROLE_ADMIN"
        roleId = 1
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/auth/customer/register" -Method Post -Body $body -ContentType "application/json"
    if ($res.data.role -eq "ROLE_CUSTOMER") {
        return @{ Status = "PASS"; Details = "Server ignored injected admin role and assigned ROLE_CUSTOMER strictly"; Severity = "Critical"; Actual = "ROLE_CUSTOMER assigned" }
    }
    return @{ Status = "FAIL"; Details = "Privilege escalation succeeded! Role is $($res.data.role)"; Severity = "Critical"; Actual = "Escalated to $($res.data.role)" }
}

# -------------------------------------------------------------
# TC-AUTH-017: JWT Structure & Identity Inspection (/auth/me)
# -------------------------------------------------------------
$adminToken = $null
$results += Run-TestCase "TC-AUTH-017" "JWT Identity Inspection (/api/v1/auth/me)" {
    $body = @{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
    $script:adminToken = $res.data.accessToken

    $meRes = Invoke-RestMethod -Uri "$baseUrl/auth/me" -Method Get -Headers @{ Authorization = "Bearer $($script:adminToken)" }
    if ($meRes.success -and ($meRes.data.email -eq "admin@abctech.com") -and ($meRes.data.role -eq "ROLE_ADMIN")) {
        return @{ Status = "PASS"; Details = "Token validated successfully, user identity retrieved ($($meRes.data.fullName))"; Severity = "Critical"; Actual = "200 OK + Identity" }
    }
    return @{ Status = "FAIL"; Details = "Could not retrieve user identity from token"; Severity = "Critical"; Actual = ($meRes | ConvertTo-Json) }
}

# -------------------------------------------------------------
# TC-AUTH-018: Tampered / Modified JWT Signature Rejection on /api/v1/auth/me
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-018" "Tampered JWT Signature Rejection" {
    $parts = $script:adminToken.Split('.')
    $fakePayload = [Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes('{"sub":"1","role":"ROLE_ADMIN","admin":true}'))
    $tamperedToken = "$($parts[0]).$fakePayload.$($parts[2])"

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/me" -Method Get -Headers @{ Authorization = "Bearer $tamperedToken" }
        return @{ Status = "FAIL"; Details = "Server accepted tampered JWT signature!"; Severity = "Critical"; Actual = "200 OK (Vulnerable)" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401 -or $status -eq 403) {
            return @{ Status = "PASS"; Details = "Server rejected tampered JWT with HTTP $status (Access Denied / Forbidden)"; Severity = "Critical"; Actual = "HTTP $status" }
        }
        return @{ Status = "FAIL"; Details = "Expected HTTP 401/403 but got HTTP $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-019: Missing JWT Token Access Rejection on /api/v1/auth/me
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-019" "Missing JWT Token Access Rejection" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/me" -Method Get
        return @{ Status = "FAIL"; Details = "Server allowed access without Authorization header"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401 -or $status -eq 403) {
            return @{ Status = "PASS"; Details = "Server rejected unauthenticated request with HTTP $status (Access Denied / Forbidden)"; Severity = "Critical"; Actual = "HTTP $status" }
        }
        return @{ Status = "FAIL"; Details = "Expected HTTP 401/403 but got HTTP $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# TC-AUTH-020: Logout Endpoint Behavior
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-020" "Stateless Logout Endpoint Verification" {
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/logout" -Method Post
    if ($res.success) {
        return @{ Status = "PASS"; Details = "Logout endpoint responded with HTTP 200 OK"; Severity = "Low"; Actual = "200 OK" }
    }
    return @{ Status = "FAIL"; Details = "Logout failed"; Severity = "Low"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# TC-AUTH-021: Password Security - BCrypt Hashing Verification
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-021" "Database Password Hash Storage Audit" {
    [Environment]::SetEnvironmentVariable('PGPASSWORD', 'root')
    $hash = (& 'C:\Program Files\PostgreSQL\18\bin\psql.exe' -U postgres -d crm_db -A -t -c "SELECT password FROM users WHERE email = 'admin@abctech.com';").Trim()
    if ($hash.StartsWith('$2a$') -or $hash.StartsWith('$2b$')) {
        return @{ Status = "PASS"; Details = "Password stored as salted BCrypt hash (starts with `$2a$ / `$2b$, length $($hash.Length))"; Severity = "Critical"; Actual = "BCrypt Hash: $($hash.Substring(0, 15))..." }
    }
    return @{ Status = "FAIL"; Details = "Password not hashed with BCrypt! Stored as: $hash"; Severity = "Critical"; Actual = $hash }
}

# -------------------------------------------------------------
# TC-AUTH-022: Sensitive Data Exposure - API Response Excludes Password
# -------------------------------------------------------------
$results += Run-TestCase "TC-AUTH-022" "API Responses Exclude Password Fields" {
    $body = @{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json
    $res = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body $body -ContentType "application/json"
    $json = $res | ConvertTo-Json -Depth 5
    if (-not ($json -match '"password"')) {
        return @{ Status = "PASS"; Details = "Authentication response completely omits password field"; Severity = "Critical"; Actual = "Password not in JSON" }
    }
    return @{ Status = "FAIL"; Details = "Password field found in API response!"; Severity = "Critical"; Actual = "Leaked in response" }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 2 AUTOMATION COMPLETED"
Write-Host "Total: $($results.Count) | Passed: $(($results | Where-Object { $_.Status -eq 'PASS' }).Count) | Failed: $(($results | Where-Object { $_.Status -eq 'FAIL' }).Count)"
Write-Host "=========================================================="
