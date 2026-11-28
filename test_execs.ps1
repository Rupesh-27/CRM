$body = '{"email":"manager@abctech.com","password":"manager123"}'
try {
    $res = Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/auth/employee/login' -Method Post -Body $body -ContentType 'application/json'
    $token = $res.data.accessToken
    Write-Host "Logged in as: $($res.data.fullName) ($($res.data.role))"

    $headers = @{ Authorization = "Bearer $token" }
    $execs = Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/users/sales-executives' -Headers $headers
    Write-Host "Sales Execs Count: $($execs.data.Count)"
    foreach ($se in $execs.data) {
        Write-Host " - $($se.fullName) ($($se.email))"
    }
} catch {
    Write-Host "Error: $($_.Exception.Message)"
}
