import 'package:equatable/equatable.dart';
import 'package:life_link/features/home/presentation/data/modal/users.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();
  @override
  List<Object> get props => [];
}

/// Event triggered when user requests an OTP for a phone number.
class SendOtpEvent extends AuthEvent {
  final String phoneNumber;
  const SendOtpEvent({required this.phoneNumber});
  @override
  List<Object> get props => [phoneNumber];
}

/// Event triggered when user verifies the OTP.
class VerifyOtpEvent extends AuthEvent {
  final String otp;
  final String phoneNumber;
  const VerifyOtpEvent({required this.otp,required this.phoneNumber});
  @override
  List<Object> get props => [otp];
}
class RegisterUserEvent extends AuthEvent {
  final RegisterUserRequest userData;
  const RegisterUserEvent({required this.userData});
}
class GetUserCountEvent extends AuthEvent {}
