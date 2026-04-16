import 'package:flutter/material.dart';

/// INTRO SCREEN / SPLASH SCREEN
/// PURPOSE: First screen user sees when app launches
/// WHY: Shows app branding and gives visual feedback while app initializes
/// LOGIC: Displays animated logo then auto-navigates to home screen after 2 seconds

class IntroScreen extends StatefulWidget {
  const IntroScreen({super.key});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen> with SingleTickerProviderStateMixin {
  // WHY: Need multiple animations happening together (fade + scale)
  // HOW: AnimationController manages the animation timeline (1200ms = 1.2 seconds)
  late AnimationController _controller;
  
  // WHY: Fade animation makes logo appear gradually (0.0 = invisible, 1.0 = fully visible)
  // HOW: Tween interpolates from 0 to 1 over the animation duration
  late Animation<double> _fadeAnimation;
  
  // WHY: Scale animation makes logo grow smoothly (0.8 = 80% size, 1.0 = 100% size)
  // HOW: Combined with Curves.easeOutBack for a bouncy, professional effect
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    
    // STEP 1: Create the animation controller
    // WHY: Controls the timing and playback of all animations
    // HOW: vsync:this syncs animation with screen refresh rate (60/120 FPS)
    // ..forward() immediately starts playing the animation (not waiting for manual start)
    _controller = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this)..forward();
    
    // STEP 2: Create fade animation (0 to 1 over 1200ms)
    // WHY: Gentle fade-in looks professional and eye-catching
    // HOW: CurvedAnimation with Curves.easeIn = slow start then accelerating fade
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    
    // STEP 3: Create scale animation (0.8 to 1.0 over 1200ms)
    // WHY: Logo grows while fading in for dynamic entry effect
    // HOW: Curves.easeOutBack creates bounce effect at the end
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));
    
    // STEP 4: Auto-navigate after 2 seconds
    // WHY: Don't keep splash screen too long - users want to reach the app
    // HOW: Future.delayed() waits 2 seconds then navigates
    // WHY check 'if (mounted)': Prevents error if widget was disposed before timer fires
    Future.delayed(const Duration(milliseconds: 2000), () {
      if (mounted) Navigator.pushReplacementNamed(context, '/home');
    });
  }

  @override
  void dispose() {
    // WHY: Stop animations and free memory
    // HOW: AnimationController must be disposed to prevent memory leaks
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // WHY: Let user tap anywhere to skip the splash screen (better UX)
      // HOW: onTap navigates immediately to home without waiting 2 seconds
      onTap: () => Navigator.pushReplacementNamed(context, '/home'),
      child: Scaffold(
        body: Container(
          // WHY: Gradient background makes splash screen attractive
          // HOW: Linear gradient from light purple (top) to cream (bottom)
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter, 
              end: Alignment.bottomCenter, 
              colors: [Color(0xFFF5F3FF), Color(0xFFFFF8E7)], // Light purple to cream
            ),
          ),
          child: Center(
            child: AnimatedBuilder(
              // WHY: Rebuild widget when animation values change
              // HOW: Listens to _controller and updates UI 60x per second
              animation: _controller,
              builder: (context, _) {
                return Opacity(
                  // WHY: Control visibility based on fade animation value
                  // HOW: opacity 0.0 = invisible, opacity 1.0 = fully visible
                  opacity: _fadeAnimation.value,
                  child: Transform.scale(
                    // WHY: Scale the entire logo based on scale animation
                    // HOW: scale 0.8 = 80% size, scale 1.0 = 100% size
                    scale: _scaleAnimation.value,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // ABC LOGO BOX
                        // WHY: Eye-catching branded logo with gradient and shadow
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
                          decoration: BoxDecoration(
                            // Purple to pink gradient for vibrant look (appealing to children)
                            gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFFEC4899)]),
                            borderRadius: BorderRadius.circular(25),
                            // WHY: Shadow adds depth and maketext pop off screen
                            // HOW: Drop shadow below the box
                            boxShadow: [BoxShadow(color: Colors.purple.withAlpha(80), blurRadius: 20, offset: const Offset(0, 8))],
                          ),
                          child: const Text('ABC', style: TextStyle(fontSize: 64, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 6)),
                        ),
                        const SizedBox(height: 24),
                        
                        // TITLE TEXT
                        const Text('Alphabet Training', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: Color(0xFF1F2937))),
                        const SizedBox(height: 8),
                        
                        // SUBTITLE
                        const Text('by Bright Steps Team', style: TextStyle(fontSize: 16, color: Color(0xFF6B7280))),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
