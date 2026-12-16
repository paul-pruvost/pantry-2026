import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'package:pantry/blocs/auth_state.dart';
import 'package:pantry/data/api_failure.dart';
import 'package:pantry/data/auth_repository.dart';
import 'package:pantry/data/token_store.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository, this._tokenStore) : super(const AuthSignedOut());

  final AuthRepository _repository;
  final TokenStore _tokenStore;

  Future<void> signIn(String username, String password) async {
    emit(const AuthLoading());
    try {
      final tokens = await _repository.login(
        username: username,
        password: password,
      );
      _tokenStore.tokens = tokens;
      emit(AuthAuthenticated(username));
    } on ApiFailure catch (failure) {
      emit(AuthError(failure));
    }
  }

  void signOut() {
    _tokenStore.clear();
    emit(const AuthSignedOut());
  }
}
