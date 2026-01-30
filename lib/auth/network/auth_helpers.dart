import 'dart:convert';
import 'dart:developer';
import 'package:demo_app/auth/response/auth_responses.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../../constant/auth_constants.dart';

/// Helper methods for SuperTokens authentication
class AuthHelpers {
  // Private constructor to prevent instantiation
  AuthHelpers._();

  // ============================================================================
  // HTTP REQUEST HELPERS
  // ============================================================================

  static Future<http.Response> makePostRequest(
      String url,
      Map<String, dynamic> body,
      ) async {
    final response = await http.post(
      Uri.parse(url),
      headers: AuthConstants.jsonHeaders,
      body: jsonEncode(body),
    );

    log('--- POST REQUEST ---');
    log('URL: $url');
    log('Request Body: ${jsonEncode(body)}');
    log('Status Code: ${response.statusCode}');
    log('Headers: ${response.headers}');
    log('Response Body: ${response.body}');
    log('--------------------');

    return response;
  }


  /// Make GET request
  static Future<http.Response> makeGetRequest(String url) {
    return http.get(Uri.parse(url));
  }

  // ============================================================================
  // FORM FIELD BUILDERS
  // ============================================================================

  /// Build form fields for email/password signup
  static List<Map<String, String>> buildSignupFormFields(
    String email,
    String password,
    Map<String, String>? additionalFields,
  ) {
    final formFields = <Map<String, String>>[
      {'id': 'email', 'value': email},
      {'id': 'password', 'value': password},
    ];

    additionalFields?.forEach((key, value) {
      formFields.add({'id': key, 'value': value});
    });

    return formFields;
  }

  // ============================================================================
  // LOGGING HELPERS
  // ============================================================================

  /// Log session tokens from response headers
  static void logSessionTokens(http.Response response) {
    final accessToken = response.headers['st-access-token'];
    final refreshToken = response.headers['st-refresh-token'];
    final frontToken = response.headers['front-token'];

    if (accessToken != null || refreshToken != null || frontToken != null) {
      debugPrint('[SuperTokens] Session tokens received:');
      debugPrint('  Access Token: ${accessToken != null ? "[Present]" : "[None]"}');
      debugPrint('  Refresh Token: ${refreshToken != null ? "[Present]" : "[None]"}');
      debugPrint('  Front Token: ${frontToken != null ? "[Present]" : "[None]"}');
    }
  }

  // ============================================================================
  // RESPONSE HANDLERS
  // ============================================================================

  /// Handle SignUp response
  static SignUpResponse handleSignUpResponse(http.Response response) {
    debugPrint('[SuperTokens] Sign up response: ${response.statusCode}');

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        return SignUpResponse.fromJson(data);
      } catch (e) {
        debugPrint('[SuperTokens] Failed to parse response: $e');
        return SignUpResponse(
          status: 'GENERAL_ERROR',
          message: 'Invalid response format',
        );
      }
    }

    return _handleErrorResponse(
      response,
      (data) => SignUpResponse.fromJson(data),
      'Sign up failed with status ${response.statusCode}',
    );
  }

  /// Handle SignIn response
  static SignInResponse handleSignInResponse(http.Response response) {
    debugPrint('[SuperTokens] Sign in response: ${response.statusCode}');

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        return SignInResponse.fromJson(data);
      } catch (e) {
        debugPrint('[SuperTokens] Failed to parse response: $e');
        return SignInResponse(
          status: 'GENERAL_ERROR',
          message: 'Invalid response format',
        );
      }
    }

    return _handleErrorResponse(
      response,
      (data) => SignInResponse.fromJson(data),
      'Sign in failed with status ${response.statusCode}',
    );
  }

  /// Handle EmailExists response
  static EmailExistsResponse handleEmailExistsResponse(http.Response response) {
    debugPrint('[SuperTokens] Email check response: ${response.statusCode}');

    if (response.statusCode == 200) {
      try {
        final data = jsonDecode(response.body);
        return EmailExistsResponse.fromJson(data);
      } catch (e) {
        debugPrint('[SuperTokens] Failed to parse response: $e');
        return EmailExistsResponse(
          status: 'GENERAL_ERROR',
          message: 'Invalid response format',
        );
      }
    }

    return _handleErrorResponse(
      response,
      (data) => EmailExistsResponse.fromJson(data),
      'Email check failed with status ${response.statusCode}',
    );
  }

  /// Generic error response handler
  static T _handleErrorResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>) fromJson,
    String defaultMessage,
  ) {
    // Check if response is HTML (404 error)
    if (response.body.startsWith('<') || response.body.contains('<html')) {
      return fromJson({
        'status': 'GENERAL_ERROR',
        'message': 'API endpoint not found. Check your API domain and base path.',
      });
    }

    // Try to parse error response
    try {
      final data = jsonDecode(response.body);
      return fromJson(data);
    } catch (e) {
      return fromJson({
        'status': 'GENERAL_ERROR',
        'message': defaultMessage,
      });
    }
  }
}
