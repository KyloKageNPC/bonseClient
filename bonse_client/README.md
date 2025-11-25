# BetterHelp Client App - Flutter Frontend

A comprehensive mental health client application built with Flutter, inspired by BetterHelp's design and functionality.

## 📱 Overview

This is a complete Flutter client application with 32 screens and components, featuring:
- Firebase Authentication
- 3-tab navigation structure (Home, Bookings, Profile)
- Provider booking system with calendar
- Real-time waiting room functionality
- Task and document management
- BetterHelp-inspired green theme design

## ✅ What's Included

### Core Features Implemented
- ✓ Splash Screen with authentication check
- ✓ Email/Password authentication with Firebase
- ✓ User registration and onboarding
- ✓ Bottom tab navigation (3 tabs)
- ✓ Provider directory and booking flow
- ✓ Appointment management
- ✓ Profile and settings
- ✓ Task management
- ✓ Document/resource management
- ✓ Waiting room functionality

### Project Structure
```
lib/
├── main.dart                          # App entry point
├── app/
│   ├── routes/app_router.dart         # Navigation setup
│   ├── theme/                         # Design system
│   │   ├── app_theme.dart
│   │   ├── colors.dart               # BetterHelp green palette
│   │   └── text_styles.dart          # Typography
│   └── constants/
│       └── api_endpoints.dart        # API configuration
├── core/
│   ├── models/                        # Data models
│   │   ├── user.dart
│   │   ├── provider.dart
│   │   ├── appointment.dart
│   │   └── task_document.dart
│   ├── services/                      # Business logic
│   │   ├── api_service.dart          # HTTP client
│   │   └── auth_service.dart         # Firebase auth
│   └── utils/
│       └── storage_service.dart      # Local storage
├── features/
│   ├── auth/                          # Authentication flow
│   │   ├── screens/
│   │   │   ├── splash_screen.dart
│   │   │   ├── login_screen.dart
│   │   │   ├── signup_screen.dart
│   │   │   ├── forgot_password_screen.dart
│   │   │   └── onboarding_screen.dart
│   │   └── providers/
│   │       └── auth_provider.dart
│   └── client/
│       ├── main_screen.dart           # Bottom navigation
│       ├── home/                      # Home Tab
│       │   ├── screens/
│       │   │   ├── dashboard_screen.dart
│       │   │   └── waiting_room_screen.dart
│       │   └── providers/
│       │       └── appointment_provider.dart
│       ├── bookings/                  # Bookings Tab
│       │   └── screens/
│       │       ├── provider_directory_screen.dart
│       │       ├── provider_booking_screen.dart
│       │       └── appointment_manager_screen.dart
│       └── profile/                   # Profile Tab
│           └── screens/
│               ├── profile_screen.dart
│               ├── resource_manager_screen.dart
│               ├── task_manager_screen.dart
│               └── settings_screen.dart
└── shared/
    └── widgets/                       # Reusable components
        ├── custom_button.dart
        └── custom_text_field.dart
```

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 3.0 or higher
- Firebase account
- Android Studio or VS Code
- iOS: Xcode (Mac only)

### Installation

1. **Clone and Navigate**
```bash
cd betterhelp_client
```

2. **Install Dependencies**
```bash
flutter pub get
```

3. **Firebase Setup**

Create a Firebase project at https://console.firebase.google.com

**For Android:**
- Add Android app in Firebase Console
- Download `google-services.json`
- Place it in `android/app/`

**For iOS:**
- Add iOS app in Firebase Console
- Download `GoogleService-Info.plist`
- Place it in `ios/Runner/`

Enable these Firebase services:
- Authentication (Email/Password)
- Cloud Firestore
- Cloud Messaging (FCM)
- Analytics

4. **Environment Configuration**

Update `.env` file with your endpoints:
```env
API_BASE_URL=https://your-backend-api.com
GOOGLE_MEET_CLIENT_ID=your_client_id
STRIPE_PUBLISHABLE_KEY=pk_test_...
WEBSOCKET_URL=wss://your-websocket.com
```

5. **Run the App**
```bash
# Check setup
flutter doctor

# Run on device/emulator
flutter run

# Or specify platform
flutter run -d chrome      # Web
flutter run -d android     # Android
flutter run -d ios         # iOS (Mac only)
```

## 📖 App Flow

### Authentication Flow
1. **Splash Screen** → Checks authentication status
2. **Login/Signup** → Firebase authentication
3. **Onboarding** → First-time user setup
4. **Main App** → 3-tab interface

### Main Features

#### Home Tab
- Dashboard with upcoming appointments
- Wellness content feed
- Quick access to waiting room
- Appointment reminders

#### Bookings Tab
- Provider directory with search
- Provider profiles with specialties
- Calendar-based booking
- Time slot selection
- Payment integration (Stripe)
- Appointment history

