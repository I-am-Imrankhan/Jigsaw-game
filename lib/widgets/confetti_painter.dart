import 'dart:math' as math;
import 'package:flutter/material.dart';

class ConfettiPainter extends CustomPainter {
  final Animation<double> animation;
  final List<ConfettiParticle> particles;

  ConfettiPainter({
    required this.animation,
    required this.particles,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    for (final particle in particles) {
      final progress = animation.value;
      if (progress < particle.delay || progress > particle.delay + particle.duration) {
        continue;
      }

      final t = (progress - particle.delay) / particle.duration;
      final y = size.height * 0.2 + (size.height * 0.6 * t);
      final x = particle.startX + (particle.velocityX * t * size.width * 0.1);
      final rotation = particle.startRotation + (particle.rotationSpeed * t * math.pi * 2);

      final paint = Paint()..color = particle.color;
      
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(rotation);
      
      // Draw star
      final path = Path();
      for (int i = 0; i < 5; i++) {
        final angle = (i * math.pi * 2 / 5) - math.pi / 2;
        final x1 = math.cos(angle) * particle.size;
        final y1 = math.sin(angle) * particle.size;
        if (i == 0) {
          path.moveTo(x1, y1);
        } else {
          path.lineTo(x1, y1);
        }
      }
      path.close();
      
      canvas.drawPath(path, paint);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(ConfettiPainter oldDelegate) {
    return oldDelegate.animation != animation || oldDelegate.particles != particles;
  }
}

class ConfettiParticle {
  final double startX;
  final double delay;
  final double duration;
  final double velocityX;
  final double startRotation;
  final double rotationSpeed;
  final Color color;
  final double size;

  ConfettiParticle({
    required this.startX,
    required this.delay,
    required this.duration,
    required this.velocityX,
    required this.startRotation,
    required this.rotationSpeed,
    required this.color,
    required this.size,
  });
}



