import 'dart:async';
import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

// ==================== MODEL ====================
enum Player {
  x,
  o,
}

extension PlayerExtension on Player {
  String get symbol => this == Player.x ? 'X' : 'O';

  Color get color => this == Player.x ? Colors.blue : Colors.orange;
}

class TicTacToeGame {
  List<List<Player?>> board;
  Player currentPlayer;
  Player? winner;
  bool isGameOver;
  int movesCount;

  TicTacToeGame()
      : board = List.generate(3, (_) => List.generate(3, (_) => null)),
        currentPlayer = Player.x,
        winner = null,
        isGameOver = false,
        movesCount = 0;

  bool makeMove(int row, int col) {
    if (isGameOver) return false;
    if (board[row][col] != null) return false;

    board[row][col] = currentPlayer;
    movesCount++;

    if (_checkWinner(row, col)) {
      winner = currentPlayer;
      isGameOver = true;
      return true;
    }

    if (movesCount == 9) {
      isGameOver = true;
      return true;
    }

    currentPlayer = currentPlayer == Player.x ? Player.o : Player.x;
    return true;
  }

  bool _checkWinner(int row, int col) {
    if (board[row][0] == currentPlayer &&
        board[row][1] == currentPlayer &&
        board[row][2] == currentPlayer) return true;

    if (board[0][col] == currentPlayer &&
        board[1][col] == currentPlayer &&
        board[2][col] == currentPlayer) return true;

    if (row == col &&
        board[0][0] == currentPlayer &&
        board[1][1] == currentPlayer &&
        board[2][2] == currentPlayer) return true;

    if (row + col == 2 &&
        board[0][2] == currentPlayer &&
        board[1][1] == currentPlayer &&
        board[2][0] == currentPlayer) return true;

    return false;
  }

  void reset() {
    board = List.generate(3, (_) => List.generate(3, (_) => null));
    currentPlayer = Player.x;
    winner = null;
    isGameOver = false;
    movesCount = 0;
  }
}

// ==================== PAGE ====================
class TicTacToePage extends StatefulWidget {
  const TicTacToePage({super.key});

  @override
  State<TicTacToePage> createState() => _TicTacToePageState();
}

class _TicTacToePageState extends State<TicTacToePage> {
  late TicTacToeGame game;
  bool _isAIEnabled = false;
  bool _isAIPlaying = false;

  static const int WIN_REWARD = 50;
  static const int DRAW_REWARD = 20;

  @override
  void initState() {
    super.initState();
    game = TicTacToeGame();
  }

  // ==================== END GAME ====================
  Future<void> _handleGameEnd() async {
    if (!game.isGameOver) return;

    int reward = 0;
    String message = '';

    if (game.winner != null) {
      if (!_isAIEnabled || game.winner == Player.x) {
        reward = WIN_REWARD;
        message = 'Kamu menang!';
      } else {
        message = 'AI menang!';
      }
    } else {
      reward = DRAW_REWARD;
      message = 'Seri!';
    }

    if (reward > 0) {
      int current = await LocalStorageService.getPoints();
      await LocalStorageService.setPoints(current + reward);
    }

    if (!mounted) return;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Game Over',
          style: TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: const TextStyle(color: Colors.white),
            ),
            const SizedBox(height: 10),
            if (reward > 0)
              Text(
                '+$reward Poin',
                style: const TextStyle(
                  color: Colors.amber,
                  fontWeight: FontWeight.bold,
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
            child: const Text('Main Lagi'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  void _resetGame() {
    setState(() {
      game.reset();
      _isAIPlaying = false;
    });
  }

  void _makeMove(int r, int c) {
    if (_isAIPlaying) return;

    setState(() {
      game.makeMove(r, c);
    });

    if (game.isGameOver) {
      _handleGameEnd();
    } else if (_isAIEnabled && game.currentPlayer == Player.o) {
      _aiMove();
    }
  }

  // ==================== AI ====================
  Future<void> _aiMove() async {
    _isAIPlaying = true;
    await Future.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;

    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (game.board[i][j] == null) {
          setState(() {
            game.makeMove(i, j);
          });
          _isAIPlaying = false;

          if (game.isGameOver) _handleGameEnd();
          return;
        }
      }
    }
  }

  void _toggleAI() {
    setState(() {
      _isAIEnabled = !_isAIEnabled;
      _resetGame();
    });
  }

  // ==================== UI ====================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        title: const Text('Tic Tac Toe'),
        backgroundColor: Colors.purple,
        actions: [
          IconButton(
            icon: Icon(_isAIEnabled ? Icons.memory : Icons.people),
            onPressed: _toggleAI,
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          Text(
            game.isGameOver
                ? (game.winner != null
                    ? '${game.winner!.symbol} Menang'
                    : 'Seri')
                : 'Giliran: ${game.currentPlayer.symbol}',
            style: const TextStyle(color: Colors.white, fontSize: 20),
          ),

          const SizedBox(height: 20),

          // BOARD
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: 9,
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
              ),
              itemBuilder: (_, i) {
                int r = i ~/ 3;
                int c = i % 3;
                Player? p = game.board[r][c];

                return GestureDetector(
                  onTap: () => _makeMove(r, c),
                  child: Container(
                    margin: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade800,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Center(
                      child: Text(
                        p?.symbol ?? '',
                        style: TextStyle(
                          fontSize: 50,
                          color: p?.color ?? Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          ElevatedButton(
            onPressed: _resetGame,
            child: const Text('Reset'),
          ),

          const SizedBox(height: 20),
        ],
      ),
    );
  }
}