import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthCodeSentSuccess extends AuthState {
  final String phoneNumber;
  final String message;
  const AuthCodeSentSuccess({required this.phoneNumber,required this.message});

  @override
  List<Object> get props => [phoneNumber];
}

class AuthLoggedIn extends AuthState {}

class AuthNeedsRegistration extends AuthState {
  final int? totalUsersCount;

  const AuthNeedsRegistration({this.totalUsersCount});

  /// Creates a copy of the current AuthLoggedIn instance with updated fields.
  AuthNeedsRegistration copyWith({
    int? totalUsersCount,
  }) {
    return AuthNeedsRegistration(
      totalUsersCount: totalUsersCount ?? this.totalUsersCount,
    );
  }

  @override
  List<Object?> get props => [totalUsersCount];
}

class AuthError extends AuthState {
  final String message;
  const AuthError(this.message);

  @override
  List<Object> get props => [message];
}