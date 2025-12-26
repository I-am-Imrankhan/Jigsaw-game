# Kids Jigsaw Puzzle Game

A child-friendly jigsaw puzzle game built with Flutter, designed for very small children with beautiful animations and intuitive interactions.

## Features

- **Age-Based Difficulty**: Automatically adjusts puzzle complexity based on child's age
  - 2-3 years: 2×2 grid (4 pieces)
  - 4-5 years: 3×3 grid (9 pieces)
  - 6-7 years: 4×4 grid (16 pieces)
  - 8+ years: 5×5 grid (25 pieces)

- **Beautiful Animations**:
  - Soft fade-in on image load
  - Smooth puzzle piece splitting animation
  - Gentle drag and drop with visual feedback
  - Celebratory completion animation with confetti
  - Smooth gap merging when puzzle is completed

- **Child-Friendly Design**:
  - No text dependencies (visual-only interface)
  - Large tap areas for easy interaction
  - Soft, non-aggressive colors and animations
  - No failure states or error messages
  - Gentle return animation when pieces are dropped incorrectly

- **Interactive Features**:
  - Drag pieces from bottom drawer
  - Visual highlight when piece is near correct slot
  - Smooth snap animation when piece is placed correctly
  - Sparkle effects on successful placement
  - Completion celebration with confetti

## Getting Started

### Prerequisites

- Flutter SDK (latest stable version)
- Dart SDK (comes with Flutter)

### Installation

1. Clone or download this project
2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run the app:
   ```bash
   flutter run
   ```

## Project Structure

```
lib/
  ├── main.dart                 # App entry point
  ├── models/                   # Data models
  │   ├── puzzle_difficulty.dart
  │   ├── puzzle_piece.dart
  │   └── puzzle_slot.dart
  ├── screens/                  # UI screens
  │   ├── age_selection_screen.dart
  │   └── game_screen.dart
  ├── services/                 # Business logic
  │   ├── puzzle_generator.dart
  │   └── sound_service.dart
  └── widgets/                  # Reusable widgets
      ├── confetti_painter.dart
      └── puzzle_frame_painter.dart
```

## Usage

1. **Age Selection**: When the app starts, select the child's age range by tapping one of the large emoji buttons.

2. **Intro Screen**: View the complete puzzle image with a floating "Start" button.

3. **Play**: 
   - Tap "Start" to begin the puzzle
   - Drag pieces from the bottom drawer to the puzzle frame
   - Place pieces in the correct slots (they'll highlight when close)
   - Complete the puzzle by placing all pieces correctly

4. **Completion**: When all pieces are placed, enjoy the celebration animation and tap the checkmark to finish.

## Customization

### Adding Custom Images

To use custom images instead of the default generated image:

1. Add image files to `assets/images/` directory
2. Update `_loadImage()` method in `game_screen.dart` to load from assets:
   ```dart
   final imageBytes = await rootBundle.load('assets/images/puzzle1.jpg');
   final codec = await ui.instantiateImageCodec(imageBytes.buffer.asUint8List());
   final frame = await codec.getNextFrame();
   _uiImage = frame.image;
   ```

### Adding Sound Effects

1. Add sound files to `assets/sounds/` directory
2. Update `sound_service.dart` to reference the sound files:
   ```dart
   await _player.play(AssetSource('sounds/success.mp3'));
   ```

## Technical Details

- Built with Flutter for cross-platform support (iOS, Android, Web)
- Uses CustomPaint for efficient puzzle piece rendering
- Implements smooth animations using AnimationController and Tween
- Responsive design that works on mobile, tablet, and web
- 60fps animations for smooth user experience

## License

This project is open source and available for educational purposes.
# Jigsaw-game
