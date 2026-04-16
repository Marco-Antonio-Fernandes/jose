# 🧪 Guia de Testes da Integração

## Pré-requisitos

- API rodando em `http://localhost:3000/api`
- Flutter app rodando no emulador ou dispositivo real
- Conexão de rede funcional

## 📝 Teste 1: Registrar Novo Usuário

### Passos

1. Abra o app Flutter
2. Na tela de login, clique em "Não possui cadastro? Cadastre-se"
3. Preencha o formulário:
   - Nome: `João Silva` (mín. 6 caracteres)
   - Email: `joao@teste.com` (email válido)
   - Senha: `senha123` (mín. 8 caracteres)
   - Confirmar: `senha123` (deve ser igual)

4. Clique em "Registrar Usuário"

### Resultado Esperado

✅ Mensagem de sucesso em verde  
✅ Redirecionamento automático para login  
✅ Usuário pode fazer login com email/senha

### Resultado se Falhar

❌ Mensagem de erro em vermelho com detalhes  
❌ Verificar:
   - API está rodando?
   - Email já não existe?
   - Dados validam corretamente?

## 📝 Teste 2: Login com Credenciais Válidas

### Passos

1. Na tela de login, preencha:
   - Email: `joao@teste.com` (usuário registrado)
   - Senha: `senha123`

2. Clique em "Entrar"
3. Observe o botão com carregamento

### Resultado Esperado

✅ Mensagem "Login realizado com sucesso!" em verde  
✅ Botão mostra estado de carregamento  
✅ Redirecionamento para `/home` (se implementado)  
✅ Token armazenado localmente  
✅ Headers das próximas requisições incluem token

### Verificação de Token

```dart
final token = await StorageService().getToken();
print('Token: $token');
```

## 📝 Teste 3: Login com Credenciais Inválidas

### Passos

1. Na tela de login, preencha:
   - Email: `invalido@email.com` (não registrado)
   - Senha: `senhaerrada`

2. Clique em "Entrar"

### Resultado Esperado

✅ Mensagem de erro em vermelho  
✅ Mensagem descreve o problema:
   - "Email ou senha inválidos"
   - "Email não encontrado"

## 📝 Teste 4: Validação de Formulário

### Teste 4.1: Email Vazio

1. Deixe o campo de email vazio
2. Clique em "Entrar"

✅ Mensagem: "Informe o e-mail"

### Teste 4.2: Email Inválido

1. Digite um email sem `@`
2. Clique em "Entrar"

✅ Mensagem: "Informe um e-mail válido!"

### Teste 4.3: Senha Vazia

1. Deixe o campo de senha vazio
2. Clique em "Entrar"

✅ Mensagem: "Informe a senha"

### Teste 4.4: Senha Muito Curta

1. Digite `123456` (6 caracteres)
2. Clique em "Entrar"

✅ Mensagem: "A senha deve conter mais de 5 dígitos!"

## 📝 Teste 5: Observar Animações

### Passos

1. Abra o app
2. Observe:
   - Logo fazendo animação de entrada
   - Fade-in suave da tela
   - Transições ao focar nos campos

### Resultado Esperado

✅ Animações suaves e fluidas  
✅ Sem travamentos ou saltos  
✅ Logo entra com efeito elástico

## 📝 Teste 6: Visibilidade da Senha

### Passos

1. Preencha o campo de senha: `senha123`
2. Clique no ícone de olho ao lado da senha
3. Clique novamente para esconder

### Resultado Esperado

✅ Ícone muda de eye para eye-slash  
✅ Texto fica visível ao clicar  
✅ Texto fica oculto novamente

## 📝 Teste 7: Limpar Campos

### Passos

1. Preencha email: `teste@email.com`
2. Clique no ícone X ao lado do email
3. Repita para senha (se houver)

### Resultado Esperado

✅ Campo é limpo imediatamente  
✅ Foco permanece no campo  
✅ Pode digitar novamente

