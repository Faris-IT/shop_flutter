import 'dart:async';
import 'package:flutter/material.dart';
import '../services/local_storage_service.dart';

// ==================== MODEL PERTANYAAN ====================
class QuizQuestion {
  final String question;
  final List<String> options;
  final int correctAnswerIndex;
  final String explanation;

  QuizQuestion({
    required this.question,
    required this.options,
    required this.correctAnswerIndex,
    required this.explanation,
  });
}

// ==================== DATA PERTANYAAN ====================
class QuizData {
  static List<QuizQuestion> getQuestions() {
    return [
      QuizQuestion(
        question: 'Apa itu Flutter?',
        options: [
          'Framework untuk membuat aplikasi web',
          'SDK untuk membuat aplikasi mobile dari satu codebase',
          'Bahasa pemrograman baru',
          'Database untuk aplikasi mobile',
        ],
        correctAnswerIndex: 1,
        explanation: 'Flutter adalah SDK open-source dari Google untuk membuat aplikasi mobile, web, dan desktop dari satu codebase.',
      ),
      QuizQuestion(
        question: 'Bahasa pemrograman apa yang digunakan Flutter?',
        options: [
          'JavaScript',
          'Kotlin',
          'Dart',
          'TypeScript',
        ],
        correctAnswerIndex: 2,
        explanation: 'Flutter menggunakan bahasa pemrograman Dart yang juga dikembangkan oleh Google.',
      ),
      QuizQuestion(
        question: 'Apa itu Widget di Flutter?',
        options: [
          'Hanya tombol dan teks',
          'Semua elemen UI adalah widget',
          'Hanya container',
          'Library eksternal',
        ],
        correctAnswerIndex: 1,
        explanation: 'Di Flutter, semuanya adalah Widget - dari tombol, teks, layout, hingga animasi.',
      ),
      QuizQuestion(
        question: 'Apa perbedaan StatelessWidget dan StatefulWidget?',
        options: [
          'StatelessWidget bisa berubah, StatefulWidget tidak',
          'StatelessWidget tidak bisa berubah, StatefulWidget bisa berubah',
          'Tidak ada perbedaan',
          'StatelessWidget lebih cepat',
        ],
        correctAnswerIndex: 1,
        explanation: 'StatelessWidget bersifat statis/tidak berubah, sedangkan StatefulWidget dapat berubah sesuai state-nya.',
      ),
      QuizQuestion(
        question: 'Apa fungsi dari setState()?',
        options: [
          'Menyimpan data ke database',
          'Mengubah state dan me-rebuild UI',
          'Mengirim data ke server',
          'Membuat widget baru',
        ],
        correctAnswerIndex: 1,
        explanation: 'setState() memberi tahu framework bahwa state berubah dan perlu me-rebuild UI.',
      ),
      QuizQuestion(
        question: 'Apa itu Hot Reload di Flutter?',
        options: [
          'Menginstal ulang aplikasi',
          'Mengupdate kode tanpa kehilangan state',
          'Me-restart emulator',
          'Mengcompile ulang semua kode',
        ],
        correctAnswerIndex: 1,
        explanation: 'Hot Reload memungkinkan update kode cepat tanpa kehilangan state aplikasi.',
      ),
      QuizQuestion(
        question: 'Package manager apa yang digunakan Flutter?',
        options: [
          'npm',
          'pip',
          'pub',
          'gem',
        ],
        correctAnswerIndex: 2,
        explanation: 'Flutter menggunakan pub sebagai package manager untuk mengelola dependencies.',
      ),
      QuizQuestion(
        question: 'Apa itu MaterialApp?',
        options: [
          'Widget untuk database',
          'Widget root yang menyediakan Material Design',
          'Package untuk API',
          'Library animasi',
        ],
        correctAnswerIndex: 1,
        explanation: 'MaterialApp adalah widget root yang mengimplementasikan Material Design dan menyediakan fitur seperti routing, theme, dll.',
      ),
      QuizQuestion(
        question: 'Apa fungsi dari Column widget?',
        options: [
          'Menampilkan widget secara horizontal',
          'Menampilkan widget secara vertikal',
          'Menampilkan widget dalam grid',
          'Menampilkan widget dalam stack',
        ],
        correctAnswerIndex: 1,
        explanation: 'Column widget menampilkan children-nya secara vertikal dari atas ke bawah.',
      ),
      QuizQuestion(
        question: 'Apa itu Future di Dart?',
        options: [
          'Tipe data untuk tanggal',
          'Object untuk menangani operasi asynchronous',
          'Looping statement',
          'Conditional statement',
        ],
        correctAnswerIndex: 1,
        explanation: 'Future digunakan untuk menangani operasi asynchronous seperti network request atau membaca file.',
      ),
    ];
  }
}

