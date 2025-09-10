import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../utils/constants.dart';

class AnimatedBackground extends StatefulWidget {
  final Widget child;
  
  const AnimatedBackground({
    super.key,
    required this.child,
  });

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with TickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 10),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0.0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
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
    return Stack(
      children: [
        // Arrière-plan animé
        AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return CustomPaint(
              painter: _BackgroundPainter(
                animation: _animation,
                primaryColor: AppConstants.primaryColor,
                secondaryColor: AppConstants.secondaryColor,
              ),
              size: Size.infinite,
            );
          },
        ),
        // Contenu principal
        widget.child,
      ],
    );
  }
}

class _BackgroundPainter extends CustomPainter {
  final Animation<double> animation;
  final Color primaryColor;
  final Color secondaryColor;

  _BackgroundPainter({
    required this.animation,
    required this.primaryColor,
    required this.secondaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint1 = Paint()
      ..color = primaryColor.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    final paint2 = Paint()
      ..color = secondaryColor.withValues(alpha: 0.05)
      ..style = PaintingStyle.fill;

    // Formes géométriques animées
    for (int i = 0; i < 5; i++) {
      final angle = animation.value + (i * math.pi / 3);
      final x = size.width * 0.5 + math.cos(angle) * 100;
      final y = size.height * 0.3 + math.sin(angle) * 50;

      // Cercles
      canvas.drawCircle(
        Offset(x, y),
        20 + i * 10,
        paint1,
      );

      // Rectangles arrondis
      final rectX = size.width * 0.8 + math.cos(angle * 0.5) * 80;
      final rectY = size.height * 0.7 + math.sin(angle * 0.5) * 40;
      
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(rectX, rectY),
            width: 40 + i * 8,
            height: 40 + i * 8,
          ),
          Radius.circular(8),
        ),
        paint2,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
} 