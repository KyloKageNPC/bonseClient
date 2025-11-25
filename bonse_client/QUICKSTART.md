# Quick Start Guide - BetterHelp Client App

## 🚀 Get Running in 5 Minutes

### Step 1: Install Flutter (if not already installed)
```bash
# Check if Flutter is installed
flutter --version

# If not, download from: https://flutter.dev/docs/get-started/install
```

### Step 2: Get Dependencies
```bash
cd betterhelp_client
flutter pub get
```

### Step 3: Run Without Firebase (Testing Mode)
```bash
# This will run with mock data
flutter run
```

The app will start but authentication won't work yet. To get full functionality:

### Step 4: Set Up Firebase (Required for Auth)

1. **Go to Firebase Console**: https://console.firebase.google.com
2. **Create New Project**: "BetterHelp Client"
3. **Add Android App**:
   - Package name: `com.example.betterhelp_client`
   - Download `google-services.json`
   - Place in `android/app/`

4. **Add iOS App** (if building for iOS):
   - Bundle ID: `com.example.betterhelpClient`
   - Download `GoogleService-Info.plist`
   - Place in `ios/Runner/`

5. **Enable Authentication**:
   - In Firebase Console → Authentication
   - Enable "Email/Password" sign-in method

6. **Create Firestore Database**:
   - In Firebase Console → Firestore Database
   - Click "Create Database"
   - Start in test mode

### Step 5: Configure Environment
```bash
# Edit .env file and add your API endpoint
# For now, you can leave the default values
```

### Step 6: Run Again
```bash
flutter run
```

## 🎯 Test the App Flow

1. **Splash Screen** → Shows for 2 seconds
2. **Login Screen** → Click "Sign Up"
3. **Signup Screen** → Create account
4. **Onboarding** → Click "Get Started"
5. **Main App** → Explore 3 tabs

### Test Accounts (after signup)
Create a test account:
- Email: `test@example.com`
- Password: `test123`

## 📱 What You Can Test

### ✅ Working Without Backend
- Navigation between screens
- UI components
- Form validation
- Theme and styling
- Tab navigation
- Calendar widget
- Settings toggles

### ⚠️ Requires Backend Integration
- Actual login/signup
- Loading provider list
- Booking appointments
- Uploading documents
- Task management
- Push notifications

## 🛠️ Quick Fixes

### Issue: "google-services.json not found"
**Solution**: Either add Firebase config OR comment out Firebase initialization in `lib/main.dart`

### Issue: "Couldn't resolve package"
**Solution**: 
```bash
flutter clean
flutter pub get
```

### Issue: "SDK version mismatch"
**Solution**:
```bash
flutter upgrade
flutter pub upgrade
```

## 📂 Project Structure Overview

```
lib/
├── main.dart                  # Start here!
├── app/
│   ├── routes/               # Navigation
│   └── theme/                # Colors & styles
├── features/
│   ├── auth/                 # Login & Signup
│   └── client/               # Main app
│       ├── home/            # Tab 1
│       ├── bookings/        # Tab 2
│       └── profile/         # Tab 3
└── shared/
    └── widgets/             # Reusable components
```

## 🎨 Customize the Theme

1. Open `lib/app/theme/colors.dart`
2. Change the primary color:
```dart
static const Color primary = Color(0xFF4CAF50); // Change this!
```
3. Hot reload to see changes

## 📝 Add a New Screen

1. Create file: `lib/features/client/my_new_screen.dart`
2. Add route in: `lib/app/routes/app_router.dart`
3. Navigate to it: `context.push('/my-new-screen')`

## 🔧 Common Commands

```bash
# Run app
flutter run

# Hot reload (while running)
Press 'r' in terminal

# Hot restart
Press 'R' in terminal

# Check for issues
flutter doctor

# Clean build
flutter clean
```

## 📚 Learn More

- **Flutter Docs**: https://docs.flutter.dev
- **Firebase Setup**: https://firebase.google.com/docs/flutter/setup
- **GoRouter**: https://pub.dev/packages/go_router

## 🆘 Need Help?

1. Check `README.md` for detailed docs
2. Review `COMPLETE_IMPLEMENTATION_GUIDE.md`
3. Check Flutter doctor: `flutter doctor -v`
4. Look at example screens in `lib/features/`

## ✨ Next Steps

1. ✅ Get the app running
2. 📱 Test all screens
3. 🎨 Customize the theme
4. 🔌 Connect to your backend
5. 🚀 Deploy to app stores

**Happy Coding! 🎉**
