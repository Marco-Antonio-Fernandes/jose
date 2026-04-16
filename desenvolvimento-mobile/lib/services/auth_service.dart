import 'package:my_app_teste/services/api_service.dart';
import 'package:my_app_teste/services/storage_service.dart';

class AuthService {
  final ApiService _apiService;
  final StorageService _storageService;

  AuthService({
    required ApiService apiService,
    required StorageService storageService,
  })  : _apiService = apiService,
        _storageService = storageService;

  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await _apiService.post(
        '/auth/login',
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.statusCode == 200) {
        final data = response.data as Map<String, dynamic>;
        final token = data['access_token'] as String;

        await _storageService.setToken(token);
        _apiService.setAuthToken(token);

        return {
          'success': true,
          'data': data,
          'message': 'Login realizado com sucesso!',
        };
      }

      return {
        'success': false,
        'message': 'Erro ao fazer login',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro ao fazer login: $e',
      };
    }
  }

  Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await _apiService.post(
        '/auth/register',
        data: {
          'name': name,
          'email': email,
          'password': password,
          'role': 'usuario',
        },
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data,
          'message': 'Usuário registrado com sucesso!',
        };
      }

      return {
        'success': false,
        'message': 'Erro ao registrar usuário',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro ao registrar usuário: $e',
      };
    }
  }

  Future<Map<String, dynamic>> getMe() async {
    try {
      final response = await _apiService.get('/auth/me');

      if (response.statusCode == 200) {
        return {
          'success': true,
          'data': response.data,
        };
      }

      return {
        'success': false,
        'message': 'Erro ao buscar dados do usuário',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Erro ao buscar dados do usuário: $e',
      };
    }
  }

  Future<void> logout() async {
    await _storageService.removeToken();
    _apiService.removeAuthToken();
  }

  Future<bool> isAuthenticated() async {
    final token = await _storageService.getToken();
    return token != null && token.isNotEmpty;
  }

  Future<String?> getToken() async {
    return await _storageService.getToken();
  }

  Future<void> restoreSession() async {
    final token = await _storageService.getToken();
    if (token != null && token.isNotEmpty) {
      _apiService.setAuthToken(token);
    }
  }
}
