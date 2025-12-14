import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../database/db_helper.dart';
import '../../services/auth_service.dart';
import 'tutorial_model.dart';

class QuizPage extends StatefulWidget {
  final Tutorial tutorial;

  const QuizPage({super.key, required this.tutorial});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  int _currentQuestionIndex = 0;
  int _score = 0;
  bool _isCompleted = false;
  final AuthService _authService = AuthService();
  final DBHelper _dbHelper = DBHelper();

  void _answerQuestion(int selectedIndex) {
    if (_isCompleted) return;

    final currentQuestion = widget.tutorial.quiz[_currentQuestionIndex];
    if (selectedIndex == currentQuestion['correct']) {
      setState(() {
        _score++;
      });
    }

    if (_currentQuestionIndex < widget.tutorial.quiz.length - 1) {
      setState(() {
        _currentQuestionIndex++;
      });
    } else {
      _finishQuiz();
    }
  }

  Future<void> _finishQuiz() async {
    setState(() {
      _isCompleted = true;
    });

    // If passed (more than 50%), mark as complete
    if (_score >= (widget.tutorial.quiz.length / 2)) {
      final userId = _authService.currentUserId;
      if (userId != null) {
        final db = await _dbHelper.db;

        // Check if already completed
        final existing = await db.query(
          'user_progress',
          where: 'userId = ? AND tutorialId = ?',
          whereArgs: [userId, widget.tutorial.id],
        );

        if (existing.isEmpty) {
          // Add completion
          await db.insert('user_progress', {
            'userId': userId,
            'tutorialId': widget.tutorial.id,
            'completed': 1,
          });

          // Add XP
          final userProfile = await db.query(
            'user_profile',
            where: 'userId = ?',
            whereArgs: [userId],
          );

          if (userProfile.isNotEmpty) {
            int currentXp = userProfile.first['xp'] as int;
            int currentLevel = userProfile.first['level'] as int;

            int newXp = currentXp + 50; // 50 XP per tutorial
            // Simple level up logic: level up every 1000 XP
            int newLevel = (newXp / 1000).floor() + 1;

            await db.update(
              'user_profile',
              {'xp': newXp, 'level': newLevel},
              where: 'userId = ?',
              whereArgs: [userId],
            );
          }
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCompleted) {
      return Scaffold(
        appBar: AppBar(
          title: Text("Quiz Results"),
          backgroundColor: Colors.green.shade800,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  _score >= (widget.tutorial.quiz.length / 2)
                      ? Icons.emoji_events
                      : Icons.sentiment_dissatisfied,
                  size: 80,
                  color: _score >= (widget.tutorial.quiz.length / 2)
                      ? Colors.amber
                      : Colors.grey,
                ),
                SizedBox(height: 20),
                Text(
                  _score >= (widget.tutorial.quiz.length / 2)
                      ? "Congratulations!"
                      : "Keep Practicing!",
                  style: GoogleFonts.poppins(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.green.shade900,
                  ),
                ),
                SizedBox(height: 10),
                Text(
                  "You scored $_score / ${widget.tutorial.quiz.length}",
                  style: GoogleFonts.poppins(fontSize: 18),
                ),
                SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade800,
                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: Text("Back to Tutorial"),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = widget.tutorial.quiz[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: Text("Quiz: ${widget.tutorial.title}"),
        backgroundColor: Colors.green.shade800,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              "Question ${_currentQuestionIndex + 1} / ${widget.tutorial.quiz.length}",
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.grey.shade600,
              ),
            ),
            SizedBox(height: 20),
            Text(
              question['question'],
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade900,
              ),
            ),
            SizedBox(height: 30),
            ...List.generate(question['options'].length, (index) {
              return Container(
                margin: EdgeInsets.only(bottom: 12),
                child: ElevatedButton(
                  onPressed: () => _answerQuestion(index),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.green.shade900,
                    elevation: 2,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: BorderSide(color: Colors.green.shade200),
                    ),
                  ),
                  child: Text(
                    question['options'][index],
                    style: GoogleFonts.poppins(fontSize: 16),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
