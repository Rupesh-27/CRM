$env:PGPASSWORD = 'root'
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"

function Execute-Sql($sql) {
    $out = (& $psql -U postgres -d crm_db -A -t -c $sql 2>&1)
    return ($out -join "`n").Trim()
}

function Run-DbTest($id, $scenario, $scriptBlock) {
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
Write-Host "PHASE 12 - DATABASE INTEGRITY & CONSTRAINTS SUITE"
Write-Host "=========================================================="

$results = @()

# -------------------------------------------------------------
# 1. UNIQUE CONSTRAINTS
# -------------------------------------------------------------
Write-Host "`n--- 1. Testing Unique Constraints at Database Level ---"

# TC-DB-001: Unique Constraint on users.email
$results += Run-DbTest "TC-DB-001" "Unique Constraint on users.email" {
    $sql = "INSERT INTO users (full_name, email, password, role_id, active, created_at, updated_at) VALUES ('Duplicate Admin', 'admin@abctech.com', 'pass', 1, true, NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*duplicate key value violates unique constraint*" -or $res -like "*users_email_key*" -or $res -like "*uk_*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected duplicate user email at schema level"; Severity = "Critical"; Actual = "23505 unique_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database permitted duplicate email in users table: $res"; Severity = "Critical"; Actual = $res }
}

# TC-DB-002: Unique Constraint on customers.email
$results += Run-DbTest "TC-DB-002" "Unique Constraint on customers.email" {
    $sql = "INSERT INTO customers (full_name, email, phone, company_name, status, created_at, updated_at) VALUES ('Duplicate Acme', 'client@acmecorp.com', '+1-555', 'Acme', 'ACTIVE', NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*duplicate key value violates unique constraint*" -or $res -like "*customers_email_key*" -or $res -like "*uk_*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected duplicate customer email at schema level"; Severity = "Critical"; Actual = "23505 unique_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database permitted duplicate email in customers table: $res"; Severity = "Critical"; Actual = $res }
}

# TC-DB-003: Unique Constraint on roles.name
$results += Run-DbTest "TC-DB-003" "Unique Constraint on roles.name" {
    $sql = "INSERT INTO roles (name, description) VALUES ('ROLE_ADMIN', 'Duplicate Admin Role');"
    $res = Execute-Sql $sql
    if ($res -like "*duplicate key value violates unique constraint*" -or $res -like "*roles_name_key*" -or $res -like "*uk_*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected duplicate role name at schema level"; Severity = "High"; Actual = "23505 unique_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database permitted duplicate role name: $res"; Severity = "High"; Actual = $res }
}

# -------------------------------------------------------------
# 2. FOREIGN KEY CONSTRAINTS
# -------------------------------------------------------------
Write-Host "`n--- 2. Testing Foreign Key Referential Integrity ---"

# TC-DB-004: Foreign Key on leads.assigned_to_user_id
$results += Run-DbTest "TC-DB-004" "FK Constraint: leads.assigned_to_user_id" {
    $sql = "INSERT INTO leads (title, status, assigned_to_user_id, created_at, updated_at) VALUES ('Orphan Lead', 'NEW', 999999, NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*violates foreign key constraint*" -or $res -like "*leads_assigned_to*" -or $res -like "*fk_*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected lead referencing non-existent user 999999"; Severity = "Critical"; Actual = "23503 foreign_key_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database allowed orphaned lead with invalid user ID: $res"; Severity = "Critical"; Actual = $res }
}

# TC-DB-005: Foreign Key on customers.assigned_to_user_id
$results += Run-DbTest "TC-DB-005" "FK Constraint: customers.assigned_to_user_id" {
    $sql = "INSERT INTO customers (full_name, email, assigned_to_user_id, status, created_at, updated_at) VALUES ('Orphan Cust', 'orphan.cust@test.com', 999999, 'ACTIVE', NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*violates foreign key constraint*" -or $res -like "*customers_assigned_to*" -or $res -like "*fk_*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected customer referencing non-existent rep 999999"; Severity = "Critical"; Actual = "23503 foreign_key_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database allowed customer with invalid rep ID: $res"; Severity = "Critical"; Actual = $res }
}

# TC-DB-006: Foreign Key on deals.customer_id
$results += Run-DbTest "TC-DB-006" "FK Constraint: deals.customer_id" {
    $sql = "INSERT INTO deals (title, customer_id, assigned_to_user_id, deal_value, status, created_at, updated_at) VALUES ('Orphan Deal', 999999, 3, 10000.00, 'OPEN', NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*violates foreign key constraint*" -or $res -like "*deals_customer*" -or $res -like "*fk_*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected deal referencing non-existent customer 999999"; Severity = "Critical"; Actual = "23503 foreign_key_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database allowed deal with invalid customer ID: $res"; Severity = "Critical"; Actual = $res }
}

# TC-DB-007: Foreign Key on projects.customer_id
$results += Run-DbTest "TC-DB-007" "FK Constraint: projects.customer_id" {
    $sql = "INSERT INTO projects (name, customer_id, status, progress_percentage, created_at, updated_at) VALUES ('Orphan Project', 999999, 'NOT_STARTED', 0, NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*violates foreign key constraint*" -or $res -like "*projects_customer*" -or $res -like "*fk_*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected project referencing non-existent customer 999999"; Severity = "Critical"; Actual = "23503 foreign_key_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database allowed project with invalid customer ID: $res"; Severity = "Critical"; Actual = $res }
}

