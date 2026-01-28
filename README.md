# SuperTokens Authentication Demo App

This is a comprehensive Flutter demo application that demonstrates both traditional Email/Password and modern Passkeys authentication using SuperTokens as the backend authentication solution.

## 🌟 Features

- **Email/Password Authentication**
  - User registration with email and password
  - User login with email and password
  - Email existence validation
  
- **Passkeys Authentication** (Passwordless)
  - User registration with biometric authentication (fingerprint, face recognition)
  - User login with biometric authentication
  - Platform support detection
  
- **Session Management**
  - User logout functionality
  - Session status checking

## 🧪 Testing Without Backend

### What You CAN Test Without Backend

1. **UI Functionality**
   - Form input validation
   - Button interactions
   - Loading states
   - Error message display
   - Passkey support detection

2. **Passkeys Support Detection**
   - Check if device supports passkeys
   - Platform-specific availability checks

### What You CANNOT Test Without Backend

1. **Email/Password Authentication** (Requires Backend)
   - User registration
   - User login
   - Email validation

2. **Passkeys Authentication** (Requires Backend)
   - Passkey registration
   - Passkey login
   - Actual authentication flow

3. **Session Management** (Requires Backend)
   - User logout
   - Session validation

## 📋 Requirements

- Flutter 3.0 or higher
- Android SDK 23 or higher (for Android)
- iOS 16.0 or higher (for iOS)
- SuperTokens backend server (for full functionality)

## 🚀 Quick Start

### 1. Install Dependencies

Add these dependencies to your `pubspec.yaml`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  passkeys: ^2.15.1           # For Passkeys functionality
  supertokens_flutter: ^0.6.3  # For session management
  http: ^1.3.0                 # For HTTP requests
```

Then run:
```bash
flutter pub get
```

### 2. Configure Android

Update your `android/app/build.gradle` file:

```kotlin
android {
    defaultConfig {
        minSdk = 23  # Required for passkeys support
    }
}
```

### 3. Configure API Domain

Before testing, you MUST update the API domain in your code:

1. Open `lib/main.dart`
2. Find the `SuperTokensAuthService` initialization
3. Replace `"https://try.supertokens.com"` with your actual SuperTokens API domain

```dart
final SuperTokensAuthService _authService = SuperTokensAuthService(
  apiDomain: "https://your-actual-api-domain.com", // ← CHANGE THIS
  apiBasePath: "/auth",
);
```

### 4. Test UI Without Backend

You can immediately test the UI functionality:

```bash
# Run the app to test UI components
flutter run
```

### 5. Full Testing (With Backend)

To test full authentication functionality, you need a SuperTokens backend (see Backend Setup section).

## 🏗️ Project Structure

```
lib/
├── auth/
│   └── supertokens_service.dart  # Authentication logic
├── main.dart                     # Main app and UI
```

## 🎯 How to Use

### For Testing UI Only (No Backend Required)

1. **Run the Application**
   ```bash
   flutter run
   ```

2. **Test UI Components**
   - Enter text in email, password, and name fields
   - Click buttons to see loading states
   - Observe form validation messages
   - Check if passkey buttons are enabled (device dependent)

### For Full Testing (Backend Required)

#### Email/Password Registration
   - Enter email, password, and optional name
   - Click "Sign Up with Email/Password"
   - Account is created if validation passes

#### Email/Password Login
   - Enter email and password
   - Click "Sign In with Email/Password"
   - Access granted if credentials are correct

#### Passkeys Registration** (if supported)
   - Enter email and username
   - Click "Register with Passkey"
   - Follow biometric prompts (fingerprint, face scan)
   - Account is created with biometric protection

#### Passkeys Login** (if supported)
   - Enter email
   - Click "Login with Passkey"
   - Follow biometric prompts
   - Access granted if biometric verification passes

## 🔧 Backend Setup

To run this demo with full functionality, you need a SuperTokens backend with both EmailPassword and WebAuthn recipes configured.

### Node.js Example

```javascript
import supertokens from "supertokens-node";
import Session from "supertokens-node/recipe/session";
import EmailPassword from "supertokens-node/recipe/emailpassword";
import WebAuthn from "supertokens-node/recipe/webauthn";

