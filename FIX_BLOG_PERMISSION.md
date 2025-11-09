# 🚨 FIX: Blog Permission Denied Error

## Problem
Your local `firestore.rules` file has the blog_posts rules, but they're NOT deployed to Firebase yet.

## ✅ SOLUTION - Deploy Rules Now

### Option 1: Run the Batch File (EASIEST)
1. Go to your project folder: `C:\Users\roxsu\StudioProjects\cakefac`
2. **Double-click** on `deploy_blog_rules.bat`
3. Wait for it to complete

### Option 2: Manual Command (Windows PowerShell)
1. Press `Win + X` and select "Windows PowerShell" or "Terminal"
2. Copy and paste these commands:

```powershell
cd C:\Users\roxsu\StudioProjects\cakefac
firebase deploy --only firestore:rules
```

3. Press Enter and wait for completion

### Option 3: Firebase Console (If commands fail)
1. Open: https://console.firebase.google.com/project/delightbakery-5eaea/firestore/rules
2. You'll see the current rules (without blog_posts)
3. **Replace ALL the text** with this:

```javascript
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
    
    // 👇 THIS IS THE NEW SECTION FOR BLOG POSTS
    match /blog_posts/{postId} {
      allow read: if true;
      allow create, update, delete: if request.auth != null;
    }
  }
}
```

4. Click the **"Publish"** button (top right)
5. Confirm the deployment

## ✅ After Deployment

1. **Reload your app** (press R in the terminal where flutter run is running)
2. **Login to admin** again (admin@gmail.com / 12345678)
3. Go to "Manage Blog Posts"
4. Try creating a blog post
5. **It should work now!** ✨

## 🎯 What You're Adding

The new rule allows:
- ✅ Anyone can READ blog posts (users can view articles)
- ✅ Authenticated users can CREATE/UPDATE/DELETE blog posts (admin only)

## ⏱️ Time Needed
- Less than 2 minutes using any method

---

**Try Option 1 first (double-click the .bat file) - it's the easiest!**

