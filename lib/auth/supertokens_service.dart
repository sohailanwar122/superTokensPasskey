import 'package:demo_app/auth/response/auth_responses.dart';

import 'email_password/email_password_auth_service.dart';
import 'pass_key/passkey_auth_service.dart';
import 'session_service.dart';

/// Main authentication service (Facade Pattern)
///
/// This is the primary entry point for all authentication operations.
/// It delegates to specialized services:
/// - [EmailPasswordAuthService] for email/password auth
/// - [PasskeyAuthService] for biometric/passkey auth
/// - [SessionService] for session management
///
/// **Usage:**
/// ```dart
/// final authService = SuperTokensAuthService();
///
/// // Email/Password
/// await authService.signUp("user@example.com", "password");
/// await authService.signIn("user@example.com", "password");
///
/// // Passkeys
/// await authService.registerWithPasskey("user@example.com", "John Doe");
/// await authService.loginWithPasskey("user@example.com");
///
/// // Session
/// await authService.logout();
/// final isLoggedIn = await authService.isLoggedIn();
/// ```
class SuperTokensAuthService {
  // Specialized services
  final _emailPasswordService = EmailPasswordAuthService();
  final _passkeyService = PasskeyAuthService();
  final _sessionService = SessionService();

  // ============================================================================
  // EMAIL/PASSWORD AUTHENTICATION
  // ============================================================================

  /// Sign up a new user with email and password
  ///
  /// Delegates to [EmailPasswordAuthService.signUp]
  Future<SignUpResponse> signUp(
    String email,
    String password, {
    Map<String, String>? additionalFields,
  }) {
    return _emailPasswordService.signUp(
      email,
      password,
      additionalFields: additionalFields,
    );
  }

  /// Sign in with email and password
  ///
  /// Delegates to [EmailPasswordAuthService.signIn]
  Future<SignInResponse> signIn(String email, String password) {
    return _emailPasswordService.signIn(email, password);
  }

  /// Check if an email exists
  ///
  /// Delegates to [EmailPasswordAuthService.checkEmailExists]
  Future<EmailExistsResponse> checkEmailExists(String email) {
    return _emailPasswordService.checkEmailExists(email);
  }

  // ============================================================================
  // PASSKEY/WEBAUTHN AUTHENTICATION
  // ============================================================================

  /// Register with passkey (biometric)
  ///
  /// Delegates to [PasskeyAuthService.registerWithPasskey]
  Future<PasskeyRegistrationResponse> registerWithPasskey(
    String email,
    String username,
  ) {
    return _passkeyService.registerWithPasskey(email, username);
  }

  /// Login with passkey (biometric)
  ///
  /// Delegates to [PasskeyAuthService.loginWithPasskey]
  Future<PasskeyLoginResponse> loginWithPasskey(String email) {
    return _passkeyService.loginWithPasskey(email);
  }

  // ============================================================================
  // SESSION MANAGEMENT
  // ============================================================================

  /// Logout current user
  ///
  /// Delegates to [SessionService.logout]
  Future<void> logout() {
    return _sessionService.logout();
  }

  /// Check if user is logged in
  ///
  /// Delegates to [SessionService.isLoggedIn]
  Future<bool> isLoggedIn() {
    return _sessionService.isLoggedIn();
  }

  /// Refresh current session
  ///
  /// Delegates to [SessionService.refreshSession]
  Future<bool> refreshSession() {
    return _sessionService.refreshSession();
  }

  // ============================================================================
  // DIRECT SERVICE ACCESS (Advanced Usage)
  // ============================================================================

  /// Get direct access to email/password service
  ///
  /// For advanced usage or if you need additional methods
  EmailPasswordAuthService get emailPassword => _emailPasswordService;

  /// Get direct access to passkey service
  ///
  /// For advanced usage or if you need additional methods
  PasskeyAuthService get passkey => _passkeyService;

  /// Get direct access to session service
  ///
  /// For advanced usage or if you need additional methods
  SessionService get session => _sessionService;
}
