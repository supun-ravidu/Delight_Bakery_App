# 🔥 Firebase Setup Guide for Delight Bakery App

## ✅ What's Already Done

I've configured your Flutter app with:
- ✅ Firebase dependencies in `pubspec.yaml`
- ✅ Firebase authentication service
- ✅ User model and provider for state management
- ✅ Updated login and register pages
- ✅ User dashboard with user name in AppBar
- ✅ Android Gradle files configured for Firebase
- ✅ Firebase options template file

## 📋 Step-by-Step Firebase Setup

### Step 1: Install Flutter Dependencies

Open Command Prompt or PowerShell and run:

```bash
cd C:\Users\roxsu\StudioProjects\cakefac
flutter pub get
```

### Step 2: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project" or "Create a project"
3. Enter project name: **Delight-Bakery** (or any name you prefer)
4. Click "Continue"
5. Disable Google Analytics (optional for this project)
6. Click "Create project"
7. Wait for project creation, then click "Continue"

### Step 3: Add Android App to Firebase

1. In Firebase Console, click the **Android icon** to add Android app
2. Enter the following details:
   - **Android package name**: `com.example.cakefac`
   - **App nickname**: Delight Bakery (optional)
   - **Debug signing certificate SHA-1**: (Skip for now, can add later)
3. Click "Register app"

### Step 4: Download google-services.json

1. Click "Download google-services.json"
2. Save the file
3. Copy `google-services.json` to:
   ```
   C:\Users\roxsu\StudioProjects\cakefac\android\app\
   ```
   (Make sure it's in the `app` folder, not just `android` folder!)

### Step 5: Enable Email/Password Authentication

1. In Firebase Console, go to **"Authentication"** from left sidebar
2. Click **"Get started"**
3. Click on **"Sign-in method"** tab
4. Click on **"Email/Password"**
5. Toggle **"Enable"** switch ON
6. Click **"Save"**

### Step 6: Set up Firestore Database (Optional but Recommended)

1. In Firebase Console, go to **"Firestore Database"** from left sidebar
2. Click **"Create database"**
3. Select **"Start in test mode"** (for development)
4. Click "Next"
5. Choose your Cloud Firestore location (select closest to you)
6. Click "Enable"

### Step 7: Configure Firebase Options (EASIEST METHOD)

**Option A: Using FlutterFire CLI (Recommended)**

1. Install Firebase CLI:
   ```bash
   npm install -g firebase-tools
   ```

2. Login to Firebase:
   ```bash
   firebase login
   ```

3. Install FlutterFire CLI:
   ```bash
   dart pub global activate flutterfire_cli
   ```

4. Configure Firebase for Flutter:
   ```bash
   cd C:\Users\roxsu\StudioProjects\cakefac
   flutterfire configure
   ```
   - Select your Firebase project
   - Select platforms (Android, iOS, etc.)
   - This will automatically generate `firebase_options.dart` with correct values

**Option B: Manual Configuration**

If you prefer manual setup, you need to update `lib/firebase_options.dart`:

1. In Firebase Console, click the **gear icon** ⚙️ next to "Project Overview"
2. Click "Project settings"
3. Scroll down to "Your apps" section
4. You'll see your Android app listed
5. Copy the values and update `lib/firebase_options.dart`:
   - Replace `YOUR_ANDROID_API_KEY` with `apiKey`
   - Replace `YOUR_ANDROID_APP_ID` with `appId`
   - Replace `YOUR_MESSAGING_SENDER_ID` with `messagingSenderId`
   - Replace `YOUR_PROJECT_ID` with `projectId`

### Step 8: Test the App

1. Make sure an Android emulator is running or device is connected
2. Run the app:
   ```bash
   cd C:\Users\roxsu\StudioProjects\cakefac
   flutter run
   ```

3. Try to register a new user:
   - Click "Sign Up"
   - Fill in the registration form
   - Click "Create Account"

4. After successful registration, you should:
   - Be automatically logged in
   - See the User Dashboard
   - Your name should appear in the AppBar

5. Try logging out and logging in again

### Step 9: Verify in Firebase Console

1. Go to Firebase Console > Authentication > Users
2. You should see your registered user(s)
3. Go to Firestore Database > Data
4. You should see a `users` collection with user documents

## 🐛 Common Issues & Solutions

### Issue 1: "google-services.json not found"
**Solution**: Make sure the file is in `android/app/` folder, not `android/`

### Issue 2: "Firebase not initialized"
**Solution**: Make sure you ran `flutter pub get` after adding dependencies

### Issue 3: Build fails with Gradle error
**Solution**: 
- Delete `android/.gradle` folder
- Run: `cd android && ./gradlew clean && cd ..`
- Run: `flutter clean`
- Run: `flutter pub get`
- Try building again

### Issue 4: "Minimum SDK version error"
**Solution**: Already fixed! minSdk is set to 21 in build.gradle.kts

### Issue 5: Can't see user data in dashboard
**Solution**: Check Firestore rules. For development, use:
```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.auth != null;
    }
  }
}
```

## 📱 App Features Now Available

### Login Page
- Email/Password authentication
- Password visibility toggle
- Remember me checkbox
- Forgot password (UI ready)
- Social login buttons (UI ready, can implement later)

### Register Page
- User registration with Firebase
- Stores user data in Firestore:
  - Full Name
  - Email
  - Phone Number
  - Created At timestamp
- Password validation
- Terms & Conditions checkbox

### User Dashboard
- **User name displayed in AppBar** ✨
- Welcome card with bakery branding
- Account information cards:
  - Full Name
  - Email
  - Phone Number
- Cake gallery (placeholder - ready to implement)
- Logout functionality

## 🚀 Next Steps

After Firebase is set up, you can:
1. Implement actual cake listings (integrate with Firestore)
2. Add admin panel for managing cakes
3. Implement cake details page
4. Add shopping cart functionality
5. Implement order system
6. Add push notifications
7. Implement forgot password functionality

## 📞 Need Help?

If you encounter any issues:
1. Check the error messages in the console
2. Verify `google-services.json` is in the correct location
3. Make sure Firebase Authentication is enabled
4. Check that you ran `flutter pub get`

## 🎉 You're All Set!

Once you complete these steps, your Delight Bakery app will have:
- ✅ Working user registration
- ✅ Working user login
- ✅ User data stored in Firestore
- ✅ User name displayed in dashboard
- ✅ Secure authentication
- ✅ Beautiful UI with pink/orange bakery theme

Enjoy building your bakery app! 🎂

