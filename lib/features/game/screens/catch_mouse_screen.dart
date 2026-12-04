import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class CatchMouseScreen extends StatefulWidget {
  const CatchMouseScreen({super.key});

  @override
  State<CatchMouseScreen> createState() => _CatchMouseScreenState();
}

class _CatchMouseScreenState extends State<CatchMouseScreen> {
  Timer? _gameTimer;
  Timer? _countdownTimer;

  int _score = 0;
  int _timeLeft = 30;
  bool _isPlaying = false;
  int? _mouseIndex;

  void _startGame() {
    setState(() {
      _score = 0;
      _timeLeft = 30;
      _isPlaying = true;
      _mouseIndex = null;
    });

    _gameTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (!_isPlaying) return;
      setState(() {
        _mouseIndex = Random().nextInt(9);
      });
    });

    // مؤقت للعد التنازلي (كل ثانية)
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPlaying) return;
      setState(() {
        _timeLeft--;
      });

      if (_timeLeft <= 0) {
        _endGame();
      }
    });
  }

  void _endGame() {
    _gameTimer?.cancel();
    _countdownTimer?.cancel();
    setState(() {
      _isPlaying = false;
      _mouseIndex = null;
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('انتهى الوقت! ⏰',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
        content: Text('لقد اصطدت $_score فأر!\nهل تريد المحاولة مرة أخرى؟',
            textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _startGame();
            },
            child: const Text('العب مرة أخرى'),
          ),
        ],
      ),
    );
  }

  void _onTapSquare(int index) {
    if (!_isPlaying || _mouseIndex != index) return;

    // لو ضغط على الفأر
    setState(() {
      _score++;
      _mouseIndex = null;
    });
  }

  @override
  void dispose() {
    _gameTimer?.cancel();
    _countdownTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('اصطد الفأر',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Column(
            children: [
              // شريط الإحصائيات
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatBox('النقاط', '$_score', Colors.orange),
                    _buildStatBox('الوقت', '$_timeLeft ث', Colors.red),
                  ],
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: GridView.builder(
                    itemCount: 9,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 16,
                      mainAxisSpacing: 16,
                    ),
                    itemBuilder: (context, index) {
                      final isMouseHere = (_mouseIndex == index && _isPlaying);

                      return GestureDetector(
                        onTap: () => _onTapSquare(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isMouseHere
                                ? Colors.yellow.shade100
                                : Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            border: isMouseHere
                                ? Border.all(color: Colors.orange, width: 3)
                                : Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(
                                color: isMouseHere
                                    ? Colors.orange.withOpacity(0.3)
                                    : Colors.black.withOpacity(0.03),
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                              )
                            ],
                          ),
                          child: Center(
                            child: isMouseHere
                                ? const Text('🐭',
                                    style: TextStyle(fontSize: 60))
                                : Icon(Icons.grass,
                                    color: Colors.green.shade100,
                                    size: 40), // خلفية عشب خفيفة
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // زر البدء (يظهر فقط إذا اللعبة متوقفة)
              if (!_isPlaying)
                Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: _startGame,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('ابدأ اللعب',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                )
              else
                const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox(String title, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          Text(value,
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
