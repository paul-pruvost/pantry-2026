import 'package:injectable/injectable.dart';

import 'package:pantry/data/auth_repository.dart';

@lazySingleton
class TokenStore {
  AuthTokens? tokens;

  String? get accessToken => tokens?.accessToken;

  void clear() {
    tokens = null;
  }
}
