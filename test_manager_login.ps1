$body = '{"email":"manager@abctech.com","password":"manager123"}'
try {
    $res = Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/auth/employee/login' -Method Post -Body $body -ContentType 'application/json'
    Write-Host "Success: $($res.success)"
    Write-Host "User: $($res.data.fullName) ($($res.data.role))"
} catch {
    Write-Host "Error: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        $stream = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($stream)
        Write-Host "Response Body: $($reader.ReadToEnd())"
    }
}
