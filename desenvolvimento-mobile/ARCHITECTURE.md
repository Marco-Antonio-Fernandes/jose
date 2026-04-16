# Arquitetura de Integração Mobile-API

## 📊 Diagrama da Arquitetura

```
┌─────────────────────────────────────────────────────────────────┐
│                     APLICATIVO FLUTTER                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐           │
│  │  LoginPage   │  │RegistrarPage │  │  HomePage    │           │
│  │   (UI)       │  │    (UI)      │  │    (UI)      │           │
│  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘           │
│         │                 │                 │                    │
│         └─────────────────┼─────────────────┘                    │
│                           │                                       │
│                    ┌──────▼──────┐                                │
│                    │ AuthService  │                              │
│                    │              │                              │
│                    │ • login()    │                              │
│                    │ • register() │                              │
│                    │ • getMe()    │                              │
│                    │ • logout()   │                              │
│                    └──────┬───────┘                               │
│                           │                                       │
│         ┌─────────────────┼─────────────────┐                   │
│         │                 │                 │                   │
│    ┌────▼────┐    ┌──────▼──────┐   ┌────▼────────┐            │
│    │APIService│    │StorageService│   │Config      │            │
│    │          │    │              │   │            │            │
│    │• get()   │    │• getToken()  │   │• baseUrl   │            │
│    │• post()  │    │• setToken()  │   │• timeout   │            │
│    │• put()   │    │• removeToken()   │• headers   │            │
│    │• delete()│    │• clear()     │   │            │            │
│    └────┬─────┘    └──────────────┘   └────────────┘            │
│         │                                                        │
│         └─────────────────┬────────────────────────────────────┘│
│                           │ HTTP (Dio)                           │
└───────────────────────────┼────────────────────────────────────┘
                            │
                            │ HTTP/1.1
                            │ Port 3000
                            │
        ┌───────────────────▼───────────────────┐
        │      API NESTJS (api-dev-mobile)      │
        ├───────────────────────────────────────┤
        │                                        │
        │  ┌──────────────────────────────────┐ │
        │  │    AuthController                │ │
        │  │                                  │ │
        │  │ POST  /auth/register             │ │
        │  │ POST  /auth/login                │ │
        │  │ GET   /auth/me (@UseGuard JWT)  │ │
        │  └────────┬─────────────────────────┘ │
        │           │                           │
        │  ┌────────▼─────────────────────────┐ │
        │  │    AuthService (NestJS)          │ │
        │  │                                  │ │
        │  │ • register()                    │ │
        │  │ • login()                       │ │
        │  │ • me()                          │ │
        │  │ • generateJWT()                 │ │
        │  │ • validatePassword()            │ │
        │  └────────┬─────────────────────────┘ │
        │           │                           │
        │  ┌────────▼──────────────────────────┐│
        │  │ UserRepository                    ││
        │  │ UserEntity                        ││
        │  │ JwtAuthGuard                      ││
        │  └────────┬──────────────────────────┘│
        │           │                           │
        │  ┌────────▼──────────────────────────┐│
        │  │      PostgreSQL Database          ││
        │  │                                   ││
        │  │ • users (id, name, email, pwd)   ││
        │  │                                   ││
        │  └───────────────────────────────────┘│
        │                                        │
        └────────────────────────────────────────┘
```

## 🔄 Fluxos de Dados

### 1. Fluxo de Login

```
┌─────────────────────────────────────────────────────────────┐
│ Usuário digita email e senha na LoginPage                   │
└──────────────────────┬──────────────────────────────────────┘
                       │
                       ▼
        ┌──────────────────────────────┐
        │ Valida formaulário (FlutterUI)│
        └──────────────┬───────────────┘
                       │
                       ▼
        ┌──────────────────────────────────────┐
        │ authService.login(email, password)   │
        └──────────────┬───────────────────────┘
                       │
                       ▼
        ┌──────────────────────────────────────┐
        │ apiService.post('/auth/login', data) │
        │ Headers: Content-Type: application/json
        │ Body: { email, password }            │
        └──────────────┬───────────────────────┘
                       │
           ┌───────────┴───────────┐
           │ (via HTTP ao servidor) │
           │                       │
           ▼                       │
┌─────────────────────────────────┴────────┐
│ API NestJS - AuthController.login()      │
│ 1. Validar email/password obrigatórios   │
│ 2. Chamar AuthService.login()            │
│ 3. Buscar usuário por email              │
│ 4. Comparar senhas com bcrypt            │
│ 5. Gerar JWT token                       │
│ 6. Retornar { access_token, user }       │
└──────────────────────┬───────────────────┘
                       │
           ┌───────────┴───────────┐
           │ (resposta JSON)        │
           │ access_token: "xxxx"   │
           │ user: { id, name, ... }
           ▼                       │
        ┌──────────────────────────────────┐
        │ Recebe resposta (DioResponse)     │
        │ Extraí token da resposta         │
        └──────────────┬───────────────────┘
                       │
        ┌──────────────▼────────────────────┐
        │ storageService.setToken(token)    │
        │ (armazena localmente)             │
        └──────────────┬────────────────────┘
                       │
        ┌──────────────▼──────────────────┐
        │ apiService.setAuthToken(token)   │
        │ (adiciona ao header de req.)    │
        │ Header: Authorization: Bearer xxx
        └──────────────┬───────────────────┘
                       │
        ┌──────────────▼─────────────────┐
        │ Mostrar sucesso e redirecionar │
        │ para /home                      │
        └─────────────────────────────────┘
```

