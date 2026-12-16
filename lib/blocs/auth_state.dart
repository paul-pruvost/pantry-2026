import 'package:pantry/data/api_failure.dart';

sealed class AuthState {
  const AuthState();
}

final class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

final class AuthLoading extends AuthState {
  const AuthLoading();
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.username);

  final String username;
}

final class AuthError extends AuthState {
  const AuthError(this.failure);

  final ApiFailure failure;
}
