class StorageService {
  static const String _tokenKey = 'auth_token';
  static final Map<String, String> _localStorage = {};

  Future<void> setToken(String token) async {
    _localStorage[_tokenKey] = token;
  }

  Future<String?> getToken() async {
    return _localStorage[_tokenKey];
  }

  Future<void> removeToken() async {
    _localStorage.remove(_tokenKey);
  }

  Future<void> clear() async {
    _localStorage.clear();
  }

  Future<bool> hasToken() async {
    return _localStorage.containsKey(_tokenKey);
  }
}
