import 'package:flutter/material.dart';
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
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = ThemeProvider();

    return ListenableBuilder(
      listenable: themeProvider,
      builder: (context, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Football Training App',
          theme: ThemeData(
            primarySwatch: Colors.green,
            useMaterial3: true,
            brightness: Brightness.light,
          ),
          darkTheme: ThemeData(
            primarySwatch: Colors.green,
            useMaterial3: true,
            brightness: Brightness.dark,
            // Midnight Green Background
            scaffoldBackgroundColor: const Color(0xFF0F1A15),
            cardColor: const Color(0xFF1A2C24),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF0F1A15),
              elevation: 0,
            ),
          ),
          themeMode: themeProvider.themeMode,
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
      body: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.green.shade800, Colors.green.shade400],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Animated Ball Drop
            AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return Align(
                  alignment: Alignment(0, -1 + 2 * _animation.value),
                  child: child,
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
            const Text(
              'Football Training App',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 50),

            // Get Started Button
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AuthChoiceScreen(),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(
                  horizontal: 50,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: const Text('Get Started', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
