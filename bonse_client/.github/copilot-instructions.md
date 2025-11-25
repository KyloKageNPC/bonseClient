# BonseHub Client - AI Coding Instructions

## Project Overview
BonseHub is a **client-only** Flutter mental health application featuring Firebase authentication, therapist discovery, booking system, real-time messaging, and 4-tab navigation. This is exclusively for mental health clients - provider features are in a separate project.

**Current Development Phase**: Firebase is the primary backend (Firestore, Auth, Messaging). API service layer exists for future dedicated backend migration but is not yet connected. Focus on Firebase integration patterns for now.

## Architecture & Organization

### Feature-Based Structure (Client-Only)
```
lib/
├── app/           # Application-wide config (routes, theme, constants)
├── core/          # Domain layer (models, services, utils)
├── features/      # Feature modules (CLIENT ONLY)
│   ├── auth/              # Authentication flow
│   └── client/            # All client features
│       ├── home/          # Dashboard & home screen
│       ├── therapists/    # Find & book therapists
│       ├── messages/      # Chat with therapist
│       ├── appointments/  # Appointment management
│       ├── profile/       # User profile
│       ├── settings/      # App settings
│       ├── journal/       # Mood tracking & journaling
│       ├── resources/     # Educational content
│       └── bookings/      # Waiting room (legacy)
└── shared/        # Reusable UI components
```

**IMPORTANT**: No provider-related code exists in this project. All therapist/provider data is accessed as read-only from Firebase.

### State Management Pattern
Uses **Provider** for state management. All providers:
- Extend `ChangeNotifier`
- Registered in `main.dart` as `ChangeNotifierProvider`
- Located in feature's `providers/` folder
- Access via `context.read<T>()` or `context.watch<T>()`

Example from `main.dart`:
```dart
ChangeNotifierProvider(create: (_) => AuthProvider()),
ChangeNotifierProvider(create: (_) => AppointmentProvider()),
```

### Navigation
Uses **GoRouter** (`go_router` package) with declarative routing:
- All routes defined in `lib/app/routes/app_router.dart`
- Navigate: `context.push('/route-name')` or `context.go('/route-name')`
- Route parameters: `state.pathParameters['paramId']`
- Main app uses **4-tab bottom navigation** with `IndexedStack` in `main_screen.dart`:
  1. **Home** (Dashboard) - Quick overview, appointments, wellness
  2. **Therapists** (Discovery) - Browse, search, book therapists
  3. **Messages** (Chat) - Real-time messaging with therapist
  4. **Profile** (Account) - Settings, appointments, journal, resources

### Firebase Integration (Primary Backend)
**Collections Structure**:
```
users/ - Client profiles
therapists/ - Therapist profiles (read-only for clients)
  ├── {therapistId}/availability/ - Available time slots
  └── {therapistId}/reviews/ - Client reviews
appointments/ - Booking data
conversations/ - Chat conversations
  └── {conversationId}/messages/ - Real-time messages
journal_entries/ - Private client journals
mood_entries/ - Mood tracking data
resources/ - Wellness content & articles
```

**Usage Pattern**:
```dart
// Read therapists
final snapshot = await FirebaseFirestore.instance
  .collection('therapists')
  .where('is_available', isEqualTo: true)
  .get();

// Real-time messages
FirebaseFirestore.instance
  .collection('conversations')
  .doc(conversationId)
  .collection('messages')
  .orderBy('created_at', descending: true)
  .snapshots()
  .listen((snapshot) {
    // Handle messages
  });
```

### Storage Strategy
Two-tier storage (`lib/core/services/storage_service.dart`):
- **Secure Storage** (`flutter_secure_storage`): Auth tokens, sensitive data
- **Shared Preferences**: App settings, non-sensitive data

```dart
await StorageService().saveAuthToken(token);  // Secure
await StorageService().setBool('onboarding_completed', true);  // SharedPrefs
```

## Design System

### Theme Configuration
BonseHub green palette (`lib/app/theme/colors.dart`):
- Primary: `#4CAF50` (BetterHelp-inspired green)
- Typography: Poppins (headers), Inter (body)
- Rounded corners: 12px standard
- Button heights: 48px (medium), 56px (large)

Theme defined in `lib/app/theme/app_theme.dart` with Material 3 components pre-configured.

### Reusable Widgets
Shared components in `lib/shared/widgets/`:
- `custom_button.dart` - Primary/secondary buttons
- `custom_text_field.dart` - Styled input fields
- `loading_overlay.dart` - Full-screen loading state

Always use shared widgets for consistency before creating new ones.

## Critical Workflows

### Running the App
```bash
# First time setup
flutter pub get

# Run app (auto-selects device)
flutter run

# Run on specific platform
flutter run -d chrome
flutter run -d android
flutter run -d ios

# Hot reload: Press 'r' in terminal
# Hot restart: Press 'R' in terminal
```

### Firebase Setup Required
App **requires** Firebase configuration to run:
1. `google-services.json` → `android/app/`
2. `GoogleService-Info.plist` → `ios/Runner/`
3. Enable in Firebase Console: Auth (Email/Password), Firestore, Messaging, Analytics

**Development workflow**: Use Firebase Console to manage data, test authentication flows, and monitor real-time updates.

### Environment Variables
Update `.env` file before first run:
```env
API_BASE_URL=https://your-backend-api.com  # Future use
WEBSOCKET_URL=wss://your-websocket.com     # Future use
STRIPE_PUBLISHABLE_KEY=pk_test_...         # Payment integration
```

Loaded in `main.dart` via `flutter_dotenv` before Firebase init.

### Testing
```bash
flutter test                    # Run all tests
flutter test --coverage         # With coverage report
```

