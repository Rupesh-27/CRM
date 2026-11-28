$loginBody = '{"email":"admin@abctech.com","password":"admin123"}'
try {
    Write-Host "Sending login request to /api/v1/auth/employee/login..."
    $res = Invoke-RestMethod -Uri 'http://localhost:8080/api/v1/auth/employee/login' -Method Post -Body $loginBody -ContentType 'application/json'
    Write-Host "Success: $($res.success)"
    Write-Host "User: $($res.data.fullName) ($($res.data.role))"
    $token = $res.data.accessToken
    Write-Host "Got token length: $($token.Length)"

    Write-Host "Sending PDF request to /api/v1/reports/sales/pdf..."
    $headers = @{
        'Authorization' = "Bearer $token"
    }
    $pdfPath = 'd:\Projects\CRM\Inzovate_Sales_Report.pdf'
    Invoke-WebRequest -Uri 'http://localhost:8080/api/v1/reports/sales/pdf' -Headers $headers -OutFile $pdfPath
    $item = Get-Item $pdfPath
    Write-Host "SUCCESS: PDF generated and downloaded to $pdfPath ($($item.Length) bytes)"
} catch {
    Write-Host "Exception: $($_.Exception.Message)"
    if ($_.Exception.Response) {
        $stream = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($stream)
        Write-Host "Error Body: $($reader.ReadToEnd())"
    }
}