### 2. Fluxo de Registro

```
┌──────────────────────────────────────────────────────────┐
│ Usuário preenche formulário na RegistrarPage             │
│ (nome, email, senha, confirmar senha)                    │
└────────────────────┬─────────────────────────────────────┘
                     │
                     ▼
        ┌────────────────────────────┐
        │ Valida formulário          │
        │ • Nome > 5 caracteres      │
        │ • Email válido             │
        │ • Senha > 8 caracteres     │
        │ • Senhas iguais            │
        └────────────┬───────────────┘
                     │
                     ▼
        ┌──────────────────────────────────────┐
        │ authService.register(name, email, pwd) │
        └────────────┬───────────────────────────┘
                     │
                     ▼
        ┌──────────────────────────────────────┐
        │ apiService.post('/auth/register', data)
        │ Body: { name, email, password, role:
        │         'usuario' }                  │
        └────────────┬───────────────────────────┘
                     │
           ┌─────────┴──────────┐
           │ (via HTTP)          │
           ▼                    │
┌──────────────────────────────┴────────────────┐
│ API NestJS - AuthController.register()        │
│ 1. Validar dados obrigatórios                 │
│ 2. Validar role (admin/usuario)               │
│ 3. Chamar AuthService.register()              │
│ 4. Hash password com bcrypt                   │
│ 5. Inserir novo usuário no DB                 │
│ 6. Retornar { success, user }                 │
└────────────────────┬──────────────────────────┘
                     │
           ┌─────────┴──────────┐
           │ (resposta JSON)     │
           ▼                    │
        ┌──────────────────────┐
        │ Mostra mensagem sucesso│
        │ Retorna para LoginPage│
        └──────────────────────┘
```

### 3. Fluxo de Requisição Autenticada

```
┌──────────────────────────────────────┐
│ App precisa acessar /auth/me          │
│ (dados do usuário autenticado)        │
└────────────┬───────────────────────────┘
             │
             ▼
    ┌────────────────────────┐
    │ authService.getMe()     │
    └────────┬─────────────────┘
             │
             ▼
    ┌─────────────────────────────────────┐
    │ apiService.get('/auth/me')          │
    │ Headers:                            │
    │ - Content-Type: application/json    │
    │ - Authorization: Bearer <token>     │
    └────────┬──────────────────────────────┘
             │
    ┌────────┴──────────┐
    │ (HTTP GET)         │
    ▼                   │
┌────────────────────────┴──────────────┐
│ API NestJS                            │
│ 1. JwtAuthGuard intercepta requisição │
│ 2. Extrai token do header             │
│ 3. Valida JWT secret                  │
│ 4. Se válido: req.user = decoded token│
│ 5. Se inválido: retorna 401           │
│ 6. AuthController.me() é executado    │
│ 7. UserRepository.findById(req.user)  │
│ 8. Retorna dados do usuário           │
└────────────────────┬───────────────────┘
                     │
           ┌─────────┴──────────┐
           │ (resposta JSON)     │
           │ { id, name, email } │
           ▼                    │
        ┌──────────────────────┐
        │ Mostra dados do user │
        └──────────────────────┘
```

## 📁 Estrutura de Arquivos

```
desenvolvimento-mobile/
├── lib/
│   ├── pages/
│   │   ├── login.dart                  (UI + integração)
│   │   └── registrar_usuario.dart      (UI + integração)
│   │
│   └── services/
│       ├── api_service.dart            (requisições HTTP)
│       ├── auth_service.dart           (lógica de auth)
│       └── storage_service.dart        (armazenamento local)
│
├── INTEGRATION_GUIDE.md                (este arquivo)
└── pubspec.yaml                        (dependências)

api-dev-mobile/
├── src/
│   ├── auth/
│   │   ├── auth.controller.ts
│   │   ├── auth.service.ts
│   │   ├── guards/
│   │   │   └── jwt-auth.guard.ts
│   │   └── types/
│   │       └── jwt-payload.type.ts
│   │
│   ├── entities/
│   │   └── UserEntity.ts
│   │
│   ├── models/
│   │   └── User.ts
│   │
│   ├── repositories/
│   │   └── UserRepository.ts
│   │
│   ├── config/
│   │   ├── db.ts
│   │   └── env.ts
│   │
│   ├── app.module.ts
│   └── main.ts
│
├── migrations/                         (migrações do banco)
├── sql/                               (scripts SQL)
├── package.json
└── tsconfig.json
```

## 🔐 Segurança

- ✅ Tokens JWT armazenados localmente
- ✅ Senha nunca é salva (apenas na transmissão)
- ✅ Senhas criptografadas no servidor com bcrypt
- ✅ CORS habilitado na API
- ✅ Headers de segurança configurados

## 🚀 Melhorias Futuras

1. **Refresh Tokens**: Implementar renovação automática de tokens
2. **Interceptadores**: Adicionar middleware para requisições
3. **Error Handling**: Tratamento mais robusto de erros HTTP
4. **Validação**: Adicionar validators mais robustos
5. **Logging**: Implementar sistema de logs
6. **Testing**: Adicionar testes unitários e de integração
7. **Biometria**: Autenticação com impressão digital
8. **Two-Factor**: Autenticação de dois fatores

---

**Status:** ✅ Integração Completa - Nenhuma alteração feita na API
