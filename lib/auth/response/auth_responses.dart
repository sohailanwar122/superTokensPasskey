// Response models for SuperTokens authentication API
//
/// These models represent the data returned from SuperTokens backend
library;


// ============================================================================
// EMAIL/PASSWORD RESPONSE MODELS
// ============================================================================

/// Response from email/password sign up
class SignUpResponse {
  final String status;
  final String? message;
  final String? reason;
  final bool? exists;
  final Map<String, dynamic>? user;

  SignUpResponse({
    required this.status,
    this.message,
    this.reason,
    this.exists,
    this.user,
  });

  factory SignUpResponse.fromJson(Map<String, dynamic> json) {
    return SignUpResponse(
      status: json['status'],
      message: json['message'],
      reason: json['reason'],
      exists: json['exists'],
      user: json['user'],
    );
  }

  bool get isSuccess => status == 'OK';
  bool get isFieldError => status == 'FIELD_ERROR';
  bool get isGeneralError => status == 'GENERAL_ERROR';
}

/// Response from email/password sign in
class SignInResponse {
  final String status;
  final String? message;
  final String? reason;
  final Map<String, dynamic>? user;

  SignInResponse({
    required this.status,
    this.message,
    this.reason,
    this.user,
  });

  factory SignInResponse.fromJson(Map<String, dynamic> json) {
    return SignInResponse(
      status: json['status'],
      message: json['message'],
      reason: json['reason'],
      user: json['user'],
    );
  }

  bool get isSuccess => status == 'OK';
  bool get isWrongCredentials => status == 'WRONG_CREDENTIALS_ERROR';
  bool get isGeneralError => status == 'GENERAL_ERROR';
}

/// Response from email exists check
class EmailExistsResponse {
  final String status;
  final String? message;
  final bool? exists;

  EmailExistsResponse({
    required this.status,
    this.message,
    this.exists,
  });

  factory EmailExistsResponse.fromJson(Map<String, dynamic> json) {
    return EmailExistsResponse(
      status: json['status'],
      message: json['message'],
      exists: json['exists'],
    );
  }

  bool get isSuccess => status == 'OK';
  bool get emailExists => exists ?? false;
}

// ============================================================================
// PASSKEY/WEBAUTHN RESPONSE MODELS
// ============================================================================

/// Response from passkey registration
class PasskeyRegistrationResponse {
  final bool success;
  final String message;
  final String? userId;

  PasskeyRegistrationResponse({
    required this.success,
    required this.message,
    this.userId,
  });

  bool get isSuccess => success;
}

/// Response from passkey login
class PasskeyLoginResponse {
  final bool success;
  final String message;
  final String? userId;

  PasskeyLoginResponse({
    required this.success,
    required this.message,
    this.userId,
  });

  bool get isSuccess => success;
}
