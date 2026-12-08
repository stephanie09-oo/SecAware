
import '../../data/models/reset_code_response_model.dart';

enum AuthOperation {
  login,
  signup,
  forgotPassword,
  verifyResetCode,
  resetPassword,
  changePassword,
  logout,
  getCurrentUser,
}

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {
  final AuthOperation? operation;

  AuthLoading([this.operation]);
}

class AuthSuccess extends AuthState {
  final AuthOperation? operation;

  AuthSuccess([this.operation]);
}

class AuthError extends AuthState {
  final String message;
  final AuthOperation? operation;

  AuthError(this.message, [this.operation]);
}

class AuthSessionChecking extends AuthState {}

class AuthAuthenticated extends AuthState {}

class AuthUnauthenticated extends AuthState {}

class AuthSessionError extends AuthState {
  final String message;

  AuthSessionError(this.message);
}

class AuthUserLoaded extends AuthState {
  final dynamic user;

  AuthUserLoaded(this.user);
}

class AuthResetCodeVerified extends AuthSuccess {
  final ResetCodeResponseModel response;

  AuthResetCodeVerified(this.response)
      : super(AuthOperation.verifyResetCode);
}
