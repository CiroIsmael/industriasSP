import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Clase que contiene transiciones personalizadas para mejorar la navegación
class PageTransitions {
  /// Transición de deslizamiento desde la derecha (estilo iOS)
  static CustomTransitionPage<T> slideFromRight<T>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// Transición de deslizamiento desde la izquierda
  static CustomTransitionPage<T> slideFromLeft<T>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(-1.0, 0.0);
        const end = Offset.zero;
        const curve = Curves.easeInOutCubic;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// Transición de deslizamiento desde abajo
  static CustomTransitionPage<T> slideFromBottom<T>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 400),
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;

        var tween = Tween(begin: begin, end: end).chain(
          CurveTween(curve: curve),
        );

        return SlideTransition(
          position: animation.drive(tween),
          child: child,
        );
      },
    );
  }

  /// Transición de fade con escala
  static CustomTransitionPage<T> fadeScale<T>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 350),
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOutQuart;
        
        var fadeAnimation = Tween(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );
        
        var scaleAnimation = Tween(begin: 0.95, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );

        return FadeTransition(
          opacity: fadeAnimation,
          child: ScaleTransition(
            scale: scaleAnimation,
            child: child,
          ),
        );
      },
    );
  }

  /// Transición de rotación con fade
  static CustomTransitionPage<T> rotationFade<T>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 500),
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const curve = Curves.easeInOutBack;
        
        var rotationAnimation = Tween(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );
        
        var fadeAnimation = Tween(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        );

        return FadeTransition(
          opacity: fadeAnimation,
          child: RotationTransition(
            turns: rotationAnimation,
            child: child,
          ),
        );
      },
    );
  }

  /// Transición personalizada para modales
  static CustomTransitionPage<T> modalTransition<T>({
    required Widget child,
    required GoRouterState state,
    Duration duration = const Duration(milliseconds: 300),
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      opaque: false,
      barrierColor: Colors.black54,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        const begin = Offset(0.0, 1.0);
        const end = Offset.zero;
        const curve = Curves.easeOutCubic;

        var slideAnimation = Tween(begin: begin, end: end).animate(
          CurvedAnimation(parent: animation, curve: curve),
        );
        
        var fadeAnimation = Tween(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(parent: animation, curve: Curves.easeInOut),
        );

        return FadeTransition(
          opacity: fadeAnimation,
          child: SlideTransition(
            position: slideAnimation,
            child: child,
          ),
        );
      },
    );
  }

  /// Transición sin animación para navegación instantánea
  static CustomTransitionPage<T> noTransition<T>({
    required Widget child,
    required GoRouterState state,
  }) {
    return CustomTransitionPage<T>(
      key: state.pageKey,
      child: child,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return child;
      },
    );
  }
}

/// Enum para definir tipos de transición
enum TransitionType {
  slideRight,
  slideLeft,
  slideBottom,
  fadeScale,
  rotationFade,
  modal,
  none,
}

/// Extensión para facilitar el uso de transiciones
extension TransitionHelper on TransitionType {
  CustomTransitionPage<T> buildTransition<T>({
    required Widget child,
    required GoRouterState state,
    Duration? duration,
  }) {
    switch (this) {
      case TransitionType.slideRight:
        return PageTransitions.slideFromRight<T>(
          child: child,
          state: state,
          duration: duration ?? const Duration(milliseconds: 300),
        );
      case TransitionType.slideLeft:
        return PageTransitions.slideFromLeft<T>(
          child: child,
          state: state,
          duration: duration ?? const Duration(milliseconds: 300),
        );
      case TransitionType.slideBottom:
        return PageTransitions.slideFromBottom<T>(
          child: child,
          state: state,
          duration: duration ?? const Duration(milliseconds: 400),
        );
      case TransitionType.fadeScale:
        return PageTransitions.fadeScale<T>(
          child: child,
          state: state,
          duration: duration ?? const Duration(milliseconds: 350),
        );
      case TransitionType.rotationFade:
        return PageTransitions.rotationFade<T>(
          child: child,
          state: state,
          duration: duration ?? const Duration(milliseconds: 500),
        );
      case TransitionType.modal:
        return PageTransitions.modalTransition<T>(
          child: child,
          state: state,
          duration: duration ?? const Duration(milliseconds: 300),
        );
      case TransitionType.none:
        return PageTransitions.noTransition<T>(
          child: child,
          state: state,
        );
    }
  }
}