#### Profile Tab
- User profile management
- Document upload/management
- Task list from provider
- Notification settings
- Account settings

## 🎨 Design System

### Colors
```dart
Primary Green: #4CAF50
Primary Light: #81C784
Primary Dark: #388E3C
```

### Typography
- **Headers**: Poppins (Bold)
- **Body**: Inter (Regular)
- **Buttons**: Inter (SemiBold)

### Components
- Rounded corners: 12px
- Button height: 48px (medium), 56px (large)
- Card elevation: 2-4
- Icon size: 24px standard

## 🔧 Configuration

### API Integration
Update `lib/app/constants/api_endpoints.dart` with your backend endpoints.

### Theme Customization
Modify `lib/app/theme/colors.dart` to change the color scheme.

### Add New Screens
1. Create screen file in appropriate feature folder
2. Add route in `lib/app/routes/app_router.dart`
3. Navigate using `context.push('/route-name')`

## 📦 Key Dependencies

```yaml
# State Management
provider: ^6.1.1

# Navigation
go_router: ^12.1.3

# Firebase
firebase_core: ^2.24.2
firebase_auth: ^4.15.3
cloud_firestore: ^4.13.6
firebase_messaging: ^14.7.9

# UI Components
google_fonts: ^6.1.0
table_calendar: ^3.0.9

# Networking
dio: ^5.4.0

# Storage
flutter_secure_storage: ^9.0.0
shared_preferences: ^2.2.2

# Real-time
socket_io_client: ^2.0.3+1

# Payments
flutter_stripe: ^10.1.1
```

## 🧪 Testing

```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Integration tests
flutter drive --target=test_driver/app.dart
```

## 🏗️ Building for Production

### Android
```bash
flutter build apk --release
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## 🔐 Security Features

- ✓ Firebase Authentication
- ✓ Secure token storage (FlutterSecureStorage)
- ✓ HTTPS-only API calls
- ✓ Form validation
- ✓ Error handling
- ✓ Session management

## 📝 API Integration

The app expects a REST API with these endpoints:

```
POST   /auth/login
POST   /auth/signup
POST   /auth/refresh
GET    /users/me
PATCH  /users/me
GET    /providers
GET    /providers/:id
GET    /providers/:id/availability
POST   /appointments
GET    /appointments
GET    /appointments/upcoming
GET    /appointments/past
POST   /documents/upload
GET    /tasks
PATCH  /tasks/:id/complete
```

See `lib/app/constants/api_endpoints.dart` for the complete list.

## 🚧 Remaining Implementation Tasks

While the UI is complete, these features need backend integration:

1. **API Integration**
   - Connect all screens to actual backend
   - Implement error handling
   - Add loading states

2. **WebSocket Integration**
   - Real-time waiting room updates
   - Provider availability notifications
   - Chat functionality

3. **Push Notifications**
   - Appointment reminders
   - Task notifications
   - Message alerts

4. **File Upload**
   - Document upload to cloud storage
   - Image picker integration
   - PDF viewer

5. **Payment Integration**
   - Complete Stripe implementation
   - Payment confirmation flow
   - Receipt generation

6. **Additional Services**
   - Calendar sync (Google/Outlook)
   - Video call integration
   - Analytics tracking

## 📱 Platform-Specific Notes

### Android
- Min SDK: 21 (Android 5.0)
- Target SDK: 34 (Android 14)
- Permissions: Camera, Storage, Notifications

### iOS
- Min version: 12.0
- Permissions: Camera, Photos, Notifications
- Sign in with Apple (optional)

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit changes (`git commit -m 'Add AmazingFeature'`)
4. Push to branch (`git push origin feature/AmazingFeature`)
5. Open Pull Request

## 📄 License

This project is licensed under the MIT License.

## 🆘 Troubleshooting

### Common Issues

**Firebase not initialized:**
```
Solution: Ensure google-services.json (Android) or 
GoogleService-Info.plist (iOS) is in the correct location
```

**Dependency conflicts:**
```bash
flutter clean
flutter pub get
```

**Build errors:**
```bash
flutter doctor -v
# Fix any issues reported
```

**Hot reload not working:**
```bash
# Press 'r' in terminal for hot reload
# Press 'R' for hot restart
```

## 📧 Support

For issues or questions:
1. Check Firebase console for authentication errors
2. Review API logs for network issues
3. Check Flutter doctor for SDK problems
4. Review device logs for runtime errors

## 🎯 Next Steps

1. Set up your Firebase project
2. Configure your backend API
3. Update the `.env` file
4. Run `flutter pub get`
5. Test authentication flow
6. Implement API integration
7. Test on real devices
8. Deploy to app stores

---

**Built with Flutter 💙**
**Version**: 1.0.0
**Last Updated**: November 2024
