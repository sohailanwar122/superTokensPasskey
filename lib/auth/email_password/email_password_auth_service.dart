import 'package:demo_app/auth/response/auth_responses.dart';
import 'package:flutter/foundation.dart';
import '../../constant/auth_constants.dart';
import '../network/auth_helpers.dart';

/// Service for email/password authentication
///
/// Handles traditional username/password authentication flows:
/// - User registration (signup)
/// - User login (signin)
/// - Email existence validation
class EmailPasswordAuthService {
  // ============================================================================
  // PUBLIC METHODS
  // ============================================================================

  /// Sign up a new user with email and password
  ///
  /// [email] - User's email address
  /// [password] - User's password
  /// [additionalFields] - Optional fields like name, age, etc.
  ///
  /// Example:
  /// ```dart
  /// final response = await service.signUp(
  ///   "user@example.com",
  ///   "password123",
  ///   additionalFields: {'name': 'John Doe'},
  /// );
  /// ```
  Future<SignUpResponse> signUp(
    String email,
    String password, {
    Map<String, String>? additionalFields,
  }) async {
    try {
      final url = AuthConstants.buildUrl(AuthConstants.signupEndpoint);
      final formFields = AuthHelpers.buildSignupFormFields(
        email,
        password,
        additionalFields,
      );

      debugPrint('[EmailPasswordAuth] Sign up request to: $url');

      final response = await AuthHelpers.makePostRequest(url, {
        'formFields': formFields,
      });

      return AuthHelpers.handleSignUpResponse(response);
    } catch (e) {
      debugPrint('[EmailPasswordAuth] Sign up failed: $e');
      return SignUpResponse(
        status: 'GENERAL_ERROR',
        message: 'Network error: $e',
      );
    }
  }

  /// Sign in an existing user with email and password
  ///
  /// [email] - User's email address
  /// [password] - User's password
  ///
  /// Returns [SignInResponse] with user data and status
  /// Session tokens are automatically handled via HTTP-only cookies
  ///
  /// Example:
  /// ```dart
  /// final response = await service.signIn("user@example.com", "password123");
  /// if (response.isSuccess) {
  ///   print('Welcome ${response.user?['email']}');
  /// }
  /// ```
  Future<SignInResponse> signIn(String email, String password) async {
    try {
      final url = AuthConstants.buildUrl(AuthConstants.signinEndpoint);
      final body = {
        'formFields': [
          {'id': 'email', 'value': email},
          {'id': 'password', 'value': password},
        ]
      };

      debugPrint('[EmailPasswordAuth] Sign in request to: $url');

      final response = await AuthHelpers.makePostRequest(url, body);
      AuthHelpers.logSessionTokens(response);

      return AuthHelpers.handleSignInResponse(response);
    } catch (e) {
      debugPrint('[EmailPasswordAuth] Sign in failed: $e');
      return SignInResponse(
        status: 'GENERAL_ERROR',
        message: 'Network error: $e',
      );
    }
  }

  /// Check if an email already exists in the system
  ///
  /// Useful for:
  /// - Pre-signup validation
  /// - Showing "email already taken" errors
  /// - Preventing duplicate accounts
  ///
  /// [email] - Email address to check
  ///
  /// Example:
  /// ```dart
  /// final response = await service.checkEmailExists("user@example.com");
  /// if (response.emailExists) {
  ///   print('Email already registered');
  /// }
  /// ```
  Future<EmailExistsResponse> checkEmailExists(String email) async {
    try {
      final url = AuthConstants.buildEmailExistsUrl(email);
      debugPrint('[EmailPasswordAuth] Email check request to: $url');

      final response = await AuthHelpers.makeGetRequest(url);
      return AuthHelpers.handleEmailExistsResponse(response);
    } catch (e) {
      debugPrint('[EmailPasswordAuth] Email exists check failed: $e');
      return EmailExistsResponse(
        status: 'GENERAL_ERROR',
        message: 'Network error: $e',
      );
    }
  }
}
