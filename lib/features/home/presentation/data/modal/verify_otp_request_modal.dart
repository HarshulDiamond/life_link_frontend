import 'package:life_link/features/home/presentation/data/modal/users.dart';

class VerifyOtpRequest {
  final String number;
  final String otp;

  VerifyOtpRequest({required this.number, required this.otp});

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'otp': otp,
    };
  }

  // Create from JSON
  factory VerifyOtpRequest.fromJson(Map<String, dynamic> json) {
    return VerifyOtpRequest(
      number: json['number'] as String,
      otp: json['otp'] as String,
    );
  }
}

class VerifyOtpResponse {
  final bool success;
  final String message;
  final bool isRegistered;
  final String? token; // Nullable
  final UserData? user;    // Nullable

  VerifyOtpResponse({
    required this.success,
    required this.message,
    required this.isRegistered,
    this.token,
    this.user,
  });


  // Create from JSON
  factory VerifyOtpResponse.fromJson(Map<String, dynamic> json) {
    return VerifyOtpResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      isRegistered: json['isRegistered'] as bool,
      token: json['token'] as String?,
      user: json['user'] != null ? UserData.fromJson(json['user']) : null,
    );
  }
}

