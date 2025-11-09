# 📧 Email Notification Setup Guide for Delight Bakery

## 🎯 Overview

Your app now sends automatic email notifications to **miningsuppa@gmail.com** when:
1. ✅ A new cake booking is created
2. ✅ A booking status is updated (Processing → Confirmed → Completed)

---

## 📋 Setup Steps (Choose ONE Method)

### **Method 1: EmailJS (Recommended - FREE & Easy)**

EmailJS is a free service that lets you send emails from your Flutter app without a backend server.

#### **Step 1: Create EmailJS Account**

1. Go to: https://www.emailjs.com/
2. Click **"Sign Up"** (top right)
3. Sign up with Google or create an account
4. Verify your email

#### **Step 2: Add Email Service**

1. After login, click **"Email Services"** in the left menu
2. Click **"Add New Service"**
3. Choose **Gmail** (or any other email provider)
4. Click **"Connect Account"**
5. Sign in with your Gmail account (miningsuppa@gmail.com)
6. Give it a name like "Delight Bakery Notifications"
7. Click **"Create Service"**
8. **Copy the Service ID** (looks like: `service_abc123`)

#### **Step 3: Create Email Template**

1. Click **"Email Templates"** in the left menu
2. Click **"Create New Template"**
3. Set template name: "Booking Notification"
4. In the template editor, use this:

**Subject:**
```
{{subject}}
```

**Content:**
```
{{message}}
```

5. Click **"Save"**
6. **Copy the Template ID** (looks like: `template_xyz789`)

#### **Step 4: Get Your User ID**

1. Click **"Account"** in the left menu
2. Find **"API Keys"** section
3. **Copy your Public Key** (this is your User ID)

#### **Step 5: Update Flutter Code**

1. Open: `lib/services/email_service.dart`
2. Replace these values (around line 9-11):

```dart
static const String serviceId = 'YOUR_SERVICE_ID';     // Replace with your Service ID
static const String templateId = 'YOUR_TEMPLATE_ID';   // Replace with your Template ID
static const String userId = 'YOUR_USER_ID';           // Replace with your Public Key
```

**Example:**
```dart
static const String serviceId = 'service_abc123';
static const String templateId = 'template_xyz789';
static const String userId = 'xK8hP2mN5tY9wQ1r';
```

3. **Save the file**

---

### **Method 2: Gmail SMTP (Alternative)**

If you prefer using Gmail directly, you can use SMTP. However, this requires enabling "Less secure app access" or creating an App Password.

#### **Step 1: Enable Gmail App Password**

1. Go to: https://myaccount.google.com/
2. Click **"Security"**
3. Enable **"2-Step Verification"** (if not already enabled)
4. Search for **"App passwords"**
5. Create a new app password for "Mail"
6. **Copy the 16-character password**

#### **Step 2: Update Code for SMTP**

Replace the content of `lib/services/email_service.dart` with SMTP implementation (I can provide this if you choose this method).

---

## 🚀 Testing Email Notifications

### **Test 1: New Booking Email**

1. **Run your Flutter app:**
   ```bash
   flutter run
   ```

2. **Register/Login as a user**

3. **Go to User Dashboard**

4. **Click on any cake**

5. **Click "Book Now"**

6. **Fill the booking form:**
   - Full Name: Test Customer
   - Phone: 1234567890
   - Date: Tomorrow
   - Description: Test booking

7. **Click "Submit Booking"**

8. **Check the admin email (miningsuppa@gmail.com)**
   - You should receive an email with booking details! 📧

### **Test 2: Status Update Email**

1. **Login as Admin** (admin@gmail.com / 12345678)

2. **Click "Manage Customer Orders"**

3. **Find a booking and click "Confirmed"**

4. **Check the admin email again**
   - You should receive a status update email! 📧

---

## 📊 Email Content Preview

### **New Booking Email:**

```
Subject: 🎂 New Cake Booking - Chocolate Cake

═══════════════════════════════════════
📋 BOOKING DETAILS
═══════════════════════════════════════

Booking ID: abc123xyz
Status: PROCESSING

═══════════════════════════════════════
🧁 CAKE INFORMATION
═══════════════════════════════════════

Cake Name: Chocolate Cake
Price: $25.99

═══════════════════════════════════════
👤 CUSTOMER INFORMATION
═══════════════════════════════════════

Customer Name: John Doe
Phone Number: 1234567890
Email: customer@email.com

═══════════════════════════════════════
📅 DELIVERY INFORMATION
═══════════════════════════════════════

Delivery Date: December 15, 2025

═══════════════════════════════════════
📝 SPECIAL REQUESTS
═══════════════════════════════════════

Please add "Happy Birthday" message

═══════════════════════════════════════
```

---

## 🔍 Troubleshooting

### **Problem 1: No emails received**

**Check:**
- ✅ EmailJS credentials are correct
- ✅ Internet connection is working
- ✅ Check spam/junk folder
- ✅ Flutter console shows no errors

**Solution:**
```bash
# Check Flutter console for errors
# Look for: "✅ Email notification sent successfully"
# Or: "❌ Failed to send email"
```

### **Problem 2: "Failed to send email: 403"**

**Cause:** Invalid EmailJS credentials

**Solution:**
- Double-check Service ID, Template ID, and User ID
- Make sure you copied them correctly (no extra spaces)

### **Problem 3: Emails go to spam**

**Solution:**
- Add sender email to contacts
- Mark email as "Not Spam"
- EmailJS emails may initially go to spam

---

## 💰 EmailJS Free Tier Limits

- **200 emails per month** (FREE)
- More than enough for a small bakery
- If you need more, upgrade to paid plan ($10/month for 1000 emails)

---

## 🔐 Security Note

The email credentials in the code are **public keys** (not passwords), so it's safe to include them in your Flutter app. However, for production apps, consider using Firebase Cloud Functions for better security.

---

## ✅ Success Checklist

- [ ] EmailJS account created
- [ ] Gmail service connected
- [ ] Email template created
- [ ] Service ID, Template ID, and User ID copied
- [ ] `email_service.dart` updated with credentials
- [ ] App restarted with `flutter run`
- [ ] Test booking created
- [ ] Email received at miningsuppa@gmail.com ✉️

---

## 🎉 Next Steps

Once email notifications are working:
1. Test all booking flows
2. Test status updates (Processing → Confirmed → Completed)
3. Verify all emails arrive at miningsuppa@gmail.com
4. Customize email templates in EmailJS dashboard

---

## 📞 Need Help?

If you have issues:
1. Check Flutter console for error messages
2. Verify EmailJS dashboard shows email activity
3. Check EmailJS logs for delivery status

---

**Your admin will now receive instant email notifications for every cake booking! 🎂📧**

