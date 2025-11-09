# 🔍 EmailJS 403 Error - Step-by-Step Fix Guide

## ❌ Current Problem

You're getting: **403 Forbidden** error from EmailJS API

This means your credentials are incorrect or the service isn't properly configured.

---

## ✅ Step-by-Step Solution

### **STEP 1: Verify Your EmailJS Account Setup**

1. **Go to EmailJS Dashboard:**
   - https://dashboard.emailjs.com/
   - Login with your account

2. **Check if you have an active service:**
   - Click **"Email Services"** in left menu
   - You should see at least one service (like Gmail)
   - If NO services exist → **Go to STEP 2**
   - If service exists → **Go to STEP 3**

---

### **STEP 2: Create/Connect Email Service (IMPORTANT!)**

**This is the most common issue - Gmail must be connected!**

1. Click **"Email Services"** in left menu
2. Click **"Add New Service"** button
3. Choose **"Gmail"**
4. Click **"Connect Account"**
5. **Sign in with: miningsuppa@gmail.com**
6. Allow EmailJS to access your Gmail
7. Service ID will be shown (like: `service_abc123`)
8. **Copy this Service ID** - this is your REAL service ID!

---

### **STEP 3: Verify Template Exists**

1. Click **"Email Templates"** in left menu
2. Check if `template_yv59tia` exists in the list
3. If it doesn't exist:
   - Click **"Create New Template"**
   - **Copy the Template ID shown** (not `template_yv59tia`)

---

### **STEP 4: Get the CORRECT Credentials**

#### **A. Get Service ID:**
1. Go to **"Email Services"**
2. Click on your Gmail service
3. **Copy the Service ID** (looks like: `service_xxxxxxx`)

#### **B. Get Template ID:**
1. Go to **"Email Templates"**
2. Click on your template
3. **Copy the Template ID** (looks like: `template_xxxxxxx`)

#### **C. Get Public Key (User ID):**
1. Click **"Account"** in left menu (or your profile icon)
2. Go to **"General"** tab
3. Find **"Public Key"** section
4. **Copy the Public Key** (looks like: `aBcDeFgHiJkLmNoPq`)

---

### **STEP 5: Update Your Flutter App**

1. Open the file: `lib/services/email_service.dart`

2. Replace lines 9-11 with YOUR ACTUAL credentials:

```dart
static const String serviceId = 'YOUR_REAL_SERVICE_ID';     // From Email Services page
static const String templateId = 'YOUR_REAL_TEMPLATE_ID';   // From Email Templates page
static const String userId = 'YOUR_REAL_PUBLIC_KEY';        // From Account page
```

3. **Save the file**

4. **IMPORTANT:** Stop your Flutter app and restart:
```bash
# Press 'q' in the terminal to quit the app
flutter run
```

---

### **STEP 6: Test Again in PowerShell**

After getting the CORRECT credentials, test again:

```powershell
$body = @{
  service_id = 'YOUR_REAL_SERVICE_ID'      # Replace with actual Service ID
  template_id = 'YOUR_REAL_TEMPLATE_ID'    # Replace with actual Template ID
  user_id = 'YOUR_REAL_PUBLIC_KEY'         # Replace with actual Public Key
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

Invoke-RestMethod -Uri 'https://api.emailjs.com/api/v1.0/email/send' -Method Post -ContentType 'application/json' -Body $body
```

**Expected Success Response:**
```
OK
```

---

## 🎯 Quick Checklist

- [ ] Logged into EmailJS dashboard
- [ ] **Gmail service is CONNECTED** (not just created - must be connected!)
- [ ] Service ID copied from "Email Services" page
- [ ] Template ID copied from "Email Templates" page
- [ ] Public Key copied from "Account" page
- [ ] All three credentials updated in `email_service.dart`
- [ ] Flutter app restarted
- [ ] PowerShell test returns "OK"

---

## 🔴 Common Mistakes

### **1. Service Not Connected**
❌ You created a service but didn't connect Gmail account
✅ Must click "Connect Account" and sign in with Gmail

### **2. Wrong Template ID**
❌ Using `template_yv59tia` but template doesn't exist
✅ Use the ACTUAL template ID from your EmailJS dashboard

### **3. Old Public Key**
❌ Using a regenerated or wrong public key
✅ Copy fresh from Account → General → Public Key

### **4. Didn't Restart App**
❌ Changed credentials but didn't restart Flutter app
✅ Stop app with 'q' and run `flutter run` again

---

## 📸 Visual Guide (Where to Find Each Credential)

### **Service ID Location:**
```
EmailJS Dashboard
├── Email Services (left menu)
│   └── [Your Gmail Service]
│       └── Service ID: service_xxxxxxx  ← COPY THIS
```

### **Template ID Location:**
```
EmailJS Dashboard
├── Email Templates (left menu)
│   └── [Your Template]
│       └── Template ID: template_xxxxxxx  ← COPY THIS
```

### **Public Key Location:**
```
EmailJS Dashboard
├── Account (top right icon)
│   └── General tab
│       └── Public Key: aBcDeFgHiJkLmNoPq  ← COPY THIS
```

---

## 🆘 Still Not Working?

If you still get 403 error after following all steps:

1. **Delete and recreate the EmailJS service:**
   - Remove the Gmail service
   - Create a brand new one
   - Reconnect Gmail (miningsuppa@gmail.com)
   - Get the NEW service ID

2. **Create a brand new template:**
   - Create new template from scratch
   - Use the default template content
   - Get the NEW template ID

3. **Copy-paste credentials EXACTLY:**
   - No extra spaces
   - No quotes
   - Exact match from dashboard

---

## 📧 Alternative: Use EmailJS Test Feature

Before testing in your app, test directly in EmailJS:

1. Go to **"Email Templates"**
2. Click on your template
3. Click **"Send Test Email"** button
4. Enter: miningsuppa@gmail.com
5. Click **"Send"**

If this works → Problem is in your Flutter app credentials
If this fails → Problem is in EmailJS configuration

---

## ✅ Success Indicator

When it works, PowerShell will show:
```
OK
```

And you'll receive an email at miningsuppa@gmail.com! 📧

---

**Next Step:** Go through STEP 2 above - connect Gmail service properly!

