import 'dart:math';
import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

class SpinWheelGame extends StatefulWidget {
  const SpinWheelGame({super.key});

  @override
  State<SpinWheelGame> createState() => _SpinWheelGameState();
}

class _SpinWheelGameState extends State<SpinWheelGame>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late double _currentAngle;
  final Random _random = Random();
  bool _isSpinning = false;
  int _selectedIndex = -1;
  
  // Data hadiah dengan warna berbeda
  final List<WheelSegment> _segments = [
    WheelSegment(reward: 50, color: Colors.red, label: '50'),
    WheelSegment(reward: 100, color: Colors.blue, label: '100'),
    WheelSegment(reward: 150, color: Colors.green, label: '150'),
    WheelSegment(reward: 200, color: Colors.orange, label: '200'),
    WheelSegment(reward: 300, color: Colors.purple, label: '300'),
    WheelSegment(reward: 500, color: Colors.teal, label: '500'),
  ];

  @override
  void initState() {
    super.initState();
    _currentAngle = 0.0;
    
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    
    _controller.addListener(() {
      setState(() {});
    });
    
    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        _controller.reset();
        await _handleSpinComplete();
      }
    });
  }
  
  Future<void> _handleSpinComplete() async {
    // Hitung hadiah berdasarkan sudut akhir
    final segmentAngle = 2 * pi / _segments.length;
    final normalizedAngle = _currentAngle % (2 * pi);
    final index = ((normalizedAngle + segmentAngle / 2) % (2 * pi) / segmentAngle).floor();
    _selectedIndex = index % _segments.length;
    final reward = _segments[_selectedIndex].reward;
    
    // Tambahkan poin ke user
    try {
      final currentPoints = await LocalStorageService.getPoints();
      await LocalStorageService.setPoints(currentPoints + reward);
      
      if (!mounted) return;
      
      // Tampilkan dialog hadiah
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.grey.shade900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Icon(
                Icons.emoji_events,
                color: Colors.amber.shade600,
                size: 32,
              ),
              const SizedBox(width: 10),
              const Text(
                'Selamat!',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.amber.shade400, Colors.orange.shade600],
                  ),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '+$reward',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Kamu mendapat $reward Faris Poin!',
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Total poin kamu sekarang: ${currentPoints + reward}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() {
                  _isSpinning = false;
                  _selectedIndex = -1;
                });
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.amber,
              ),
              child: const Text(
                'OK',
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
        _isSpinning = false;
        _selectedIndex = -1;
      });
    }
  }

  void _spinWheel() {
    if (_isSpinning) return;
    
    setState(() {
      _isSpinning = true;
      _selectedIndex = -1;
    });
    
    // Tentukan putaran acak (5-15 putaran)
    final spins = _random.nextInt(11) + 5; // 5-15 putaran
    final extraAngle = _random.nextDouble() * 2 * pi;
    final endAngle = spins * 2 * pi + extraAngle;
    
    // Animasi berhenti perlahan
    _controller.duration = const Duration(seconds: 3);
    final tween = Tween<double>(
      begin: _currentAngle,
      end: _currentAngle + endAngle,
    );
    
    _controller.animateTo(
      1.0,
      duration: const Duration(milliseconds: 2500),
      curve: Curves.easeOutCubic,
    );
    
    _currentAngle += endAngle;
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        title: const Text(
          'Spin Wheel',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        backgroundColor: Colors.amber.shade800,
        elevation: 0,
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          
          // Wheel Container
          Expanded(
            child: Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Wheel Shadow
                  Container(
                    width: 320,
                    height: 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.5),
                          blurRadius: 20,
                          spreadRadius: 5,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                  ),
                  
                  // Main Wheel
                  Transform.rotate(
                    angle: _currentAngle,
                    child: CustomPaint(
                      size: const Size(300, 300),
                      painter: WheelPainter(_segments, _selectedIndex),
                    ),
                  ),
                  
                  // Center decoration
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          Colors.amber.shade400,
                          Colors.amber.shade800,
                        ],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 10,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.star,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                  
                  // Pointer/Indicator
                  Positioned(
                    top: -10,
                    child: Container(
                      width: 0,
                      height: 0,
                      child: CustomPaint(
                        painter: PointerPainter(),
                        size: const Size(30, 40),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: 20),
          
          // Info Panel
          Container(
            margin: const EdgeInsets.all(20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey.shade800,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: Colors.amber.shade600.withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: _segments.map((segment) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: segment.color.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: segment.color,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        '${segment.reward}',
                        style: TextStyle(
                          color: segment.color,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                
                // Spin Button
                ElevatedButton(
                  onPressed: _isSpinning ? null : _spinWheel,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.amber.shade600,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 50,
                      vertical: 15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                    elevation: 5,
                    disabledBackgroundColor: Colors.grey.shade600,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        _isSpinning ? Icons.hourglass_empty : Icons.casino,
                        size: 24,
                      ),
                      const SizedBox(width: 10),
                      Text(
                        _isSpinning ? 'SPINNING...' : 'SPIN WHEEL',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

// Custom Painter untuk Wheel
class WheelPainter extends CustomPainter {
  final List<WheelSegment> segments;
  final int selectedIndex;
  
  WheelPainter(this.segments, this.selectedIndex);
  
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final segmentAngle = 2 * pi / segments.length;
    
    for (int i = 0; i < segments.length; i++) {
      final startAngle = i * segmentAngle;
      final endAngle = startAngle + segmentAngle;
      
      // Pilih warna (highlight jika terpilih)
      final isSelected = i == selectedIndex;
      final paint = Paint()
        ..color = isSelected 
            ? segments[i].color.withOpacity(0.8)
            : segments[i].color
        ..style = PaintingStyle.fill;
      
      // Gambar segmen
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        startAngle,
        segmentAngle,
        true,
        paint,
      );
      
      // Gambar garis pemisah
      final linePaint = Paint()
        ..color = Colors.white
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;
      
      canvas.drawLine(
        center,
        Offset(
          center.dx + radius * cos(startAngle),
          center.dy + radius * sin(startAngle),
        ),
        linePaint,
      );
      
      // Gambar teks hadiah
      final textSpan = TextSpan(
        text: segments[i].label,
        style: TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.bold,
        ),
      );
      
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      
      textPainter.layout();
      
      final textAngle = startAngle + segmentAngle / 2;
      final textRadius = radius * 0.65;
      final textOffset = Offset(
        center.dx + textRadius * cos(textAngle),
        center.dy + textRadius * sin(textAngle),
      );
      
      textPainter.paint(
        canvas,
        textOffset - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
    
    // Gambar lingkaran luar
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    
    canvas.drawCircle(center, radius, borderPaint);
  }
  
  @override
  bool shouldRepaint(WheelPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex;
  }
}

// Custom Painter untuk Pointer
class PointerPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber.shade600
      ..style = PaintingStyle.fill;
    
    final path = Path();
    path.moveTo(size.width / 2, 0);
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.close();
    
    canvas.drawPath(path, paint);
    
    // Gambar border
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    
    canvas.drawPath(path, borderPaint);
  }
  
  @override
  bool shouldRepaint(PointerPainter oldDelegate) => false;
}

// Model untuk segmen wheel
class WheelSegment {
  final int reward;
  final Color color;
  final String label;
  
  WheelSegment({
    required this.reward,
    required this.color,
    required this.label,
  });
}