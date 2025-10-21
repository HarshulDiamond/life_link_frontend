import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:life_link/core/services/storage_service.dart';
import 'package:life_link/features/auth/presentation/bloc/auth_event.dart';
import 'package:life_link/features/auth/presentation/bloc/auth_state.dart';
import 'package:life_link/features/home/presentation/data/modal/update_fcm_token.dart';

import '../../../../core/di/service_locator.dart';
import '../../../../core/services/database_service/api_retrofit.dart';
import '../../../home/presentation/data/modal/send_otp_request.dart';
import '../../../home/presentation/data/modal/verify_otp_request_modal.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final StorageService storageService;
  final ApiClient apiClient;

  AuthBloc({required this.storageService, required this.apiClient})
      : super(AuthInitial()) {
    on<SendOtpEvent>(_onSendOtp);
    on<VerifyOtpEvent>(_onVerifyOtp);
    on<RegisterUserEvent>(_onRegistered);
    on<GetUserCountEvent>(_onGetUserCountEvent);
  }

  // -------------------- Send OTP --------------------
  Future<void> _onSendOtp(SendOtpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await apiClient.sendOtp(
        SendOtpRequest(number: event.phoneNumber),
      );

      if (response.success) {
        emit(AuthCodeSentSuccess(
            phoneNumber: event.phoneNumber, message: response.message));
      } else {
        emit(AuthError(response.message));
      }
    } on DioException catch (e) {
      print('DioException sending OTP: $e');
      emit(AuthError('Failed to send OTP. Check your internet.$e'));
    } catch (e) {
      print('Unexpected error sending OTP: $e');
      emit(AuthError('An unexpected error occurred: $e.'));
    }
  }

  // -------------------- Verify OTP --------------------
  Future<void> _onVerifyOtp(
      VerifyOtpEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await apiClient.verifyOtp(
        VerifyOtpRequest(number: event.phoneNumber, otp: event.otp),
      );

      if (response.success) {
        print(response);
        // Save token and user ID if available
        if (response.token != null && response.user?.id != null) {
          await storageService.saveToken(response.token!);
          await storageService.saveUserId(response.user!.id!);

        }
        final fcmToken = getIt<StorageService>().getFcmToken();
        if(fcmToken!=null && response.user?.id!=null) {
          await getIt<ApiClient>().updateFcmToken(UpdateFcmTokenRequest(
            fcmToken: fcmToken,
            platform: "ANDROID",
            // Or determine dynamically e.g., using Platform.isIOS
            userId: response.user!.id!,
          ));
        }

        if (response.isRegistered) {
          emit(AuthLoggedIn());
        } else {
          emit(AuthNeedsRegistration());
        }
      } else {
        emit(AuthError(response.message));
      }
    } on DioException catch (e) {
      print('DioException verifying OTP: $e');
      emit(AuthError('Failed to verify OTP. Check your internet.$e'));
    } catch (e) {
      print('Unexpected error verifying OTP: $e');
      emit(AuthError('An unexpected error occurred.$e'));
    }
  }

  // -------------------- Register User --------------------
  Future<void> _onRegistered(
      RegisterUserEvent event, Emitter<AuthState> emit) async {
    emit(AuthLoading());
    try {
      final response = await apiClient.registerUser(event.userData);

      if (response.success == true) {
        if (response.token != null && response.user?.id != null) {
          await storageService.saveToken(response.token!);
          await storageService.saveUserId(response.user!.id!);
        }
        final fcmToken = getIt<StorageService>().getFcmToken();
        if(fcmToken!=null && response.user!.id!=null) {
          await getIt<ApiClient>().updateFcmToken(UpdateFcmTokenRequest(
            fcmToken: fcmToken,
            platform: "ANDROID",
            // Or determine dynamically e.g., using Platform.isIOS
            userId: response.user!.id!,
          ));
        }
        emit(AuthLoggedIn());
      } else {
        emit(AuthError(response.message ?? 'Registration failed'));
      }
    } on DioException catch (e) {
      print('DioException during registration: $e');
      emit(AuthError('Could not connect to server.'));
    } catch (e) {
      print('Unexpected error during registration: $e');
      emit(AuthError('An unexpected error occurred.'));
    }
  }

  // -------------------- Get User Count --------------------
  Future<void> _onGetUserCountEvent(
      GetUserCountEvent event, Emitter<AuthState> emit) async {
    final currentState = state;

    if (currentState is AuthNeedsRegistration) {
      try {
        final apiResponse = await apiClient.getUserCount();
        if (apiResponse.success) {
          emit(currentState.copyWith(totalUsersCount: apiResponse.count));
        } else {
          print('API Error: ${apiResponse.message}');
        }
      } on DioException catch (e) {
        print('Failed to fetch user count (DioException): $e');
      } catch (e) {
        print('Unexpected error fetching user count: $e');
      }
    }
  }
}