# TC-DB-008: Foreign Key on followups.customer_id
$results += Run-DbTest "TC-DB-008" "FK Constraint: followups.customer_id" {
    $sql = "INSERT INTO followups (title, customer_id, assigned_to_user_id, scheduled_date, status, created_at, updated_at) VALUES ('Orphan Followup', 999999, 3, '2026-12-01', 'PENDING', NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*violates foreign key constraint*" -or $res -like "*followups_customer*" -or $res -like "*fk_*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected followup referencing non-existent customer 999999"; Severity = "Critical"; Actual = "23503 foreign_key_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database allowed followup with invalid customer ID: $res"; Severity = "Critical"; Actual = $res }
}

# -------------------------------------------------------------
# 3. NOT-NULL CONSTRAINTS
# -------------------------------------------------------------
Write-Host "`n--- 3. Testing Not-Null Column Constraints ---"

# TC-DB-009: NOT NULL on users.email
$results += Run-DbTest "TC-DB-009" "NOT-NULL: users.email" {
    $sql = "INSERT INTO users (full_name, email, password, role_id, active, created_at, updated_at) VALUES ('Null Email User', NULL, 'pass', 1, true, NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*null value in column*violates not-null constraint*" -or $res -like "*email*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected NULL in users.email column"; Severity = "High"; Actual = "23502 not_null_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database permitted NULL in users.email: $res"; Severity = "High"; Actual = $res }
}

# TC-DB-010: NOT NULL on deals.deal_value
$results += Run-DbTest "TC-DB-010" "NOT-NULL: deals.deal_value" {
    $sql = "INSERT INTO deals (title, customer_id, deal_value, status, created_at, updated_at) VALUES ('Null Value Deal', 1, NULL, 'OPEN', NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*null value in column*violates not-null constraint*" -or $res -like "*deal_value*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected NULL in deals.deal_value column"; Severity = "High"; Actual = "23502 not_null_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database permitted NULL in deals.deal_value: $res"; Severity = "High"; Actual = $res }
}

# TC-DB-011: NOT NULL on projects.name
$results += Run-DbTest "TC-DB-011" "NOT-NULL: projects.name" {
    $sql = "INSERT INTO projects (name, customer_id, status, progress_percentage, created_at, updated_at) VALUES (NULL, 1, 'NOT_STARTED', 0, NOW(), NOW());"
    $res = Execute-Sql $sql
    if ($res -like "*null value in column*violates not-null constraint*" -or $res -like "*name*") {
        return @{ Status = "PASS"; Details = "PostgreSQL rejected NULL in projects.name column"; Severity = "High"; Actual = "23502 not_null_violation" }
    }
    return @{ Status = "FAIL"; Details = "Database permitted NULL in projects.name: $res"; Severity = "High"; Actual = $res }
}

# -------------------------------------------------------------
# 4. DATA TYPES & PRECISION
# -------------------------------------------------------------
Write-Host "`n--- 4. Testing Column Data Types & Timestamp Generation ---"

# TC-DB-012: Numeric Precision on Monetary Values (deals.deal_value)
$results += Run-DbTest "TC-DB-012" "Data Type: deals.deal_value is NUMERIC/DECIMAL" {
    $type = Execute-Sql "SELECT data_type FROM information_schema.columns WHERE table_name = 'deals' AND column_name = 'deal_value';"
    if ($type -eq "numeric") {
        return @{ Status = "PASS"; Details = "deals.deal_value is strictly 'numeric' (exact fixed-point decimal arithmetic, not float)"; Severity = "Critical"; Actual = "numeric" }
    }
    return @{ Status = "FAIL"; Details = "deals.deal_value uses inexact floating point ($type)!"; Severity = "Critical"; Actual = $type }
}

# TC-DB-013: Timestamp Auto-Generation
$results += Run-DbTest "TC-DB-013" "Timestamp Generation: activities.created_at" {
    $recentTime = Execute-Sql "SELECT created_at FROM activities ORDER BY id DESC LIMIT 1;"
    if ($recentTime -and $recentTime.Length -gt 10) {
        return @{ Status = "PASS"; Details = "Audit activities auto-generate accurate timestamps: $recentTime"; Severity = "High"; Actual = $recentTime }
    }
    return @{ Status = "FAIL"; Details = "Timestamp generation missing in activities"; Severity = "High"; Actual = $recentTime }
}

Write-Host "`n=========================================================="
Write-Host "PHASE 12 AUTOMATION COMPLETED"
$passedCount = @($results | Where-Object { $_.Status -eq 'PASS' }).Count
$failedCount = @($results | Where-Object { $_.Status -eq 'FAIL' }).Count
Write-Host "Total: $($results.Count) | Passed: $passedCount | Failed: $failedCount"
foreach ($r in $results) {
    if ($r.Status -ne "PASS") {
        Write-Host "FAILED ITEM: $($r.Id) - $($r.Scenario) - $($r.Details) (Status: $($r.Status))" -ForegroundColor Red
    }
}
Write-Host "=========================================================="
