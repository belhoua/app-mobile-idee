import 'package:flutter/material.dart';
import '../utils/constants.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final Color? color;
  final bool animated;

  const AppLogo({
    Key? key,
    this.size = 60,
    this.color,
    this.animated = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final logoColor = color ?? AppConstants.primaryColor;
    
    if (animated) {
      return TweenAnimationBuilder<double>(
        duration: Duration(milliseconds: 800),
        tween: Tween(begin: 0.0, end: 1.0),
        builder: (context, value, child) {
          return Transform.scale(
            scale: value,
            child: _buildLogo(logoColor),
          );
        },
      );
    }
    
    return _buildLogo(logoColor);
  }

  Widget _buildLogo(Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            color,
            color.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(size * 0.2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Icône de lampe principale
          Icon(
            Icons.lightbulb,
            color: Colors.white,
            size: size * 0.5,
          ),
          // Effet de brillance
          Positioned(
            top: size * 0.15,
            left: size * 0.15,
            child: Container(
              width: size * 0.1,
              height: size * 0.1,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
            ),
          ),
          // Petites étincelles
          Positioned(
            top: size * 0.1,
            right: size * 0.15,
            child: Icon(
              Icons.star,
              color: Colors.yellow,
              size: size * 0.15,
            ),
          ),
          Positioned(
            bottom: size * 0.15,
            left: size * 0.1,
            child: Icon(
              Icons.star,
              color: Colors.yellow,
              size: size * 0.1,
            ),
          ),
        ],
      ),
    );
  }
}

class AnimatedAppLogo extends StatefulWidget {
  final double size;
  final Color? color;

  const AnimatedAppLogo({
    Key? key,
    this.size = 60,
    this.color,
  }) : super(key: key);

  @override
  State<AnimatedAppLogo> createState() => _AnimatedAppLogoState();
}

class _AnimatedAppLogoState extends State<AnimatedAppLogo>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _rotationAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    );

    _rotationAnimation = Tween<double>(
      begin: 0,
      end: 0.1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.1,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Transform.rotate(
          angle: _rotationAnimation.value,
          child: Transform.scale(
            scale: _scaleAnimation.value,
            child: AppLogo(
              size: widget.size,
              color: widget.color,
              animated: false,
            ),
          ),
        );
      },
    );
  }
} 