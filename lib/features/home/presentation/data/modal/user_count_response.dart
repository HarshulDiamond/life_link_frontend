class UserCountResponse {
  final bool success;
  final int count;
  final String? message;

  UserCountResponse({required this.success, required this.count,this.message});

  factory UserCountResponse.fromJson(Map<String, dynamic> json) {
    return UserCountResponse(
      success: json['success'],
      count: json['totalUsers'],
      message: json['message'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'success': success,
      'totalUsers': count,
      'message': message,
    };
  }
}