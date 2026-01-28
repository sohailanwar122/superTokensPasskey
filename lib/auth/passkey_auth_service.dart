import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'auth_constants.dart';
import 'auth_responses.dart';
import 'auth_helpers.dart';
import 'passkey_platform_channel.dart';

/// Service for passkey/WebAuthn authentication
/// 
/// Handles passwordless authentication using biometrics:
/// - Passkey registration (using Face ID, Touch ID, fingerprint)
/// - Passkey signin (biometric authentication)
/// 
/// This service communicates with both:
/// - SuperTokens backend (for challenge generation and verification)
/// - Native platform (Android Credential Manager / iOS Authentication Services)
class PasskeyAuthService {
  // ============================================================================
  // PUBLIC METHODS
  // ============================================================================

  /// Register a new user with passkey (WebAuthn)
  /// 
  /// This creates a new account using biometric authentication.
  /// The user will see their device's biometric prompt (Face ID/Touch ID/Fingerprint).
  /// 
  /// **Flow:**
  /// 1. Request registration options from backend
  /// 2. Create passkey credential using native platform
  /// 3. Send credential to backend for verification
  /// 
  /// [email] - User's email address
  /// [username] - Display name for the passkey
  /// 
  /// **Example:**
  /// ```dart
  /// final response = await service.registerWithPasskey(
  ///   "user@example.com",
  ///   "John Doe",
  /// );
  /// if (response.isSuccess) {
  ///   print('Passkey registered! User ID: ${response.userId}');
  /// }
  /// ```
  /// 
  /// **Throws:** [PasskeyException] if biometric authentication fails
  Future<PasskeyRegistrationResponse> registerWithPasskey(
    String email,
    String username,
  ) async {
    try {
      // Step 1: Get registration options from backend
      debugPrint('[PasskeyAuth] Starting passkey registration for: $email');
      final optionsData = await PasskeyRegistrationHelper.getRegistrationOptions(
        email,
        username,
      );

      if (optionsData == null) {
        return PasskeyRegistrationResponse(
          success: false,
          message: 'Failed to get registration options from server',
        );
      }

      // Step 2: Create credential using native platform (Android/iOS)
      final credentialData = await PasskeyCredentialHelper.createCredential(
        optionsData,
      );

      // Step 3: Complete signup with backend
      return await PasskeyRegistrationHelper.completeSignup(
        optionsData['webauthnGeneratedOptionsId'],
        credentialData,
      );
    } on PasskeyException catch (e) {
      debugPrint('[PasskeyAuth] Passkey registration exception: $e');
      return PasskeyRegistrationResponse(
        success: false,
        message: 'Passkey error: ${e.message}',
      );
    } catch (e) {
      debugPrint('[PasskeyAuth] Passkey registration failed: $e');
      return PasskeyRegistrationResponse(
        success: false,
        message: 'Registration error: $e',
      );
    }
  }

  /// Sign in an existing user with passkey (WebAuthn)
  /// 
  /// This logs in a user using biometric authentication.
  /// No password needed - just Face ID/Touch ID/Fingerprint!
  /// 
  /// **Flow:**
  /// 1. Request signin options from backend
  /// 2. Get passkey credential using native platform
  /// 3. Send credential to backend for verification
  /// 
  /// [email] - User's email address
  /// 
  /// **Example:**
  /// ```dart
  /// final response = await service.loginWithPasskey("user@example.com");
  /// if (response.isSuccess) {
  ///   print('Logged in! User ID: ${response.userId}');
  /// }
  /// ```
  /// 
  /// **Throws:** [PasskeyException] if biometric authentication fails
  Future<PasskeyLoginResponse> loginWithPasskey(String email) async {
    try {
      // Step 1: Get signin options from backend
      debugPrint('[PasskeyAuth] Starting passkey login for: $email');
      final optionsData = await PasskeySigninHelper.getSigninOptions(email);

      if (optionsData == null) {
        return PasskeyLoginResponse(
          success: false,
          message: 'Failed to get signin options from server',
        );
      }

      // Step 2: Get credential using native platform (Android/iOS)
      final credentialData = await PasskeyCredentialHelper.getCredential(
        optionsData,
      );

      // Step 3: Complete signin with backend
      return await PasskeySigninHelper.completeSignin(
        optionsData['webauthnGeneratedOptionsId'],
        credentialData,
      );
    } on PasskeyException catch (e) {
      debugPrint('[PasskeyAuth] Passkey login exception: $e');
      return PasskeyLoginResponse(
        success: false,
        message: 'Passkey error: ${e.message}',
      );
    } catch (e) {
      debugPrint('[PasskeyAuth] Passkey login failed: $e');
      return PasskeyLoginResponse(
        success: false,
        message: 'Login error: $e',
      );
    }
  }
}

// ============================================================================
// PASSKEY REGISTRATION HELPER
// ============================================================================

/// Helper class for passkey registration operations
class PasskeyRegistrationHelper {
  PasskeyRegistrationHelper._(); // Private constructor

  /// Get passkey registration options from backend
  static Future<Map<String, dynamic>?> getRegistrationOptions(
    String email,
    String username,
  ) async {
    final url = AuthConstants.buildUrl(AuthConstants.passkeyRegisterOptionsEndpoint);
    debugPrint('[PasskeyRegistration] Getting registration options: $url');

    final response = await AuthHelpers.makePostRequest(url, {
      'email': email,
      'displayName': username,
    });

    debugPrint('[PasskeyRegistration] Response: ${response.statusCode}');

    if (response.statusCode != 200) {
      debugPrint('[PasskeyRegistration] Failed: ${response.body}');
      return null;
    }

    return jsonDecode(response.body);
  }

