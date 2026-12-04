import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class MemoryGameScreen extends StatefulWidget {
  const MemoryGameScreen({super.key});

  @override
  State<MemoryGameScreen> createState() => _MemoryGameScreenState();
}

class _MemoryGameScreenState extends State<MemoryGameScreen> {
  // قائمة الحيوانات (إيموجيز)
  final List<String> _emojis = ['🐶', '🐱', '🐦', '🐟', '🐢', '🐰', '🦊', '🐼'];

  late List<String> _cards;
  late List<bool> _flipped;
  late List<bool> _matched;

  int? _firstFlippedIndex;
  bool _isBusy = false;
  int _moves = 0;

  @override
  void initState() {
    super.initState();
    _startGame();
  }

  void _startGame() {
    // نضاعف الإيموجيز عشان يكون كل واحد موجود مرتين (زوج)
    List<String> gameCards = [..._emojis, ..._emojis];

    // نخلط الكروت عشوائياً
    gameCards.shuffle();

    setState(() {
      _cards = gameCards;
      _flipped = List.generate(_cards.length, (index) => false);
      _matched = List.generate(_cards.length, (index) => false);
      _firstFlippedIndex = null;
      _isBusy = false;
      _moves = 0;
    });
  }

  void _onCardTap(int index) {
    // إذا كان في عملية شغالة، أو الكرت مقلوب/مطابق، ما نعمل شي
    if (_isBusy || _flipped[index] || _matched[index]) return;

    setState(() {
      _flipped[index] = true;
    });

    if (_firstFlippedIndex == null) {
      // أول كرت بينقلب
      _firstFlippedIndex = index;
    } else {
      // تاني كرت بينقلب
      _moves++;
      int secondFlippedIndex = index;

      if (_cards[_firstFlippedIndex!] == _cards[secondFlippedIndex]) {
        // لو الكرتين متطابقين
        setState(() {
          _matched[_firstFlippedIndex!] = true;
          _matched[secondFlippedIndex] = true;
          _firstFlippedIndex = null;
        });
        _checkWin();
      } else {
        // لو مش متطابقين، نستنى شوية ونرجع نقلبهم
        _isBusy = true;
        Timer(const Duration(milliseconds: 800), () {
          setState(() {
            _flipped[_firstFlippedIndex!] = false;
            _flipped[secondFlippedIndex] = false;
            _firstFlippedIndex = null;
            _isBusy = false;
          });
        });
      }
    }
  }

  void _checkWin() {
    if (_matched.every((element) => element == true)) {
      // اللاعب فاز!
      Timer(const Duration(milliseconds: 500), () {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (ctx) => AlertDialog(
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Text('🎉 أحسنت!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            content: Text(
                'لقد أكملت اللعبة في $_moves حركة.\nهل تريد اللعب مرة أخرى؟',
                textAlign: TextAlign.center),
            actionsAlignment: MainAxisAlignment.center,
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(ctx);
                  _startGame();
                },
                child: const Text('لعب مرة أخرى'),
              ),
            ],
          ),
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('لعبة الذاكرة',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primaryColor),
            onPressed: _startGame,
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: 600), // عشان يزبط على الكروم
          child: Column(
            children: [
              // شريط الإحصائيات
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10)
                        ],
                      ),
                      child: Text('الحركات: $_moves',
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryColor)),
                    ),
                    ElevatedButton.icon(
                      onPressed: _startGame,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('إعادة'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    )
                  ],
                ),
              ),

              // شبكة اللعبة
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: GridView.builder(
                    itemCount: _cards.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemBuilder: (context, index) {
                      bool isFlipped = _flipped[index] || _matched[index];

                      return GestureDetector(
                        onTap: () => _onCardTap(index),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          decoration: BoxDecoration(
                            color: isFlipped
                                ? Colors.white
                                : AppTheme.primaryColor,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: isFlipped
                                    ? Colors.black.withOpacity(0.1)
                                    : AppTheme.primaryColor.withOpacity(0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              )
                            ],
                            border: isFlipped && _matched[index]
                                ? Border.all(color: Colors.green, width: 3)
                                : null,
                          ),
                          child: Center(
                            child: isFlipped
                                ? Text(_cards[index],
                                    style: const TextStyle(fontSize: 40))
                                : const Icon(Icons.pets,
                                    color: Colors.white54, size: 40),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
