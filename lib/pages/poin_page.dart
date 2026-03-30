import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';
import 'spin_wheel_game.dart';
import 'snake_game.dart';
import 'quiz_game.dart';
import 'tictactoe_game.dart'; // ✅ TAMBAHAN

class PoinPage extends StatefulWidget {
  const PoinPage({super.key});

  @override
  State<PoinPage> createState() => _PoinPageState();
}

class _PoinPageState extends State<PoinPage> {
  int userPoints = 0;

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    int points = await LocalStorageService.getPoints();
    setState(() {
      userPoints = points;
    });
  }

  // fallback manual poin
  Future<void> _addPoints(int value) async {
    int current = await LocalStorageService.getPoints();
    await LocalStorageService.setPoints(current + value);
    _loadPoints();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Kamu mendapat $value Faris Poin!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text('Faris Poin'),
      ),
      body: RefreshIndicator(
        onRefresh: _loadPoints,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildPointCard(),
              _buildMenuGame(),
            ],
          ),
        ),
      ),
    );
  }

  // ================= SALDO =================
  Widget _buildPointCard() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Colors.orange, Colors.deepOrange],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Total Poin',
                style: TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 8),
              Text(
                '$userPoints',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          const Icon(Icons.stars, color: Colors.white, size: 42),
        ],
      ),
    );
  }

  // ================= MENU GAME =================
  Widget _buildMenuGame() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mini Games',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),

          // ================= SPIN =================
          _gameCard(
            title: 'Spin Wheel',
            subtitle: 'Putar & dapat poin random',
            icon: Icons.casino,
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SpinWheelGame()),
              ).then((_) => _loadPoints());
            },
          ),

          // ================= SNAKE =================
          _gameCard(
            title: 'Snake Game',
            subtitle: 'Kumpulkan score jadi poin',
            icon: Icons.sports_esports,
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SnakeGamePage()),
              ).then((_) => _loadPoints());
            },
          ),

          // ================= QUIZ =================
          _gameCard(
            title: 'Flutter Quiz',
            subtitle: 'Jawab soal & dapat poin',
            icon: Icons.quiz,
            color: Colors.orange,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const QuizGamePage()),
              ).then((_) => _loadPoints());
            },
          ),

          // ================= TIC TAC TOE =================
          _gameCard(
            title: 'Tic Tac Toe',
            subtitle: 'Menang dapat 50 poin!',
            icon: Icons.grid_3x3,
            color: Colors.purple,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TicTacToePage()),
              ).then((_) => _loadPoints());
            },
          ),

          // ================= DUMMY =================
          _gameCard(
            title: 'Tap Cepat',
            subtitle: 'Coming Soon...',
            icon: Icons.touch_app,
            color: Colors.grey,
            onTap: () => _addPoints(20),
          ),
        ],
      ),
    );
  }

  // ================= CARD =================
  Widget _gameCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
            )
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color, size: 26),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),

            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }
}