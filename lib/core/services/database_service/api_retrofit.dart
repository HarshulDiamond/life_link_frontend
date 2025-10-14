// lib/core/network/api_retrofit.dart

// CRITICAL: These imports are necessary for annotations and networking.


import 'dart:io';

import 'package:dio/dio.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:retrofit/retrofit.dart';
import 'package:path/path.dart' as p;


// IMPORTANT: Make sure the paths to your data models are correct.
import '../../../features/home/presentation/data/modal/create_request_response.dart';
import '../../../features/home/presentation/data/modal/send_otp_request.dart';
import '../../../features/home/presentation/data/modal/update_fcm_token.dart';
import '../../../features/home/presentation/data/modal/user_count_response.dart';
import '../../../features/home/presentation/data/modal/users.dart';
import '../../../features/home/presentation/data/modal/verify_otp_request_modal.dart';
import '../../../features/home/presentation/pages/blood_request_response.dart';

// CRITICAL: This line links this file to the generated file.
part 'api_retrofit.g.dart';

// ------------------- API Client Definition -------------------
@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String? baseUrl}) = _ApiClient;

  /// Fetches the total count of registered donors.
  @GET('/users/count')
  Future<UserCountResponse> getUserCount();

  /// Registers a new user with the provided details.
  @POST('/users/register')
  Future<RegisterUserResponse> registerUser(@Body() RegisterUserRequest user);

  @POST('/users/send-otp')
  Future<SendOtpResponse> sendOtp(@Body() SendOtpRequest request);

  /// Verifies the OTP and checks if the user is registered.
  @POST('/users/verify-otp')
  Future<VerifyOtpResponse> verifyOtp(@Body() VerifyOtpRequest request);

  @POST('/users/update-fcm-token')
  Future<UpdateFcmTokenResponse> updateFcmToken(
      @Body() UpdateFcmTokenRequest request);

  /// Fetches nearby blood donation requests.
  @GET('/blood/request')
  Future<BloodRequestsResponse> getBloodDonationRequests(
      @Query("userId") String userId,
      @Query("latitude") double? latitude,
      @Query("longitude") double? longitude,
      @Query("page") int page,
      @Query("limit") int limit,
      );

  /// **[CORRECTED]** Creates a new blood request.
  /// This now uses named parameters for better readability and safety.
  @POST('/blood/request')
  @MultiPart()
  Future<CreateRequestResponse> createBloodRequest({
    @Part(name: "requester") required String requester,
    @Part(name: "patientName") required String patientName,
    @Part(name: "patientAge") required int patientAge,
    @Part(name: "patientSex") required String patientSex,
    @Part(name: "bloodGroup") required String bloodGroup,
    @Part(name: "unitsRequired") required int unitsRequired,
    @Part(name: "hospitalName") required String hospitalName,
    @Part(name: "hospitalAddress") required String hospitalAddress,
    @Part(name: "contactNumber") required String contactNumber,
    @Part(name: "reason") String? reason,
    @Part(name: "location") required String location,
    @Part(name: "doctorPrescriptionUrl") required File doctorPrescriptionUrl,
  });
}