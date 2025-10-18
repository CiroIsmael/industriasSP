// login_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

import '../providers/auth_provider.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../styles/app_styles.dart';

class LoginScreen extends StatefulWidget {
  static const String routeName = '/login';

  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _rememberMe = false;
  bool _isPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    // Cargar credenciales guardadas si existe
    _cargarCredencialesGuardadas();
  }

  void _cargarCredencialesGuardadas() {
    // Simular carga de credenciales guardadas
    _emailController.text = 'admin@example.com';
    _passwordController.text = 'password123';
    _rememberMe = true;
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      
      try {
        await authProvider.signIn(
          _emailController.text.trim(),
          _passwordController.text,
        );

        if (authProvider.isAuthenticated) {
          context.go('/panel-control');
        }
      } catch (e) {
        // El error ya es manejado por el AuthProvider
      }
    }
  }

  void _navigateToRegister() {
    context.go('/registro');
  }

  void _navigateAsGuest() {
    context.go('/panel-control');
  }

  void _handlePasswordReset() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Recuperar Contraseña'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Ingrese su email para recibir instrucciones de recuperación:'),
            SizedBox(height: 16),
            TextFormField(
              decoration: InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Email de recuperación enviado')),
              );
            },
            child: Text('Enviar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              AppStyles.primaryColor,
              AppStyles.accentColor,
              AppStyles.lightColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: AppStyles.screenPadding,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Logo y título
                  _buildHeader(context),
                  SizedBox(height: 40),
                  
                  // Formulario
                  _buildLoginForm(context, authProvider),
                  SizedBox(height: 24),
                  
                  // Registro
                  _buildRegisterSection(context, authProvider),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppStyles.lightColor.withOpacity(0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: AppStyles.lightColor.withOpacity(0.3),
              width: 2,
            ),
          ),
          child: Icon(
            Icons.factory_rounded,
            size: 80,
            color: AppStyles.lightColor,
          ),
        ),
        SizedBox(height: 24),
        Text(
          'GESTIÓN INDUSTRIAL',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: AppStyles.lightColor,
            letterSpacing: 2.0,
            shadows: [
              Shadow(
                offset: Offset(0, 2),
                blurRadius: 4,
                color: Colors.black26,
              ),
            ],
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Sistema de Gestión Integral',
          style: TextStyle(
            fontSize: 18,
            color: AppStyles.lightBlue,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm(BuildContext context, AuthProvider authProvider) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(26),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            CustomTextField(
              controller: _emailController,
              label: 'Email',
              hint: 'Ingresa tu email',
              prefixIcon: Icons.email_outlined,
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa tu email';
                }
                if (!value.contains('@')) {
                  return 'Ingresa un email válido';
                }
                return null;
              },
            ),
            SizedBox(height: 20),
            
            CustomTextField(
              controller: _passwordController,
              label: 'Contraseña',
              hint: 'Ingresa tu contraseña',
              prefixIcon: Icons.lock_outline,
              obscureText: !_isPasswordVisible,
              suffixIcon: IconButton(
                icon: Icon(
                  _isPasswordVisible ? Icons.visibility : Icons.visibility_off,
                  color: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () {
                  setState(() {
                    _isPasswordVisible = !_isPasswordVisible;
                  });
                },
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Por favor ingresa tu contraseña';
                }
                if (value.length < 6) {
                  return 'La contraseña debe tener al menos 6 caracteres';
                }
                return null;
              },
            ),
            SizedBox(height: 16),
            
            // Recordar usuario y olvidé contraseña
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Checkbox(
                      value: _rememberMe,
                      onChanged: (value) {
                        setState(() {
                          _rememberMe = value!;
                        });
                      },
                    ),
                    Text('Recordarme'),
                  ],
                ),
                TextButton(
                  onPressed: _handlePasswordReset,
                  child: Text(
                    '¿Olvidaste tu contraseña?',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            
            // Botón de inicio de sesión
            CustomButton(
              text: 'INICIAR SESIÓN',
              onPressed: authProvider.isLoading ? null : _handleLogin,
              isLoading: authProvider.isLoading,
              width: double.infinity,
              height: 50,
            ),
            
            SizedBox(height: 16),
            
            // Botón para modo invitado
            if (!authProvider.isLoading)
            CustomButton(
              text: 'ENTRAR COMO INVITADO',
              onPressed: _navigateAsGuest,
              type: ButtonType.outline,
              icon: Icons.login_outlined,
              width: double.infinity,
              height: 50,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterSection(BuildContext context, AuthProvider authProvider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          '¿No tienes una cuenta?',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        SizedBox(width: 8),
        TextButton(
          onPressed: authProvider.isLoading ? null : _navigateToRegister,
          child: Text(
            'Regístrate',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 16,
              decoration: TextDecoration.underline,
            ),
          ),
        ),
      ],
    );
  }
}