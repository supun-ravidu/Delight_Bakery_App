# Test EmailJS credentials
# Run this in PowerShell after getting your REAL credentials from EmailJS dashboard

# STEP 1: Replace these with YOUR ACTUAL credentials from EmailJS
# ================================================================
# Get Service ID from: Email Services → Click your service → Copy Service ID
# Get Template ID from: Email Templates → Click your template → Copy Template ID
# Get Public Key from: Account (top right) → General → Copy Public Key

$serviceId = 'service_2kdime8'          # ← Your correct Service ID
$templateId = 'template_yv59tia'        # ← Your correct Template ID
$publicKey = 'lcQgpb3KNN5Px_tKS'        # ← Your correct Public Key (UPDATED!)

# STEP 2: Run this test
# ================================================================
$body = @{
  service_id = $serviceId
  template_id = $templateId
  user_id = $publicKey
  template_params = @{
    to_email = 'miningsuppa@gmail.com'
    from_name = 'Delight Bakery System'
    subject = 'Test Email from Delight Bakery'
    message = 'This is a test booking message from EmailJS.'
    booking_id = 'TEST123'
    customer_name = 'Test Customer'
    cake_name = 'Chocolate Test Cake'
    price = '$9.99'
    delivery_date = 'December 31, 2025'
    phone = '0123456789'
  }
} | ConvertTo-Json -Depth 5

Write-Host "Testing EmailJS with credentials:" -ForegroundColor Yellow
Write-Host "Service ID: $serviceId" -ForegroundColor Cyan
Write-Host "Template ID: $templateId" -ForegroundColor Cyan
Write-Host "Public Key: $publicKey" -ForegroundColor Cyan
Write-Host ""
Write-Host "Sending test email to miningsuppa@gmail.com..." -ForegroundColor Yellow

try {
    $response = Invoke-RestMethod -Uri 'https://api.emailjs.com/api/v1.0/email/send' -Method Post -ContentType 'application/json' -Body $body
    Write-Host ""
    Write-Host "✅ SUCCESS! Email sent successfully!" -ForegroundColor Green
    Write-Host "Check miningsuppa@gmail.com inbox (or spam folder)" -ForegroundColor Green
    Write-Host ""
    Write-Host "Now update lib/services/email_service.dart with these credentials!" -ForegroundColor Yellow
}
catch {
    Write-Host ""
    Write-Host "❌ FAILED! Error:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
    Write-Host ""
    Write-Host "Common issues:" -ForegroundColor Yellow
    Write-Host "1. Gmail service not CONNECTED in EmailJS (just created isn't enough!)" -ForegroundColor White
    Write-Host "2. Wrong Service ID - copy from Email Services page" -ForegroundColor White
    Write-Host "3. Wrong Template ID - copy from Email Templates page" -ForegroundColor White
    Write-Host "4. Wrong Public Key - copy from Account page" -ForegroundColor White
    Write-Host ""
    Write-Host "Read EMAILJS_DEBUG_GUIDE.md for detailed instructions!" -ForegroundColor Yellow
}
