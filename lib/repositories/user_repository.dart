

import '../core/services/database_service/api_retrofit.dart';
import '../features/home/presentation/data/modal/user_count_response.dart';
import '../features/home/presentation/data/modal/users.dart';

class UserRepository {
  final ApiClient _apiClient;

  UserRepository({required ApiClient apiClient}) : _apiClient = apiClient;

  Future<RegisterUserResponse> registerUser(RegisterUserRequest request) async {
    try {
      final response = await _apiClient.registerUser(request);
      return response;
    } catch (e) {
      // It's good practice to catch specific DioErrors and handle them
      // but for now, we'll rethrow the error.
      rethrow;
    }
  }

  Future<UserCountResponse> getDonorCount() async {
    try {
      final response = await _apiClient.getUserCount();
      return response;
    } catch (e) {
      rethrow;
    }
  }
}
