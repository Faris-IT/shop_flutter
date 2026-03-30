import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

// ================= MODEL =================
enum Direction { up, down, left, right }

class SnakeGame {
  List<Point<int>> snake;
  late Point<int> food;
  Direction direction;
  Direction nextDirection;
  bool isGameOver;
  int score;
  int highScore;
  int gridSize;
  int cellSize;

  SnakeGame({
    required this.gridSize,
    required this.cellSize,
  })  : snake = [
          Point(gridSize ~/ 2, gridSize ~/ 2),
          Point(gridSize ~/ 2 - 1, gridSize ~/ 2),
          Point(gridSize ~/ 2 - 2, gridSize ~/ 2),
        ],
        direction = Direction.right,
        nextDirection = Direction.right,
        isGameOver = false,
        score = 0,
        highScore = 0 {
    _loadHighScore();
    _generateFood();
  }

  Future<void> _loadHighScore() async {
    try {
      highScore = await LocalStorageService.getSnakeHighScore();
    } catch (e) {
      highScore = 0;
    }
  }

  Future<void> _saveHighScore() async {
    try {
      await LocalStorageService.setSnakeHighScore(highScore);
    } catch (e) {
      // ignore error
    }
  }

  void _generateFood() {
    final random = Random();
    Point<int> newFood;

    do {
      newFood = Point(
        random.nextInt(gridSize),
        random.nextInt(gridSize),
      );
    } while (snake.contains(newFood));

    food = newFood;
  }

  void update() {
    if (isGameOver) return;

    direction = nextDirection;

    final newHead = Point(
      snake.first.x + _offset(direction).x,
      snake.first.y + _offset(direction).y,
    );

    // wall collision
    if (newHead.x < 0 ||
        newHead.y < 0 ||
        newHead.x >= gridSize ||
        newHead.y >= gridSize) {
      isGameOver = true;
      return;
    }

    // self collision (except when eating food and moving into tail)
    if (snake.contains(newHead) && newHead != snake.last) {
      isGameOver = true;
      return;
    }

    snake.insert(0, newHead);

    if (newHead == food) {
      score++;
      if (score > highScore) {
        highScore = score;
        _saveHighScore();
      }
      _generateFood();
    } else {
      snake.removeLast();
    }
  }

  Point<int> _offset(Direction dir) {
    switch (dir) {
      case Direction.up:
        return const Point(0, -1);
      case Direction.down:
        return const Point(0, 1);
      case Direction.left:
        return const Point(-1, 0);
      case Direction.right:
        return const Point(1, 0);
    }
  }

  void changeDirection(Direction newDir) {
    if ((direction == Direction.up && newDir == Direction.down) ||
        (direction == Direction.down && newDir == Direction.up) ||
        (direction == Direction.left && newDir == Direction.right) ||
        (direction == Direction.right && newDir == Direction.left)) {
      return;
    }

    nextDirection = newDir;
  }

  void reset() {
    snake = [
      Point(gridSize ~/ 2, gridSize ~/ 2),
      Point(gridSize ~/ 2 - 1, gridSize ~/ 2),
      Point(gridSize ~/ 2 - 2, gridSize ~/ 2),
    ];
    direction = Direction.right;
    nextDirection = Direction.right;
    isGameOver = false;
    score = 0;
    _generateFood();
  }
}

// ================= GAME PAGE =================
class SnakeGamePage extends StatefulWidget {
  const SnakeGamePage({super.key});

  @override
  State<SnakeGamePage> createState() => _SnakeGamePageState();
}

class _SnakeGamePageState extends State<SnakeGamePage> {
  late SnakeGame game;
  Timer? timer;
  bool _isPaused = false;

  final int gridSize = 15;
  final int cellSize = 22;

  @override
  void initState() {
    super.initState();
    game = SnakeGame(gridSize: gridSize, cellSize: cellSize);
    _startGameLoop();
  }

  void _startGameLoop() {
    timer?.cancel();
    timer = Timer.periodic(const Duration(milliseconds: 150), (_) {
      if (!_isPaused && mounted) {
        setState(() {
          game.update();
          if (game.isGameOver) {
            _showGameOverDialog();
          }
        });
      }
    });
  }

