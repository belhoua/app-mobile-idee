import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../utils/constants.dart';

class AnimatedLampIcon extends StatefulWidget {
  final double size;
  final Color? color;
  final bool isGlowing;
  final Duration animationDuration;

  const AnimatedLampIcon({
    super.key,
    this.size = 120.0,
    this.color,
    this.isGlowing = true,
    this.animationDuration = const Duration(milliseconds: 2000),
  });

  @override
  State<AnimatedLampIcon> createState() => _AnimatedLampIconState();
}

class _AnimatedLampIconState extends State<AnimatedLampIcon>
    with TickerProviderStateMixin {
  late AnimationController _rotationController;
  late AnimationController _glowController;
  late AnimationController _pulseController;
  late Animation<double> _rotationAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // Contrôleur pour la rotation
    _rotationController = AnimationController(
      duration: widget.animationDuration,
      vsync: this,
    );
    
    // Contrôleur pour l'effet de lueur
    _glowController = AnimationController(
      duration: Duration(milliseconds: 1500),
      vsync: this,
    );
    
    // Contrôleur pour l'effet de pulsation
    _pulseController = AnimationController(
      duration: Duration(milliseconds: 1000),
      vsync: this,
    );

    // Animation de rotation subtile
    _rotationAnimation = Tween<double>(
      begin: -0.05,
      end: 0.05,
    ).animate(CurvedAnimation(
      parent: _rotationController,
      curve: Curves.easeInOut,
    ));

    // Animation de lueur
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeInOut,
    ));

    // Animation de pulsation
    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Démarrer les animations
    _startAnimations();
  }

  void _startAnimations() {
    _rotationController.repeat(reverse: true);
    _glowController.repeat(reverse: true);
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _rotationController.dispose();
    _glowController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lampColor = widget.color ?? AppConstants.primaryColor;
    
    return AnimatedBuilder(
      animation: Listenable.merge([
        _rotationController,
        _glowController,
        _pulseController,
      ]),
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Transform.rotate(
            angle: _rotationAnimation.value,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Effet de lueur en arrière-plan
                if (widget.isGlowing)
                  Container(
                    width: widget.size * 1.5,
                    height: widget.size * 1.5,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                                              gradient: RadialGradient(
                          colors: [
                            lampColor.withOpacity(0.3 * _glowAnimation.value),
                            lampColor.withOpacity(0.1 * _glowAnimation.value),
                            Colors.transparent,
                          ],
                          stops: [0.0, 0.7, 1.0],
                        ),
                    ),
                  ),
                
                // Icône de lampe principal
                Container(
                  width: widget.size,
                  height: widget.size,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        lampColor,
                        lampColor.withOpacity(0.8),
                      ],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: lampColor.withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 5,
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.lightbulb,
                    size: widget.size * 0.6,
                    color: Colors.white,
                  ),
                ),
                
                // Effet de brillance
                Positioned(
                  top: widget.size * 0.15,
                  left: widget.size * 0.15,
                  child: Container(
                    width: widget.size * 0.2,
                    height: widget.size * 0.2,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.8),
                    ),
                  ),
                ),
                
                // Particules lumineuses
                if (widget.isGlowing) ...[
                  _buildParticle(0.2, 0.1, lampColor),
                  _buildParticle(0.8, 0.2, lampColor),
                  _buildParticle(0.1, 0.8, lampColor),
                  _buildParticle(0.9, 0.9, lampColor),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildParticle(double x, double y, Color color) {
    return Positioned(
      left: widget.size * x,
      top: widget.size * y,
      child: AnimatedBuilder(
        animation: _glowController,
        builder: (context, child) {
          return Transform.scale(
            scale: 0.5 + 0.5 * _glowAnimation.value,
            child: Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color.withOpacity(0.6),
                boxShadow: [
                  BoxShadow(
                    color: color.withOpacity(0.4),
                    blurRadius: 4,
                    spreadRadius: 1,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
} 