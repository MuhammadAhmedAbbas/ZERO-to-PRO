import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'tutorial_model.dart';
import '../progress/progress_service.dart';
import '../profile/profile_service.dart';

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
  
  // Use services instead of raw DB
  final ProgressService _progressService = ProgressService();
  final ProfileService _profileService = ProfileService();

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
       try {
         // Update progress
         await _progressService.updateProgress(widget.tutorial.id);
         
         // Update XP
         // 50 XP per tutorial, assume ProfileService handles logic or add simple method if needed.
         // ProgressService's updateProgress might handle basic XP if logic was there, but it wasn't.
         // Let's call addXP directly.
         await _profileService.addXP(50);
         
         print("Quiz passed. Progress updated.");
       } catch (e) {
         print("Error updating progress after quiz: $e");
       }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isCompleted) {
      return Scaffold(
        appBar: AppBar(
          title: const Text("Quiz Results"),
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
                const SizedBox(height: 20),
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
                const SizedBox(height: 10),
                Text(
                  "You scored $_score / ${widget.tutorial.quiz.length}",
                  style: GoogleFonts.poppins(fontSize: 18),
                ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green.shade800,
                    padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  ),
                  child: const Text("Back to Tutorial"),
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
            const SizedBox(height: 20),
            Text(
              question['question'],
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green.shade900,
              ),
            ),
            const SizedBox(height: 30),
            ...List.generate(question['options'].length, (index) {
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: ElevatedButton(
                  onPressed: () => _answerQuestion(index),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.green.shade900,
                    elevation: 2,
                    padding: const EdgeInsets.symmetric(vertical: 16),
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
