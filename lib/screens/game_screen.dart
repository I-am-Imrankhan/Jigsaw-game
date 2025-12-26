import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import '../models/puzzle_difficulty.dart';
import '../models/puzzle_piece.dart';
import '../models/puzzle_slot.dart';
import '../services/puzzle_generator.dart';
import '../services/sound_service.dart';
import '../widgets/puzzle_frame_painter.dart';
import '../widgets/confetti_painter.dart';

class GameScreen extends StatefulWidget {
  final PuzzleDifficulty difficulty;

  const GameScreen({super.key, required this.difficulty});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with TickerProviderStateMixin {
  // Animation controllers
  late AnimationController _introController;
  late AnimationController _splitController;
  late AnimationController _completionController;
  late AnimationController _gapAnimationController;
  late AnimationController _confettiController;

  // Animations
  late Animation<double> _imageFadeAnimation;
  late Animation<double> _imageScaleAnimation;
  late Animation<double> _startButtonAnimation;
  late Animation<double> _gapAnimation;
  late Animation<double> _completionAnimation;

  // Game state
  ui.Image? _uiImage;
  ui.Image? _displayImage; // For displaying the full image in intro
  List<PuzzlePiece> _pieces = [];
  List<PuzzleSlot> _slots = [];
  PuzzlePiece? _draggedPiece;
  Offset? _dragPosition;
  double _gap = 0.0;
  bool _isGameStarted = false;
  bool _isComplete = false;
  bool _showConfetti = false;

  // Size management
  Size _frameSize = const Size(300, 300);
  final GlobalKey _frameKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadImage();
    _initializeAnimations();
  }

