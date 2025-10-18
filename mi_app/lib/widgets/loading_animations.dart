import 'package:flutter/material.dart';
import '../styles/app_styles.dart';

/// Widget de animación de carga personalizada
class CustomLoadingAnimation extends StatefulWidget {
  final LoadingType type;
  final Color? color;
  final double size;
  final Duration duration;
  final String? text;
  
  const CustomLoadingAnimation({
    super.key,
    this.type = LoadingType.pulse,
    this.color,
    this.size = 50.0,
    this.duration = const Duration(milliseconds: 1200),
    this.text,
  });

  @override
  State<CustomLoadingAnimation> createState() => _CustomLoadingAnimationState();
}

class _CustomLoadingAnimationState extends State<CustomLoadingAnimation>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: widget.duration,
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? Theme.of(context).primaryColor;
    
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size,
          height: widget.size,
          child: _buildAnimation(color),
        ),
        if (widget.text != null) ...
          [
            const SizedBox(height: 16),
            Text(
              widget.text!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: color,
              ),
              textAlign: TextAlign.center,
            ),
          ],
      ],
    );
  }

  Widget _buildAnimation(Color color) {
    switch (widget.type) {
      case LoadingType.pulse:
        return _buildPulseAnimation(color);
      case LoadingType.wave:
        return _buildWaveAnimation(color);
      case LoadingType.dots:
        return _buildDotsAnimation(color);
      case LoadingType.spinner:
        return _buildSpinnerAnimation(color);
      case LoadingType.bounce:
        return _buildBounceAnimation(color);
    }
  }

  Widget _buildPulseAnimation(Color color) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.scale(
          scale: 0.8 + (_animation.value * 0.4),
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withOpacity(0.8 - (_animation.value * 0.3)),
            ),
          ),
        );
      },
    );
  }

  Widget _buildWaveAnimation(Color color) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(3, (index) {
            final delay = index * 0.2;
            final animationValue = (_animation.value + delay) % 1.0;
            final height = 4 + (animationValue * 16);
            
            return Container(
              width: 4,
              height: height,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildDotsAnimation(Color color) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(3, (index) {
            final delay = index * 0.3;
            final animationValue = (_animation.value + delay) % 1.0;
            final opacity = animationValue < 0.5 
                ? animationValue * 2 
                : 2 - (animationValue * 2);
            
            return Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(opacity),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildSpinnerAnimation(Color color) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Transform.rotate(
          angle: _animation.value * 2 * 3.14159,
          child: Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: color.withOpacity(0.3),
                width: 3,
              ),
            ),
            child: Container(
              margin: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border(
                  top: BorderSide(color: color, width: 3),
                  right: BorderSide(color: Colors.transparent, width: 3),
                  bottom: BorderSide(color: Colors.transparent, width: 3),
                  left: BorderSide(color: Colors.transparent, width: 3),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBounceAnimation(Color color) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final bounceValue = _animation.value < 0.5
            ? 4 * _animation.value * _animation.value * _animation.value
            : 1 - 4 * (1 - _animation.value) * (1 - _animation.value) * (1 - _animation.value);
        
        return Transform.translate(
          offset: Offset(0, -bounceValue * 20),
          child: Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color,
            ),
          ),
        );
      },
    );
  }
}

/// Tipos de animación de carga
enum LoadingType {
  pulse,
  wave,
  dots,
  spinner,
  bounce,
}

/// Widget de pantalla de carga completa
class LoadingScreen extends StatelessWidget {
  final String? message;
  final LoadingType loadingType;
  final Color? backgroundColor;
  final Color? loadingColor;
  final bool showLogo;
  
