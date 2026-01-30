// ============================================================================
// PASSKEY CREDENTIAL HELPER
// ============================================================================

import 'dart:convert';

import 'package:demo_app/auth/pass_key/native/passkey_platform_channel.dart';
import 'package:flutter/foundation.dart';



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