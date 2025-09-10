import 'package:flutter/material.dart';
import 'dart:math' as math;

class FloatingParticles extends StatefulWidget {
  final int particleCount;
  final Color color;
  final double size;
  
  const FloatingParticles({
    super.key,
    this.particleCount = 20,
    this.color = Colors.blue,
    this.size = 4.0,
  });

  @override
  State<FloatingParticles> createState() => _FloatingParticlesState();
}

class _FloatingParticlesState extends State<FloatingParticles>
    with TickerProviderStateMixin {
  late List<AnimationController> _controllers;
  late List<Animation<double>> _animations;
  late List<Offset> _positions;
  final math.Random _random = math.Random();

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      widget.particleCount,
      (index) => AnimationController(
        duration: Duration(seconds: 3 + _random.nextInt(4)),
        vsync: this,
      ),
    );

    _animations = _controllers.map((controller) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: controller,
        curve: Curves.easeInOut,
      ));
    }).toList();

    _positions = List.generate(
      widget.particleCount,
      (index) => Offset(
        _random.nextDouble(),
        _random.nextDouble(),
      ),
    );

    for (var controller in _controllers) {
      controller.repeat();
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _ParticlePainter(
          animations: _animations,
          positions: _positions,
          color: widget.color,
          size: widget.size,
        ),
      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {
  final List<Animation<double>> animations;
  final List<Offset> positions;
  final Color color;
  final double size;

  _ParticlePainter({
    required this.animations,
    required this.positions,
    required this.color,
    required this.size,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    for (int i = 0; i < animations.length; i++) {
      final animation = animations[i];
      final position = positions[i];
      
      final x = position.dx * size.width;
      final y = position.dy * size.height + 
                (animation.value - 0.5) * 100; // Mouvement vertical

      canvas.drawCircle(
        Offset(x, y),
        this.size * (0.5 + animation.value * 0.5),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
} 