## 📝 Teste 8: Loading State

### Passos

1. Preencha credenciais válidas
2. Clique em "Entrar"
3. Observe o botão durante o carregamento

### Resultado Esperado

✅ Botão mostra spinner de carregamento  
✅ Texto muda para "Autenticando..."  
✅ Botão fica desabilitado (não pode clicar novamente)  
✅ Após sucesso, retorna ao estado normal

## 📝 Teste 9: Teste com cURL

### Registrar Usuário

```bash
curl -X POST http://localhost:3000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Teste cURL",
    "email": "curl@teste.com",
    "password": "senha123"
  }'
```

Resposta esperada:
```json
{
  "id": 1,
  "name": "Teste cURL",
  "email": "curl@teste.com",
  "role": "usuario"
}
```

### Login

```bash
curl -X POST http://localhost:3000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "curl@teste.com",
    "password": "senha123"
  }'
```

Resposta esperada:
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": 1,
    "name": "Teste cURL",
    "email": "curl@teste.com",
    "role": "usuario"
  }
}
```

### Obter Dados do Usuário

```bash
# Use o token recebido no login
curl -X GET http://localhost:3000/api/auth/me \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
```

Resposta esperada:
```json
{
  "id": 1,
  "name": "Teste cURL",
  "email": "curl@teste.com",
  "role": "usuario"
}
```

## 📝 Teste 10: Verificar Logs

### No Console do App

```dart
// Verificar requisições sendo feitas
final apiService = ApiService();
final authService = AuthService(
  apiService: apiService,
  storageService: StorageService(),
);

// Todos os logs aparecerão no console Flutter
```

### No Console da API

```
[NestFactory] Starting HTTP server...
Registrando usuário: {...}
Logado com Sucesso!
API rodando em http://localhost:3000/api
```

## 🔍 Verificação de Dados

### Banco de Dados PostgreSQL

```sql
-- Conectar ao banco
psql -U seu_usuario -d seu_banco

-- Listar usuários
SELECT * FROM users;

-- Ver estrutura
\d users;
```

### LocalStorage do App

```dart
final token = await StorageService().getToken();
print('Token armazenado: $token');
```

## 📊 Matriz de Testes

| Teste | Entrada | Resultado Esperado | Status |
|-------|---------|-------------------|--------|
| Registrar | Dados válidos | ✅ Usuário criado | |
| Login | Email + Senha válida | ✅ Token recebido | |
| Login | Email inválido | ❌ Erro 401 | |
| Validação | Email vazio | ❌ Mensagem erro | |
| Validação | Email sem @ | ❌ Mensagem erro | |
| Validação | Senha < 6 | ❌ Mensagem erro | |
| Animação | Abrir app | ✅ Fade + Scale | |
| Toggle Senha | Clicar ícone | ✅ Visibilidade muda | |
| Limpar Campo | Clicar X | ✅ Campo limpo | |
| Loading | Enviar form | ✅ Spinner ativo | |

## ⚠️ Cenários de Erro

| Cenário | Ação | Resultado |
|---------|------|-----------|
| API offline | Tentar login | Erro de conexão |
| Token expirado | Fazer requisição | Re-login necessário |
| Email duplicado | Registrar 2x | Erro 400 |
| Senha fraca | Registrar | Mensagem erro |
| CORS error | Request bloqueado | Erro 403 |

## ✅ Checklist Final

- [ ] Registrar funciona
- [ ] Login funciona
- [ ] Token armazenado
- [ ] Animações funcionam
- [ ] Validações funcionam
- [ ] Loading state funciona
- [ ] Mensagens de erro aparecem
- [ ] Campos se limpam
- [ ] Senha alterna visibilidade
- [ ] API retorna dados corretos
- [ ] Banco de dados atualiza
- [ ] Sem erros no console

---

**Quando todos os testes passarem, a integração está pronta para produção!** 🚀

