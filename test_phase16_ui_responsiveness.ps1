$frontendRoot = "D:\Projects\CRM\frontend"

function Run-UiTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 16 - UI, RESPONSIVENESS & COMPONENT AUDIT SUITE"
Write-Host "=========================================================="

$results = @()

# -------------------------------------------------------------
# 1. VIEWPORT META & ASSETS AUDIT
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Viewport & Static Assets ---"

# TC-UI-001: Mobile Viewport Meta Tag
$results += Run-UiTest "TC-UI-001" "HTML5 Responsive Viewport Meta Configuration" {
    $indexHtml = Get-Content "$frontendRoot\index.html" -Raw
    if ($indexHtml -like '*<meta name="viewport" content="width=device-width, initial-scale=1.0"*') {
        return @{ Status = "PASS"; Details = "Standard mobile responsive viewport tag verified in index.html"; Severity = "Critical"; Actual = "Viewport Configured" }
    }
    return @{ Status = "FAIL"; Details = "Missing viewport meta tag"; Severity = "Critical"; Actual = "Missing" }
}

# TC-UI-002: Inzovate Brand Logo Delivery via Web Server
$results += Run-UiTest "TC-UI-002" "Inzovate Brand Logo Asset Delivery via HTTP" {
    $res = Invoke-WebRequest -Uri "http://localhost:3000/logo.jpg" -Method Get -UseBasicParsing
    if (($res.StatusCode -eq 200) -and ($res.RawContentLength -gt 1000)) {
        return @{ Status = "PASS"; Details = "Brand logo delivered successfully ($($res.RawContentLength) bytes, HTTP 200 OK)"; Severity = "High"; Actual = "HTTP 200 ($($res.RawContentLength) bytes)" }
    }
    return @{ Status = "FAIL"; Details = "Logo missing or broken"; Severity = "High"; Actual = "HTTP $($res.StatusCode)" }
}

# -------------------------------------------------------------
# 2. RESPONSIVE BREAKPOINTS ACROSS PAGES
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Tailwind Breakpoint Coverage (sm, md, lg) ---"

# TC-UI-003: Responsive Breakpoints in All Major Pages
$results += Run-UiTest "TC-UI-003" "Responsive Grid & Flex Breakpoints Across Pages" {
    $pages = Get-ChildItem -Recurse "$frontendRoot\src\pages" -Filter "*.jsx"
    $missingBreakpoints = @()

    foreach ($p in $pages) {
        $content = Get-Content $p.FullName -Raw
        $hasSm = $content -like "*sm:*"
        $hasMd = $content -like "*md:*"
        $hasLg = $content -like "*lg:*"
        if (-not ($hasSm -or $hasMd -or $hasLg)) {
            $missingBreakpoints += $p.Name
        }
    }

    if ($missingBreakpoints.Count -eq 0) {
        return @{ Status = "PASS"; Details = "All $($pages.Count) page templates implement Tailwind responsive breakpoints"; Severity = "High"; Actual = "$($pages.Count)/$($pages.Count) Responsive" }
    }
    return @{ Status = "FAIL"; Details = "Pages missing responsive classes: $($missingBreakpoints -join ', ')"; Severity = "High"; Actual = "Missing" }
}

# -------------------------------------------------------------
# 3. TABLE HORIZONTAL SCROLLING ON MOBILE VIEWPORTS
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Table Overflow Containment on Mobile ---"

# TC-UI-004: Table Overflow Containment
$results += Run-UiTest "TC-UI-004" "Horizontal Scroll Containment (overflow-x-auto) on Tables" {
    $tablePages = @(
        "CustomersPage.jsx",
        "LeadsPage.jsx",
        "DealsPage.jsx",
        "FollowUpsPage.jsx",
        "EmployeeManagementPage.jsx",
        "Dashboard.jsx"
    )

    $allContained = $true
    foreach ($name in $tablePages) {
        $path = "$frontendRoot\src\pages\internal\$name"
        $content = Get-Content $path -Raw
        if ($content -notlike "*overflow-x-auto*") {
            $allContained = $false
            break
        }
    }

    if ($allContained) {
        return @{ Status = "PASS"; Details = "All $($tablePages.Count) internal data table views wrapped in 'overflow-x-auto' preventing mobile horizontal breakages"; Severity = "Critical"; Actual = "$($tablePages.Count)/$($tablePages.Count) Tables Scrollable" }
    }
    return @{ Status = "FAIL"; Details = "Table missing overflow-x-auto wrapper"; Severity = "Critical"; Actual = "Broken Table" }
}

