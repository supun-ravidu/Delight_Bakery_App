# 📍 How to Add Your Bakery Location

## Your Google Maps Link:
https://maps.app.goo.gl/MzRtsrB1MJw8b3K28

---

## 🎯 Step 1: Get Your Exact Coordinates

### Method 1: From Your Google Maps Link (Easiest)
1. Open your Google Maps link: https://maps.app.goo.gl/MzRtsrB1MJw8b3K28
2. Once the map opens, the URL will change to show the full address
3. Look in the URL bar - you'll see something like:
   ```
   https://www.google.com/maps/place/.../@LATITUDE,LONGITUDE,17z/...
   ```
4. Copy the numbers after the `@` symbol (before the `z`)
   - Example: `@6.9271,79.8612` means:
     - Latitude: `6.9271`
     - Longitude: `79.8612`

### Method 2: Right-Click on the Map
1. Open your Google Maps link
2. Right-click on the exact spot of your bakery
3. Click "What's here?" from the menu
4. At the bottom, you'll see coordinates like: `6.9271, 79.8612`

---

## 🔧 Step 2: Update Your App

### Option A: Through the App (When Firebase Rules are Deployed)
1. Run your app: `flutter run`
2. Login as **admin** (admin@gmail.com / 12345678)
3. Click **"Delivery Settings"** button (red button with delivery icon)
4. Fill in:
   - **Bakery Name**: Delight Bakery
   - **Address**: [Your actual address from the map]
   - **Latitude**: [The number you copied - first number]
   - **Longitude**: [The number you copied - second number]
   - **Phone**: Your bakery phone number
5. Click **"Save Settings"**

### Option B: Update the Code (Backup Method)
If Firebase isn't working yet, update the default coordinates:

Open: `lib/models/delivery_settings.dart`

Find this section (around line 105):
```dart
factory DeliverySettings.defaultSettings() {
  return DeliverySettings(
    id: 'default',
    bakeryName: 'Delight Bakery',
    bakeryAddress: 'Your Bakery Address Here',  // ← UPDATE THIS
    bakeryLatitude: 6.9271,  // ← UPDATE THIS (from your map)
    bakeryLongitude: 79.8612,  // ← UPDATE THIS (from your map)
    bakeryPhone: '+94 77 123 4567',  // ← UPDATE THIS
```

Replace with your actual:
- Address (from Google Maps)
- Latitude (first number)
- Longitude (second number)
- Phone number

---

## ✨ What You Get:

### 1. **User Dashboard** - New "Find Our Bakery 📍" Button
- Users can tap the **blue button** to see:
  - 📍 Map with your bakery location
  - 📞 Call bakery directly
  - 🗺️ Get directions in Google Maps
  - ⏰ Business hours
  - 📝 Pickup instructions

### 2. **Booking Flow**
- When users book a cake, they see:
  - **Delivery option** with your location on map
  - **Distance calculation** from their location
  - **Delivery fee** automatically calculated

### 3. **Admin Dashboard**
- Click **"Delivery Settings"** to:
  - Configure bakery location
  - Preview on map
  - Set delivery radius (10km default)
  - Manage business hours

---

## 🚀 Step 3: Deploy Firebase Rules (IMPORTANT!)

Before the admin can save settings, deploy the rules:

```cmd
cd C:\Users\roxsu\StudioProjects\cakefac
firebase deploy --only firestore:rules
```

Or double-click: **`deploy_firestore_rules.bat`**

---

## 📱 Step 4: Test It!

### As User:
1. Open app
2. Click **"Find Our Bakery 📍"** button (blue button)
3. See your bakery on the map!
4. Tap "Get Directions" → Opens Google Maps with route
5. Tap "Call Bakery" → Calls your phone number

### As Admin:
1. Login as admin
2. Click **"Delivery Settings"** (red button)
3. Update location details
4. Click "Preview on Map" to verify
5. Save settings

---

## 🎯 Quick Example:

Let's say your Google Maps link shows:
```
Location: Colombo Bakery
Address: 456 Galle Road, Colombo 03, Sri Lanka
Coordinates: 6.9176, 79.8562
Phone: +94 77 999 8888
```

You would update to:
```dart
bakeryName: 'Delight Bakery',
bakeryAddress: '456 Galle Road, Colombo 03, Sri Lanka',
bakeryLatitude: 6.9176,
bakeryLongitude: 79.8562,
bakeryPhone: '+94 77 999 8888',
```

---

## ✅ What's Already Set Up:

✅ Google Maps API Key added (AIzaSyBrN5VaWoa98J1xJeGkhWCuh4ELMAiLfqs)
✅ New screen: `BakeryLocationScreen` - Shows your bakery beautifully
✅ User Dashboard: Blue button "Find Our Bakery 📍"
✅ Admin Dashboard: Can configure location
✅ Delivery Options: Shows map when booking
✅ Pickup Instructions: Includes map link

---

## 🗺️ Features Available:

1. **Static Map Preview** - Shows image of your location
2. **Interactive Map** - Tap to open full map with markers
3. **Get Directions** - Opens Google Maps navigation
4. **Call Button** - Direct phone call
5. **Business Hours** - Display opening/closing times
6. **Pickup Instructions** - Custom message for customers

---

## 🎨 UI Components Added:

### User Dashboard:
- **New Button**: "Find Our Bakery 📍" (blue/cyan gradient)
  - Below "Baking Inspiration & Tips"
  - Above "Processing Orders"

### Bakery Location Screen:
- 📍 Map preview (static image)
- 🏪 Bakery name & address
- 📞 Phone number (clickable)
- ⏰ Business hours
- 📝 Pickup instructions
- 3 Action Buttons:
  - Get Directions (blue)
  - Call Bakery (green)
  - Open in Google Maps (outlined pink)

---

## 🔥 Next Steps:

1. **Deploy Firebase Rules** (CRITICAL!)
   ```cmd
   firebase deploy --only firestore:rules
   ```

2. **Get Your Coordinates** from the Google Maps link above

3. **Run the App**
   ```cmd
   flutter run
   ```

4. **Login as Admin** and update delivery settings

5. **Test as User** - Click "Find Our Bakery 📍"

---

## 💡 Pro Tips:

- The map shows a **10km delivery radius** (blue circle)
- You can adjust radius in Delivery Settings
- Static map loads fast, interactive map for details
- Users see estimated distance from their location
- Free delivery available for orders above threshold

---

## 🎉 You're All Set!

Your bakery location will be visible to all customers with:
- Beautiful map interface
- One-tap directions
- Easy phone contact
- Professional presentation

Just update the coordinates and deploy! 🚀

