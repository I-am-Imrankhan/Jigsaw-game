import 'package:flutter/material.dart';
import '../models/puzzle_slot.dart';

class PuzzleFramePainter extends CustomPainter {
  final List<PuzzleSlot> slots;
  final double gap;
  final bool showGaps;

  PuzzleFramePainter({
    required this.slots,
    required this.gap,
    this.showGaps = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final shadowPaint = Paint()
      ..color = Colors.black.withOpacity(0.1)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    for (final slot in slots) {
      if (slot.isOccupied) continue;

      final rect = slot.rect;
      
      // Draw shadow
      final shadowRect = Rect.fromLTWH(
        rect.left + 2,
        rect.top + 2,
        rect.width,
        rect.height,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(shadowRect, const Radius.circular(12)),
        shadowPaint,
      );

      // Draw slot with highlight
      final slotPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = slot.isHighlighted
            ? Colors.blue.withOpacity(0.2)
            : Colors.white;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(12)),
        slotPaint,
      );

      // Draw border
      final borderPaint = Paint()
        ..style = PaintingStyle.stroke
        ..color = Colors.grey.withOpacity(0.3)
        ..strokeWidth = 2;

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(12)),
        borderPaint,
      );
    }
  }

  @override
  bool shouldRepaint(PuzzleFramePainter oldDelegate) {
    return oldDelegate.slots != slots ||
        oldDelegate.gap != gap ||
        oldDelegate.showGaps != showGaps;
  }
}

