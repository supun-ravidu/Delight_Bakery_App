# 🎂 Delight Bakery - Admin Guide

## 🔐 Admin Login Credentials

- **Email**: `admin@gmail.com`
- **Password**: `12345678`

---

## 📋 How to Use Admin Dashboard

### Step 1: Login as Admin

1. Open the app
2. Click **"Admin Login"** button on the registration page
3. Enter admin credentials:
   - Email: `admin@gmail.com`
   - Password: `12345678`
4. Click **"Sign In as Admin"**

### Step 2: Add a New Cake

1. In the Admin Dashboard, click the **"+ Add Cake"** button (bottom right)
2. A dialog will appear with three fields:
   - **Cake Name**: Enter the name of the cake (e.g., "Chocolate Cake")
   - **Price ($)**: Enter the price (e.g., "25.99")
   - **Image URL**: Enter a valid image URL (must start with http:// or https://)
3. The image will preview automatically if the URL is valid
4. Click **"Add"** button to save the cake

### Step 3: Edit a Cake

1. In the cake list, find the cake you want to edit
2. Click the **Edit icon** (pencil) on the right side
3. Modify the fields as needed
4. Click **"Update"** to save changes

### Step 4: Delete a Cake

1. In the cake list, find the cake you want to delete
2. Click the **Delete icon** (trash) on the right side
3. Confirm the deletion in the popup dialog
4. The cake will be removed from the database

### Step 5: Logout

1. Click the **Logout icon** in the top-right corner of the app bar
2. You'll be redirected to the registration page

---

## 🖼️ Finding Image URLs

You can use these sources for cake images:

### Option 1: Google Images
1. Search for "cake" on Google Images
2. Right-click on an image → "Open image in new tab"
3. Copy the URL from the address bar
4. Paste into the "Image URL" field

### Option 2: Free Image Sites
- **Unsplash**: https://unsplash.com/s/photos/cake
- **Pexels**: https://www.pexels.com/search/cake/
- **Pixabay**: https://pixabay.com/images/search/cake/

Click on any image → Copy the image URL

### Sample Image URLs (Ready to Use):

```
https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=800
https://images.unsplash.com/photo-1588195538326-c5b1e9f80a1b?w=800
https://images.unsplash.com/photo-1464349095431-e9a21285b5f3?w=800
https://images.unsplash.com/photo-1586985289688-ca3cf47d3e6e?w=800
https://images.unsplash.com/photo-1563729784474-d77dbb933a9e?w=800
```

---

## 👥 User View

When users log in:
- They will see **all cakes** added by the admin
- Cakes are displayed in a **beautiful grid layout**
- Users can click on any cake to see details
- The user's name appears in the **app bar**

---

## 🔥 Firebase Integration

All cakes are stored in **Firebase Firestore** under the collection: `cakes`

Each cake document contains:
- `id`: Unique identifier
- `name`: Cake name
- `price`: Cake price (number)
- `imageUrl`: Image URL (string)
- `createdAt`: Timestamp when created

---

## ✅ Features Summary

### Admin Features:
- ✅ Secure admin login
- ✅ Add cakes with name, price, and image URL
- ✅ View all cakes in a list
- ✅ Edit existing cakes
- ✅ Delete cakes
- ✅ Real-time database sync
- ✅ Image preview before adding
- ✅ Beautiful UI with gradient design

### User Features:
- ✅ Register with email & password
- ✅ Login with credentials
- ✅ View all cakes in grid layout
- ✅ See cake details (image, name, price)
- ✅ User name displayed in app bar
- ✅ Logout functionality

---

## 🎨 Color Scheme

The app uses a bakery-friendly color palette:
- **Primary**: Pink (#D81B60) - Represents sweetness
- **Secondary**: Orange - Warm and inviting
- **Accent**: Purple - Professional admin panel

---

## 🚀 Quick Start

1. **Run the app**: `flutter run`
2. **Admin Login**: Use `admin@gmail.com` / `12345678`
3. **Add cakes**: Click "+" button and fill in details
4. **Users can register**: Regular users create accounts
5. **Everyone sees the cakes**: Real-time sync across all devices

---

## 📱 Tested On

- ✅ Android Emulator
- ✅ Real Android Devices
- ✅ iOS Simulator (if configured)

---

## 🛠️ Troubleshooting

### Issue: Can't add cakes
**Solution**: Make sure Firebase Firestore is enabled in your Firebase Console

### Issue: Images not loading
**Solution**: Check that the image URL is valid and starts with https://

### Issue: Login not working
**Solution**: Make sure Firebase Authentication is enabled with Email/Password provider

---

## 📞 Support

For issues or questions, check:
1. Firebase Console → Firestore Database (check if cakes are being saved)
2. Firebase Console → Authentication (check if users are registered)
3. Flutter console for error messages

---

**Enjoy managing your Delight Bakery! 🎂✨**

