import 'package:my_app_teste/model/response_cadastrar_usuario_dto.dart';
import 'package:my_app_teste/services/api_service.dart';
import 'package:my_app_teste/services/auth_service.dart';
import 'package:my_app_teste/services/storage_service.dart';

class RegistrarUsuarioService {
  final ApiService _apiService = ApiService();
  late final AuthService _authService;

  RegistrarUsuarioService() {
    _authService = AuthService(
      apiService: _apiService,
      storageService: StorageService(),
    );
  }

  Future<ResponseCadastrarUsuario> registrarUsuario(
    String name,
    String email,
    String password,
  ) async {
    try {
      final result = await _authService.register(name, email, password);

      if (result['success'] as bool) {
        return ResponseCadastrarUsuario();
      } else {
        return ResponseCadastrarUsuario(
          message: result['message'] ?? 'Erro ao registrar usuário',
        );
      }
    } catch (e) {
      return ResponseCadastrarUsuario(message: e.toString());
    }
  }
}