### Building for Production
```bash
flutter build apk --release            # Android APK
flutter build appbundle --release      # Android Bundle (Play Store)
flutter build ios --release            # iOS (requires Mac)
flutter build web --release            # Web
```

## Project-Specific Conventions

### File Naming
- Screens: `*_screen.dart` (e.g., `therapist_directory_screen.dart`)
- Providers: `*_provider.dart` (e.g., `auth_provider.dart`)
- Services: `*_service.dart` (e.g., `api_service.dart`)
- Models: Noun only (e.g., `therapist.dart`, `message.dart`, `journal.dart`)
- Widgets: Descriptive name (e.g., `custom_button.dart`, `therapist_card.dart`)

### Key Models
- **User** (`user.dart`) - Client profile, always role='client'
- **Therapist** (`therapist.dart`) - Therapist profiles, pricing, specialties
- **Appointment** (`appointment.dart`) - Booking sessions
- **Conversation** & **Message** (`message.dart`) - Chat functionality
- **JournalEntry** & **MoodEntry** (`journal.dart`) - Mental health tracking

### Adding New Screens
1. Create in appropriate `features/*/screens/` folder
2. Add route to `lib/app/routes/app_router.dart`:
```dart
GoRoute(
  path: '/new-screen',
  name: 'new-screen',
  builder: (context, state) => const NewScreen(),
),
```
3. Create provider if needed in `features/*/providers/`
4. Register provider in `main.dart` if global state required

### Provider Usage Pattern
```dart
// Watch (rebuild on change)
final user = context.watch<AuthProvider>().user;

// Read once (no rebuild)
context.read<AuthProvider>().signOut();

// Access in stateless widget
Consumer<AuthProvider>(
  builder: (context, authProvider, child) => Text(authProvider.user?.name ?? ''),
)
```

### API Error Handling
**Development Phase**: Handle Firebase errors directly:
```dart
try {
  await FirebaseFirestore.instance.collection('users').doc(uid).get();
} on FirebaseException catch (e) {
  // Handle Firebase-specific errors
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(e.message ?? 'An error occurred')),
  );
}
```

**Future**: `ApiService` will throw `Exception` with user-friendly messages:
```dart
try {
  final response = await ApiService().get('/endpoint');
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(e.toString())),
  );
}
```

### Navigation Best Practices
- Use `context.push()` to add to stack
- Use `context.go()` to replace (e.g., after auth)
- Main tabs navigate via `MainScreen(initialIndex: n)`
- Pass parameters via path: `/provider/:providerId`

## Dependencies Overview

**Core**:
- `provider` - State management
- `go_router` - Navigation
- `dio` - HTTP client
- `flutter_dotenv` - Environment variables

**Firebase**:
- `firebase_core`, `firebase_auth`, `cloud_firestore`, `firebase_messaging`

**Storage**:
- `flutter_secure_storage` - Sensitive data
- `shared_preferences` - App settings

**UI**:
- `google_fonts` - Typography
- `table_calendar` - Booking calendar
- `cached_network_image` - Image optimization

**Real-time**:
- `socket_io_client` - WebSocket (future implementation for waiting room, notifications)
- Currently: Use Firestore real-time listeners for live updates

**Payments**:
- `flutter_stripe` - Payment processing

## Common Pitfalls

1. **Development Phase - Use Firebase SDK**: Don't try to use `ApiService()` - it's not connected yet. Use Firebase services directly (`FirebaseFirestore.instance`, `FirebaseAuth.instance`)
2. **Client-Only App**: Never create provider/therapist management features. Therapists are read-only data from Firebase.
3. **Don't call `StorageService().initialize()` manually** - Already called in `main.dart`
4. **Don't create new colors** - Use `AppColors.*` from theme
5. **Don't hardcode text styles** - Use `AppTextStyles.*` from theme
6. **Don't bypass GoRouter** - Use `context.push()/go()` instead of `Navigator.push()`
7. **Provider registration** - Global providers go in `main.dart`, scoped providers use `ChangeNotifierProvider` in widget tree
8. **Firebase queries in providers** - Keep Firestore logic in providers/services, not directly in UI widgets
9. **Real-time listeners** - Always dispose of Firestore stream subscriptions in `dispose()` method

## Key Files Reference
- **App entry**: `lib/main.dart`
- **Routing**: `lib/app/routes/app_router.dart`
- **Theme**: `lib/app/theme/app_theme.dart`, `colors.dart`, `text_styles.dart`
- **Models**: `lib/core/models/` (therapist.dart, message.dart, journal.dart, etc.)
- **Storage**: `lib/core/services/storage_service.dart`
- **Auth**: `lib/features/auth/providers/auth_provider.dart`
- **Main navigation**: `lib/features/client/home/main_screen.dart` (4-tab layout)
- **Therapist discovery**: `lib/features/client/therapists/screens/therapist_directory_screen.dart`
- **Messaging**: `lib/features/client/messages/screens/conversations_screen.dart`

## Client-Focused Features
### Implemented
- ✅ Authentication (login, signup, onboarding)
- ✅ Dashboard with appointments & wellness
- ✅ 4-tab navigation (Home, Therapists, Messages, Profile)
- ✅ Basic therapist directory screen (UI only)
- ✅ Basic conversations screen (UI only)

### To Implement
- 🔲 Therapist detail screen with booking
- 🔲 Real-time chat functionality
- 🔲 Appointment management screens
- 🔲 Journal & mood tracking
- 🔲 Resources/wellness content library
- 🔲 Video/audio session integration (future)
- 🔲 Payment processing (Stripe - future)

## Platform Support
- **Android**: Min SDK 21, Target SDK 34
- **iOS**: Min version 12.0
- **Web**: Supported
- **Desktop**: Linux, macOS, Windows (experimental)
