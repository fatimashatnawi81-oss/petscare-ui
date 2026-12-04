import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

enum Direction { up, down, left, right }

class SnakeGameScreen extends StatefulWidget {
  const SnakeGameScreen({super.key});

  @override
  State<SnakeGameScreen> createState() => _SnakeGameScreenState();
}

class _SnakeGameScreenState extends State<SnakeGameScreen> {
  final int gridSize = 15; // شبكة 15x15

  List<Point<int>> snake = [];
  Point<int> apple = const Point(5, 5);
  Direction currentDirection = Direction.right;
  Direction nextDirection = Direction.right;

  Timer? _gameLoop;
  int _score = 0;
  bool _isPlaying = false;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  void _initGame() {
    _gameLoop?.cancel();
    setState(() {
      snake = [
        const Point(7, 7),
        const Point(6, 7),
        const Point(5, 7),
      ];
      currentDirection = Direction.right;
      nextDirection = Direction.right;
      _score = 0;
      _isPlaying = false;
      _isGameOver = false;
      _spawnApple();
    });
  }

  void _startGame() {
    setState(() => _isPlaying = true);

    _gameLoop = Timer.periodic(const Duration(milliseconds: 180), (timer) {
      if (!_isPlaying || _isGameOver) return;
      _moveSnake();
    });
  }

  void _moveSnake() {
    setState(() {
      currentDirection = nextDirection;

      Point<int> head = snake.first;
      Point<int> newHead;

      switch (currentDirection) {
        case Direction.up:
          newHead = Point(head.x, head.y - 1);
          break;
        case Direction.down:
          newHead = Point(head.x, head.y + 1);
          break;
        case Direction.left:
          newHead = Point(head.x - 1, head.y);
          break;
        case Direction.right:
          newHead = Point(head.x + 1, head.y);
          break;
      }

      // اصطدام بالحيط
      if (newHead.x < 0 ||
          newHead.x >= gridSize ||
          newHead.y < 0 ||
          newHead.y >= gridSize) {
        _gameOver();
        return;
      }

      // اصطدام بالنفس
      if (snake.contains(newHead)) {
        _gameOver();
        return;
      }

      snake.insert(0, newHead);

      // أكل التفاحة
      if (newHead == apple) {
        _score += 10;
        _spawnApple();
      } else {
        snake.removeLast(); // إزالة الذيل عشان تتحرك
      }
    });
  }

  void _spawnApple() {
    Random random = Random();
    Point<int> newApple;
    do {
      newApple = Point(random.nextInt(gridSize), random.nextInt(gridSize));
    } while (snake.contains(newApple)); // نتأكد إن التفاحة مش على الأفعى
    apple = newApple;
  }

  void _gameOver() {
    _isPlaying = false;
    _isGameOver = true;
    _gameLoop?.cancel();
  }

  void _changeDirection(Direction dir) {
    // منع الرجوع للخلف (عكس الاتجاه)
    if ((currentDirection == Direction.up && dir == Direction.down) ||
        (currentDirection == Direction.down && dir == Direction.up) ||
        (currentDirection == Direction.left && dir == Direction.right) ||
        (currentDirection == Direction.right && dir == Direction.left)) {
      return;
    }
    nextDirection = dir;
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E1E24), // خلفية داكنة للنيون
      appBar: AppBar(
        title: const Text('الأفعى الجائعة',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              // النقاط
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'النقاط: $_score',
                  style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.greenAccent),
                ),
              ),

              // لوحة اللعب
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: LayoutBuilder(builder: (context, constraints) {
                    final boardSize =
                        min(constraints.maxWidth, constraints.maxHeight);
                    final cellSize = boardSize / gridSize;

                    return Center(
                      child: Container(
                        width: boardSize,
                        height: boardSize,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          border: Border.all(
                              color: Colors.greenAccent.withOpacity(0.5),
                              width: 4),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.greenAccent.withOpacity(0.2),
                                blurRadius: 20)
                          ],
                        ),
                        child: Stack(
                          children: [
                            // التفاحة
                            Positioned(
                              left: apple.x * cellSize,
                              top: apple.y * cellSize,
                              child: Container(
                                width: cellSize,
                                height: cellSize,
                                alignment: Alignment.center,
                                child: Text('🍎',
                                    style: TextStyle(fontSize: cellSize * 0.8)),
                              ),
                            ),
                            // الأفعى
                            ...snake.map((point) {
                              bool isHead = point == snake.first;
                              return Positioned(
                                left: point.x * cellSize,
                                top: point.y * cellSize,
                                child: Container(
                                  width: cellSize,
                                  height: cellSize,
                                  margin: EdgeInsets.all(cellSize *
                                      0.1), // مسافة صغيرة بين المربعات
                                  decoration: BoxDecoration(
                                    color: isHead
                                        ? Colors.greenAccent
                                        : Colors.green.withOpacity(0.7),
                                    borderRadius:
                                        BorderRadius.circular(cellSize / 3),
                                    boxShadow: isHead
                                        ? [
                                            BoxShadow(
                                                color: Colors.greenAccent,
                                                blurRadius: 10)
                                          ]
                                        : [],
                                  ),
                                ),
                              );
                            }),

                            // شاشة البداية والنهاية
                            if (!_isPlaying && !_isGameOver)
                              _buildOverlay(
                                  'هل أنت مستعد؟ 🐍', 'ابدأ اللعب', _startGame),
                            if (_isGameOver)
                              _buildOverlay('انتهت اللعبة! 💥\nنقاطك: $_score',
                                  'العب مرة أخرى', _initGame),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ),

              // أزرار التحكم (D-Pad) - كبرناها شوي
              Padding(
                padding: const EdgeInsets.only(bottom: 24.0),
                child: Column(
                  children: [
                    _buildControlButton(Icons.keyboard_arrow_up, Direction.up),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildControlButton(
                            Icons.keyboard_arrow_left, Direction.left),
                        const SizedBox(
                            width:
                                100), // <--- كبرنا المسافة بين اليمين والشمال
                        _buildControlButton(
                            Icons.keyboard_arrow_right, Direction.right),
                      ],
                    ),
                    _buildControlButton(
                        Icons.keyboard_arrow_down, Direction.down),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay(String text, String buttonText, VoidCallback onPressed) {
    return Container(
      color: Colors.black.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(text,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: onPressed,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.greenAccent,
                foregroundColor: Colors.black,
                padding:
                    const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30)),
              ),
              child: Text(buttonText,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  // دالة تصميم زر التحكم - تم تكبير الحجم
  Widget _buildControlButton(IconData icon, Direction direction) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Container(
        width: 85, // <--- عرض الزر
        height: 85, // <--- ارتفاع الزر
        decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            shape: BoxShape.circle,
            border: Border.all(
                color: Colors.greenAccent.withOpacity(0.5), width: 2),
            boxShadow: [
              BoxShadow(
                  color: Colors.greenAccent.withOpacity(0.15),
                  blurRadius: 15,
                  spreadRadius: 2)
            ]),
        child: IconButton(
          icon: Icon(icon,
              size: 55, color: Colors.greenAccent), // <--- كبرنا الأيقونة كمان
          onPressed: () => _changeDirection(direction),
        ),
      ),
    );
  }
}
