/// Authentication constants for SuperTokens configuration
/// 
/// Update these values to match your backend configuration
class AuthConstants {
  // Private constructor to prevent instantiation
  AuthConstants._();

  /// SuperTokens API domain
  /// 
  /// Example: "http://192.168.88.41:3001" or "https://api.yourapp.com"
  static const String apiDomain = "https://supertokens-api-dev.ozqr.dev";

  /// SuperTokens API base path
  /// 
  /// Default: "/auth"
  static const String apiBasePath = "/auth";

  // ============================================================================
  // EMAIL/PASSWORD ENDPOINTS
  // ============================================================================

  /// Email/Password signup endpoint
  static const String signupEndpoint = "/signup";

  /// Email/Password signin endpoint
  static const String signinEndpoint = "/signin";

  /// Email exists check endpoint
  static const String emailExistsEndpoint = "/emailpassword/email/exists";

  // ============================================================================
  // PASSKEY/WEBAUTHN ENDPOINTS
  // ============================================================================

  /// Passkey registration options endpoint
  static const String passkeyRegisterOptionsEndpoint = "/webauthn/options/register";

  /// Passkey signup (complete registration) endpoint
  static const String passkeySignupEndpoint = "/webauthn/signup";

  /// Passkey signin options endpoint
  static const String passkeySigninOptionsEndpoint = "/webauthn/options/signin";

  /// Passkey signin (complete authentication) endpoint
  static const String passkeySigninEndpoint = "/webauthn/signin";

  // ============================================================================
  // SESSION ENDPOINTS
  // ============================================================================

  /// Logout endpoint
  static const String logoutEndpoint = "/signout";

  /// Session check endpoint
  static const String sessionCheckEndpoint = "/session";

  // ============================================================================
  // HTTP HEADERS
  // ============================================================================

  /// Content-Type header for JSON requests
  static const Map<String, String> jsonHeaders = {
    'Content-Type': 'application/json',
  };

  // ============================================================================
  // HELPER METHODS
  // ============================================================================

  /// Build full URL from endpoint path
  static String buildUrl(String endpoint) => '$apiDomain$apiBasePath$endpoint';

  /// Build email exists URL with query parameter
  static String buildEmailExistsUrl(String email) =>
      '$apiDomain$apiBasePath$emailExistsEndpoint?email=$email';
}
