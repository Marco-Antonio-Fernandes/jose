# 🚀 Quick Start - Integração Mobile-API

## 1️⃣ Preparação Inicial

### Na API (api-dev-mobile)

```bash
cd C:\Users\marco\Documents\Projetos\jose\api-dev-mobile

# Instalar dependências
npm install

# Configurar variáveis de ambiente
# Copiar .env.example para .env e preencher valores

# Executar migrações do banco (se houver)
npm run migrate

# Iniciar servidor
npm run dev
```

A API estará disponível em: `http://localhost:3000/api`

### No Mobile (desenvolvimento-mobile)

```bash
cd C:\Users\marco\Documents\Projetos\jose\desenvolvimento-mobile

# Instalar dependências
flutter pub get

# Executar app
flutter run
```

## 2️⃣ Usar os Serviços

### Exemplo 1: Login

```dart
import 'package:my_app_teste/services/api_service.dart';
import 'package:my_app_teste/services/auth_service.dart';
import 'package:my_app_teste/services/storage_service.dart';

// Inicializar serviços
final authService = AuthService(
  apiService: ApiService(),
  storageService: StorageService(),
);

// Fazer login
final result = await authService.login('usuario@email.com', 'senha123');

if (result['success'] as bool) {
  print('Login bem-sucedido!');
  print('Token: ${result['data']['access_token']}');
} else {
  print('Erro: ${result['message']}');
}
```

### Exemplo 2: Registrar Usuário

```dart
final result = await authService.register(
  'João Silva',
  'joao@email.com',
  'senha123',
);

if (result['success'] as bool) {
  print('Usuário registrado com sucesso!');
} else {
  print('Erro no registro: ${result['message']}');
}
```

### Exemplo 3: Obter Dados do Usuário

```dart
final result = await authService.getMe();

if (result['success'] as bool) {
  final userData = result['data'];
  print('Usuário: ${userData['name']}');
  print('Email: ${userData['email']}');
} else {
  print('Erro: ${result['message']}');
}
```

### Exemplo 4: Fazer Logout

```dart
await authService.logout();
print('Deslogado com sucesso!');
```

## 3️⃣ Verificar Autenticação

```dart
final isAuthenticated = await authService.isAuthenticated();

if (isAuthenticated) {
  print('Usuário está logado');
} else {
  print('Usuário não está autenticado');
}
```

## 4️⃣ Restaurar Sessão

```dart
@override
void initState() {
  super.initState();
  
  // Ao iniciar o app, restaurar sessão anterior
  _authService.restoreSession();
  
  // Verificar se está logado
  _authService.isAuthenticated().then((isLoggedIn) {
    if (isLoggedIn) {
      // Ir para home
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // Manter na tela de login
    }
  });
}
```

## 5️⃣ Adicionar Novos Endpoints

### Opção A: Usar ApiService Diretamente

```dart
final apiService = ApiService();

// GET
final response = await apiService.get('/users/profile');
final userData = response.data;

// POST
final response = await apiService.post(
  '/users/update',
  data: {'name': 'Novo Nome'},
);

// DELETE
await apiService.delete('/users/account');
```

### Opção B: Criar um Novo Serviço

```dart
// lib/services/user_service.dart
import 'package:my_app_teste/services/api_service.dart';

class UserService {
  final ApiService _apiService;

  UserService(this._apiService);

  Future<Map<String, dynamic>> getProfile() async {
    try {
      final response = await _apiService.get('/users/profile');
      return {
        'success': true,
        'data': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateProfile(String name, String email) async {
    try {
      final response = await _apiService.put(
        '/users/profile',
        data: {'name': name, 'email': email},
      );
      return {
        'success': true,
        'data': response.data,
      };
    } catch (e) {
      return {
        'success': false,
        'message': e.toString(),
      };
    }
  }
}
```

## 6️⃣ Testar com cURL

```bash
# Registrar usuário
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "João Silva",
    "email": "joao@email.com",
    "password": "senha123"
  }'

# Login
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "joao@email.com",
    "password": "senha123"
  }'

# Resposta esperada:
# {
#   "access_token": "eyJhbGciOiJIUzI1NiIs...",
#   "user": {
#     "id": 1,
#     "name": "João Silva",
#     "email": "joao@email.com",
#     "role": "usuario"
#   }
# }

# Obter dados do usuário (use o token recebido)
curl -X GET http://localhost:3000/api/auth/me \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIs..."
```

## 7️⃣ Solução de Problemas

### Erro: "Connection refused"
- Verifique se a API está rodando: `npm run dev`
- Verifique a porta: deve ser 3000
- Para emulador: use `10.0.2.2` (não localhost)

### Erro: "Invalid token"
- Token expirou, faça login novamente
- Token foi corrompido no storage
- Limpe o storage: `await storageService.clear()`

### Erro: "CORS error"
- Verifique se `app.enableCors()` está em `main.ts` da API
- Verifique se headers estão corretos em ApiService

### Erro: "Email já existe"
- Usuário já foi registrado
- Tente fazer login em vez de registrar

## 8️⃣ Estrutura de Resposta

Todos os serviços retornam um mapa com esta estrutura:

```dart
{
  'success': bool,      // true = sucesso, false = erro
  'data': dynamic,      // Dados da resposta (JSON da API)
  'message': String,    // Mensagem descritiva
}
```

Exemplo:
```dart
// Sucesso
{
  'success': true,
  'data': {
    'access_token': 'eyJhbGci...',
    'user': {'id': 1, 'name': 'João', 'email': 'joao@email.com'}
  },
  'message': 'Login realizado com sucesso!'
}

// Erro
{
  'success': false,
  'data': null,
  'message': 'Email ou senha inválidos'
}
```

## 9️⃣ Variáveis de Ambiente (API)

Crie um arquivo `.env` na raiz de `api-dev-mobile`:

```env
PORT=3000
JWT_SECRET=sua_chave_super_secreta_aqui
JWT_EXPIRES_IN=24h
DB_HOST=localhost
DB_PORT=5432
DB_USER=seu_usuario_postgres
DB_PASSWORD=sua_senha_postgres
DB_NAME=nome_do_banco
```

## 🔟 Verificar Status

```bash
# Verificar se API está rodando
curl http://localhost:3000/api

# Deve retornar algo como:
# {"message":"API rodando"}

# Ou use no terminal:
lsof -i :3000

# Deve mostrar o processo node rodando
```

---

**Pronto!** Agora você tem uma integração completa entre o app mobile e a API. 🎉

Para mais detalhes, veja:
- `INTEGRATION_GUIDE.md` - Documentação completa
- `ARCHITECTURE.md` - Diagrama da arquitetura
