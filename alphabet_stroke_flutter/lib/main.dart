import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'screens/intro_screen.dart';
import 'screens/home_screen.dart';
import 'screens/selection_screen.dart';
import 'screens/frequency_screen.dart';
import 'screens/practice_screen.dart';

/// LANGUAGE NOTIFIER
/// WHY: Shared global state so SelectionScreen toggle and PracticeScreen
///      both read/write the same language choice without complex state mgmt.
/// HOW:  isTamil = false → English (default)  |  true → Tamil
final languageNotifier = ValueNotifier<bool>(false);

void main() {
  // WHY: Initialize Flutter binding before any async operations
  // HOW: Ensures the Flutter engine is properly initialized before SystemChrome calls
  WidgetsFlutterBinding.ensureInitialized();
  
  // WHY: Lock app to landscape only - better for tablet use and video display
  // HOW: Set preferred orientations to both landscape left and right variations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  
  // WHY: Hide the system status bar for full immersive experience
  // HOW: Use immersiveSticky mode to hide status bar but allow edge gestures
  // BENEFIT: Maximizes screen space for video playback and animations
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  
  runApp(const AlphabetStrokeApp());
}

/// ROOT APP WIDGET
/// This is the main entry point for the entire application
/// WHY: Provides global Material Design theme and routing configuration
/// HOW: MaterialApp sets up navigation, theming, and initial route
class AlphabetStrokeApp extends StatelessWidget {
  const AlphabetStrokeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Alphabet Stroke Training',
      // WHY: Hide debug banner in top-right corner for cleaner UI (important for accessibility apps)
      debugShowCheckedModeBanner: false,
      
      /// THEME CONFIGURATION
      /// WHY: Centralized styling for consistent colors across all screens
      /// HOW: Uses purple as primary color with light cream background
      theme: ThemeData(
        // Uses purple as the seed color for the Material Design color scheme
        // This generates complementary colors automatically (tints, shades, etc.)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7C3AED), // Purple
          surface: const Color(0xFFFFF8E7),   // Cream
        ),
        // Default background color for Scaffold widgets throughout the app
        scaffoldBackgroundColor: const Color(0xFFFFF8E7), // Cream
        // WHY: Use Material Design 3 - modern, cleaner components
        useMaterial3: true,
      ),
      
      /// NAVIGATION SETUP
      /// WHY: Define all routes/screens so navigation uses route names instead of direct widget creation
      /// HOW: Each route maps a string path to a screen constructor
      initialRoute: '/', // First screen shown when app starts
      routes: {
        '/': (context) => const IntroScreen(),        // Splash screen
        '/home': (context) => const HomeScreen(),      // Welcome screen
        '/selection': (context) => const SelectionScreen(),  // Pick letter A-Z
        '/frequency': (context) => const FrequencyScreen(),  // Pick repetition count
        '/practice': (context) => const PracticeScreen(),    // Video playback
      },
    );
  }
}