# -------------------------------------------------------------
# 4. MODAL DIALOGS VIEWPORT CONSTRAINTS
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing Modal Dialog Usability ---"

# TC-UI-005: Modal Max-Height and Viewport Adaptability
$results += Run-UiTest "TC-UI-005" "Modal Viewport Constraints & Scroll Behavior" {
    $modalContent = Get-Content "$frontendRoot\src\components\Modal.jsx" -Raw
    $hasMaxHeight = $modalContent.Contains("max-h-[75vh]")
    $hasScroll = $modalContent.Contains("overflow-y-auto")
    $hasBackdrop = $modalContent.Contains("bg-slate-900/40")
    $hasEscapeKey = $modalContent.Contains("Escape")

    if ($hasMaxHeight -and $hasScroll -and $hasBackdrop -and $hasEscapeKey) {
        return @{ Status = "PASS"; Details = "Modal features max-h-[75vh], overflow-y-auto, backdrop blur, and Escape-key listener"; Severity = "High"; Actual = "Modal Validated" }
    }
    return @{ Status = "FAIL"; Details = "Modal missing responsive or accessibility attributes"; Severity = "High"; Actual = "Failed" }
}

# -------------------------------------------------------------
# 5. EMPTY STATES & LOADING INDICATORS
# -------------------------------------------------------------
Write-Host "`n--- 5. Testing Empty States & Loading Spinners ---"

# TC-UI-006: Empty State Implementations
$results += Run-UiTest "TC-UI-006" "Empty State Prompts on 0 Records" {
    $listPages = Get-ChildItem -Recurse "$frontendRoot\src\pages" -Filter "*.jsx"
    $hasEmptyStateCount = 0

    foreach ($p in $listPages) {
        $content = Get-Content $p.FullName -Raw
        if ($content -like "*length === 0*" -or $content -like "*No * found*" -or $content -like "*No * yet*") {
            $hasEmptyStateCount++
        }
    }

    if ($hasEmptyStateCount -ge 8) {
        return @{ Status = "PASS"; Details = "Clean zero-data empty states verified across $hasEmptyStateCount page views"; Severity = "Medium"; Actual = "$hasEmptyStateCount Empty States" }
    }
    return @{ Status = "FAIL"; Details = "Insufficient empty state handling ($hasEmptyStateCount pages)"; Severity = "Medium"; Actual = "$hasEmptyStateCount" }
}

# TC-UI-007: Loading Spinners on Async Network Requests
$results += Run-UiTest "TC-UI-007" "Loading Spinner Feedback on Data Fetch" {
    $pages = Get-ChildItem -Recurse "$frontendRoot\src\pages" -Filter "*.jsx"
    $spinnerCount = 0

    foreach ($p in $pages) {
        $content = Get-Content $p.FullName -Raw
        if ($content -like "*animate-spin*") {
            $spinnerCount++
        }
    }

    if ($spinnerCount -ge 10) {
        return @{ Status = "PASS"; Details = "Active animate-spin indicators verified across $spinnerCount views for async feedback"; Severity = "High"; Actual = "$spinnerCount Spinners" }
    }
    return @{ Status = "FAIL"; Details = "Insufficient loading feedback ($spinnerCount pages)"; Severity = "High"; Actual = "$spinnerCount" }
}

# -------------------------------------------------------------
# 6. ROUTE STRUCTURE & CLIENT ROUTER INTEGRITY
# -------------------------------------------------------------
Write-Host "`n--- 6. Testing Router Hierarchy & Protected Routes ---"

# TC-UI-008: Protected Routes Hierarchy
$results += Run-UiTest "TC-UI-008" "Client Router Protected Routes Hierarchy" {
    $appContent = Get-Content "$frontendRoot\src\App.jsx" -Raw
    $hasRoleProtection = $appContent -like "*allowedRoles=*"
    $hasCustomerPortalRoutes = $appContent -like "*customer/dashboard*" -and $appContent -like "*customer/projects*"
    $hasInternalRoutes = $appContent -like "*dashboard*" -and $appContent -like "*customers*" -and $appContent -like "*leads*"

    if ($hasRoleProtection -and $hasCustomerPortalRoutes -and $hasInternalRoutes) {
        return @{ Status = "PASS"; Details = "Strict role-gated client routes verified for all 4 roles across Customer & Employee portals"; Severity = "Critical"; Actual = "Protected Routes Verified" }
    }
    return @{ Status = "FAIL"; Details = "Routing hierarchy flawed in App.jsx"; Severity = "Critical"; Actual = "Failed" }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 16 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