supertokens.init({
    framework: "express",
    supertokens: {
        // Use try.supertokens.io for testing, or your self-hosted instance
        connectionURI: "https://try.supertokens.io",
    },
    appInfo: {
        appName: "Demo App",
        apiDomain: "https://your-api-domain.com",        // ← Change this
        websiteDomain: "https://your-website-domain.com", // ← Change this
        apiBasePath: "/auth",
        websiteBasePath: "/auth"
    },
    recipeList: [
        EmailPassword.init(),
        WebAuthn.init({
            // Configure WebAuthn options as needed
            rpName: "Demo App",
            rpID: "your-domain.com",  // ← Change this
            origin: "https://your-website-domain.com"  // ← Change this
        }),
        Session.init()
    ]
});
```

For detailed backend setup, see [SuperTokens documentation](https://supertokens.com/docs/getting-started).

## 📱 Platform Support

### Passkeys Support
- ✅ Android (SDK 23+)
- ✅ iOS (16.0+)
- ✅ Web (Modern browsers)
- ❌ Older platforms

The app automatically detects passkey support and shows relevant UI only when available.

## 🛡️ Security Considerations

1. **Session Management**: Uses SuperTokens secure session handling
2. **Password Security**: Backend handles password hashing and validation
3. **Passkeys Security**: Uses platform biometric security (KeyStore, Secure Enclave)
4. **Communication**: HTTPS required for production

## 🧪 Testing

### Device Testing
1. **Android**: Test on API 23+ emulator or physical device
2. **iOS**: Test on iOS 16+ simulator or physical device
3. **Web**: Test on modern browsers with WebAuthn support

### Test Scenarios
1. ✅ UI component functionality (no backend required)
2. ✅ Passkey support detection (no backend required)
3. ✅ Form validation (no backend required)
4. ✅ Full authentication flow (backend required)
5. ✅ Error handling (backend required)

## 📦 Dependencies Explained

| Package | Purpose |
|---------|---------|
| `passkeys` | Implements WebAuthn/Passkeys functionality |
| `supertokens_flutter` | Handles session management |
| `http` | Makes HTTP requests to backend |

## 🚨 Important Notes

### Testing Without Backend
- UI components work immediately
- Passkey support detection works
- Actual authentication requires backend

### Common Issues and Solutions

1. **"FormatException: Unexpected character" Error**
   - **Cause**: API endpoint not found (404), returning HTML instead of JSON
   - **Solution**: 
     - Verify your `apiDomain` is correct in `main.dart`
     - Ensure your SuperTokens backend is running
     - Check that the API endpoints exist (e.g., `/auth/signup`, `/auth/signin`)
     - Use a tool like Postman to verify the endpoints are accessible

2. **"API endpoint not found" Message**
   - **Cause**: Incorrect API domain or base path configuration
   - **Solution**:
     - Double-check your SuperTokens backend configuration
     - Ensure the `apiDomain` matches your backend server address
     - Verify the `apiBasePath` matches your backend configuration (default is `/auth`)

### Production Considerations
1. Replace `https://try.supertokens.io` with your own SuperTokens instance
2. Configure proper domain settings for WebAuthn
3. Add comprehensive error handling
4. Implement proper loading states and user feedback
5. Add analytics and logging as needed

### Demo Limitations
1. Uses direct HTTP calls (in production, consider using SuperTokens frontend SDK)
2. Minimal UI (focuses on functionality demonstration)
3. Basic error handling (expand for production use)

## 📚 Useful Resources

- [SuperTokens Official Documentation](https://supertokens.com/docs)
- [Passkeys Package Documentation](https://pub.dev/packages/passkeys)
- [WebAuthn Standard Specification](https://www.w3.org/TR/webauthn-2/)
- [Flutter Development Guide](https://flutter.dev/docs)

## 🤝 Support

For issues with this demo:
1. Check that your SuperTokens backend is properly configured
2. Verify API domain settings
3. Ensure platform requirements are met
4. Check console logs for detailed error messages

For SuperTokens support:
- [Discord Community](https://supertokens.com/discord)
- [GitHub Issues](https://github.com/supertokens/supertokens-core/issues)