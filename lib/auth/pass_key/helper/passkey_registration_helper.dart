// ============================================================================
// PASSKEY REGISTRATION HELPER
// ============================================================================

import 'dart:convert';
import 'package:demo_app/auth/response/auth_responses.dart';
import 'package:demo_app/constant/auth_constants.dart';
import 'package:demo_app/auth/network/auth_helpers.dart';
import 'package:flutter/foundation.dart';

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