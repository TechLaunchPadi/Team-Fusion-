# Firebase Authentication - Quick Reference

## 🚀 Quick Start

Your app now has Firebase Authentication configured! Here's what you need to know:

## Sign-Out Implementation

Add this to your settings or profile screen:

```dart
import 'package:fertility_tracker/utils/firebase_auth_helper.dart';

// Sign-out button
ElevatedButton(
  onPressed: () => FirebaseAuthHelper.signOut(context),
  child: const Text('Sign Out'),
)
```

## Access User Information

```dart
import 'package:fertility_tracker/provider/auth_state_provider.dart';
import 'package:provider/provider.dart';

// In your widget
final authProvider = Provider.of<AuthStateProvider>(context);

// Get user details
String email = authProvider.userEmail;
String name = authProvider.userDisplayName;
String userId = authProvider.userId;
bool isVerified = authProvider.isEmailVerified;
```

## Google Sign-In Setup (Required)

### Android
1. Get SHA-1 fingerprint:
   ```bash
   cd android
   ./gradlew signingReport
   ```

2. Add to Firebase Console:
   - Project Settings → Your Apps → Android
   - Add SHA-1 fingerprint
   - Download updated `google-services.json`
   - Replace `android/app/google-services.json`

3. Enable Google Sign-In in Firebase Console:
   - Authentication → Sign-in method → Google → Enable

### iOS
1. Download `GoogleService-Info.plist` from Firebase
2. Replace `ios/Runner/GoogleService-Info.plist`
3. Add URL scheme to `ios/Runner/Info.plist`

## Testing

Run your app:
```bash
flutter run
```

### Test Flow:
1. ✅ Register new account → Check email for verification
2. ✅ Verify email → Sign in
3. ⚠️ Configure Google Sign-In (see above)
4. ✅ Test Google authentication
5. ✅ Test sign-out

## Files Created

- `lib/service/firebase_auth_service.dart` - Core auth service
- `lib/data/repository/firebase_auth_repository.dart` - Repository layer
- `lib/provider/auth_state_provider.dart` - State management
- `lib/views/startup/firebase_login_screen.dart` - Login UI
- `lib/views/startup/firebase_signup_screen.dart` - Signup UI
- `lib/utils/firebase_auth_helper.dart` - Helper utilities

## Files Modified

- `lib/service/locator.dart` - Added service registrations
- `lib/main.dart` - Added auth state provider

## Need Help?

See the comprehensive [walkthrough.md](file:///C:/Users/Smith/.gemini/antigravity/brain/06e034c8-2f8e-4f8c-bd01-324881c36697/walkthrough.md) for detailed documentation.
