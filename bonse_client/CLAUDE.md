# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

BonseHub mental health client application built with Flutter. Features Firebase authentication, 3-tab navigation (Home, Bookings, Profile), provider booking system, and real-time waiting room functionality.

## Common Commands

```bash
# Install dependencies
flutter pub get

# Run the app
flutter run

# Run on specific platform
flutter run -d chrome      # Web
flutter run -d android     # Android
flutter run -d ios         # iOS

# Run tests
flutter test
flutter test --coverage

# Build for production
flutter build apk --release      # Android APK
flutter build appbundle --release # Android Bundle
flutter build ios --release       # iOS
flutter build web --release       # Web

# Clean and rebuild
flutter clean && flutter pub get

# Check environment
flutter doctor -v
```

## Architecture

### Clean Architecture Pattern

```
lib/
├── main.dart              # App entry point
├── app/                   # Application layer
│   ├── constants/         # API endpoints, app constants
│   ├── routes/            # GoRouter navigation setup
│   └── theme/             # Colors, typography, themes
├── core/                  # Domain layer
│   ├── models/            # Data models (user, appointment, etc.)
│   ├── services/          # Business logic (API, auth, storage)
│   └── utils/             # Utilities (validators, date utils)
├── features/              # Feature modules
│   ├── auth/              # Authentication flow
│   │   ├── screens/       # Login, signup, splash, etc.
│   │   └── providers/     # Auth state management
│   ├── client/            # Main app features
│   │   ├── home/          # Dashboard, waiting room
│   │   ├── bookings/      # Provider directory, booking
│   │   ├── profile/       # User profile, settings
│   │   └── settings/      # App settings
│   └── provider/          # Provider-specific features
│       ├── today/         # Provider booking
│       ├── management/    # Appointment, resource, task management
│       └── directory/     # Provider directory
└── shared/                # Shared components
    ├── widgets/           # Reusable UI components
    └── providers/         # Shared state providers
```

### State Management

Uses **Provider** pattern (`provider: ^6.1.1`). Providers are located in feature folders under `providers/` subdirectories.

### Navigation

Uses **GoRouter** (`go_router: ^12.1.3`) for declarative routing. All routes defined in `lib/app/routes/app_router.dart`. Navigate with `context.push('/route-name')`.

### API Layer

- **Dio** HTTP client with interceptors in `lib/core/services/api_service.dart`
- API endpoints configured in `lib/app/constants/api_endpoints.dart`
- Auto token refresh handled by interceptors

### Authentication

- Firebase Authentication (Email/Password)
- Auth state managed by `AuthProvider` in `lib/features/auth/providers/`
- Secure token storage via `flutter_secure_storage`

## Key Dependencies

- **State**: provider
- **Navigation**: go_router
- **Firebase**: firebase_core, firebase_auth, cloud_firestore, firebase_messaging
- **HTTP**: dio
- **Storage**: flutter_secure_storage, shared_preferences
- **UI**: google_fonts, table_calendar
- **Real-time**: socket_io_client
- **Payments**: flutter_stripe

## Design System

- **Primary Color**: #4CAF50 (BonseHub green)
- **Typography**: Poppins (headers), Inter (body)
- **Rounded corners**: 12px
- **Button heights**: 48px (medium), 56px (large)

Theme files in `lib/app/theme/`: `colors.dart`, `text_styles.dart`, `app_theme.dart`

## Firebase Setup Required

1. Create Firebase project at https://console.firebase.google.com
2. Add `google-services.json` to `android/app/`
3. Add `GoogleService-Info.plist` to `ios/Runner/`
4. Enable: Authentication (Email/Password), Cloud Firestore, Cloud Messaging, Analytics

## Environment Configuration

Update `.env` file:
```env
API_BASE_URL=https://your-backend-api.com
GOOGLE_MEET_CLIENT_ID=your_client_id
STRIPE_PUBLISHABLE_KEY=pk_test_...
WEBSOCKET_URL=wss://your-websocket.com
```

## Adding New Features

1. Create screen file in appropriate `features/` folder
2. Add route in `lib/app/routes/app_router.dart`
3. Create provider in the feature's `providers/` folder if needed
4. Use shared widgets from `lib/shared/widgets/`

## Platform Requirements

- **Flutter SDK**: >=3.0.0
- **Dart SDK**: >=3.0.0 <4.0.0
- **Android**: Min SDK 21, Target SDK 34
- **iOS**: Min version 12.0
