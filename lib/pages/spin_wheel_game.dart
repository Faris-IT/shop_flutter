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
  late Animation<double> _animation;
  double _currentAngle = 0.0;
  double _targetAngle = 0.0;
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
      duration: const Duration(milliseconds: 2500),
    );
    
    _animation = Tween<double>(begin: 0, end: 0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );
    
    _animation.addListener(() {
      setState(() {
        _currentAngle = _animation.value;
      });
    });
    
    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        await _handleSpinComplete();
      }
    });
  }
  
  Future<void> _handleSpinComplete() async {
    // Hitung hadiah berdasarkan sudut akhir
    final segmentAngle = 2 * pi / _segments.length;
    
    // Pointer berada di Bawah (angle pi/2) menunjuk ke atas
    // Tapi karena roda yang berputar, kita hitung segmen yang berada di posisi pointer
    final pointerAngle = pi / 2; // Pointer pointing to the right? Wait, let's fix this
    
    // Normalisasi sudut roda
    final normalizedWheelAngle = _targetAngle % (2 * pi);
    
    // Hitung sudut relatif pointer terhadap segmen
    // Pointer berada di posisi 270 derajat (3/4 pi) atau -pi/2 tergantung orientasi
    // Mari kita gunakan pointer di bawah (sudut pi/2)
    final pointerPosition = pi / 2; // 90 derajat (posisi bawah)
    
    // Sudut yang menunjuk ke pointer dari pusat roda
    // Karena roda berputar, kita perlu menghitung segmen mana yang berada di posisi pointer
    final angleAtPointer = (pointerPosition - normalizedWheelAngle) % (2 * pi);
    
    // Cari segmen berdasarkan sudut
    int index = (angleAtPointer / segmentAngle).floor();
    index = index % _segments.length;
    
    _selectedIndex = index;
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
    final totalRotation = spins * 2 * pi + extraAngle;
    
    // Hitung target angle akhir
    _targetAngle = _currentAngle + totalRotation;
    
    // Set animasi dari current angle ke target angle
    _animation = Tween<double>(
      begin: _currentAngle,
      end: _targetAngle,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
      ),
    );
    
    // Reset animasi dan mulai
    _controller.reset();
    _controller.forward();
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
                  
                  // Pointer/Indicator di Bawah
                  Positioned(
                    bottom: -15,
                    child: Container(
                      width: 30,
                      height: 40,
                      child: const CustomPaint(
                        painter: PointerPainter(),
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
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: _segments.map((segment) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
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
                          fontSize: 14,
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
      
      // Pilih warna (highlight jika terpilih)
      final isSelected = i == selectedIndex;
      final paint = Paint()
        ..color = isSelected 
            ? segments[i].color.withOpacity(0.9)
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
        ..strokeWidth = 2.5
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
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
          shadows: [
            Shadow(
              color: Colors.black26,
              blurRadius: 2,
              offset: Offset(1, 1),
            ),
          ],
        ),
      );
      
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      
      textPainter.layout();
      
      final textAngle = startAngle + segmentAngle / 2;
      final textRadius = radius * 0.7;
      final textOffset = Offset(
        center.dx + textRadius * cos(textAngle),
        center.dy + textRadius * sin(textAngle),
      );
      
      canvas.save();
      canvas.translate(textOffset.dx, textOffset.dy);
      canvas.rotate(textAngle + pi / 2);
      textPainter.paint(
        canvas,
        Offset(-textPainter.width / 2, -textPainter.height / 2),
      );
      canvas.restore();
    }
    
    // Gambar lingkaran luar
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke;
    
    canvas.drawCircle(center, radius, borderPaint);
    
    // Gambar lingkaran dalam
    final innerPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawCircle(center, radius * 0.2, innerPaint);
  }
  
  @override
  bool shouldRepaint(WheelPainter oldDelegate) {
    return oldDelegate.selectedIndex != selectedIndex;
  }
}

// Custom Painter untuk Pointer (menghadap ke atas/menunjuk ke roda)
class PointerPainter extends CustomPainter {
  const PointerPainter();
  
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.amber.shade600
      ..style = PaintingStyle.fill;
    
    final path = Path();
    // Membuat segitiga yang menghadap ke atas (menunjuk ke roda)
    path.moveTo(size.width / 2, size.height); // titik bawah tengah
    path.lineTo(0, 0); // titik kiri atas
    path.lineTo(size.width, 0); // titik kanan atas
    path.close();
    
    canvas.drawPath(path, paint);
    
    // Gambar border
    final borderPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawPath(path, borderPaint);
    
    // Tambahkan lingkaran kecil di ujung pointer
    final circlePaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    
    canvas.drawCircle(
      Offset(size.width / 2, size.height * 0.3),
      3,
      circlePaint,
    );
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