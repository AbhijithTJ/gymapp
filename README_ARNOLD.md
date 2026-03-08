# Arnold - Gym Management Mobile App

A modern Flutter UI for gym management with a dark fitness theme.

## Features

### Screens Implemented

1. **Splash Screen**
   - Gym-style design with app logo
   - Dark fitness theme with gradient background
   - Auto-navigates to login after 3 seconds

2. **Login Screen**
   - Email/Password fields
   - Modern, clean UI
   - Password visibility toggle

3. **Admin Dashboard**
   - Overview cards showing:
     - Total Members
     - Active Members
     - Fees Due Members
     - Revenue
   - Recent members list
   - Quick access to QR scanner
   - Floating action button to add members

4. **Member List Screen**
   - Search functionality
   - List of all members with:
     - Profile icon
     - Name
     - Membership status (Active/Inactive)
     - Fees status (Paid/Due)
   - Tap to view member details

5. **Member Details Screen**
   - Complete member information:
     - Name, Phone, Email
     - Join Date
     - Membership Plan
     - Fees Amount & Status
     - Last Payment Date
   - Action buttons for QR code and payment

6. **QR Scanner Screen**
   - Real camera-based QR code scanning
   - "Scan Member QR Code" text
   - Flashlight toggle for low light
   - Shows member info after successful scan
   - Matches scanned code with member IDs

7. **Add Member Screen**
   - Form with fields:
     - Name
     - Phone
     - Email
     - Membership Plan (dropdown)
     - Fees Amount
   - Form validation
   - Save button (UI only)

## Design Features

- Material 3 design system
- Dark theme with orange/red accent colors
- Clean card layouts
- Fitness-related icons
- Responsive layout
- Smooth navigation

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── theme/
│   └── app_theme.dart       # Dark theme configuration
├── models/
│   └── member.dart          # Member data model
├── screens/
│   ├── splash_screen.dart
│   ├── login_screen.dart
│   ├── admin_dashboard_screen.dart
│   ├── member_list_screen.dart
│   ├── member_details_screen.dart
│   ├── qr_scanner_screen.dart
│   └── add_member_screen.dart
└── utils/
    └── dummy_data.dart      # Mock data for testing
```

## Getting Started

1. Install dependencies:
```bash
flutter pub get
```

2. Run the app:
```bash
flutter run
```

## Dependencies

- flutter SDK
- cupertino_icons: ^1.0.8
- intl: ^0.19.0
- mobile_scanner: ^5.2.3

## Camera Permissions

The app requires camera access for QR code scanning:

### Android
Camera permissions are configured in `android/app/src/main/AndroidManifest.xml`:
```xml
<uses-permission android:name="android.permission.CAMERA" />
<uses-feature android:name="android.hardware.camera" />
<uses-feature android:name="android.hardware.camera.autofocus" />
```

### iOS
Camera usage description in `ios/Runner/Info.plist`:
```xml
<key>NSCameraUsageDescription</key>
<string>This app needs camera access to scan member QR codes</string>
```

## Notes

- This is a UI-only implementation
- No backend or API integration
- Uses dummy data for demonstration
- QR scanner uses real camera with mobile_scanner package
- Camera permission required for scanning
- All buttons and forms are UI-only (no data persistence)

## Color Scheme

- Primary: #FF6B35 (Orange-Red)
- Secondary: #F7931E (Orange)
- Background: #121212 (Dark)
- Surface: #1A1A1A (Dark Gray)
- Cards: #1E1E1E (Lighter Dark)
