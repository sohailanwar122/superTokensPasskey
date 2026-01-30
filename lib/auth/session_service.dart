import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../constant/auth_constants.dart';

/// Service for session management
///
/// Handles user session operations:
/// - Logout (clear session)
/// - Check if user is logged in
///
/// Sessions are managed by SuperTokens via HTTP-only cookies
class SessionService {
  // ============================================================================
  // PUBLIC METHODS
  // ============================================================================

  /// Sign out the current user
  ///
  /// Clears the session on the backend and removes session cookies.
  /// After logout, the user will need to sign in again.
  ///
  /// **Example:**
  /// ```dart
  /// await sessionService.logout();
  /// // User is now logged out
  /// ```
  Future<void> logout() async {
    try {
      final url = AuthConstants.buildUrl(AuthConstants.logoutEndpoint);
      debugPrint('[Session] Logout request to: $url');

      await http.post(Uri.parse(url), headers: AuthConstants.jsonHeaders);

      debugPrint('[Session] Logout successful');
    } catch (e) {
      debugPrint('[Session] Logout failed: $e');
      // Don't throw error - best effort logout
    }
  }

  /// Check if a user is currently logged in
  ///
  /// Returns `true` if a valid session exists, `false` otherwise.
  ///
  /// Useful for:
  /// - Protecting routes/screens
  /// - Showing different UI for logged-in users
  /// - Auto-redirecting to login page
  ///
  /// **Example:**
  /// ```dart
  /// final isLoggedIn = await sessionService.isLoggedIn();
  /// if (!isLoggedIn) {
  ///   // Redirect to login page
  /// }
  /// ```
  Future<bool> isLoggedIn() async {
    try {
      final url = AuthConstants.buildUrl(AuthConstants.sessionCheckEndpoint);
      debugPrint('[Session] Checking session: $url');

      final response = await http.get(
        Uri.parse(url),
        headers: AuthConstants.jsonHeaders,
      );

      final loggedIn = response.statusCode == 200;
      debugPrint('[Session] User logged in: $loggedIn');

      return loggedIn;
    } catch (e) {
      debugPrint('[Session] Session check failed: $e');
      return false;
    }
  }

  /// Refresh the current session
  ///
  /// Extends the session expiry time.
  /// Usually called automatically by SuperTokens, but can be manually triggered.
  ///
  /// **Example:**
  /// ```dart
  /// await sessionService.refreshSession();
  /// ```
  Future<bool> refreshSession() async {
    try {
      final url =
          '${AuthConstants.apiDomain}${AuthConstants.apiBasePath}/session/refresh';
      debugPrint('[Session] Refreshing session: $url');

      final response = await http.post(
        Uri.parse(url),
        headers: AuthConstants.jsonHeaders,
      );

      final success = response.statusCode == 200;
      debugPrint(
        '[Session] Session refresh: ${success ? "success" : "failed"}',
      );

      return success;
    } catch (e) {
      debugPrint('[Session] Session refresh failed: $e');
      return false;
    }
  }
}
