import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'football_data.dart';

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  State<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, String>> _messages = [
    {
      "role": "bot",
      "text": "Hello! I'm your AI Football Coach. Ask me anything about training, tactics, or football rules!"
    }
  ];
  bool _isLoading = false;

  void _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add({"role": "user", "text": text});
      _isLoading = true;
      _controller.clear();
    });

    // Simulate AI delay and response
    // TODO: Integrate Google Generative AI here
    await Future.delayed(const Duration(seconds: 1));

    String botResponse = _getParamsResponse(text);

    if (mounted) {
      setState(() {
        _messages.add({"role": "bot", "text": botResponse});
        _isLoading = false;
      });
    }
  }


  String _getParamsResponse(String input) {
    final lower = input.toLowerCase().trim();
    
    // 0. Specialized Interactions (Greetings, WhoAmI)
    if (_containsAny(lower, ['hello', 'hi', 'hey', 'start'])) {
      return "Hi there! I'm your AI Football Coach. I have access to a massive database of football terms, tactics, and drills. Try asking about 'Gegenpressing', 'Rabona', or just 'Passing'!";
    }
    if (_containsAny(lower, ['who are you', 'what are you'])) {
      return "I'm your personal AI Football Coach. I know thousands of rules, terms, and drills. Test me!";
    }

    // 1. Check for Direct Requests for Detailed Guides
    if (lower.contains("pass") || lower.contains("participate")) {
       final def = FootballData.knowledgeBase['passing'] ?? "";
       final details = FootballData.getPassingDetails();
       return "$def\n\nTypes:\n${details['types']}\n\nControl:\n${details['control']}";
    }
    
    if (lower.contains("shoot") || lower.contains("score") || lower.contains("finishing")) {
       final def = FootballData.knowledgeBase['shoot'] ?? "";
       final details = FootballData.getShootingDetails();
       return "$def\n\nTypes:\n${details['types']}\n\nPro Tips:\n${details['tips']}\n\nRecommended Drills:\n${details['drills']}";
    }
    
    // Check for specific position guides
    final positions = FootballData.getPositionGuides();
    for (var pos in positions.keys) {
      if (lower.contains(pos)) {
        return "Position Guide: **${pos.toUpperCase()}**\n\n${positions[pos]}";
      }
    }

    // 2. Search in Knowledge Base (Exact or Partial Match)
    // First, look for exact keys
    if (FootballData.knowledgeBase.containsKey(lower)) {
      return FootballData.knowledgeBase[lower]!;
    }

    // Second, look for the term appearing inside a key
    for (var key in FootballData.knowledgeBase.keys) {
      if (lower.contains(key) || key.contains(lower)) {
         // Avoid very short matches like "a" or "is"
         if (key.length > 3) { 
            return "**${key.toUpperCase()}**: ${FootballData.knowledgeBase[key]}";
         }
      }
    }
    
    // 3. Fallback / Fuzzy
    if (lower.contains("drill") || lower.contains("training")) {
       return "I have many drills! Ask about 'Rondo', 'Shuttle Runs', 'Keep Ups', or 'Shooting Practice'.";
    }

    return "I'm scanning my tactical database... I didn't find a perfect match for that. Try asking for a specific term like 'Offside', 'VAR', 'False 9', or 'Corner Kick'.";
  }

  bool _containsAny(String input, List<String> keywords) {
    for (var word in keywords) {
      if (input.contains(word)) return true;
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    
    return Scaffold(
      appBar: AppBar(
        title: Text("AI Coach", style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade800,
        elevation: 0,
      ),
      backgroundColor: isDarkMode ? const Color(0xFF0F1A15) : Colors.green.shade50,
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 5),
                    padding: const EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: isUser 
                          ? Colors.green.shade600 
                          : (isDarkMode ? const Color(0xFF1A2C24) : Colors.white),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(15),
                        topRight: const Radius.circular(15),
                        bottomLeft: isUser ? const Radius.circular(15) : Radius.zero,
                        bottomRight: isUser ? Radius.zero : const Radius.circular(15),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2)
                        )
                      ]
                    ),
                    child: Text(
                      msg['text']!,
                      style: GoogleFonts.poppins(
                        color: isUser 
                            ? Colors.white 
                            : (isDarkMode ? Colors.white : Colors.black87),
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8.0),
              child: LinearProgressIndicator(color: Colors.greenAccent),
            ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDarkMode ? const Color(0xFF1A2C24) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -5)
                )
              ]
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    style: GoogleFonts.poppins(
                        color: isDarkMode ? Colors.white : Colors.black87),
                    decoration: InputDecoration(
                      hintText: "Ask about football...",
                      hintStyle: GoogleFonts.poppins(color: Colors.grey),
                      border: InputBorder.none,
                      filled: true,
                      fillColor: isDarkMode ? Colors.black26 : Colors.grey.shade100,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: const BorderSide(color: Colors.green, width: 1),
                      ),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  backgroundColor: Colors.green.shade600,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: _sendMessage,
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
