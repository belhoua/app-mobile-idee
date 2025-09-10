import 'package:flutter/material.dart';
import '../utils/constants.dart';

class SimpleLampIcon extends StatelessWidget {
  final double size;
  final Color? color;

  const SimpleLampIcon({
    super.key,
    this.size = 120.0,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final lampColor = color ?? AppConstants.primaryColor;
    
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: lampColor,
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
        size: size * 0.6,
        color: Colors.white,
      ),
    );
  }
} 