// ==================== QUIZ GAME SCREEN ====================
class QuizGamePage extends StatefulWidget {
  const QuizGamePage({super.key});

  @override
  State<QuizGamePage> createState() => _QuizGamePageState();
}

class _QuizGamePageState extends State<QuizGamePage> {
  List<QuizQuestion> questions = [];
  int currentQuestionIndex = 0;
  int score = 0;
  int selectedAnswerIndex = -1;
  bool isAnswered = false;
  bool isQuizCompleted = false;
  Timer? timer;
  int timeRemaining = 30;
  
  @override
  void initState() {
    super.initState();
    questions = QuizData.getQuestions();
    _startTimer();
  }
  
  void _startTimer() {
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() {
          if (timeRemaining > 0 && !isAnswered && !isQuizCompleted) {
            timeRemaining--;
            if (timeRemaining == 0) {
              _handleTimeOut();
            }
          }
        });
      }
    });
  }
  
  void _handleTimeOut() {
    if (!isAnswered && !isQuizCompleted && mounted) {
      setState(() {
        isAnswered = true;
      });
      _showResultDialog(false, 'Time\'s up!', 0);
    }
  }
  
  void _checkAnswer(int selectedIndex) {
    if (isAnswered) return;
    
    setState(() {
      isAnswered = true;
      selectedAnswerIndex = selectedIndex;
      
      bool isCorrect = selectedIndex == questions[currentQuestionIndex].correctAnswerIndex;
      if (isCorrect) {
        int pointsEarned = timeRemaining;
        score += pointsEarned;
        _showResultDialog(true, 'Correct! +$pointsEarned points', pointsEarned);
      } else {
        _showResultDialog(false, 'Wrong answer!', 0);
      }
    });
  }
  
  void _showResultDialog(bool isCorrect, String message, int pointsEarned) {
    timer?.cancel();
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey.shade900,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: Icon(
          isCorrect ? Icons.check_circle : Icons.cancel,
          color: isCorrect ? Colors.green : Colors.red,
          size: 60,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              questions[currentQuestionIndex].explanation,
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _nextQuestion();
            },
            child: const Text(
              'Next',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
  
  void _nextQuestion() {
    if (currentQuestionIndex + 1 < questions.length) {
      setState(() {
        currentQuestionIndex++;
        selectedAnswerIndex = -1;
        isAnswered = false;
        timeRemaining = 30;
      });
      timer?.cancel();
      _startTimer();
    } else {
      _completeQuiz();
    }
  }
  
  Future<void> _completeQuiz() async {
    timer?.cancel();
    setState(() {
      isQuizCompleted = true;
    });
    
    // Hitung reward poin (1 point per 10 skor, minimal 10 poin)
    int reward = (score / 10).ceil();
    if (reward < 10) reward = 10;
    if (reward > 20) reward = 100;
    
    // Simpan poin ke LocalStorage
    try {
      final currentPoints = await LocalStorageService.getPoints();
      await LocalStorageService.setPoints(currentPoints + reward);
      
      if (!mounted) return;
      
      double percentage = (score / (questions.length * 30)) * 100;
      String grade = '';
      if (percentage >= 80) {
        grade = '🌟 Excellent!';
      } else if (percentage >= 60) {
        grade = '👍 Good!';
      } else if (percentage >= 40) {
        grade = '📚 Keep Learning!';
      } else {
        grade = '💪 Need More Practice!';
      }
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.grey.shade900,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Quiz Completed!',
            style: TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.emoji_events,
                size: 80,
                color: Colors.amber,
              ),
              const SizedBox(height: 20),
              Text(
                'Your Score: $score / ${questions.length * 30}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Percentage: ${percentage.toStringAsFixed(1)}%',
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                grade,
                style: const TextStyle(
                  color: Colors.amber,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.amber, width: 1),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '+$reward Poin',
                      style: const TextStyle(
                        color: Colors.amber,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Total poin kamu sekarang: ${currentPoints + reward}',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.blue,
                  ),
                  child: const Text(
                    'HOME',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _resetQuiz();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: const Text('PLAY AGAIN'),
                ),
              ],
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
    }
  }
  
  void _resetQuiz() {
    setState(() {
      currentQuestionIndex = 0;
      score = 0;
      selectedAnswerIndex = -1;
      isAnswered = false;
      isQuizCompleted = false;
      timeRemaining = 30;
    });
    timer?.cancel();
    _startTimer();
  }
  
  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    if (isQuizCompleted) {
      return const SizedBox.shrink();
    }
    
    QuizQuestion currentQuestion = questions[currentQuestionIndex];
    int maxPossibleScore = questions.length * 30;
    
    return Scaffold(
      backgroundColor: Colors.grey.shade900,
      appBar: AppBar(
        title: const Text(
          'Flutter Quiz',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        backgroundColor: Colors.blue.shade800,
        elevation: 0,
        centerTitle: true,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.blue.shade900,
              Colors.purple.shade900,
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with progress and score
              Container(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Question ${currentQuestionIndex + 1}/${questions.length}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Score: $score / $maxPossibleScore',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    // Timer
                    LinearProgressIndicator(
                      value: timeRemaining / 30,
                      backgroundColor: Colors.white.withOpacity(0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 8,
                    ),
                    const SizedBox(height: 5),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Icon(
                          Icons.timer,
                          color: timeRemaining < 10 ? Colors.red : Colors.white,
                          size: 20,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          '$timeRemaining s',
                          style: TextStyle(
                            color: timeRemaining < 10 ? Colors.red : Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Question Card
              Expanded(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.2),
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.help_outline,
                        size: 50,
                        color: Colors.white,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        currentQuestion.question,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              
              // Options
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: List.generate(
                    currentQuestion.options.length,
                    (index) => _buildOptionCard(
                      index,
                      currentQuestion.options[index],
                      currentQuestion.correctAnswerIndex,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
  
  Widget _buildOptionCard(int index, String option, int correctIndex) {
    bool isSelected = selectedAnswerIndex == index;
    bool isCorrect = correctIndex == index;
    
    Color getBackgroundColor() {
      if (!isAnswered) {
        return Colors.white.withOpacity(0.1);
      }
      if (isSelected) {
        return isCorrect ? Colors.green : Colors.red;
      }
      if (isCorrect && isAnswered) {
        return Colors.green.withOpacity(0.5);
      }
      return Colors.white.withOpacity(0.1);
    }
    
    return GestureDetector(
      onTap: () => _checkAnswer(index),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              getBackgroundColor(),
              getBackgroundColor().withOpacity(0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected && isAnswered
                ? (isCorrect ? Colors.green : Colors.red)
                : Colors.white.withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(
                  String.fromCharCode(65 + index),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Text(
                option,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
            if (isAnswered && isCorrect && isSelected)
              const Icon(Icons.check_circle, color: Colors.white),
            if (isAnswered && !isCorrect && isSelected)
              const Icon(Icons.cancel, color: Colors.white),
          ],
        ),
      ),
    );
  }
}