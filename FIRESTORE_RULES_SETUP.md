# 🔥 Firestore Security Rules Setup - Fix Permission Denied Error

## ❌ Problem
You're getting: **"permission denied! The caller does not have permission to execute the specified operation"**

This happens because Firestore has default security rules that block all read/write operations.

---

## ✅ Solution: Update Firestore Rules

### Method 1: Using Firebase Console (EASIEST - DO THIS NOW!)

1. **Go to Firebase Console**
   - Open: https://console.firebase.google.com/
   - Select your project: **DelightBakery** (delightbakery-5eaea)

2. **Navigate to Firestore Database**
   - Click **"Firestore Database"** in the left sidebar
   - If you haven't created it yet, click **"Create database"**
   - Choose **"Start in test mode"** (for development)
   - Select a location (any nearby region)
   - Click **"Enable"**

3. **Update Security Rules**
   - Click on the **"Rules"** tab at the top
   - You'll see the current rules (probably very restrictive)
   - **Replace ALL the rules** with the following:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    
    // Cakes collection - Allow all users to read, allow writes for development
    match /cakes/{cakeId} {
      allow read: if true;
      allow write: if true;  // For now, allow all writes (we'll secure this later)
    }
    
    // Bookings collection - Users can create and read their own bookings
    match /bookings/{bookingId} {
      allow read: if true;  // Allow all to read (admin needs to see all bookings)
      allow create: if request.auth != null;  // Only authenticated users can create bookings
      allow update, delete: if request.auth != null;  // Only authenticated users can modify
    }
    
    // Users collection - Allow users to read/write their own user data
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

4. **Click "Publish"** button
5. **Wait 30 seconds** for rules to propagate

---

## 🔐 Better Rules (After Testing)

Once your app is working, use these more secure rules:

```javascript
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    
    // Cakes collection
    match /cakes/{cakeId} {
      // Anyone can read cakes (for user dashboard)
      allow read: if true;
      
      // Only authenticated users can write (admin check would be in app logic)
      allow create, update, delete: if request.auth != null;
    }
    
    // Bookings collection
    match /bookings/{bookingId} {
      // Users can read their own bookings, or all if authenticated (for admin)
      allow read: if request.auth != null;
      
      // Users can only create bookings for themselves
      allow create: if request.auth != null && request.auth.uid == request.resource.data.userId;
      
      // Users can update/delete only their own bookings
      allow update, delete: if request.auth != null && request.auth.uid == resource.data.userId;
    }
    
    // Users collection
    match /users/{userId} {
      // Users can only read/write their own data
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
  }
}
```

---

## 📋 Step-by-Step Visual Guide

### Step 1: Open Firebase Console
```
https://console.firebase.google.com/
```

### Step 2: Select Your Project
- Look for **"DelightBakery"** or **"delightbakery-5eaea"**
- Click on it

### Step 3: Create/Open Firestore Database
- Left sidebar → **Build** → **Firestore Database**
- If button says "Create database", click it:
  - Mode: **"Start in test mode"** ✅
  - Location: Choose closest region
  - Click **"Enable"**

### Step 4: Update Rules
- Click **"Rules"** tab (next to "Data", "Indexes", "Usage")
- Delete everything in the editor
- Paste the rules from above
- Click **"Publish"**

### Step 5: Verify
- You should see: "Last updated: just now"
- Status should show as "Published"

---

## 🧪 Test Your Setup

After updating rules:

1. **Restart your Flutter app** (hot restart won't work)
   ```
   Press 'R' in terminal or stop and run again
   ```

2. **Try adding a cake:**
   - Login as admin: `admin@gmail.com` / `12345678`
   - Click "Add Cake"
   - Fill in:
     - Name: "Test Cake"
     - Price: "10.99"
     - Image URL: `https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=800`
   - Click "Add"

3. **Check if it works:**
   - You should see: "Cake added successfully!" ✅
   - The cake should appear in the list

4. **Test bookings:**
   - Login as a regular user
   - Try to create a booking
   - Check if you can only see your own bookings

---

## 🔍 Verify in Firebase Console

After adding a cake:

1. Go to Firebase Console → Firestore Database
2. Click **"Data"** tab
3. You should see a **"cakes"** collection
4. Click on it to see your cake documents

Each cake should have:
- `id` (string)
- `name` (string)
- `price` (number)
- `imageUrl` (string)
- `createdAt` (timestamp)

---

## ⚠️ Common Issues

### Issue 1: Rules not taking effect
**Solution:** Wait 30-60 seconds after publishing, then restart your app

### Issue 2: Still getting permission error
**Solution:** 
- Make sure you clicked "Publish" button
- Check the rules are exactly as shown above
- Clear app data and restart

### Issue 3: "Firestore is not enabled"
**Solution:** You need to create the Firestore database first (Step 3 above)

---

## 🎯 Quick Checklist

- [ ] Opened Firebase Console
- [ ] Selected DelightBakery project
- [ ] Created Firestore Database (test mode)
- [ ] Updated security rules
- [ ] Clicked "Publish"
- [ ] Waited 30 seconds
- [ ] Restarted Flutter app
- [ ] Tested adding a cake
- [ ] Success! ✅

---

## 📞 Still Having Issues?

If you're still getting errors:

1. **Check Firebase Console Logs:**
   - Firebase Console → Firestore → Usage tab
   - Look for error messages

2. **Verify Authentication:**
   - Firebase Console → Authentication
   - Make sure Email/Password is enabled

3. **Check Flutter Console:**
   - Look for detailed error messages
   - Share the full error for more help

---

## 🚀 After Fixing

Once this works:
- Admin can add/edit/delete cakes ✅
- Users can view all cakes ✅
- Data syncs in real-time ✅
- Everyone is happy! 🎂

---

**Go fix those Firestore rules now! It takes only 2 minutes! 🔥**
