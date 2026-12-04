import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class FallingItem {
  double x;
  double y;
  String emoji;
  bool isGood;
  double speed;

  FallingItem({
    required this.x,
    required this.y,
    required this.emoji,
    required this.isGood,
    required this.speed,
  });
}

class HungryPetScreen extends StatefulWidget {
  const HungryPetScreen({super.key});

  @override
  State<HungryPetScreen> createState() => _HungryPetScreenState();
}

class _HungryPetScreenState extends State<HungryPetScreen> {
  double _petX = 150; // مكان الحيوان أفقياً
  final double _petSize = 70;
  final double _groundHeight = 80;

  List<FallingItem> _items = [];
  Timer? _gameLoop;
  Timer? _spawnTimer;

  int _score = 0;
  int _lives = 3;
  bool _isPlaying = false;
  bool _isGameOver = false;
  double _speedMultiplier = 1.0;

  // الأكل الحلو (بما فيه الخضار زي ما طلبت)
  final List<String> _goodEmojis = ['🍎', '🍖', '🥕', '🍌', '🍗', '🥦'];

  // العناصر المضرة
  final List<String> _badEmojis = ['💣', '👟', '🧦', '🪨'];

  @override
  void initState() {
    super.initState();
  }

  void _startGame() {
    _gameLoop?.cancel();
    _spawnTimer?.cancel();

    setState(() {
      _petX = 150;
      _items = [];
      _score = 0;
      _lives = 3;
      _speedMultiplier = 1.0;
      _isPlaying = true;
      _isGameOver = false;
    });

    // حلقة اللعبة الأساسية (تحريك العناصر واكتشاف الاصطدام)
    _gameLoop = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!_isPlaying || _isGameOver) return;

      setState(() {
        // 1. تحريك العناصر لتحت
        for (var item in _items) {
          item.y += item.speed * _speedMultiplier;
        }

        // 2. حذف العناصر اللي خرجت من الشاشة
        _items
            .removeWhere((item) => item.y > MediaQuery.of(context).size.height);

        // 3. اكتشاف الاصطدام مع الحيوان (بناءً على رأس الكلب)
        for (var item in _items.toList()) {
          // حساب مكان رأس الكلب (نقطة الاصطدام)
          double petHeadY = MediaQuery.of(context).size.height -
              _groundHeight -
              _petSize +
              20;

          // حساب نهاية العنصر (الجزء السفلي من الإيموجي)
          double itemBottomY = item.y + 40;

          // إذا نهاية العنصر لمست رأس الكلب أو عدتها
          bool hitVertically = itemBottomY >= petHeadY &&
              item.y < MediaQuery.of(context).size.height - _groundHeight;
          // إذا كان في نفس النطاق الأفقي للكلب
          bool hitHorizontally =
              item.x > _petX - 10 && item.x < _petX + _petSize - 20;

          if (hitVertically && hitHorizontally) {
            // إذا اصطدم، بنشيل العنصر فوراً عشان يختفي
            _items.remove(item);

            if (item.isGood) {
              _score += 10;
              if (_score % 50 == 0) _speedMultiplier += 0.2;
            } else {
              _lives--;
              if (_lives <= 0) {
                _gameOver();
              }
            }
          }
        }
      });
    });

    // حلقة توليد العناصر
    _spawnTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (!_isPlaying || _isGameOver) return;
      _spawnItem();
    });
  }

  void _spawnItem() {
    final random = Random();
    final isGood = random.nextDouble() > 0.3; // 70% أكل حلو، 30% مضر

    String emoji;
    if (isGood) {
      emoji = _goodEmojis[random.nextInt(_goodEmojis.length)];
    } else {
      emoji = _badEmojis[random.nextInt(_badEmojis.length)];
    }

    // مكان عشوائي أفقي
    double x = random.nextDouble() * (MediaQuery.of(context).size.width - 40);

    // سرعة عشوائية
    double speed = 4.0 + random.nextDouble() * 3.0;

    setState(() {
      _items.add(FallingItem(
        x: x,
        y: -50, // يبدأ من فوق الشاشة
        emoji: emoji,
        isGood: isGood,
        speed: speed,
      ));
    });
  }

  void _gameOver() {
    _isPlaying = false;
    _isGameOver = true;
    _gameLoop?.cancel();
    _spawnTimer?.cancel();
  }

  @override
  void dispose() {
    _gameLoop?.cancel();
    _spawnTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFE8F5E9), // لون أخضر فاتح
      appBar: AppBar(
        title: const Text('الحيوان الجائع',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: GestureDetector(
        // عشان نسحب الحيوان
        onHorizontalDragUpdate: (details) {
          if (!_isPlaying || _isGameOver) return;
          setState(() {
            _petX += details.delta.dx;
            // منع الحيوان يطلع برا الشاشة
            if (_petX < 0) _petX = 0;
            if (_petX > MediaQuery.of(context).size.width - _petSize) {
              _petX = MediaQuery.of(context).size.width - _petSize;
            }
          });
        },
        child: Stack(
          children: [
            // النقاط والقلوب
            Positioned(
              top: 20,
              left: 20,
              right: 20,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'النقاط: $_score',
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark),
                  ),
                  Row(
                    children: List.generate(3, (index) {
                      return Icon(
                        index < _lives ? Icons.favorite : Icons.favorite_border,
                        color: Colors.red,
                        size: 30,
                      );
                    }),
                  )
                ],
              ),
            ),

            // العناصر اللي بتنزل
            ..._items.map((item) => Positioned(
                  left: item.x,
                  top: item.y,
                  child: Text(item.emoji, style: const TextStyle(fontSize: 40)),
                )),

            // الأرض
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                height: _groundHeight,
                color: Colors.green.shade300,
              ),
            ),

            // الحيوان
            Positioned(
              bottom: _groundHeight - 10,
              left: _petX,
              child: const Text('🐶', style: TextStyle(fontSize: 70)),
            ),

            // شاشة البداية
            if (!_isPlaying && !_isGameOver)
              Container(
                color: Colors.black.withOpacity(0.4),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text('🐶 اجمع الأكل اللذيذ!',
                          style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white)),
                      const SizedBox(height: 8),
                      const Text('اسحب يميناً ويساراً لتحريك الكلب',
                          style:
                              TextStyle(fontSize: 18, color: Colors.white70)),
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
                        child: const Text('ابدأ اللعب',
                            style:
                                TextStyle(fontSize: 20, color: Colors.white)),
                      ),
                    ],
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
