import 'package:demo_app/auth/pass_key/helper/passkey_credential_helper.dart';
import 'package:demo_app/auth/pass_key/helper/passkey_registration_helper.dart';
import 'package:demo_app/auth/pass_key/helper/passkey_signin_helper.dart';
import 'package:demo_app/auth/response/auth_responses.dart';
import 'package:flutter/foundation.dart';

import 'native/passkey_platform_channel.dart';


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






