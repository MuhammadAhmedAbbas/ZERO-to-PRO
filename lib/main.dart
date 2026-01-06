import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart'; // Add GoogleFonts import
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:hive_flutter/hive_flutter.dart'; // Import Hive Flutter
import 'modules/challenges/challenge_model.dart'; // Import ChallengeModel
import 'modules/challenges/challenge_adapter.dart'; // Import Adapter
import 'modules/profile/profile_model.dart'; // Import ProfileModel
import 'modules/profile/profile_adapter.dart'; // Import ProfileAdapter
import 'screens/AuthChoiceScreen.dart';
import 'pages/home_page.dart';
import 'services/auth_service.dart';
import 'theme_provider.dart';

Future<void> main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    print("DEBUG: Flutter Binding Initialized");

    // Initialize Hive
    print("DEBUG: Initializing Hive...");
    await Hive.initFlutter();
    Hive.registerAdapter(ChallengeAdapter());
    Hive.registerAdapter(ProfileAdapter());
    await Hive.openBox<ChallengeModel>('daily_challenges');
    await Hive.openBox<ChallengeModel>('weekly_challenges');
    await Hive.openBox<ProfileModel>('user_profile_box'); // Box for profile
    await Hive.openBox('active_challenges'); // For state persistence
    print("DEBUG: Hive Initialized");

    // Initialize Supabase
    print("DEBUG: Initializing Supabase...");
    await Supabase.initialize(
      url: 'https://jlfxkxgmzzezknooytqk.supabase.co',
      anonKey: 'sb_publishable_HwyQ7d9DghgeO5BRIA_F0A_UQg4zDUo',
    );
    print("DEBUG: Supabase Initialized");

    runApp(const MyApp());
    print("DEBUG: MyApp Running");
  } catch (e, stack) {
    print("CRITICAL ERROR during startup: $e");
    print(stack);
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Text(
                "Startup Error:\n$e\n\n$stack",
                style: const TextStyle(color: Colors.red, fontSize: 16),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider();

    // Tech Theme Colors
    const primaryColor = Color(0xFF00FF88); // Neon Green
    const backgroundColor = Color(0xFF0F1A15); // Deep Dark Green/Black
    const cardColor = Color(0xFF15251F);
    const textColor = Colors.white;

    return ListenableBuilder(
      listenable: themeProvider,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Football Training App',
          themeMode: themeProvider.themeMode, // Dynamic Theme Mode
          
          // LIGHT THEME (Modern Minimal)
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.light,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: const Color(0xFFF5F5F5), // Light Grey/White
            colorScheme: const ColorScheme.light(
              primary: primaryColor,
              secondary: primaryColor,
              surface: Colors.white,
              background: Color(0xFFF5F5F5),
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: Colors.white,
              elevation: 0,
              iconTheme: IconThemeData(color: primaryColor),
              titleTextStyle: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 20),
            ),
            textTheme: TextTheme(
              bodyLarge: GoogleFonts.openSans(color: Colors.black87),
              bodyMedium: GoogleFonts.openSans(color: Colors.black54),
              titleLarge: GoogleFonts.montserrat(color: Colors.black, fontWeight: FontWeight.bold),
              titleMedium: GoogleFonts.montserrat(color: Colors.black87, fontWeight: FontWeight.bold),
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: Colors.grey.withOpacity(0.1)),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.white,
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryColor),
              ),
              labelStyle: GoogleFonts.montserrat(color: Colors.grey.shade600),
            ),
          ),

          // DARK THEME (Modern Tech)
          darkTheme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            primaryColor: primaryColor,
            scaffoldBackgroundColor: backgroundColor,
            colorScheme: const ColorScheme.dark(
              primary: primaryColor,
              secondary: primaryColor,
              surface: cardColor,
              background: backgroundColor,
            ),
            appBarTheme: const AppBarTheme(
              backgroundColor: backgroundColor,
              elevation: 0,
              iconTheme: IconThemeData(color: primaryColor),
            ),
            textTheme: TextTheme(
              bodyLarge: GoogleFonts.openSans(color: textColor),
              bodyMedium: GoogleFonts.openSans(color: textColor.withOpacity(0.8)),
              titleLarge: GoogleFonts.montserrat(color: primaryColor, fontWeight: FontWeight.bold),
              titleMedium: GoogleFonts.montserrat(color: textColor, fontWeight: FontWeight.bold),
            ),
            cardTheme: CardThemeData(
              color: cardColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: primaryColor.withOpacity(0.2)),
              ),
            ),
            elevatedButtonTheme: ElevatedButtonThemeData(
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryColor,
                foregroundColor: Colors.black,
                elevation: 5,
                shadowColor: primaryColor.withOpacity(0.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                textStyle: GoogleFonts.montserrat(fontWeight: FontWeight.bold),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.black.withOpacity(0.3),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.1)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: primaryColor),
              ),
              labelStyle: GoogleFonts.montserrat(color: Colors.grey),
            ),
          ),
          
          home: const AuthWrapper(),
        );
      },
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  final AuthService _authService = AuthService();

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<String?>(
      stream: _authService.authStateChanges,
      builder: (context, snapshot) {
        // Show loading while checking auth state
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // If user is logged in, show home page
        if (snapshot.hasData && snapshot.data != null) {
          final email = _authService.currentUserEmail ?? 'User';
          return HomePage(username: email);
        }

        // If user is not logged in, show landing page
        return const LandingPage();
      },
    );
  }
}

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _animation = CurvedAnimation(
      parent: _controller,
      curve: Curves.bounceOut, // bounce effect
    );

    _controller.forward(); // start animation
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1A15),
      body: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: RadialGradient(
            colors: [
              const Color(0xFF00FF88).withOpacity(0.1), 
              const Color(0xFF0F1A15)
            ],
            radius: 1.5,
            center: Alignment.center,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Ball Drop with Glow
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Align(
                  alignment: Alignment(0, -1 + 2 * _animation.value),
                  child: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF00FF88).withOpacity(0.6),
                          blurRadius: 30,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: child,
                  ),
                );
              },
              child: const Icon(
                Icons.sports_soccer,
                size: 100,
                color: Colors.white,
              ),
            ),

            const SizedBox(height: 20),

            // App Name
            Text(
              'ZERO TO PRO',
              style: GoogleFonts.montserrat(
                color: const Color(0xFF00FF88),
                fontSize: 32,
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
                shadows: [
                  Shadow(color: const Color(0xFF00FF88).withOpacity(0.5), blurRadius: 10),
                ]
              ),
              textAlign: TextAlign.center,
            ),
             Text(
              'FOOTBALL ACADEMY',
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontSize: 16,
                letterSpacing: 4,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 50),

            // Get Started Button
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00FF88).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5)
                  )
                ]
              ),
              child: ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AuthChoiceScreen(),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00FF88),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 60,
                    vertical: 20,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: Text(
                  'INITIALIZE',
                  style: GoogleFonts.montserrat(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold
                  )
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
