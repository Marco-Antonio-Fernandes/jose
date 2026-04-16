# Guia de Integração Mobile com API

## 📱 Conexão do App Mobile com API REST

### Configuração Base

A integração foi realizada entre o projeto Flutter (`desenvolvimento-mobile`) e a API NestJS (`api-dev-mobile`).

**URL Base da API:** `http://10.0.2.2:3000/api`

> **Nota:** O endereço `10.0.2.2` é usado para acessar o localhost do seu PC quando executando em um emulador Android. Para iOS, use `localhost:3000`.

### Serviços Criados

#### 1. **ApiService** (`lib/services/api_service.dart`)
Serviço central para todas as requisições HTTP.

```dart
final apiService = ApiService();

// GET
await apiService.get('/endpoint');

// POST
await apiService.post('/endpoint', data: {'key': 'value'});

// PUT
await apiService.put('/endpoint', data: {'key': 'value'});

// DELETE
await apiService.delete('/endpoint');
```

**Recursos:**
- Configuração automática de headers
- Gestão de tokens JWT
- Tratamento de erros centralizado
- Timeout configurável

#### 2. **AuthService** (`lib/services/auth_service.dart`)
Serviço específico para autenticação.

```dart
final authService = AuthService(
  apiService: apiService,
  storageService: storageService,
);

// Login
final result = await authService.login(email, password);
if (result['success']) {
  // Token foi salvo automaticamente
}

// Registro
final result = await authService.register(name, email, password);

// Obter dados do usuário autenticado
final result = await authService.getMe();

// Logout
await authService.logout();

// Verificar autenticação
final isAuth = await authService.isAuthenticated();
```

#### 3. **StorageService** (`lib/services/storage_service.dart`)
Serviço para armazenar dados locais (tokens, etc).

```dart
final storageService = StorageService();

// Salvar token
await storageService.setToken('seu_token');

// Recuperar token
final token = await storageService.getToken();

// Remover token
await storageService.removeToken();

// Limpar tudo
await storageService.clear();
```

### Endpoints da API Integrados

#### Autenticação
- `POST /api/auth/register` - Registrar novo usuário
- `POST /api/auth/login` - Fazer login
- `GET /api/auth/me` - Obter dados do usuário autenticado

### Fluxo de Autenticação

```
┌─────────────┐
│   Usuario   │
└──────┬──────┘
       │
       │ Digita email e senha
       ▼
┌─────────────────────┐
│  LoginPage (Flutter)│
└──────┬──────────────┘
       │
       │ Chama authService.login()
       ▼
┌──────────────────┐
│   AuthService    │
└──────┬───────────┘
       │
       │ POST /auth/login
       ▼
┌──────────────────┐
│   API NestJS     │
└──────┬───────────┘
       │
       │ Retorna access_token
       ▼
┌──────────────────┐
│ StorageService   │ ◄── Salva token
└──────────────────┘
       │
       │ ApiService.setAuthToken()
       ▼
┌──────────────────┐
│    Headers       │ ◄── Authorization: Bearer <token>
└──────────────────┘
```

### Uso na Tela de Login

```dart
final authService = AuthService(
  apiService: ApiService(),
  storageService: StorageService(),
);

// No método de login
final result = await authService.login(email, password);

if (result['success'] as bool) {
  // Login bem-sucedido!
  Navigator.of(context).pushReplacementNamed('/home');
} else {
  // Mostrar erro
  print(result['message']);
}
```

### Restaurar Sessão

Para manter o usuário logado após fechar o app:

```dart
@override
void initState() {
  super.initState();
  
  // Restaurar sessão anterior
  _authService.restoreSession();
}
```

### Variáveis de Ambiente

A API espera as seguintes variáveis em `.env`:

```
PORT=3000
JWT_SECRET=sua_chave_secreta
JWT_EXPIRES_IN=1h
DB_HOST=localhost
DB_PORT=5432
DB_USER=seu_usuario
DB_PASSWORD=sua_senha
DB_NAME=seu_banco
```

### Executar a API

```bash
cd C:\Users\marco\Documents\Projetos\jose\api-dev-mobile

# Instalar dependências
npm install

# Executar em desenvolvimento
npm run dev

# Ou compilar e executar em produção
npm run build
npm run start
```

### Testar a Integração

1. **Inicie a API:**
   ```bash
   npm run dev
   ```

2. **Execute o app:**
   ```bash
   flutter run
   ```

3. **Tente fazer login** com as credenciais de um usuário registrado.

### Tratamento de Erros

Todos os serviços retornam um mapa com a estrutura:

```dart
{
  'success': bool,      // true se sucesso
  'data': dynamic,      // Dados da resposta
  'message': String,    // Mensagem de erro/sucesso
}
```

### Adicionar Mais Endpoints

Para adicionar novos endpoints, você pode:

1. **Usar ApiService diretamente:**
   ```dart
   final response = await apiService.get('/users/profile');
   ```

2. **Criar um novo serviço:**
   ```dart
   class UserService {
     final ApiService _apiService;
     
     UserService(this._apiService);
     
     Future<User> getProfile() async {
       final response = await _apiService.get('/users/profile');
       return User.fromJson(response.data);
     }
   }
   ```

### Próximos Passos

- ✅ Integração de login/registro completa
- ⏳ Adicionar mais endpoints conforme necessário
- ⏳ Implementar refresh de tokens
- ⏳ Adicionar validações e tratamento de erros mais robustos
- ⏳ Implementar interceptadores para requisições

---

**Obs:** Nenhuma alteração foi feita na API. Todos os serviços foram implementados apenas no lado do mobile.