  void _initializeAnimations() {
    // Intro animation
    _introController = AnimationController(
      duration: const Duration(milliseconds: 1000),
      vsync: this,
    );
    _imageFadeAnimation = CurvedAnimation(
      parent: _introController,
      curve: Curves.easeIn,
    );

    // Start button animation
    _startButtonAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _introController,
        curve: const Interval(0.5, 1.0, curve: Curves.easeOut),
      ),
    );

    // Image scale for start
    _imageScaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(
        parent: _introController,
        curve: Curves.easeInOut,
      ),
    );

    // Split animation
    _splitController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    // Gap animation (for completion - merging gaps)
    _gapAnimationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _gapAnimation = Tween<double>(begin: 8.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _gapAnimationController,
        curve: Curves.easeInOut,
      ),
    );

    // Completion animation
    _completionController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _completionAnimation = CurvedAnimation(
      parent: _completionController,
      curve: Curves.easeInOut,
    );

    // Confetti animation
    _confettiController = AnimationController(
      duration: const Duration(milliseconds: 3000),
      vsync: this,
    );

    _introController.forward();
  }

  Future<void> _loadImage() async {
    // Create a colorful gradient image for demo
    // In production, you'd load from assets
    final image = await _createDefaultImage();
    setState(() {
      _uiImage = image;
      _displayImage = image;
    });
  }

  Future<ui.Image> _createDefaultImage() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = Size(400, 400);

    // Draw a colorful gradient
    final paint = Paint()
      ..shader = ui.Gradient.linear(
        Offset.zero,
        Offset(size.width, size.height),
        [
          Colors.pink.shade300,
          Colors.blue.shade300,
          Colors.green.shade300,
          Colors.yellow.shade300,
        ],
        const [0.0, 0.33, 0.66, 1.0],
      );

    canvas.drawRect(Offset.zero & size, paint);

    // Add some shapes for visual interest
    paint.shader = null;
    paint.color = Colors.white.withOpacity(0.5);
    canvas.drawCircle(Offset(size.width * 0.3, size.height * 0.3), 50, paint);
    canvas.drawCircle(Offset(size.width * 0.7, size.height * 0.7), 60, paint);
    canvas.drawRect(
        Rect.fromCenter(
            center: Offset(size.width * 0.5, size.height * 0.5),
            width: 80,
            height: 80),
        paint);

    final picture = recorder.endRecording();
    return await picture.toImage(size.width.toInt(), size.height.toInt());
  }

  Future<void> _startGame() async {
    await _introController.forward();

    setState(() {
      _gap = 8.0;
      _isGameStarted = true;
    });

    // Generate puzzle pieces and slots
    _generatePuzzle();

    // Start split animation
    _splitController.forward();
  }

  void _generatePuzzle() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final RenderBox? renderBox =
          _frameKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        if (_uiImage != null) {
          setState(() {
            _frameSize = renderBox.size;
            _pieces = PuzzleGenerator.generatePieces(
              _uiImage!,
              widget.difficulty,
              _frameSize,
              _gap,
            );
            _pieces = PuzzleGenerator.shufflePieces(_pieces);
            _slots = PuzzleGenerator.generateSlots(
              _frameSize,
              widget.difficulty,
              _gap,
            );
          });
        }
      }
    });
  }

  void _onPieceDragStart(PuzzlePiece piece) {
    setState(() {
      _draggedPiece = piece;
      piece.position = Offset.zero;
    });
  }

  void _onPieceDragUpdate(Offset globalPosition) {
    if (_draggedPiece == null) return;

    // Convert global position to local position relative to puzzle frame
    final RenderBox? frameBox =
        _frameKey.currentContext?.findRenderObject() as RenderBox?;
    if (frameBox == null) return;

    final localPosition = frameBox.globalToLocal(globalPosition);

    setState(() {
      _dragPosition = globalPosition;

      // Check for slot highlighting
      for (final slot in _slots) {
        slot.isHighlighted = false;
        if (!slot.isOccupied &&
            slot.row == _draggedPiece!.row &&
            slot.col == _draggedPiece!.col) {
          final pieceSize = (_frameSize.width -
                  (_gap * (widget.difficulty.gridSize - 1))) /
              widget.difficulty.gridSize;
          final pieceRect = Rect.fromCenter(
            center: localPosition,
            width: pieceSize,
            height: pieceSize,
          );

          final overlap = PuzzleGenerator.calculateOverlap(pieceRect, slot.rect);
          if (overlap > 0.5) {
            slot.isHighlighted = true;
          }
        }
      }
    });
  }

  void _onPieceDragEnd() {
    if (_draggedPiece == null) return;

    final piece = _draggedPiece!;
    final globalPosition = _dragPosition ?? Offset.zero;

    // Convert global position to local position relative to puzzle frame
    final RenderBox? frameBox =
        _frameKey.currentContext?.findRenderObject() as RenderBox?;
    if (frameBox == null) {
      _returnPieceToDrawer(piece);
      return;
    }

    final localPosition = frameBox.globalToLocal(globalPosition);

    // Find correct slot
    final correctSlot = _slots.firstWhere(
      (slot) => slot.row == piece.row && slot.col == piece.col,
    );

    final pieceSize = (_frameSize.width - (_gap * (widget.difficulty.gridSize - 1))) /
        widget.difficulty.gridSize;
    final pieceRect = Rect.fromCenter(
      center: localPosition,
      width: pieceSize,
      height: pieceSize,
    );

    final overlap = PuzzleGenerator.calculateOverlap(pieceRect, correctSlot.rect);

    if (overlap > 0.5 && !correctSlot.isOccupied) {
      // Correct placement
      setState(() {
        piece.isPlaced = true;
        piece.isLocked = true;
        piece.position = Offset(correctSlot.rect.left, correctSlot.rect.top);
        correctSlot.isOccupied = true;
        correctSlot.isHighlighted = false;
        _draggedPiece = null;
        _dragPosition = null;
      });

      SoundService.playPlacement();
      _checkCompletion();
    } else {
      // Return to drawer
      _returnPieceToDrawer(piece);
    }

    // Clear highlights
    for (final slot in _slots) {
      slot.isHighlighted = false;
    }
  }

  void _returnPieceToDrawer(PuzzlePiece piece) {
    setState(() {
      _draggedPiece = null;
      _dragPosition = null;
    });
    SoundService.playWhoosh();
  }

  void _checkCompletion() {
    final allPlaced = _pieces.every((piece) => piece.isPlaced);
    if (allPlaced && !_isComplete) {
      setState(() {
        _isComplete = true;
        _showConfetti = true;
      });

      SoundService.playCelebration();
      _gapAnimationController.forward();
      _completionController.forward();
      _confettiController.repeat();
    }
  }

  List<ConfettiParticle> _generateConfettiParticles() {
    final random = math.Random();
    final particles = <ConfettiParticle>[];
    final colors = [
      Colors.pink,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.purple,
      Colors.orange,
    ];

    for (int i = 0; i < 30; i++) {
      particles.add(ConfettiParticle(
        startX: random.nextDouble(),
        delay: random.nextDouble() * 0.5,
        duration: 0.5 + random.nextDouble() * 0.5,
        velocityX: (random.nextDouble() - 0.5) * 2,
        startRotation: random.nextDouble() * math.pi * 2,
        rotationSpeed: random.nextDouble() * 2 - 1,
        color: colors[random.nextInt(colors.length)],
        size: 8 + random.nextDouble() * 12,
      ));
    }

    return particles;
  }

  @override
  void dispose() {
    _introController.dispose();
    _splitController.dispose();
    _completionController.dispose();
    _gapAnimationController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isMobile = screenSize.width < 600;

    final stackChildren = <Widget>[
      // Puzzle frame
      Center(
        child: Container(
          key: _frameKey,
          width: isMobile ? screenSize.width * 0.9 : 400,
          height: isMobile ? screenSize.width * 0.9 : 400,
          margin: const EdgeInsets.all(20),
          child: _buildPuzzleArea(),
        ),
      ),

      // Intro overlay (image + start button)
      if (!_isGameStarted) _buildIntroOverlay(),

      // Bottom drawer for pieces
      if (_isGameStarted && !_isComplete) _buildPiecesDrawer(),

      // Completion overlay
      if (_isComplete) _buildCompletionOverlay(),

      // Dragged piece overlay (on top of everything)
      if (_draggedPiece != null && _dragPosition != null)
        Positioned(
          left: _dragPosition!.dx - 50,
          top: _dragPosition!.dy - 50,
          width: 100,
          height: 100,
          child: _buildDraggedPiece(_draggedPiece!),
        ),
    ];

    Widget body = Stack(children: stackChildren);

    // Wrap in Listener when dragging to capture pointer events
    if (_draggedPiece != null) {
      body = Listener(
        onPointerMove: (event) {
          _onPieceDragUpdate(event.position);
        },
        onPointerUp: (event) {
          _onPieceDragEnd();
        },
        child: body,
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(child: body),
    );
  }

  Widget _buildIntroOverlay() {
    return FadeTransition(
      opacity: _imageFadeAnimation,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _imageScaleAnimation,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.2),
                      blurRadius: 30,
                      spreadRadius: 10,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _displayImage != null
                      ? CustomPaint(
                          size: const Size(300, 300),
                          painter: _FullImagePainter(image: _displayImage!),
                        )
                      : const SizedBox(),
                ),
              ),
            ),
            const SizedBox(height: 40),
            FadeTransition(
              opacity: _startButtonAnimation,
              child: GestureDetector(
                onTap: _startGame,
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.blue.withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    color: Colors.white,
                    size: 80,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPuzzleArea() {
    if (!_isGameStarted) {
      return const SizedBox();
    }

    return AnimatedBuilder(
      animation: Listenable.merge([_gapAnimation, _completionAnimation]),
      builder: (context, child) {
        final currentGap = _isComplete ? _gapAnimation.value : _gap;

        // Regenerate slots with current gap for completion animation
        List<PuzzleSlot> displaySlots = _slots;
        if (_isComplete) {
          displaySlots = PuzzleGenerator.generateSlots(
            _frameSize,
            widget.difficulty,
            currentGap,
          );
          // Copy occupied state
          for (int i = 0; i < displaySlots.length; i++) {
            displaySlots[i].isOccupied = _slots[i].isOccupied;
          }
        }

        return CustomPaint(
          painter: PuzzleFramePainter(
            slots: displaySlots,
            gap: currentGap,
            showGaps: !_isComplete || _gapAnimation.value > 0,
          ),
          child: Stack(
            children: [
              // Placed pieces
              ..._pieces.where((p) => p.isPlaced && !p.isLocked).map((piece) {
                final slot = _slots.firstWhere(
                  (s) => s.row == piece.row && s.col == piece.col,
                );
                return Positioned(
                  left: _isComplete
                      ? slot.rect.left * (1 - _completionAnimation.value) +
                          (piece.sourceRect.left * _completionAnimation.value)
                      : slot.rect.left,
                  top: _isComplete
                      ? slot.rect.top * (1 - _completionAnimation.value) +
                          (piece.sourceRect.top * _completionAnimation.value)
                      : slot.rect.top,
                  width: slot.rect.width,
                  height: slot.rect.height,
                  child: _buildPieceWidget(piece, isPlaced: true),
                );
              }),

              // Locked pieces (snapped in place)
              ..._pieces.where((p) => p.isLocked).map((piece) {
                return Positioned(
                  left: piece.position.dx,
                  top: piece.position.dy,
                  width: (_frameSize.width -
                          (currentGap * (widget.difficulty.gridSize - 1))) /
                      widget.difficulty.gridSize,
                  height: (_frameSize.height -
                          (currentGap * (widget.difficulty.gridSize - 1))) /
                      widget.difficulty.gridSize,
                  child: _buildPieceWidget(piece, isPlaced: true),
                );
              }),

            ],
          ),
        );
      },
    );
  }

  Widget _buildPieceWidget(PuzzlePiece piece, {bool isPlaced = false}) {
    if (_uiImage == null) return const SizedBox();

    final pieceSize = (_frameSize.width - (_gap * (widget.difficulty.gridSize - 1))) /
        widget.difficulty.gridSize;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: CustomPaint(
        size: Size(pieceSize, pieceSize),
        painter: _PiecePainter(
          image: _uiImage!,
          sourceRect: piece.sourceRect,
          showSparkle: isPlaced && piece.isLocked,
        ),
      ),
    );
  }

  Widget _buildDraggedPiece(PuzzlePiece piece) {
    return Transform.scale(
      scale: 1.1,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              spreadRadius: 5,
            ),
          ],
        ),
        child: _buildPieceWidget(piece),
      ),
    );
  }

  Widget _buildPiecesDrawer() {
    final unplacedPieces = _pieces.where((p) => !p.isPlaced).toList();

    return DraggableScrollableSheet(
      initialChildSize: 0.3,
      minChildSize: 0.2,
      maxChildSize: 0.5,
      builder: (context, scrollController) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                spreadRadius: 5,
              ),
            ],
          ),
          child: GridView.builder(
            controller: scrollController,
            padding: const EdgeInsets.all(20),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: widget.difficulty.gridSize > 3 ? 5 : 4,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
            ),
            itemCount: unplacedPieces.length,
            itemBuilder: (context, index) {
              final piece = unplacedPieces[index];
              return GestureDetector(
                onTap: () {
                  _onPieceDragStart(piece);
                },
                onPanStart: (details) {
                  _onPieceDragStart(piece);
                  _onPieceDragUpdate(details.globalPosition);
                },
                onPanUpdate: (details) {
                  _onPieceDragUpdate(details.globalPosition);
                },
                onPanEnd: (details) {
                  _onPieceDragEnd();
                },
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.grey.shade300, width: 2),
                  ),
                  child: _buildPieceWidget(piece),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCompletionOverlay() {
    final confettiParticles = _generateConfettiParticles();

    return Stack(
      children: [
        // Confetti background
        if (_showConfetti)
          AnimatedBuilder(
            animation: _confettiController,
            builder: (context, child) {
              return CustomPaint(
                size: MediaQuery.of(context).size,
                painter: ConfettiPainter(
                  animation: _confettiController,
                  particles: confettiParticles,
                ),
              );
            },
          ),

        // Completed image
        Center(
          child: FadeTransition(
            opacity: _completionAnimation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.8, end: 1.0).animate(
                CurvedAnimation(
                  parent: _completionController,
                  curve: Curves.easeOut,
                ),
              ),
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 40,
                      spreadRadius: 20,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _displayImage != null
                      ? CustomPaint(
                          size: const Size(300, 300),
                          painter: _FullImagePainter(image: _displayImage!),
                        )
                      : const SizedBox(),
                ),
              ),
            ),
          ),
        ),

        // Next button
        Positioned(
          bottom: 100,
          left: 0,
          right: 0,
          child: FadeTransition(
            opacity: _completionAnimation,
            child: Center(
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.5),
                        blurRadius: 30,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.check,
                    color: Colors.white,
                    size: 80,
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FullImagePainter extends CustomPainter {
  final ui.Image image;

  _FullImagePainter({required this.image});

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      Offset.zero & size,
      Paint(),
    );
  }

  @override
  bool shouldRepaint(_FullImagePainter oldDelegate) {
    return oldDelegate.image != image;
  }
}

class _PiecePainter extends CustomPainter {
  final ui.Image image;
  final Rect sourceRect;
  final bool showSparkle;

  _PiecePainter({
    required this.image,
    required this.sourceRect,
    this.showSparkle = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      image,
      sourceRect,
      Offset.zero & size,
      Paint(),
    );

    if (showSparkle) {
      final sparklePaint = Paint()
        ..color = Colors.yellow.withOpacity(0.6)
        ..style = PaintingStyle.fill;

      // Draw sparkles at corners
      canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.2), 5, sparklePaint);
      canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.2), 5, sparklePaint);
      canvas.drawCircle(Offset(size.width * 0.2, size.height * 0.8), 5, sparklePaint);
      canvas.drawCircle(Offset(size.width * 0.8, size.height * 0.8), 5, sparklePaint);
    }
  }

  @override
  bool shouldRepaint(_PiecePainter oldDelegate) {
    return oldDelegate.showSparkle != showSparkle;
  }
}

