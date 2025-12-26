import 'dart:math';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../models/puzzle_piece.dart';
import '../models/puzzle_difficulty.dart';
import '../models/puzzle_slot.dart';

class PuzzleGenerator {
  static List<PuzzlePiece> generatePieces(
    ui.Image image,
    PuzzleDifficulty difficulty,
    Size frameSize,
    double gap,
  ) {
    final pieces = <PuzzlePiece>[];
    final gridSize = difficulty.gridSize;
    final pieceWidth = (frameSize.width - (gap * (gridSize - 1))) / gridSize;
    final pieceHeight = (frameSize.height - (gap * (gridSize - 1))) / gridSize;

    int id = 0;
    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final sourceRect = Rect.fromLTWH(
          col * pieceWidth + col * gap,
          row * pieceHeight + row * gap,
          pieceWidth,
          pieceHeight,
        );

        pieces.add(PuzzlePiece(
          id: id++,
          row: row,
          col: col,
          sourceRect: sourceRect,
        ));
      }
    }

    return pieces;
  }

  static List<PuzzleSlot> generateSlots(
    Size frameSize,
    PuzzleDifficulty difficulty,
    double gap,
  ) {
    final slots = <PuzzleSlot>[];
    final gridSize = difficulty.gridSize;
    final slotWidth = (frameSize.width - (gap * (gridSize - 1))) / gridSize;
    final slotHeight = (frameSize.height - (gap * (gridSize - 1))) / gridSize;

    for (int row = 0; row < gridSize; row++) {
      for (int col = 0; col < gridSize; col++) {
        final rect = Rect.fromLTWH(
          col * (slotWidth + gap),
          row * (slotHeight + gap),
          slotWidth,
          slotHeight,
        );

        slots.add(PuzzleSlot(row: row, col: col, rect: rect));
      }
    }

    return slots;
  }

  static List<PuzzlePiece> shufflePieces(List<PuzzlePiece> pieces) {
    final shuffled = List<PuzzlePiece>.from(pieces);
    shuffled.shuffle(Random());
    return shuffled;
  }

  static PuzzleSlot? findSlotAt(
    Offset position,
    List<PuzzleSlot> slots,
    PuzzlePiece piece,
  ) {
    for (final slot in slots) {
      if (!slot.isOccupied && slot.rect.contains(position)) {
        // Check if this is the correct slot for this piece
        if (slot.row == piece.row && slot.col == piece.col) {
          return slot;
        }
      }
    }
    return null;
  }

  static double calculateOverlap(Rect rect1, Rect rect2) {
    final intersection = rect1.intersect(rect2);
    if (intersection.isEmpty) return 0.0;
    
    final intersectionArea = intersection.width * intersection.height;
    final rect1Area = rect1.width * rect1.height;
    return intersectionArea / rect1Area;
  }
}

