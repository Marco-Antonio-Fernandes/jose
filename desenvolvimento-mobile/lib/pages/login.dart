import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:my_app_teste/pages/registrar_usuario.dart';
import 'package:my_app_teste/services/api_service.dart';
import 'package:my_app_teste/services/auth_service.dart';
import 'package:my_app_teste/services/storage_service.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  bool _obscureText = true;
  bool _isLoading = false;
  final _formKey = GlobalKey<FormState>();

  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late AuthService _authService;

  final TextEditingController _emailControler = TextEditingController();
  final TextEditingController _senhaControler = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..forward();

    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    )..forward();

    _authService = AuthService(
      apiService: ApiService(),
      storageService: StorageService(),
    );
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _emailControler.dispose();
    _senhaControler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color.fromARGB(255, 15, 32, 89),
              Color.fromARGB(255, 45, 55, 140),
              Color.fromARGB(255, 25, 50, 130),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: FadeTransition(
          opacity: _fadeController,
          child: SingleChildScrollView(
            physics: ClampingScrollPhysics(),
            child: Container(
              height: size.height,
              padding: EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ScaleTransition(
                    scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                      CurvedAnimation(
                        parent: _scaleController,
                        curve: Curves.elasticOut,
                      ),
                    ),
                    child: Container(
                      margin: EdgeInsets.only(bottom: 40.0),
                      child: Image.asset(
                        "assets/img/logo_v1.png",
                        height: 140.0,
                        width: 140.0,
                      ),
                    ),
                  ),
                  Text(
                    "Bem-vindo",
                    style: TextStyle(
                      fontSize: 32.0,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: 8.0),
                  Text(
                    "Faça login para continuar",
                    style: TextStyle(
                      fontSize: 16.0,
                      color: Colors.white70,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: 40.0),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildTextFormField(
                          controller: _emailControler,
                          label: "E-mail",
                          icon: FontAwesomeIcons.envelope,
                          suffixIcon: FontAwesomeIcons.xmark,
                          suffixIconFunction: () => _emailControler.clear(),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Informe o e-mail";
                            } else if (!value.contains('@')) {
                              return "Informe um e-mail válido!";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 20.0),
                        _buildTextFormField(
                          controller: _senhaControler,
                          label: "Senha",
                          icon: FontAwesomeIcons.lock,
                          suffixIcon: _obscureText
                              ? FontAwesomeIcons.eyeSlash
                              : FontAwesomeIcons.eye,
                          suffixIconFunction: () {
                            setState(() {
                              _obscureText = !_obscureText;
                            });
                          },
                          isPassword: true,
                          obscureText: _obscureText,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return "Informe a senha";
                            } else if (value.length < 6) {
                              return "A senha deve conter mais de 5 dígitos!";
                            }
                            return null;
                          },
                        ),
                        SizedBox(height: 24.0),
                        Align(
                          alignment: Alignment.centerRight,
                          child: GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => RegistrarUsuario(),
                                ),
                              );
                            },
                            child: RichText(
                              text: TextSpan(
                                children: [
                                  TextSpan(
                                    text: "Não possui cadastro? ",
                                    style: TextStyle(
                                      fontSize: 14.0,
                                      color: Colors.white70,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  TextSpan(
                                    text: "Cadastre-se",
                                    style: TextStyle(
                                      fontSize: 14.0,
                                      color: Colors.cyan,
                                      fontWeight: FontWeight.w700,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 32.0),
                        _buildLoginButton(),
                        SizedBox(height: 24.0),
                        GestureDetector(
                          onTap: () {},
                          child: Text(
                            "Esqueceu sua senha?",
                            style: TextStyle(
                              fontSize: 13.0,
                              color: Colors.white60,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextFormField({
    required TextEditingController controller,
    required String label,
    required FaIconData icon,
    FaIconData? suffixIcon,
    VoidCallback? suffixIconFunction,
    bool isPassword = false,
    bool obscureText = false,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText && isPassword,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: Colors.white70,
          fontSize: 15.0,
          fontWeight: FontWeight.w500,
        ),
        filled: true,
        fillColor: Colors.white.withValues(alpha: 0.1),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: BorderSide(color: Colors.white24, width: 1.5),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: BorderSide(color: Colors.white24, width: 1.5),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: BorderSide(color: Colors.cyan, width: 2.0),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: BorderSide(color: Colors.red, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14.0),
          borderSide: BorderSide(color: Colors.red, width: 2.0),
        ),
        prefixIcon: Padding(
          padding: EdgeInsets.only(left: 16.0, right: 12.0),
          child: FaIcon(icon, color: Colors.white70, size: 18.0),
        ),
        prefixIconConstraints: BoxConstraints(minWidth: 0, minHeight: 0),
        suffixIcon: suffixIcon != null
            ? Padding(
                padding: EdgeInsets.only(right: 10.0),
                child: IconButton(
                  onPressed: suffixIconFunction,
                  icon: FaIcon(suffixIcon, color: Colors.white60, size: 16.0),
                  splashRadius: 24.0,
                ),
              )
            : null,
        contentPadding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
        errorStyle: TextStyle(fontSize: 12.0, fontWeight: FontWeight.w500),
      ),
      style: TextStyle(
        color: Colors.white,
        fontSize: 15.0,
        fontWeight: FontWeight.w500,
      ),
      validator: validator,
    );
  }

  Widget _buildLoginButton() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromARGB(255, 0, 200, 200),
            Color.fromARGB(255, 0, 150, 180),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14.0),
        boxShadow: [
          BoxShadow(
            color: Color.fromARGB(255, 0, 200, 200).withValues(alpha: 0.3),
            blurRadius: 20.0,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isLoading ? null : _handleLogin,
          borderRadius: BorderRadius.circular(14.0),
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isLoading)
                  SizedBox(
                    width: 20.0,
                    height: 20.0,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      strokeWidth: 2.0,
                    ),
                  )
                else ...[
                  FaIcon(
                    FontAwesomeIcons.arrowRightToBracket,
                    color: Colors.white,
                    size: 18.0,
                  ),
                  SizedBox(width: 12.0),
                ],
                Text(
                  _isLoading ? "Autenticando..." : "Entrar",
                  style: TextStyle(
                    fontSize: 16.0,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleLogin() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              FaIcon(FontAwesomeIcons.triangleExclamation, color: Colors.white),
              SizedBox(width: 12.0),
              Text("Verifique o formulário!"),
            ],
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.0),
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    final result = await _authService.login(
      _emailControler.text.trim(),
      _senhaControler.text,
    );

    if (!mounted) return;

    setState(() {
      _isLoading = false;
    });

    if (result['success'] as bool) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              FaIcon(FontAwesomeIcons.circleCheck, color: Colors.white),
              SizedBox(width: 12.0),
              Text("Login realizado com sucesso!"),
            ],
          ),
          backgroundColor: Color.fromARGB(255, 76, 175, 80),
          duration: Duration(seconds: 3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.0),
        ),
      );

      Future.delayed(Duration(seconds: 1), () {
        if (mounted) {
          Navigator.of(context).pushReplacementNamed('/home');
        }
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              FaIcon(FontAwesomeIcons.circleExclamation, color: Colors.white),
              SizedBox(width: 12.0),
              Expanded(child: Text(result['message'] ?? 'Erro ao fazer login')),
            ],
          ),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
          ),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.all(16.0),
        ),
      );
    }
  }
}