  /// Complete passkey signup with backend
  static Future<PasskeyRegistrationResponse> completeSignup(
    String optionsId,
    Map<String, dynamic> credential,
  ) async {
    final url = AuthConstants.buildUrl(AuthConstants.passkeySignupEndpoint);
    debugPrint('[PasskeyRegistration] Completing signup: $url');

    final response = await AuthHelpers.makePostRequest(url, {
      'webauthnGeneratedOptionsId': optionsId,
      'credential': credential,
      'shouldTryLinkingWithSessionUser': false,
    });

    debugPrint('[PasskeyRegistration] Signup response: ${response.statusCode}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK') {
        return PasskeyRegistrationResponse(
          success: true,
          message: 'Passkey registered successfully!',
          userId: data['user']?['id'],
        );
      }
    }

    return PasskeyRegistrationResponse(
      success: false,
      message: 'Failed to register: ${response.body}',
    );
  }
}

// ============================================================================
// PASSKEY SIGNIN HELPER
// ============================================================================

/// Helper class for passkey signin operations
class PasskeySigninHelper {
  PasskeySigninHelper._(); // Private constructor

  /// Get passkey signin options from backend
  static Future<Map<String, dynamic>?> getSigninOptions(String email) async {
    final url = AuthConstants.buildUrl(AuthConstants.passkeySigninOptionsEndpoint);
    debugPrint('[PasskeySignin] Getting signin options: $url');

    final response = await AuthHelpers.makePostRequest(url, {'email': email});
    debugPrint('[PasskeySignin] Response: ${response.statusCode}');

    if (response.statusCode != 200) {
      debugPrint('[PasskeySignin] Failed: ${response.body}');
      return null;
    }

    return jsonDecode(response.body);
  }

  /// Complete passkey signin with backend
  static Future<PasskeyLoginResponse> completeSignin(
    String optionsId,
    Map<String, dynamic> credential,
  ) async {
    final url = AuthConstants.buildUrl(AuthConstants.passkeySigninEndpoint);
    debugPrint('[PasskeySignin] Completing signin: $url');

    final response = await AuthHelpers.makePostRequest(url, {
      'webauthnGeneratedOptionsId': optionsId,
      'credential': credential,
      'shouldTryLinkingWithSessionUser': false,
    });

    debugPrint('[PasskeySignin] Signin response: ${response.statusCode}');

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'OK') {
        return PasskeyLoginResponse(
          success: true,
          message: 'Login successful!',
          userId: data['user']?['id'],
        );
      }
    }

    return PasskeyLoginResponse(
      success: false,
      message: 'Failed to signin: ${response.body}',
    );
  }
}

// ============================================================================
// PASSKEY CREDENTIAL HELPER
// ============================================================================

/// Helper class for native platform credential operations
/// 
/// Communicates with:
/// - Android: Credential Manager API
/// - iOS: Authentication Services framework
class PasskeyCredentialHelper {
  PasskeyCredentialHelper._(); // Private constructor

  /// Create passkey credential using native platform
  /// 
  /// This triggers the biometric prompt on the user's device
  static Future<Map<String, dynamic>> createCredential(
    Map<String, dynamic> optionsData,
  ) async {
    debugPrint('[PasskeyCredential] Creating credential with native platform');

    // Build request for native platform
    final credentialRequestJson = PasskeyPlatformChannel.buildCreateCredentialRequest(
      challenge: optionsData['challenge'],
      rpId: optionsData['rp']['id'],
      rpName: optionsData['rp']['name'],
      userId: optionsData['user']['id'],
      userName: optionsData['user']['name'],
      userDisplayName: optionsData['user']['displayName'],
      pubKeyCredParams: List<Map<String, dynamic>>.from(
        optionsData['pubKeyCredParams'] ?? [],
      ),
      authenticatorSelection: optionsData['authenticatorSelection'] != null
          ? Map<String, dynamic>.from(optionsData['authenticatorSelection'])
          : null,
      timeout: optionsData['timeout'] ?? 60000,
    );

    // Call native platform (Android/iOS)
    final credentialResponseJson = await PasskeyPlatformChannel.createCredential(
      credentialRequestJson,
    );

    debugPrint('[PasskeyCredential] Credential created successfully');
    return jsonDecode(credentialResponseJson);
  }

  /// Get passkey credential using native platform
  /// 
  /// This triggers the biometric prompt for authentication
  static Future<Map<String, dynamic>> getCredential(
    Map<String, dynamic> optionsData,
  ) async {
    debugPrint('[PasskeyCredential] Getting credential from native platform');

    // Build request for native platform
    final credentialRequestJson = PasskeyPlatformChannel.buildGetCredentialRequest(
      challenge: optionsData['challenge'],
      rpId: optionsData['rpId'],
      timeout: optionsData['timeout'] ?? 60000,
    );

    // Call native platform (Android/iOS)
    final credentialResponseJson = await PasskeyPlatformChannel.getCredential(
      credentialRequestJson,
    );

    debugPrint('[PasskeyCredential] Credential retrieved successfully');
    return jsonDecode(credentialResponseJson);
  }
}
