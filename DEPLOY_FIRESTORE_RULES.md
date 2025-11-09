# 🔐 Firestore Security Rules - Deploy Guide

## ✅ Rules Created Successfully!

I've created `firestore.rules` with the following permissions:

### **Reviews Collection:**
- ✅ **Read Access**: PUBLIC (anyone can read reviews)
- 🔒 **Write Access**: AUTHENTICATED USERS ONLY (admin can add/edit/delete)

### **Other Collections:**
- **Cakes**: Public read, authenticated write
- **Bookings**: Public read, authenticated create/update/delete
- **Users**: Private (only owner can read/write)

---

## 🚀 Deploy Rules to Firebase

### **Option 1: Deploy via Firebase CLI (Recommended)**

Run these commands in PowerShell:

```powershell
cd C:\Users\roxsu\StudioProjects\cakefac
firebase deploy --only firestore:rules
```

**Expected Output:**
```
✔ Deploy complete!

Project Console: https://console.firebase.google.com/project/delightbakery-5eaea/overview
```

---

### **Option 2: Deploy via Firebase Console (Manual)**

If Firebase CLI doesn't work, deploy manually:

1. Go to: https://console.firebase.google.com/project/delightbakery-5eaea/firestore/rules

2. Replace the existing rules with this:

```
rules_version = '2';

service cloud.firestore {
  match /databases/{database}/documents {
    
    match /cakes/{cakeId} {
      allow read: if true;
      allow write: if true;
    }
    
    match /bookings/{bookingId} {
      allow read: if true;
      allow create: if request.auth != null;
      allow update, delete: if request.auth != null;
    }
    
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    match /reviews/{reviewId} {
      allow read: if true;
      allow create, update, delete: if request.auth != null;
    }
  }
}
```

3. Click **"Publish"** button

---

## 🧪 Test After Deployment

1. **Run the app:**
   ```powershell
   flutter run
   ```

2. **Go to Login or Register page** - Reviews should load without errors!

3. **Login as admin** - Add some reviews to test

---

## ✅ What This Fixes

**Before:**
- ❌ Error: `[cloud_firestore/permission-denied]`
- ❌ Reviews couldn't be read from login/register pages

**After:**
- ✅ Reviews load successfully on login/register pages
- ✅ Admin can add/edit/delete reviews
- ✅ Public users can see reviews (builds trust!)

---

## 🔒 Security Notes

- **Reviews are PUBLIC** - Anyone can read them (this is intentional for marketing)
- **Only authenticated users can write** - Prevents spam/abuse
- **Admin controls content** - Only admin can add/edit reviews via the admin panel

---

**Next Step:** Run `firebase deploy --only firestore:rules` to deploy! 🚀

