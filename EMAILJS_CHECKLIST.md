# ✅ EmailJS Setup Checklist - Fix 403 Error

## 🎯 Your Current Problem
**Error:** 403 Forbidden when testing EmailJS
**Cause:** Incorrect credentials OR Gmail not connected

---

## 📋 Step-by-Step Checklist

### ☐ **STEP 1: Login to EmailJS**
- Go to: https://dashboard.emailjs.com/
- Login with your EmailJS account

---

### ☐ **STEP 2: Connect Gmail Service (MOST IMPORTANT!)**

**This is where most people fail!**

1. Click **"Email Services"** in the left sidebar
2. Do you see a service listed?
   - [ ] **YES** → Go to step 3
   - [ ] **NO** → Continue below

3. **If NO service exists:**
   - Click **"Add New Service"**
   - Choose **"Gmail"**
   - Click **"Connect Account"**
   - Sign in with: **miningsuppa@gmail.com**
   - Allow EmailJS access
   - Click **"Create Service"**

4. **If service exists but shows "Not Connected":**
   - Click on the service
   - Click **"Connect Account"**
   - Sign in with: **miningsuppa@gmail.com**
   - Allow EmailJS access

5. **Verify it says "Connected"** with a green checkmark ✓

6. **Copy your Service ID:**
   ```
   Service ID: service_____________
   ```
   Write it here: ___________________________

---

### ☐ **STEP 3: Create/Verify Email Template**

1. Click **"Email Templates"** in the left sidebar
2. Do you see a template named `template_yv59tia`?
   - [ ] **YES** → Copy its ID
   - [ ] **NO** → Create a new one

3. **To create a new template:**
   - Click **"Create New Template"**
   - Template Name: "Delight Bakery Booking"
   - In the template editor:
     - **To Email:** `{{to_email}}`
     - **Subject:** `{{subject}}`
     - **Content/Body:** `{{message}}`
   - Click **"Save"**

4. **Copy your Template ID:**
   ```
   Template ID: template_____________
   ```
   Write it here: ___________________________

---

### ☐ **STEP 4: Get Your Public Key**

1. Click your **profile icon** (top right corner)
2. Click **"Account"**
3. Go to **"General"** tab
4. Find **"Public Key"** section
5. Click **"Copy"** button

6. **Copy your Public Key:**
   ```
   Public Key: ___________________________
   ```
   Write it here: ___________________________

---

### ☐ **STEP 5: Test with PowerShell**

1. Open the file: `test_emailjs.ps1`
2. Replace the credentials at the top:
   ```powershell
   $serviceId = 'YOUR_SERVICE_ID'      # From Step 2
   $templateId = 'YOUR_TEMPLATE_ID'    # From Step 3
   $publicKey = 'YOUR_PUBLIC_KEY'      # From Step 4
   ```

3. Open PowerShell and run:
   ```powershell
   cd C:\Users\roxsu\StudioProjects\cakefac
   .\test_emailjs.ps1
   ```

4. **Expected result:**
   ```
   ✅ SUCCESS! Email sent successfully!
   ```

5. **Check your email:**
   - Go to: miningsuppa@gmail.com
   - Check inbox (or spam folder)
   - You should see a test email! 📧

---

### ☐ **STEP 6: Update Flutter App**

1. Open: `lib/services/email_service.dart`

2. Find lines 19-21 and replace:
   ```dart
   static const String serviceId = 'YOUR_SERVICE_ID';      // From Step 2
   static const String templateId = 'YOUR_TEMPLATE_ID';    // From Step 3
   static const String userId = 'YOUR_PUBLIC_KEY';         // From Step 4
   ```

3. **Save the file**

4. **Restart your Flutter app:**
   ```bash
   # In the terminal running Flutter, press 'q' to quit
   # Then run again:
   flutter run
   ```

---

### ☐ **STEP 7: Test in Flutter App**

1. **Open the app** on your emulator/device
2. **Register/Login as a user**
3. **Book a cake:**
   - Go to User Dashboard
   - Click on any cake
   - Click "Book Now"
   - Fill the form and submit

4. **Check Flutter console:**
   - Look for: `✅ Email notification sent successfully`

5. **Check email:**
   - Go to: miningsuppa@gmail.com
   - You should receive booking details! 🎂📧

---

## 🔴 Common Issues & Solutions

### Issue 1: "403 Forbidden" in PowerShell
**Cause:** Wrong credentials or Gmail not connected
**Solution:** 
- Verify Gmail is CONNECTED (step 2)
- Re-copy all credentials from dashboard
- Make sure no extra spaces when copying

### Issue 2: "Template not found"
**Cause:** Template ID doesn't exist
**Solution:**
- Go to Email Templates
- Copy the EXACT template ID
- Or create a new template and use its ID

### Issue 3: "Invalid public key"
**Cause:** Wrong or old public key
**Solution:**
- Go to Account → General
- Copy the current public key
- If regenerated, use the new one

### Issue 4: PowerShell test works but Flutter doesn't
**Cause:** Flutter app not restarted
**Solution:**
- Press 'q' to quit Flutter app
- Run `flutter run` again

---

## ✅ Final Verification

- [ ] PowerShell test returns "OK" or "SUCCESS"
- [ ] Email received at miningsuppa@gmail.com from PowerShell test
- [ ] Credentials updated in `lib/services/email_service.dart`
- [ ] Flutter app restarted
- [ ] Test booking created in app
- [ ] Email received from app booking

---

## 🎉 Success Criteria

When everything works:
1. ✅ PowerShell test succeeds
2. ✅ Test email arrives at miningsuppa@gmail.com
3. ✅ Booking from app sends email
4. ✅ Status updates send email
5. ✅ No 403 errors in console

---

## 📞 Still Having Issues?

If you still get 403 error after following ALL steps:

1. **Screenshot your EmailJS dashboard:**
   - Email Services page (showing connected Gmail)
   - Email Templates page (showing your template)
   - Account page (showing public key)

2. **Check EmailJS free tier limits:**
   - Login to EmailJS
   - Check if you've exceeded 200 emails/month
   - If yes, upgrade or wait for next month

3. **Try the EmailJS test feature:**
   - Go to Email Templates
   - Click your template
   - Click "Send Test Email"
   - If this fails, the problem is in EmailJS setup

---

**Next Action:** Go to Step 1 and work through each checkbox! 🚀

