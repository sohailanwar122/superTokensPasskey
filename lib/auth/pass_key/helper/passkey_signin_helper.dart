// ============================================================================
// PASSKEY SIGNIN HELPER
// ============================================================================
import 'dart:convert';
import 'package:demo_app/auth/response/auth_responses.dart';
import 'package:demo_app/constant/auth_constants.dart';
import 'package:demo_app/auth/network/auth_helpers.dart';
import 'package:flutter/material.dart';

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