  Future<void> _showGameOverDialog() async {
    timer?.cancel();
    
    // Hitung reward poin
    final reward = game.score * 20;
    
    try {
      final currentPoints = await LocalStorageService.getPoints();
      await LocalStorageService.setPoints(currentPoints + reward);
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.grey.shade900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Game Over!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.green.shade400, Colors.green.shade800],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${game.score}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Score: ${game.score}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'High Score: ${game.highScore}',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '+$reward Poin',
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Total poin kamu sekarang: ${currentPoints + reward}',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _resetGame();
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.green,
              ),
              child: const Text(
                'PLAY AGAIN',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
              ),
              child: const Text(
                'EXIT',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
      setState(() {
        _resetGame();
      });
    }
  }

  void _resetGame() {
    setState(() {
      game.reset();
      _isPaused = false;
    });
    _startGameLoop();
  }

  void _togglePause() {
    setState(() {
      _isPaused = !_isPaused;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        title: const Text(
          'Snake Game',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        backgroundColor: Colors.green.shade800,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_isPaused ? Icons.play_arrow : Icons.pause),
            onPressed: _togglePause,
            color: Colors.white,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Score Panel
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade800, Colors.green.shade900],
                ),
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SCORE',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        '${game.score}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const Column(
                    children: [
                      Icon(
                        Icons.sports_esports,
                        color: Colors.white,
                        size: 40,
                      ),
                    ],
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text(
                        'BEST',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                      Text(
                        '${game.highScore}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Game Board
            Expanded(
              child: Center(
                child: GestureDetector(
                  onVerticalDragUpdate: (details) {
                    if (details.delta.dy.abs() > details.delta.dx.abs()) {
                      if (details.delta.dy > 0) {
                        game.changeDirection(Direction.down);
                      } else if (details.delta.dy < 0) {
                        game.changeDirection(Direction.up);
                      }
                    } else {
                      if (details.delta.dx > 0) {
                        game.changeDirection(Direction.right);
                      } else if (details.delta.dx < 0) {
                        game.changeDirection(Direction.left);
                      }
                    }
                    setState(() {});
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.green.shade900,
                          Colors.green.shade800,
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 15,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: CustomPaint(
                        painter: SnakePainter(game),
                        size: Size(
                          gridSize * cellSize.toDouble(),
                          gridSize * cellSize.toDouble(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            
            // Control Panel
            Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade800,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: Colors.green.shade600.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Column(
                children: [
                  const Text(
                    'CONTROLS',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      letterSpacing: 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildControlButton(
                        Icons.arrow_upward,
                        Direction.up,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildControlButton(
                        Icons.arrow_back,
                        Direction.left,
                      ),
                      const SizedBox(width: 20),
                      _buildControlButton(
                        Icons.arrow_downward,
                        Direction.down,
                      ),
                      const SizedBox(width: 20),
                      _buildControlButton(
                        Icons.arrow_forward,
                        Direction.right,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Swipe on game area to control',
                    style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(IconData icon, Direction direction) {
    return GestureDetector(
      onTap: () {
        setState(() {
          game.changeDirection(direction);
        });
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.grey.shade700,
              Colors.grey.shade900,
            ],
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.5),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
          border: Border.all(
            color: Colors.green.shade400.withOpacity(0.5),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 30,
        ),
      ),
    );
  }
}

// ================= PAINTER =================
class SnakePainter extends CustomPainter {
  final SnakeGame game;

  SnakePainter(this.game);

  @override
  void paint(Canvas canvas, Size size) {
    final cell = game.cellSize.toDouble();
    final gridSize = game.gridSize;

    // Draw grid lines
    final gridPaint = Paint()
      ..color = Colors.green.shade600.withOpacity(0.3)
      ..strokeWidth = 0.5;

    for (int i = 0; i <= gridSize; i++) {
      canvas.drawLine(
        Offset(i * cell, 0),
        Offset(i * cell, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, i * cell),
        Offset(size.width, i * cell),
        gridPaint,
      );
    }

    // Draw food with gradient
    final foodPaint = Paint()
      ..shader = RadialGradient(
        colors: [Colors.red.shade400, Colors.red.shade800],
        stops: const [0.3, 1.0],
      ).createShader(Rect.fromCircle(
        center: Offset(
          game.food.x * cell + cell / 2,
          game.food.y * cell + cell / 2,
        ),
        radius: cell / 2,
      ));

    // Glow effect for food
    final glowPaint = Paint()
      ..color = Colors.red.withOpacity(0.3)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);

    canvas.drawCircle(
      Offset(
        game.food.x * cell + cell / 2,
        game.food.y * cell + cell / 2,
      ),
      cell / 2.2,
      glowPaint,
    );

    canvas.drawRect(
      Rect.fromLTWH(
        game.food.x * cell + 2,
        game.food.y * cell + 2,
        cell - 4,
        cell - 4,
      ),
      foodPaint,
    );

    // Draw snake with gradient
    for (int i = 0; i < game.snake.length; i++) {
      final point = game.snake[i];
      final isHead = i == 0;

      final snakePaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isHead
              ? [Colors.green.shade300, Colors.green.shade600]
              : [Colors.green.shade400, Colors.green.shade700],
        ).createShader(Rect.fromLTWH(
          point.x * cell,
          point.y * cell,
          cell,
          cell,
        ));

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            point.x * cell + 1.5,
            point.y * cell + 1.5,
            cell - 3,
            cell - 3,
          ),
          Radius.circular(6),
        ),
        snakePaint,
      );

      // Draw eyes on head
      if (isHead) {
        final eyePaint = Paint()..color = Colors.white;
        final pupilPaint = Paint()..color = Colors.black;
        final eyeSize = cell / 6;
        final eyeOffset = cell / 3.5;

        // Left eye
        canvas.drawCircle(
          Offset(
            point.x * cell + eyeOffset,
            point.y * cell + eyeOffset,
          ),
          eyeSize,
          eyePaint,
        );
        canvas.drawCircle(
          Offset(
            point.x * cell + eyeOffset,
            point.y * cell + eyeOffset,
          ),
          eyeSize / 1.5,
          pupilPaint,
        );

        // Right eye
        canvas.drawCircle(
          Offset(
            point.x * cell + cell - eyeOffset,
            point.y * cell + eyeOffset,
          ),
          eyeSize,
          eyePaint,
        );
        canvas.drawCircle(
          Offset(
            point.x * cell + cell - eyeOffset,
            point.y * cell + eyeOffset,
          ),
          eyeSize / 1.5,
          pupilPaint,
        );

        // Eye highlights
        final highlightPaint = Paint()..color = Colors.white.withOpacity(0.8);
        final highlightSize = eyeSize / 2.5;

        canvas.drawCircle(
          Offset(
            point.x * cell + eyeOffset - 1,
            point.y * cell + eyeOffset - 1,
          ),
          highlightSize,
          highlightPaint,
        );
        canvas.drawCircle(
          Offset(
            point.x * cell + cell - eyeOffset - 1,
            point.y * cell + eyeOffset - 1,
          ),
          highlightSize,
          highlightPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}