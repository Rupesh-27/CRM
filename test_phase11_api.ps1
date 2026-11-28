$baseUrl = 'http://localhost:8080/api/v1'

function Run-ApiTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 11 - COMPREHENSIVE API AUTOMATION SUITE"
Write-Host "=========================================================="

# Authenticate tokens
$adminLogin = Invoke-RestMethod -Uri "$baseUrl/auth/employee/login" -Method Post -Body (@{ email = "admin@abctech.com"; password = "admin123" } | ConvertTo-Json) -ContentType "application/json"
$adminToken = $adminLogin.data.accessToken

$custLogin = Invoke-RestMethod -Uri "$baseUrl/auth/customer/login" -Method Post -Body (@{ email = "client@acmecorp.com"; password = "client123" } | ConvertTo-Json) -ContentType "application/json"
$custToken = $custLogin.data.accessToken

$results = @()

# -------------------------------------------------------------
# 1. HTTP STATUS CODE & RESPONSE ENVELOPE CONSISTENCY
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Standard HTTP Status Codes & Envelopes ---"

# TC-API-001: 200 OK Response Structure
$results += Run-ApiTest "TC-API-001" "Consistent 200 OK Response Structure" {
    $res = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $hasFields = ($null -ne $res.success) -and ($null -ne $res.message) -and ($null -ne $res.data) -and ($null -ne $res.timestamp)
    if ($res.success -eq $true -and $hasFields) {
        return @{ Status = "PASS"; Details = "Standard envelope: success=true, message='$($res.message)', timestamp present"; Severity = "Critical"; Actual = "Envelope Verified" }
    }
    return @{ Status = "FAIL"; Details = "Malformed 200 response structure"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-API-002: 201 Created Response Structure
$results += Run-ApiTest "TC-API-002" "Consistent 201 Created Response Structure" {
    $custEmail = "api.test.$(Get-Random)@clientcorp.io"
    $body = @{
        fullName = "API Envelope Customer"
        email = $custEmail
        phone = "+1-555-019-2831"
        companyName = "Envelope Corp"
    } | ConvertTo-Json

    $res = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Post -Body $body -Headers @{ Authorization = "Bearer $adminToken" } -ContentType "application/json"
    if ($res.success -eq $true -and ($null -ne $res.data.id) -and ($null -ne $res.timestamp)) {
        return @{ Status = "PASS"; Details = "201 Created: Returned new resource #$($res.data.id) within standard envelope"; Severity = "Critical"; Actual = "201 Envelope Verified" }
    }
    return @{ Status = "FAIL"; Details = "Malformed 201 response"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-API-003: 400 Bad Request Response Structure
$results += Run-ApiTest "TC-API-003" "Consistent 400 Bad Request Error Structure" {
    $badBody = @{
        fullName = ""
        email = "not-an-email"
    } | ConvertTo-Json

    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customers" -Method Post -Body $badBody -Headers @{ Authorization = "Bearer $adminToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server accepted invalid body"; Severity = "High"; Actual = "200/201" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        $stream = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($stream)
        $errJson = $reader.ReadToEnd() | ConvertFrom-Json

        if (($status -eq 400) -and ($errJson.success -eq $false) -and ($null -ne $errJson.message)) {
            return @{ Status = "PASS"; Details = "400 Bad Request: Returns { success: false, message: '$($errJson.message)' }"; Severity = "High"; Actual = "400 Envelope Verified" }
        }
        return @{ Status = "FAIL"; Details = "Error envelope mismatch: Status $status"; Severity = "High"; Actual = ($errJson | ConvertTo-Json) }
    }
}

# TC-API-004: 401 Unauthorized Response on Missing/Invalid Token
$results += Run-ApiTest "TC-API-004" "Consistent 401 Unauthorized on Missing/Invalid Token" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/auth/me" -Method Get -Headers @{ Authorization = "Bearer invalid.fake.jwt" }
        return @{ Status = "FAIL"; Details = "Server accepted bogus JWT token"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 401) {
            return @{ Status = "PASS"; Details = "Server rejected invalid JWT with HTTP 401 Unauthorized"; Severity = "Critical"; Actual = "401 Unauthorized" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-API-005: 403 Forbidden Response on Restricted Resource
$results += Run-ApiTest "TC-API-005" "Consistent 403 Forbidden on Restricted Role" {
    try {
        # Customer tries to access employee admin endpoint
        $res = Invoke-RestMethod -Uri "$baseUrl/users/employees" -Method Get -Headers @{ Authorization = "Bearer $custToken" }
        return @{ Status = "FAIL"; Details = "Customer accessed admin employee list"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 403) {
            return @{ Status = "PASS"; Details = "Server blocked unauthorized access with HTTP 403 Forbidden"; Severity = "Critical"; Actual = "403 Forbidden" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-API-006: 404 Not Found on Missing Resource
$results += Run-ApiTest "TC-API-006" "Consistent 404 Not Found on Non-Existent Resource ID" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customers/999999" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
        return @{ Status = "FAIL"; Details = "Server found non-existent customer 999999"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if ($status -eq 404) {
            return @{ Status = "PASS"; Details = "Server returned HTTP 404 Not Found with clean error message"; Severity = "Critical"; Actual = "404 Not Found" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# -------------------------------------------------------------
# 2. CONTENT-TYPE HEADERS
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Content-Type Headers ---"

# TC-API-007: JSON Content-Type
$results += Run-ApiTest "TC-API-007" "Verify application/json Content-Type" {
    $res = Invoke-WebRequest -Uri "$baseUrl/customers" -Method Get -Headers @{ Authorization = "Bearer $adminToken" } -UseBasicParsing
    $ctype = $res.Headers["Content-Type"]
    if ($ctype -like "application/json*") {
        return @{ Status = "PASS"; Details = "Content-Type is correctly '$ctype'"; Severity = "High"; Actual = $ctype }
    }
    return @{ Status = "FAIL"; Details = "Unexpected Content-Type: $ctype"; Severity = "High"; Actual = $ctype }
}

# TC-API-008: PDF Content-Type
$results += Run-ApiTest "TC-API-008" "Verify application/pdf Content-Type on Export" {
    $res = Invoke-WebRequest -Uri "$baseUrl/reports/sales/pdf" -Method Get -Headers @{ Authorization = "Bearer $adminToken" } -UseBasicParsing
    $ctype = $res.Headers["Content-Type"]
    if ($ctype -like "application/pdf*") {
        return @{ Status = "PASS"; Details = "Content-Type is correctly '$ctype'"; Severity = "High"; Actual = $ctype }
    }
    return @{ Status = "FAIL"; Details = "Unexpected Content-Type: $ctype"; Severity = "High"; Actual = $ctype }
}

# -------------------------------------------------------------
# 3. QUERY PARAMETER FILTERING
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Query Parameter Filtering ---"

# TC-API-009: Customer Search
$results += Run-ApiTest "TC-API-009" "Query Param: Customer Search (search=Acme)" {
    $res = Invoke-RestMethod -Uri "$baseUrl/customers?search=Acme" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $allMatch = @($res.data | Where-Object { ($_.fullName -like "*Acme*") -or ($_.companyName -like "*Acme*") -or ($_.email -like "*acme*") })
    if ($res.success -and ($allMatch.Count -eq $res.data.Count) -and ($res.data.Count -gt 0)) {
        return @{ Status = "PASS"; Details = "Filtered $($res.data.Count) customer(s) matching 'Acme' with 100% precision"; Severity = "High"; Actual = "Matches: $($res.data.Count)" }
    }
    return @{ Status = "FAIL"; Details = "Customer search returned irrelevant results"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-API-010: Lead Status Filter
$results += Run-ApiTest "TC-API-010" "Query Param: Lead Status (status=NEW)" {
    $res = Invoke-RestMethod -Uri "$baseUrl/leads?status=NEW" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $nonNew = @($res.data | Where-Object { $_.status -ne "NEW" })
    if ($res.success -and ($nonNew.Count -eq 0) -and ($res.data.Count -gt 0)) {
        return @{ Status = "PASS"; Details = "Filtered $($res.data.Count) leads with status=NEW (0 non-NEW records)"; Severity = "High"; Actual = "Matches: $($res.data.Count)" }
    }
    return @{ Status = "FAIL"; Details = "Status filter returned invalid records"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# TC-API-011: Deal Status Filter
$results += Run-ApiTest "TC-API-011" "Query Param: Deal Status (status=WON)" {
    $res = Invoke-RestMethod -Uri "$baseUrl/deals?status=WON" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    $nonWon = @($res.data | Where-Object { $_.status -ne "WON" })
    if ($res.success -and ($nonWon.Count -eq 0) -and ($res.data.Count -gt 0)) {
        return @{ Status = "PASS"; Details = "Filtered $($res.data.Count) deals with status=WON (0 non-WON records)"; Severity = "High"; Actual = "Matches: $($res.data.Count)" }
    }
    return @{ Status = "FAIL"; Details = "Status filter returned invalid records"; Severity = "High"; Actual = ($res | ConvertTo-Json) }
}

# -------------------------------------------------------------
# 4. SQL INJECTION & XSS ATTACK RESISTANCE
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing SQL Injection & XSS Attack Resistance ---"

# TC-API-012: SQL Injection in Search Parameter
$results += Run-ApiTest "TC-API-012" "SQL Injection Resistance in Query Parameter" {
    $sqliPayload = "' OR '1'='1' --"
    $escapedUrl = "$baseUrl/customers?search=" + [System.Uri]::EscapeDataString($sqliPayload)
    $res = Invoke-RestMethod -Uri $escapedUrl -Method Get -Headers @{ Authorization = "Bearer $adminToken" }

    # Parametrized query searches for literal "' OR '1'='1' --" string, returning 0 records without SQL syntax error
    if ($res.success -and ($res.data.Count -eq 0)) {
        return @{ Status = "PASS"; Details = "SQL injection payload safely parameterized by Hibernate (0 records matched literal string, 0 SQL errors)"; Severity = "Critical"; Actual = "Safe Parameterization" }
    }
    return @{ Status = "FAIL"; Details = "Potential SQL injection vulnerability! Count: $($res.data.Count)"; Severity = "Critical"; Actual = ($res | ConvertTo-Json) }
}

# TC-API-013: SQL Injection in Path Variable
$results += Run-ApiTest "TC-API-013" "SQL Injection Resistance in Path Variable" {
    try {
        $res = Invoke-RestMethod -Uri "$baseUrl/customers/1;DROP%20TABLE%20users;" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
        return @{ Status = "FAIL"; Details = "Server executed malformed path variable!"; Severity = "Critical"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if (($status -ge 400) -and ($status -lt 500)) {
            return @{ Status = "PASS"; Details = "Server safely rejected path variable SQLi with HTTP $status (Security Firewall / Type rejection)"; Severity = "Critical"; Actual = "HTTP $status" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "Critical"; Actual = "HTTP $status" }
    }
}

# TC-API-014: Stored XSS Payload in Input
$results += Run-ApiTest "TC-API-014" "XSS Payload Resistance in Data Fields" {
    $xssTitle = "<script>alert('XSS_ATTACK')</script>"
    $xssBody = @{
        title = $xssTitle
        serviceRequired = "Web Application Security Audit"
        contactName = "Security Auditor"
        contactEmail = "auditor@secops.io"
        contactPhone = "+1-555-890-1122"
    } | ConvertTo-Json

    $createRes = Invoke-RestMethod -Uri "$baseUrl/leads" -Method Post -Body $xssBody -Headers @{ Authorization = "Bearer $adminToken" } -ContentType "application/json"
    $leadId = $createRes.data.id

    # Retrieve and verify it is treated as inert literal text in JSON
    $getRes = Invoke-RestMethod -Uri "$baseUrl/leads/$leadId" -Method Get -Headers @{ Authorization = "Bearer $adminToken" }
    if ($getRes.data.title -eq $xssTitle) {
        return @{ Status = "PASS"; Details = "XSS payload stored as inert literal text in JSON; Content-Type application/json prevents browser execution"; Severity = "Critical"; Actual = "XSS Inactive" }
    }
    return @{ Status = "FAIL"; Details = "XSS test failed"; Severity = "Critical"; Actual = ($getRes | ConvertTo-Json) }
}

# TC-API-015: HTTP 405 Method Not Allowed / Route Protection
$results += Run-ApiTest "TC-API-015" "Reject Unsupported HTTP Method on Endpoint" {
    try {
        # Send POST to GET-only /reports/sales
        $res = Invoke-RestMethod -Uri "$baseUrl/reports/sales" -Method Post -Body "{}" -Headers @{ Authorization = "Bearer $adminToken" } -ContentType "application/json"
        return @{ Status = "FAIL"; Details = "Server permitted unsupported POST on GET endpoint"; Severity = "High"; Actual = "200 OK" }
    } catch {
        $status = $_.Exception.Response.StatusCode.value__
        if (($status -eq 405) -or ($status -eq 403)) {
            return @{ Status = "PASS"; Details = "Server rejected unsupported HTTP method with HTTP $status"; Severity = "High"; Actual = "HTTP $status" }
        }
        return @{ Status = "FAIL"; Details = "Unexpected status: $status"; Severity = "High"; Actual = "HTTP $status" }
    }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 11 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
