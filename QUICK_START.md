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

## App Flow

1. **Splash Screen** (3 seconds) → Auto-navigates to Login
2. **Login Screen** → Enter any credentials → Dashboard
3. **Dashboard** → View stats, recent members, navigate to other screens

## Navigation

From Dashboard you can:
- Tap **QR Scanner icon** (top right) → Scan member QR codes
- Tap **Add Member FAB** (bottom right) → Add new members
- Tap **View All** → See complete member list
- Tap any **member card** → View member details

## Test Credentials

Since this is UI-only, any email/password will work to login.

## Dummy Data

The app includes 5 sample members with different:
- Membership plans (Basic, Standard, Premium)
- Fee statuses (Paid/Due)
- Active status

## Features to Explore

✅ Dark fitness theme with orange accents
✅ Material 3 design
✅ Smooth animations and transitions
✅ Search functionality in member list
✅ Form validation in add member screen
✅ Simulated QR scanning
✅ Responsive card layouts

## Notes

- No backend integration (UI only)
- No data persistence
- QR scanner simulates scanning (no camera)
- All forms are validated but don't save data
