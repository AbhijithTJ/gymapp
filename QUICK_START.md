# Arnold - Quick Start Guide

## Running the App

1. **Install dependencies:**
```bash
flutter pub get
```

2. **Run the app:**
```bash
flutter run
```

3. **Run tests:**
```bash
flutter test
```

4. **Check for issues:**
```bash
flutter analyze
```

## Camera Permissions

The app requires camera permissions for QR code scanning:

- **Android**: Permissions are configured in `android/app/src/main/AndroidManifest.xml`
- **iOS**: Camera usage description is in `ios/Runner/Info.plist`

The app will request camera permission when you first open the QR scanner.

## App Flow

1. **Splash Screen** (3 seconds) → Auto-navigates to Login
2. **Login Screen** → Enter any credentials → Dashboard
3. **Dashboard** → View stats, recent members, navigate to other screens

## Navigation

From Dashboard you can:
- Tap **QR Scanner icon** (top right) → Scan member QR codes with camera
- Tap **Add Member FAB** (bottom right) → Add new members
- Tap **View All** → See complete member list
- Tap any **member card** → View member details

## QR Code Scanning

The app now includes **real QR code scanning** using the device camera:

1. Tap the QR scanner icon in the dashboard
2. Allow camera permissions when prompted
3. Point your camera at a QR code containing a member ID
4. The app will automatically detect and process the QR code
5. If the member ID matches an existing member, their details will be shown
6. Use the flashlight button (top right) to scan in low light
7. Use the camera switch button to toggle between front/back cameras

### Testing QR Scanning

To test the scanner:
- Scan any QR code containing text "001", "002", "003", "004", or "005" to match existing members
- Any other QR code will create a mock member entry
- You can view a member's QR code by going to Member Details → Show QR

## Test Credentials

Since this is UI-only, any email/password will work to login.

## Dummy Data

The app includes 5 sample members with different:
- Membership plans (Basic, Standard, Premium)
- Fee statuses (Paid/Due)
- Active status
- Member IDs: 001, 002, 003, 004, 005

## Features to Explore

✅ Dark fitness theme with orange accents
✅ Material 3 design
✅ Smooth animations and transitions
✅ Search functionality in member list
✅ Form validation in add member screen
✅ **Real QR code scanning with camera**
✅ Flashlight support for scanning
✅ Front/back camera switching
✅ Member QR code display
✅ Responsive card layouts

## Notes

- No backend integration (UI only)
- No data persistence
- QR scanner uses real camera with mobile_scanner package
- All forms are validated but don't save data
- Camera permission required for QR scanning

