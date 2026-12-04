import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class JumpingDogScreen extends StatefulWidget {
  const JumpingDogScreen({super.key});

  @override
  State<JumpingDogScreen> createState() => _JumpingDogScreenState();
}

class _JumpingDogScreenState extends State<JumpingDogScreen> {
  // إعدادات الفيزياء (الارتفاع من الأرض)
  double _dogY = 0; // 0 يعني واقف على الأرض
  double _velocity = 0;
  final double _gravity = -0.8; // السالب يعني جذب لتحت
  final double _jumpForce = 14.0; // قوة النطة لفوق

  // إعدادات العوائق
  List<double> _obstacles = []; // بنخزن بس الـ X بتاعهم
  final double _obstacleWidth = 40;
  final double _obstacleHeight = 50;
  final double _speed = 6.0;
  final double _groundHeight = 60; // ارتفاع الأرضية

  Timer? _gameLoop;
  int _score = 0;
  bool _isPlaying = false;
  bool _isGameOver = false;

  @override
  void initState() {
    super.initState();
  }

  void _startGame() {
    _gameLoop?.cancel();
    setState(() {
      _dogY = 0;
      _velocity = 0;
      _score = 0;
      _obstacles = [];
      _isPlaying = true;
      _isGameOver = false;
    });

    _gameLoop = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!_isPlaying || _isGameOver) return;

      setState(() {
        // 1. تطبيق الجاذبية
        _velocity += _gravity;
        _dogY += _velocity;

        // الكلب ما ينزل تحت الأرض
        if (_dogY < 0) {
          _dogY = 0;
          _velocity = 0;
        }

        // 2. تحريك العوائق
        for (int i = 0; i < _obstacles.length; i++) {
          _obstacles[i] -= _speed;
        }

        // 3. إضافة عوائق جديدة
        if (_obstacles.isEmpty || _obstacles.last < 400) {
          // نسبة عشوائية عشان ما يكون في عائق ورا التاني فوراً
          if (Random().nextDouble() < 0.03) {
            _obstacles.add(600); // تظهر من برا الشاشة
          }
        }

        // 4. حذف العوائق اللي خرجت
        _obstacles.removeWhere((x) => x < -_obstacleWidth);

        // 5. احتساب النقاط
        for (double obsX in _obstacles) {
          // لو العائق تعدى الكلب (الكب في مكان X = 50)
          if (obsX < 45 && obsX > 45 - _speed) {
            _score++;
          }
        }

        // 6. اكتشاف الاصطدام
        _checkCollision();
      });
    });
  }

  void _checkCollision() {
    for (double obsX in _obstacles) {
      // الكلب عرضه تقريباً 40 ومكانه X من 50 لـ 90
      // العائق عرضه 40
      // لو في تقاطع في المحور الأفقي
      if (obsX < 90 && obsX + _obstacleWidth > 50) {
        // لو الكلب مش عالي كفاية ينط فوق العائق
        if (_dogY < _obstacleHeight) {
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
      _startGame();
    } else if (_isPlaying) {
      // الكلب ينط بس إذا كان واقف على الأرض
      if (_dogY <= 0) {
        setState(() {
          _velocity = _jumpForce;
        });
      }
    } else {
      _startGame();
    }
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // نستخدم LayoutBuilder عشان نعرف ارتفاع الشاشة بالضبط
    return Scaffold(
      backgroundColor: const Color(0xFFFDEBD0),
      body: GestureDetector(
        onTap: _onTap,
        behavior: HitTestBehavior.opaque,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Stack(
              children: [
                // الشمس
                Positioned(
                  top: 50,
                  right: 50,
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.yellow.shade400,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                            color: Colors.yellow.withOpacity(0.5),
                            blurRadius: 20)
                      ],
                    ),
                  ),
                ),

                // السحاب
                Positioned(
                  top: 100,
                  left: 100,
                  child: Icon(Icons.cloud,
                      size: 60, color: Colors.white.withOpacity(0.7)),
                ),
                Positioned(
                  top: 150,
                  right: 200,
                  child: Icon(Icons.cloud,
                      size: 40, color: Colors.white.withOpacity(0.7)),
                ),

                // الأرض
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: _groundHeight,
                    color: const Color(0xFFE6B0AA),
                  ),
                ),
                Positioned(
                  bottom: _groundHeight,
                  left: 0,
                  right: 0,
                  child: Container(height: 4, color: Colors.brown.shade300),
                ),

                // العوائق (الصبار)
                ..._obstacles.map((obsX) => Positioned(
                      left: obsX,
                      bottom: _groundHeight, // واقفين على الأرض
                      child: const Text('🌵', style: TextStyle(fontSize: 50)),
                    )),

                // الكلب
                Positioned(
                  bottom: _groundHeight + _dogY, // الارتفاع من الأرض
                  left: 50,
                  child: const Text('🐕', style: TextStyle(fontSize: 50)),
                ),

                // النقاط
                Positioned(
                  top: 50,
                  left: 50,
                  child: Text(
                    'النقاط: $_score',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textDark,
                    ),
                  ),
                ),

                // شاشة البداية
                if (!_isPlaying && !_isGameOver)
                  Container(
                    color: Colors.black.withOpacity(0.3),
                    child: const Center(
                      child: Text(
                        'اضغط للبدء! 🐕',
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
                                style: TextStyle(
                                    fontSize: 20, color: Colors.white)),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
