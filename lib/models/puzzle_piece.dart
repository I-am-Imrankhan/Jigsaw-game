import 'dart:ui';

class PuzzlePiece {
  final int id;
  final int row;
  final int col;
  final Rect sourceRect;
  Offset position;
  bool isPlaced;
  bool isLocked;

  PuzzlePiece({
    required this.id,
    required this.row,
    required this.col,
    required this.sourceRect,
    Offset? position,
    this.isPlaced = false,
    this.isLocked = false,
  }) : position = position ?? Offset.zero;
}



