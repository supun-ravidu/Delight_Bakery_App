# Image Upload Setup Guide

## ✅ What's Been Added:

1. **Image Picker Package**: Select JPG/PNG images from gallery or camera
2. **Firebase Storage**: Upload images to Firebase cloud storage
3. **Image Upload Service**: Handles image picking and uploading
4. **Updated Admin Dashboard**: Now has image selection buttons

## 🔧 Firebase Storage Setup (Required):

### Step 1: Enable Firebase Storage

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select your project: **DelightBakery**
3. Click **"Storage"** in the left sidebar (or Build → Storage)
4. Click **"Get started"**
5. A dialog will appear about security rules
6. Click **"Next"**
7. Choose your Cloud Storage location (same as Firestore, e.g., `asia-southeast1`)
8. Click **"Done"**

### Step 2: Update Storage Rules (For Testing)

1. In Firebase Storage, click on the **"Rules"** tab
2. Replace the rules with:

```
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /{allPaths=**} {
      allow read: if true;  // Anyone can read
      allow write: if true; // Anyone can write (for testing only)
    }
  }
}
```

3. Click **"Publish"**

**Note**: For production, you should secure these rules!

### Step 3: Install Dependencies

Run this command in PowerShell:

```powershell
cd C:\Users\roxsu\StudioProjects\cakefac
flutter pub get
```

### Step 4: Update Android Permissions

The permissions are already in your AndroidManifest.xml, but verify you have:
- Camera permission
- Storage/Photo permission

## 🚀 How to Use:

### For Admin:

1. **Hot Reload** the app (press `R` in terminal)
2. Login as admin (admin@gmail.com / 12345678)
3. Click **"+ Add Cake"** button
4. Fill in Cake Name and Price
5. Click **"Select Image (JPG/PNG)"** button
6. Choose:
   - **Gallery**: Pick from your device photos
   - **Camera**: Take a new photo
7. Selected image will preview in the dialog
8. Click **"Add"** button
9. Image will be uploaded to Firebase Storage automatically
10. Users will see the uploaded image immediately!

### Features:

✅ **Select from Gallery**: Choose existing JPG/PNG photos
✅ **Take Photo**: Use camera to capture new photos  
✅ **Image Preview**: See selected image before uploading
✅ **Image Compression**: Images are compressed to 85% quality
✅ **Auto Upload**: Images upload to Firebase Storage automatically
✅ **Fallback to URL**: Can still use image URLs if preferred
✅ **Real-time Sync**: Users see new cakes immediately

## 📱 Testing:

1. Make sure Firebase Storage is enabled
2. Run `flutter pub get`
3. Hot restart your app: Press `R` in terminal
4. Go to Admin Dashboard
5. Add a cake with an image from gallery
6. Check that it appears in User Dashboard

## 🔍 Verify in Firebase Console:

After uploading an image:
1. Go to Firebase Console → **Storage**
2. You should see a **"cake_images"** folder
3. Click on it to see uploaded images
4. Images are named with timestamp + cake name

## 🎨 Image Format Support:

- ✅ JPG/JPEG files
- ✅ PNG files
- ✅ Images are resized to max 1800x1800 pixels
- ✅ Quality compressed to 85% to save space

Ready to test! 🎉

