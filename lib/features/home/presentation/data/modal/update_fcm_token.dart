class UpdateFcmTokenRequest {
  final String fcmToken;
  final String platform; // e.g., 'android' or 'ios'
  final String userId;

  UpdateFcmTokenRequest({
    required this.fcmToken,
    required this.platform,
    required this.userId,
  });

  // Create an instance from JSON
  factory UpdateFcmTokenRequest.fromJson(Map<String, dynamic> json) {
    return UpdateFcmTokenRequest(
      fcmToken: json['fcmToken'] ?? '',
      platform: json['platform'] ?? '',
      userId: json['userId'] ?? '',
    );
  }

  // Convert an instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'fcmToken': fcmToken,
      'platform': platform,
      'userId': userId,
    };
  }
}
class UpdateFcmTokenResponse {
  final bool success;
  final String message;

  UpdateFcmTokenResponse({
    required this.success,
    required this.message,
  });

  // Create an instance from JSON
  factory UpdateFcmTokenResponse.fromJson(Map<String, dynamic> json) {
    return UpdateFcmTokenResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
    );
  }

  // Convert an instance to JSON
  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'message': message,
    };
  }
}
