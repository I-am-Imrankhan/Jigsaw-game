import 'dart:ui';

class PuzzleSlot {
  final int row;
  final int col;
  final Rect rect;
  bool isOccupied;
  bool isHighlighted;

  PuzzleSlot({
    required this.row,
    required this.col,
    required this.rect,
    this.isOccupied = false,
    this.isHighlighted = false,
  });
}



