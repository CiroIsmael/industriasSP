import 'package:flutter/material.dart';
import 'dart:async';
import '../styles/app_styles.dart';
import '../presentation/providers/auth_provider.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  
  @override
  SplashScreenState createState() => SplashScreenState();
}

class SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 2),
    );
    
    _animation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _animationController.forward();
    
    // Validar sesión después de la animación
    Timer(Duration(seconds: 3), () {
      _checkAuthStatus();
    });
  }

  // Método para verificar el estado de autenticación
  void _checkAuthStatus() async {
    if (!mounted) return;
    
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.initialize();
    
    if (!mounted) return;
    
    if (authProvider.isAuthenticated) {
      context.go('/');
    } else {
      context.go('/login');
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppStyles.primaryGradient,
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Logo animado
              ScaleTransition(
                scale: _animation,
                child: FadeTransition(
                  opacity: _animation,
                  child: Container(
                    padding: EdgeInsets.all(20),
                    decoration: AppStyles.roundedContainerDecoration(context),
                    child: Icon(
                      Icons.factory_rounded,
                      size: 100,
                      color: AppStyles.textLightColor,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 40),
              // Título animado
              FadeTransition(
                opacity: _animation,
                child: Text(
                  'GESTIÓN INDUSTRIAL',
                  style: AppStyles.headingStyle.copyWith(
                    fontSize: 32,
                    letterSpacing: 2.0,
                  ),
                ),
              ),
              SizedBox(height: 16),
              // Subtítulo
              FadeTransition(
                opacity: _animation,
                child: Text(
                  'Optimiza tu producción',
                  style: AppStyles.subheadingStyle,
                ),
              ),
              SizedBox(height: 60),
              // Indicador de carga
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppStyles.textLightColor),
              ),
            ],
          ),
        ),
      ),
    );
  }
}