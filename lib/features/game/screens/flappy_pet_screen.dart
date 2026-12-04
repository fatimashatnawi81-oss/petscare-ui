import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class FlappyPetScreen extends StatefulWidget {
  const FlappyPetScreen({super.key});

  @override
  State<FlappyPetScreen> createState() => _FlappyPetScreenState();
}

class _FlappyPetScreenState extends State<FlappyPetScreen> {
  // إعدادات اللعبة
  double _birdY = 300;
  double _velocity = 0;
  final double _gravity = 1.2;
  final double _jumpStrength = -10.0;

  List<Map<String, double>> _pipes = [];
  Timer? _gameLoop;
  int _score = 0;
  bool _isPlaying = false;
  bool _isGameOver = false;

  final double _pipeWidth = 80;
  final double _gapHeight = 220; // كبرنا الفتحة شوي عشان تكون أسهل
  final double _pipeSpeed = 4.0;

  @override
  void initState() {
    super.initState();
    // ما بنبدأ اللعبة أول ما نفتح الشاشة، بنستنى المستخدم يدوس
  }

  void _startGame() {
    _gameLoop?.cancel();
    setState(() {
      _birdY = 300;
      _velocity = 0;
      _score = 0;
      _pipes = [];
      _isPlaying = true;
      _isGameOver = false;
    });

    _gameLoop = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!_isPlaying || _isGameOver) return;

      setState(() {
        // 1. تطبيق الجاذبية
        _velocity += _gravity;
        _birdY += _velocity;

        // 2. تحريك الأنابيب
        for (var pipe in _pipes) {
          pipe['x'] = pipe['x']! - _pipeSpeed;
        }

        // 3. إضافة أنابيب جديدة
        if (_pipes.isEmpty || _pipes.last['x']! < 300) {
          _pipes.add({
            'x': 500,
            'gapY': Random().nextDouble() * 200 + 150,
          });
        }

        // 4. حذف الأنابيب اللي خرجت من الشاشة
        _pipes.removeWhere((pipe) => pipe['x']! < -_pipeWidth);

        // 5. احتساب النقاط
        for (var pipe in _pipes) {
          if (pipe['x']! < 150 && pipe['x']! > 150 - _pipeSpeed) {
            _score++;
          }
        }

        // 6. اكتشاف الاصطدام
        _checkCollision();
      });
    });
  }

  void _checkCollision() {
    // اصطدام بالأرض أو السقف
    if (_birdY > 600 || _birdY < -50) {
      _gameOver();
      return;
    }

    // اصطدام بالأنابيب
    for (var pipe in _pipes) {
      if (pipe['x']! < 200 && pipe['x']! + _pipeWidth > 100) {
        if (_birdY < pipe['gapY']! ||
            _birdY + 40 > pipe['gapY']! + _gapHeight) {
          _gameOver();
          return;
        }
      }
    }
  }

  void _gameOver() {
    _isPlaying = false;
    _isGameOver = true;
    _gameLoop?.cancel();
    setState(() {});
  }

  void _onTap() {
    if (_isGameOver) {
      _startGame(); // لو اللعبة خلصت، الضغطة بتبدأ من جديد
    } else if (_isPlaying) {
      setState(() {
        _velocity = _jumpStrength; // لو اللعبة شغالة، الضغطة بتنط القطة
      });
    } else {
      _startGame(); // لو اللعبة لسا ما بلشت، الضغطة بتبدأ اللعب
    }
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.lightBlue.shade100,
      body: GestureDetector(
        onTap: _onTap,
        behavior: HitTestBehavior.opaque, // <-- هذا أهم سطر عشان تلتقط الضغطات
        child: Stack(
          children: [
            // الأرض
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(height: 50, color: Colors.green.shade400),
            ),

            // الأنابيب
            ..._pipes.map((pipe) => Positioned(
                  left: pipe['x']!,
                  top: 0,
                  child: Column(
                    children: [
                      Container(
                        width: _pipeWidth,
                        height: pipe['gapY']!,
                        decoration: BoxDecoration(
                          color: Colors.green.shade600,
                          border: Border.all(
                              color: Colors.green.shade800, width: 4),
                          borderRadius: const BorderRadius.vertical(
                              bottom: Radius.circular(10)),
                        ),
                      ),
                      Container(
                        height: _gapHeight,
                        width: _pipeWidth,
                        color: Colors.transparent,
                      ),
                      Container(
                        width: _pipeWidth,
                        height: 600 - pipe['gapY']! - _gapHeight,
                        decoration: BoxDecoration(
                          color: Colors.green.shade600,
                          border: Border.all(
                              color: Colors.green.shade800, width: 4),
                          borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(10)),
                        ),
                      ),
                    ],
                  ),
                )),

            // القطة
            Positioned(
              top: _birdY,
              left: 100,
              child: Transform.rotate(
                angle: _velocity * 0.05,
                child: const Text('🐱', style: TextStyle(fontSize: 50)),
              ),
            ),

            // النقاط
            Positioned(
              top: 50,
              left: 0,
              right: 0,
              child: Center(
                child: Text(
                  '$_score',
                  style: const TextStyle(
                    fontSize: 60,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [Shadow(color: Colors.black45, blurRadius: 5)],
                  ),
                ),
              ),
            ),

            // شاشة البداية
            if (!_isPlaying && !_isGameOver)
              Container(
                color: Colors.black.withOpacity(0.3),
                child: const Center(
                  child: Text(
                    'اضغط للبدء! 🐱',
                    style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white),
                  ),
                ),
              ),

            // شاشة النهاية
            if (_isGameOver)
              Container(
                color: Colors.black.withOpacity(0.7),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('انتهت اللعبة! 💥',
                          style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 16),
                      Text('نقاطك: $_score',
                          style: const TextStyle(
                              fontSize: 24, color: Colors.white)),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _startGame,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 40, vertical: 16),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text('العب مرة أخرى',
                            style:
                                TextStyle(fontSize: 20, color: Colors.white)),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