  const LoadingScreen({
    super.key,
    this.message,
    this.loadingType = LoadingType.pulse,
    this.backgroundColor,
    this.loadingColor,
    this.showLogo = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor ?? Theme.of(context).scaffoldBackgroundColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (showLogo) ...
              [
                Icon(
                  Icons.inventory_2_outlined,
                  size: 80,
                  color: loadingColor ?? Theme.of(context).primaryColor,
                ),
                const SizedBox(height: 32),
              ],
            CustomLoadingAnimation(
              type: loadingType,
              color: loadingColor,
              size: 60,
              text: message ?? 'Cargando...',
            ),
          ],
        ),
      ),
    );
  }
}

/// Widget de transición de carga entre pantallas
class PageTransitionLoader extends StatefulWidget {
  final Widget child;
  final bool isLoading;
  final String? loadingMessage;
  final LoadingType loadingType;
  final Duration transitionDuration;
  
  const PageTransitionLoader({
    super.key,
    required this.child,
    required this.isLoading,
    this.loadingMessage,
    this.loadingType = LoadingType.pulse,
    this.transitionDuration = const Duration(milliseconds: 300),
  });

  @override
  State<PageTransitionLoader> createState() => _PageTransitionLoaderState();
}

class _PageTransitionLoaderState extends State<PageTransitionLoader>
    with TickerProviderStateMixin {
  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  
  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: widget.transitionDuration,
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
    
    if (!widget.isLoading) {
      _fadeController.forward();
    }
  }

  @override
  void didUpdateWidget(PageTransitionLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isLoading != oldWidget.isLoading) {
      if (widget.isLoading) {
        _fadeController.reverse();
      } else {
        _fadeController.forward();
      }
    }
  }

  @override
  void dispose() {
    _fadeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        AnimatedBuilder(
          animation: _fadeAnimation,
          builder: (context, child) {
            return Opacity(
              opacity: _fadeAnimation.value,
              child: widget.child,
            );
          },
        ),
        if (widget.isLoading)
          Container(
            color: Theme.of(context).scaffoldBackgroundColor.withOpacity(0.9),
            child: Center(
              child: CustomLoadingAnimation(
                type: widget.loadingType,
                text: widget.loadingMessage ?? 'Cargando...',
                size: 50,
              ),
            ),
          ),
      ],
    );
  }
}

/// Widget de indicador de progreso personalizado
class CustomProgressIndicator extends StatefulWidget {
  final double progress;
  final Color? backgroundColor;
  final Color? progressColor;
  final double height;
  final String? label;
  final bool showPercentage;
  
  const CustomProgressIndicator({
    super.key,
    required this.progress,
    this.backgroundColor,
    this.progressColor,
    this.height = 8.0,
    this.label,
    this.showPercentage = true,
  });

  @override
  State<CustomProgressIndicator> createState() => _CustomProgressIndicatorState();
}

class _CustomProgressIndicatorState extends State<CustomProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _currentProgress = 0.0;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: 0.0,
      end: widget.progress,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));
    
    _controller.forward();
  }

  @override
  void didUpdateWidget(CustomProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.progress != oldWidget.progress) {
      _animation = Tween<double>(
        begin: _currentProgress,
        end: widget.progress,
      ).animate(CurvedAnimation(
        parent: _controller,
        curve: Curves.easeInOut,
      ));
      _controller.reset();
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final backgroundColor = widget.backgroundColor ?? 
        Theme.of(context).primaryColor.withOpacity(0.2);
    final progressColor = widget.progressColor ?? 
        Theme.of(context).primaryColor;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...
          [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.label!,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                if (widget.showPercentage)
                  AnimatedBuilder(
                    animation: _animation,
                    builder: (context, child) {
                      _currentProgress = _animation.value;
                      return Text(
                        '${(_currentProgress * 100).toInt()}%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: progressColor,
                        ),
                      );
                    },
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
        Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(widget.height / 2),
          ),
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, child) {
              return FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: _animation.value,
                child: Container(
                  decoration: BoxDecoration(
                    color: progressColor,
                    borderRadius: BorderRadius.circular(widget.height / 2),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}