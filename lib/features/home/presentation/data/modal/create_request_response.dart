// lib/features/home/presentation/pages/create_request_response.dart

import '../../pages/blood_request_response.dart';

class CreateRequestResponse {
  final bool success;
  final String message;


  CreateRequestResponse({
    required this.success,
    required this.message,

  });

  // --- fromJson ---
  factory CreateRequestResponse.fromJson(Map<String, dynamic> json) {
    return CreateRequestResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',

    );
  }

  // --- toJson ---
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,

    };
  }
}
