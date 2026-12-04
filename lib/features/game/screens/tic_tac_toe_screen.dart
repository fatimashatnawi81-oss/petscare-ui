import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class TicTacToeScreen extends StatefulWidget {
  const TicTacToeScreen({super.key});

  @override
  State<TicTacToeScreen> createState() => _TicTacToeScreenState();
}

class _TicTacToeScreenState extends State<TicTacToeScreen> {
  List<String> _board = List.filled(9, '');
  bool _isPlayerTurn = true;
  String _winner = ''; // 'X' أو 'O' أو 'draw'

  int _playerScore = 0;
  int _computerScore = 0;

  void _handleTap(int index) {
    if (!_isPlayerTurn || _board[index] != '' || _winner != '') return;

    setState(() {
      _board[index] = '🐶'; // اللاعب
      _isPlayerTurn = false;
    });

    _checkWinner();

    if (_winner == '' && !_board.contains('')) {
      setState(() => _winner = 'draw');
      return;
    }

    if (_winner == '') {
      // دور الكمبيوتر
      Timer(const Duration(milliseconds: 600), _computerMove);
    }
  }

  void _computerMove() {
    if (_winner != '' || _isPlayerTurn) return;

    // 1. هل الكمبيوتر يقدر يفوز؟
    int? winIndex = _findBestMove('🐱');
    if (winIndex != null) {
      _makeComputerMove(winIndex);
      return;
    }

    // 2. هل اللاعب على وشك الفوز؟ نمنعه
    int? blockIndex = _findBestMove('🐶');
    if (blockIndex != null) {
      _makeComputerMove(blockIndex);
      return;
    }

    // 3. خذ المنتصف إذا كان فاضي
    if (_board[4] == '') {
      _makeComputerMove(4);
      return;
    }

    // 4. خذ أي مكان فاضي عشوائي
    List<int> emptySpots = [];
    for (int i = 0; i < 9; i++) {
      if (_board[i] == '') emptySpots.add(i);
    }

    if (emptySpots.isNotEmpty) {
      _makeComputerMove(emptySpots[Random().nextInt(emptySpots.length)]);
    }
  }

  void _makeComputerMove(int index) {
    setState(() {
      _board[index] = '🐱';
      _isPlayerTurn = true;
    });
    _checkWinner();
  }

  // دالة للبحث عن حركة الفوز أو الصد
  int? _findBestMove(String symbol) {
    // كل الاحتمالات للفوز
    const List<List<int>> winningCombos = [
      [0, 1, 2], [3, 4, 5], [6, 7, 8], // الصفوف
      [0, 3, 6], [1, 4, 7], [2, 5, 8], // الأعمدة
      [0, 4, 8], [2, 4, 6] // الأقطار
    ];

    for (var combo in winningCombos) {
      // إذا كان في مكانين فيهم نفس الرمز والمكان الثالث فاضي
      if (_board[combo[0]] == symbol &&
          _board[combo[1]] == symbol &&
          _board[combo[2]] == '') return combo[2];
      if (_board[combo[0]] == symbol &&
          _board[combo[2]] == symbol &&
          _board[combo[1]] == '') return combo[1];
      if (_board[combo[1]] == symbol &&
          _board[combo[2]] == symbol &&
          _board[combo[0]] == '') return combo[0];
    }
    return null;
  }

  void _checkWinner() {
    const List<List<int>> winningCombos = [
      [0, 1, 2],
      [3, 4, 5],
      [6, 7, 8],
      [0, 3, 6],
      [1, 4, 7],
      [2, 5, 8],
      [0, 4, 8],
      [2, 4, 6]
    ];

    for (var combo in winningCombos) {
      if (_board[combo[0]] != '' &&
          _board[combo[0]] == _board[combo[1]] &&
          _board[combo[1]] == _board[combo[2]]) {
        setState(() {
          _winner = _board[combo[0]];
          if (_winner == '🐶') {
            _playerScore++;
          } else if (_winner == '🐱') {
            _computerScore++;
          }
        });
        return;
      }
    }
  }

  void _resetGame() {
    setState(() {
      _board = List.filled(9, '');
      _isPlayerTurn = true;
      _winner = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('الكلب ضد القطة',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Column(
            children: [
              // النتائج
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildScoreCard('أنت 🐶', _playerScore, Colors.orange),
                    const Text('VS',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey)),
                    _buildScoreCard(
                        'الكمبيوتر 🐱', _computerScore, Colors.blue),
                  ],
                ),
              ),

              // حالة اللعبة
              Text(
                _winner == ''
                    ? (_isPlayerTurn ? 'دورك يا بطل!' : 'دور القطة...')
                    : _winner == 'draw'
                        ? 'تعادل!'
                        : _winner == '🐶'
                            ? 'أنت فزت! 🎉'
                            : 'القطة فازت! 🐱',
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: _winner == '🐶'
                        ? Colors.green
                        : _winner == '🐱'
                            ? Colors.red
                            : AppTheme.textDark),
              ),
              const SizedBox(height: 24),

              // لوحة اللعب
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: AspectRatio(
                    aspectRatio: 1, // عشان يطلع مربع على الويب والموبايل
                    child: GridView.builder(
                      itemCount: 9,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () => _handleTap(index),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                )
                              ],
                              border: _board[index] != ''
                                  ? Border.all(
                                      color: AppTheme.primaryColor
                                          .withOpacity(0.2),
                                      width: 2)
                                  : null,
                            ),
                            child: Center(
                              child: Text(
                                _board[index],
                                style: const TextStyle(fontSize: 50),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),

              // زر إعادة اللعب
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton.icon(
                    onPressed: _resetGame,
                    icon: const Icon(Icons.refresh),
                    label: const Text('لعبة جديدة',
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(String title, int score, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: color.withOpacity(0.1), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Text(title, style: TextStyle(fontSize: 14, color: Colors.grey[600])),
          Text('$score',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        ],
      ),
    );
  }
}
