import 'dart:convert';
import 'dart:developer';
import 'package:flutter/services.dart';

class PasskeyPlatformChannel {
  static const MethodChannel _channel = MethodChannel('com.example.demo_app/passkey');

  /// Create a new passkey credential using the native platform
  /// 
  /// [requestJson] - The JSON request from the backend containing the challenge
  /// Returns the credential response JSON string
  static Future<String> createCredential(String requestJson) async {
    try {
      final String result = await _channel.invokeMethod('createCredential', {
        'requestJson': requestJson,
      });
      log('createCredential method channel: $requestJson');
      return result;
    } on PlatformException catch (e) {
      throw PasskeyException(
        'Failed to create credential: ${e.code} - ${e.message}',
        e.code,
      );
    }
  }

  /// Get an existing passkey credential using the native platform
  /// 
  /// [requestJson] - The JSON request from the backend containing the challenge
  /// Returns the authentication response JSON string
  static Future<String> getCredential(String requestJson) async {
    try {
      final String result = await _channel.invokeMethod('getCredential', {
        'requestJson': requestJson,
      });
      log('getCredential method channel: $requestJson');
      return result;
    } on PlatformException catch (e) {
      throw PasskeyException(
        'Failed to get credential: ${e.code} - ${e.message}',
        e.code,
      );
    }
  }

  /// Convert the backend registration options to the format required by native platforms
  /// Works for both Android Credential Manager and iOS Authentication Services
  static String buildCreateCredentialRequest({
    required String challenge,
    required String rpId,
    required String rpName,
    required String userId,
    required String userName,
    required String userDisplayName,
    required List<Map<String, dynamic>> pubKeyCredParams,
    Map<String, dynamic>? authenticatorSelection,
    int timeout = 60000,
  }) {
    final request = {
      'challenge': challenge,
      'rp': {
        'id': rpId,
        'name': rpName,
      },
      'user': {
        'id': userId,
        'name': userName,
        'displayName': userDisplayName,
      },
      'pubKeyCredParams': pubKeyCredParams
      // [
      //   {'type': 'public-key', 'alg': -7},  // ES256
      //   {'type': 'public-key', 'alg': -257}, // RS256
      // ]
      ,
      'timeout': timeout,
      'attestation': 'none',
      // 'authenticatorSelection': authenticatorSelection,
    };
    // Only include if backend sends it
    if (authenticatorSelection != null) {
      request['authenticatorSelection'] = authenticatorSelection;
    }
    return jsonEncode(request);
  }

  /// Convert the backend sign-in options to the format required by native platforms
  /// Works for both Android Credential Manager and iOS Authentication Services
  static String buildGetCredentialRequest({
    required String challenge,
    required String rpId,
    int timeout = 60000,
  }) {
    final request = {
      'challenge': challenge,
      'rpId': rpId,
      'timeout': timeout,
      'userVerification': 'required',
    };

    return jsonEncode(request);
  }
}

class PasskeyException implements Exception {
  final String message;
  final String? code;

  PasskeyException(this.message, [this.code]);

  @override
  String toString() => 'PasskeyException: $message';
}
