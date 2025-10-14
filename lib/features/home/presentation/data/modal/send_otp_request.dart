class SendOtpRequest {
  final String number;

  SendOtpRequest({required this.number});

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'number': number,
    };
  }

  // Create from JSON
  factory SendOtpRequest.fromJson(Map<String, dynamic> json) {
    return SendOtpRequest(
      number: json['number'] as String,
    );
  }
}

class SendOtpResponse {
  final bool success;
  final String message;
  final String? otp; // Nullable

  SendOtpResponse({required this.success, required this.message, this.otp});

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
      'otp': otp,
    };
  }

  // Create from JSON
  factory SendOtpResponse.fromJson(Map<String, dynamic> json) {
    return SendOtpResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      otp: json['otp'] as String?,
    );
  }
}
