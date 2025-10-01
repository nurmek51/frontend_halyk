// SMS API Models
class SendOtpRequest {
  final String phone;

  const SendOtpRequest({required this.phone});

  Map<String, dynamic> toJson() => {'phone': phone};
}

class SendOtpResponse {
  final bool success;
  final String? hash;
  final String? message;
  final String? error;

  const SendOtpResponse({
    required this.success,
    this.hash,
    this.message,
    this.error,
  });

  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    // The API response format is: {"phone": "+77777777772", "hash": "hash_value"}
    // Success is determined by the presence of the 'hash' field
    final hasHash = json['hash'] != null && json['hash'].toString().isNotEmpty;
    return SendOtpResponse(
      success: hasHash,
      hash: json['hash'],
      message: json['message'] ?? (hasHash ? 'OTP sent successfully' : null),
      error: json['error'],
    );
  }
}

class VerifyOtpRequest {
  final String phone;
  final String hash;
  final String otp;

  const VerifyOtpRequest({
    required this.phone,
    required this.hash,
    required this.otp,
  });

  Map<String, dynamic> toJson() => {'phone': phone, 'hash': hash, 'otp': otp};
}

class VerifyOtpResponse {
  final bool success;
  final String? token;
  final String? message;
  final String? error;
  final Map<String, dynamic>? userData;

  const VerifyOtpResponse({
    required this.success,
    this.token,
    this.message,
    this.error,
    this.userData,
  });

  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    // Handle the actual SMS API response format: {"phone": "...", "token": "..."}
    // Success is determined by the presence of the 'token' field
    final hasToken =
        json['token'] != null && json['token'].toString().isNotEmpty;
    return VerifyOtpResponse(
      success: hasToken,
      token: json['token'],
      message:
          json['message'] ?? (hasToken ? 'OTP verified successfully' : null),
      error: json['error'],
      userData:
          json['userData'] ??
          {'phone': json['phone']}, // Include phone in userData
    );
  }
}

// Token Exchange Models
class ExchangeTokenRequest {
  final String customToken;

  const ExchangeTokenRequest({required this.customToken});

  Map<String, dynamic> toJson() => {'custom_token': customToken};
}

class ExchangeTokenResponse {
  final bool success;
  final String? accessToken;
  final String? refreshToken;
  final String? tokenType;
  final int? expiresIn;
  final String? message;
  final String? error;

  const ExchangeTokenResponse({
    required this.success,
    this.accessToken,
    this.refreshToken,
    this.tokenType,
    this.expiresIn,
    this.message,
    this.error,
  });

  factory ExchangeTokenResponse.fromJson(Map<String, dynamic> json) {
    final hasAccessToken = json['access_token'] != null && 
        json['access_token'].toString().isNotEmpty;
    return ExchangeTokenResponse(
      success: json['success'] ?? hasAccessToken,
      accessToken: json['access_token'],
      refreshToken: json['refresh_token'],
      tokenType: json['token_type'] ?? 'Bearer',
      expiresIn: json['expires_in'],
      message: json['message'],
      error: json['error'],
    );
  }
}
