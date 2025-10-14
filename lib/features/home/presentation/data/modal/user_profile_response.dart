// lib/features/home/presentation/data/modal/profile_response.dart

import 'package:life_link/features/home/presentation/pages/blood_request_response.dart';
import 'package:life_link/features/home/presentation/data/modal/users.dart'; // Assuming your User model is here

class UserProfileResponse {
  final bool success;
  final UserProfileData data;

  UserProfileResponse({required this.success, required this.data});

  factory UserProfileResponse.fromJson(Map<String, dynamic> json) {
    return UserProfileResponse(
      success: json['success'],
      data: UserProfileData.fromJson(json['data']),
    );
  }
}

class UserProfileData {
  final RegisterUserRequest user; // Reusing your existing User model
  final List<Request> requests;

  UserProfileData({required this.user, required this.requests});

  factory UserProfileData.fromJson(Map<String, dynamic> json) {
    return UserProfileData(
      user: RegisterUserRequest.fromJson(json['user']),
      requests: List<Request>.from(json['requests'].map((x) => Request.fromJson(x))),
    );
  }
}