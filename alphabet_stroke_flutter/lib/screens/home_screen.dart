import 'package:flutter/material.dart';
import 'dart:math' as math;

/// HOME SCREEN / WELCOME SCREEN
/// PURPOSE: Main landing page after splash screen
/// WHY: Engages user with animations and guideshow to start training
/// LOGIC: Multiple simultaneous animations create dynamic, appealing UI

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

/// ANIMATION EXPLANATION
/// This screen has 3 independent animations:
/// 1. BOUNCE: Logo bounces in elastically when screen loads (1 time)
/// 2. FLOAT: Logo continuously floats up/down (repeating)
/// 3. PULSE: "Start Training" button pulses to draw attention (repeating)
/// These run simultaneously for dynamic, engaging effect
class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  // WHY: TickerProviderStateMixin allows multiple AnimationControllers (needed for 3 animations)
  // HOW: vsync parameter in AnimationController uses this as the ticker provider
  
  // Animation controller for bounce effect (plays once)
  // WHY: Bounce animation happens once when screen loads for entry effect
  late AnimationController _bounceController;
  
  // Animation controller for floating effect (continuous)
  // WHY: Keeps logo floating up/down to sustain user interest
  late AnimationController _floatController;
  
  // Animation controller for button pulse effect (continuous)
  // WHY: Pulsing button draws attention to the "Start Training" call-to-action
  late AnimationController _pulseController;
  
  // Animation value for bounce (0 = start, 1 = end of animation)
  late Animation<double> _bounceAnimation;
  
  // Animation value for float (vertical offset in pixels)
  late Animation<double> _floatAnimation;
  
  // Animation value for pulse (scale: 1.0 = normal, 1.08 = 8% larger)
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    // ===== BOUNCE ANIMATION SETUP =====
    // WHY: Creates elastic bounce effect when logo enters (1200ms duration)
    // HOW: elasticOut curve creates springy, bouncy motion
    // RESULT: Logo bounces in and settles smoothly
    _bounceController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this)..forward();
    _bounceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _bounceController, curve: Curves.elasticOut));
    // .forward() = play animation immediately when controller is created
    
    // ===== FLOAT ANIMATION SETUP =====
    // WHY: Logo floats up/down continuously (2500ms per cycle)
    // HOW: ..repeat(reverse:true) makes animation loop back and forth
    // RESULT: Smooth floating motion from -8 to +8 pixels vertically
    _floatController = AnimationController(duration: const Duration(milliseconds: 2500), vsync: this)..repeat(reverse: true);
    _floatAnimation = Tween<double>(begin: -8, end: 8).animate(_floatController);
    // Negative = up, Positive = down
    
    // ===== PULSE ANIMATION SETUP =====
    // WHY: Button pulses (gets slightly larger) every 1500ms to draw attention
    // HOW: ..repeat(reverse:true) makes it grow then shrink continuously
    // RESULT: Button scales from 1.0 (normal) to 1.08 (8% larger) repeatedly
    _pulseController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this)..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.08).animate(_pulseController);
  }

  @override
  void dispose() {
    // WHY: CRITICAL - Stop all animations and free memory
    // HOW: dispose() each controller to prevent memory leaks
    // IMPACT: If not done properly, animations keep running after screen is closed
    _bounceController.dispose();
    _floatController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // WHY: Gradient background creates appealing, colorful backdrop
        // HOW: 3-color gradient (blue → orange → pink) for vibrant feel
        // BENEFIT: More engaging than solid color for kids/autism users
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE3F2FD), Color(0xFFFFF8E7), Color(0xFFFCE4EC)]),
        ),
        child: Stack(
          children: [
            // WHY: Create 6 decorative background shapes that float
            // HOW: List.generate(6, ...) creates 6 _BackgroundShape widgets
            // BENEFIT: Adds visual interest without cluttering the main content
            ...List.generate(6, (i) => _BackgroundShape(controller: _floatController, index: i)),
            
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // ===== ANIMATED ABC LOGO =====
                  // WHY: Floating animated logo is the main visual attraction
                  // HOW: Combines bounce and float animations together
                  AnimatedBuilder(
                    // WHY: Listen to TWO animations at once (bounce + float)
                    // HOW: Listenable.merge() combines multiple animation streams
                    animation: Listenable.merge([_bounceController, _floatController]),
                    builder: (context, _) {
                      return Transform.translate(
                        // WHY: Float animation controls vertical position (up/down movement)
                        // HOW: offset (x,y) where y changes from -8 to +8 pixels
                        offset: Offset(0, _floatAnimation.value),
                        child: Transform.scale(
                          // WHY: Bounce animation controls size (0 = invisible, 1 = full size)
                          // HOW: Scale from 0 to 1 with elastic curve for bouncy effect
                          scale: _bounceAnimation.value,
                          child: Container(
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              // Purple to pink gradient for eye appeal
                              gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFFEC4899)]),
                              borderRadius: BorderRadius.circular(30),
                              // WHY: Shadow under logo makes it appear to float
                              // HOW: box shadow with blur and spread creates depth effect
                              boxShadow: [BoxShadow(color: Colors.purple.withAlpha(100), blurRadius: 25, spreadRadius: 5)],
                            ),
                            child: const Text('ABC', style: TextStyle(fontSize: 60, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 4)),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  
                  // ===== TITLE WITH EMOJIS =====
                  // WHY: Emojis make the screen more child-friendly and visually interesting
                  const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [Text('🌈', style: TextStyle(fontSize: 28)), SizedBox(width: 10), Text('Alphabet Training', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, color: Color(0xFF1F2937))), SizedBox(width: 10), Text('🌈', style: TextStyle(fontSize: 28))],
                  ),
                  const SizedBox(height: 8),
                  
                  // ===== SUBTITLE =====
                  const Text('🎨 Learn letter strokes with fun! 🎨', style: TextStyle(fontSize: 18, color: Color(0xFF6B7280))),
                  const SizedBox(height: 40),
                  
                  // ===== PULSING START BUTTON =====
                  // WHY: Animated button is most important element - draws user to tap it
                  // HOW: Button size changes (pulses) based on _pulseAnimation
                  AnimatedBuilder(
                    animation: _pulseAnimation,
                    builder: (context, child) {
                      return Transform.scale(
                        // WHY: Scale animation makes button grow/shrink
                        // HOW: Scales from 1.0 to 1.08 (8% size increase) continuously
                        scale: _pulseAnimation.value,
                        child: GestureDetector(
                          // WHY: Navigate to letter selection when button is tapped
                          // HOW: pushNamed navigates to '/selection' route
                          onTap: () => Navigator.pushNamed(context, '/selection'),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFFEC4899)]),
                              borderRadius: BorderRadius.circular(50),
                              // WHY: Shadow under button makes it appear clickable
                              boxShadow: [BoxShadow(color: Colors.purple.withAlpha(100), blurRadius: 20, offset: const Offset(0, 8))],
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [Text('🚀', style: TextStyle(fontSize: 24)), SizedBox(width: 10), Text('Start Training', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white)), SizedBox(width: 10), Text('🚀', style: TextStyle(fontSize: 24))],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// BACKGROUND SHAPE WIDGET
/// PURPOSE: Decorative floating circles in background
/// WHY: Adds visual interest and movement to screen without distracting from main content
/// These shapes float around the logo, creating a playful atmosphere
class _BackgroundShape extends StatelessWidget {
  final AnimationController controller;
  final int index;
  const _BackgroundShape({required this.controller, required this.index});
  
  @override
  Widget build(BuildContext context) {
    // WHY: Configure different positions and sizes for each shape
    // HOW: Use a list of maps with x, y, size, and color for each shape
    final configs = [
      {'x': -60.0, 'y': -40.0, 'size': 180.0, 'color': Colors.purple},
      {'x': 600.0, 'y': -20.0, 'size': 140.0, 'color': Colors.pink},
      {'x': -30.0, 'y': 280.0, 'size': 120.0, 'color': Colors.cyan},
      {'x': 700.0, 'y': 200.0, 'size': 160.0, 'color': Colors.amber},
      {'x': 300.0, 'y': -50.0, 'size': 100.0, 'color': Colors.teal},
      {'x': 400.0, 'y': 320.0, 'size': 90.0, 'color': Colors.red},
    ];
    final c = configs[index];
    
    return AnimatedBuilder(
      // WHY: Listen to floatController to make shapes bob up/down
      // HOW: Rebuild widget every frame to update shape position
      animation: controller,
      builder: (context, _) {
        // WHY: Calculate smooth up/down motion using sine wave
        // HOW: 
        //  - controller.value = 0 to 1 (animation progress)
        //  - math.sin() creates smooth wave motion
        //  - index * 0.8 offsets each shape's wave slightly (staggered effect)
        //  - * 12 = maximum vertical offset of 12 pixels
        final offset = math.sin(controller.value * math.pi * 2 + index * 0.8) * 12;
        
        return Positioned(
          // WHY: Fixed positions for each shape
          // HOW: Use left and top properties to place on screen
          left: c['x'] as double,
          top: (c['y'] as double) + offset, // offset makes shape float vertically
          child: Container(
            width: c['size'] as double,
            height: c['size'] as double,
            decoration: BoxDecoration(
              // WHY: Circles (not squares) are softer, more child-friendly
              shape: BoxShape.circle,
              // WHY: Semi-transparent colors (alpha: 50) so they don't block content
              // HOW: withAlpha(50) makes color 50/255 opacity (about 20% visible)
              color: (c['color'] as Color).withAlpha(50),
            ),
          ),
        );
      },
    );
  }
}
