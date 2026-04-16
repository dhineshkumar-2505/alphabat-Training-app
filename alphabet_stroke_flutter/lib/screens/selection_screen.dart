import 'package:flutter/material.dart';
import 'dart:math' as math;
import '../main.dart' show languageNotifier;

/// SELECTION SCREEN / LETTER PICKER
/// PURPOSE: User selects which letter (A-Z) to practice
/// WHY: Gives users control and choice over their learning
/// LOGIC: 26 animated letter buttons with rainbow colors, staggered entrance, and wiggle effect

class SelectionScreen extends StatefulWidget {
  const SelectionScreen({super.key});

  @override
  State<SelectionScreen> createState() => _SelectionScreenState();
}

class _SelectionScreenState extends State<SelectionScreen> with TickerProviderStateMixin {
  // WHY: Two independent animations - stagger (one-time) and wiggle (continuous)
  // HOW: TickerProviderStateMixin allows multiple AnimationControllers
  
  /// STAGGER ANIMATION: Makes each letter fade in one after another
  /// WHY: Creates sequential entrance effect (letter 1, then 2, then 3, etc.)
  /// HOW: Each letter has slightly delayed start based on its index
  late AnimationController _staggerController;
  
  /// WIGGLE ANIMATION: Makes letters wiggle continuously
  /// WHY: Keeps screen visually interesting and draws attention to interactive elements
  /// HOW: Repeats indefinitely to create constant gentle rotation/wiggle
  late AnimationController _wiggleController;
  
  /// RAINBOW COLORS: 8-color palette that repeats for each letter
  /// WHY: Rainbow colors are fun, engaging for children with autism
  /// HOW: Use modulo (%) operator to cycle through 8 colors for 26 letters
  static const rainbowColors = [
    Color(0xFFFF6B6B), // Red
    Color(0xFFFFA94D), // Orange
    Color(0xFFFFD43B), // Yellow
    Color(0xFF51CF66), // Green
    Color(0xFF38D9A9), // Cyan
    Color(0xFF4DABF7), // Blue
    Color(0xFF9775FA), // Purple
    Color(0xFFF783AC), // Pink
  ];

  @override
  void initState() {
    super.initState();
    
    // STAGGER CONTROLLER: Play once for 1500ms
    // WHY: 1500ms gives smooth staggered entrance for all 26 letters
    // HOW: ..forward() plays immediately, no repeat
    _staggerController = AnimationController(duration: const Duration(milliseconds: 1500), vsync: this)..forward();
    
    // WIGGLE CONTROLLER: Repeat forever
    // WHY: Keeps letters wiggling to sustain engagement
    // HOW: ..repeat() creates infinite loop without reverse (always moving)
    _wiggleController = AnimationController(duration: const Duration(milliseconds: 3000), vsync: this)..repeat();
  }

  @override
  void dispose() {
    // WHY: Stop both animations when screen closes
    // HOW: dispose() each controller to prevent memory leaks
    _staggerController.dispose();
    _wiggleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // WHY: Convert alphabet string into list of individual letters
    // HOW: split('') creates ['A','B','C',...,'Z']
    final letters = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');

    return Scaffold(
      body: Container(
        // WHY: Gradient background matches other screens for visual consistency
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE3F2FD), Color(0xFFFFF8E7), Color(0xFFFCE4EC)]),
        ),
        child: SafeArea( // WHY: Respect system notches and status bars
          child: Column(
            children: [
              // ===== HEADER WITH BACK BUTTON & TITLE =====
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    // Back button with animation
                    _AnimatedBackButton(onPressed: () => Navigator.pop(context)),
                    const Spacer(),
                    
                    // Title with gradient text effect
                    // WHY: ShaderMask creates gradient text effect (looks premium)
                    // HOW: Apply linear gradient shader to text
                    ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFFEC4899), Color(0xFFF59E0B)]).createShader(bounds),
                      child: const Text('🔤 Pick a Letter! 🎯', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Colors.white)),
                    ),
                    const Spacer(),

                    // ===== LANGUAGE TOGGLE =====
                    // WHY: Let user switch between English and Tamil audio
                    // HOW: ValueListenableBuilder rebuilds only this widget on change
                    ValueListenableBuilder<bool>(
                      valueListenable: languageNotifier,
                      builder: (context, isTamil, _) {
                        return GestureDetector(
                          onTap: () => languageNotifier.value = !isTamil,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            height: 40,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              gradient: LinearGradient(
                                colors: isTamil
                                    ? [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)] // Tamil: orange-red
                                    : [const Color(0xFF4DABF7), const Color(0xFF7C3AED)], // English: blue-purple
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: (isTamil ? const Color(0xFFFF6B6B) : const Color(0xFF7C3AED)).withValues(alpha: 0.4),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // English side
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: !isTamil ? Colors.white.withValues(alpha: 0.25) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '🇬🇧 ENG',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: !isTamil ? FontWeight.w900 : FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                // Tamil side
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 250),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: isTamil ? Colors.white.withValues(alpha: 0.25) : Colors.transparent,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    '🇮🇳 தமிழ்',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isTamil ? FontWeight.w900 : FontWeight.w500,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                  ],
                ),
              ),
              
              // ===== LETTER GRID =====
              Expanded(
                child: Center(
                  child: SingleChildScrollView( // WHY: Allow scrolling if needed on small screens
                    padding: const EdgeInsets.all(16),
                    child: Wrap( // WHY: Wrap automatically arranges children left-to-right, wrapping to next line
                      alignment: WrapAlignment.center,
                      spacing: 14,      // Horizontal space between items
                      runSpacing: 14,   // Vertical space between rows
                      children: letters.asMap().entries.map((entry) {
                        // WHY: asMap().entries gives index and value for each letter
                        // HOW: entry.key = index (0-25), entry.value = letter (A-Z)
                        return _AnimatedLetter(
                          letter: entry.value,
                          // WHY: Cycle through rainbow colors (purple, pink, etc.)
                          // HOW: entry.key % 8 gives remainder when dividing by 8 (0-7)
                          color: rainbowColors[entry.key % rainbowColors.length],
                          index: entry.key,
                          staggerController: _staggerController,  // Shared stagger animation
                          wiggleController: _wiggleController,    // Shared wiggle animation
                          // WHY: Navigate to frequency screen with letter as argument
                          // HOW: pushNamed passes letter to FrequencyScreen
                          onTap: () => Navigator.pushNamed(context, '/frequency', arguments: entry.value),
                        );
                      }).toList(),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// ANIMATED BACK BUTTON
/// PURPOSE: Navigate back to previous screen with smooth entry animation
/// WHY: Consistent UI element with entrance animation
class _AnimatedBackButton extends StatefulWidget {
  final VoidCallback onPressed;
  const _AnimatedBackButton({required this.onPressed});
  
  @override
  State<_AnimatedBackButton> createState() => _AnimatedBackButtonState();
}

class _AnimatedBackButtonState extends State<_AnimatedBackButton> with SingleTickerProviderStateMixin {
  // WHY: Animated button entrance
  // HOW: _c = controller, _a = animation value
  late AnimationController _c;
  late Animation<double> _a;
  
  @override
  void initState() {
    super.initState();
    // WHY: Button bounces in with elastic curve (professional, fun look)
    // HOW: elasticOut creates springy bounce effect
    _c = AnimationController(duration: const Duration(milliseconds: 800), vsync: this)..forward();
    _a = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _c, curve: Curves.elasticOut));
  }
  
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _a,
      builder: (context, child) {
        return Transform.scale(
          // WHY: Scale animation makes button grow from nothing to full size
          // HOW: scale 0 = invisible, scale 1 = full size
          scale: _a.value,
          child: ElevatedButton.icon(
            onPressed: widget.onPressed,
            icon: const Icon(Icons.chevron_left, size: 28),
            label: const Text('Back', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFFD43B), // Yellow
              foregroundColor: const Color(0xFF1F2937), // Dark text
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              elevation: 5, // Shadow depth
            ),
          ),
        );
      },
    );
  }
}

/// ANIMATED LETTER BUTTON
/// PURPOSE: Interactive letter selection button with multiple animations
/// WHY: Makes selection engaging and responsive to user interaction
/// LOGIC: Combines entrance animation, wiggle effect, and press feedback
class _AnimatedLetter extends StatefulWidget {
  final String letter;
  final Color color;
  final int index;
  final AnimationController staggerController;  // Shared: entrance animation
  final AnimationController wiggleController;   // Shared: wiggle effect
  final VoidCallback onTap;
  
  const _AnimatedLetter({
    required this.letter,
    required this.color,
    required this.index,
    required this.staggerController,
    required this.wiggleController,
    required this.onTap,
  });
  
  @override
  State<_AnimatedLetter> createState() => _AnimatedLetterState();
}

class _AnimatedLetterState extends State<_AnimatedLetter> with SingleTickerProviderStateMixin {
  /// PRESS ANIMATION: Button shrinks when tapped for tactile feedback
  /// WHY: Immediate visual feedback confirms user interaction
  /// HOW: Scale from 1.0 (normal) to 0.85 (15% smaller) in 100ms
  late AnimationController _pressController;
  late Animation<double> _pressAnimation;
  
  /// ENTRANCE ANIMATION: Letter fades in with staggered timing
  /// WHY: Creates sequential cascade effect (each letter enters after the previous)
  /// HOW: Calculate delay based on index, use Interval to control animation curve
  late Animation<double> _entranceAnimation;
  
  @override
  void initState() {
    super.initState();
    
    // PRESS CONTROLLER: Quick shrink when button is pressed
    // WHY: 100ms = fast feedback to feel responsive
    // HOW: Animates from scale 1.0 to 0.85 (shrinks 15%)
    _pressController = AnimationController(duration: const Duration(milliseconds: 100), vsync: this);
    _pressAnimation = Tween<double>(begin: 1.0, end: 0.85).animate(_pressController);
    
    // ENTRANCE ANIMATION: Staggered fade-in
    // WHY: Each letter appears in sequence, not all at once
    // HOW:
    //   - delay = widget.index * 0.03 → each letter delays 30ms more than previous
    //   - Interval(start, end) → control which portion of staggerController's timeline to use
    //   - This letter enters from delay to delay+0.3 (30% of overall 1500ms)
    final delay = widget.index * 0.03;
    _entranceAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: widget.staggerController,
        curve: Interval(
          delay,
          (delay + 0.3).clamp(0, 1), // Clamp ensures value stays 0-1
          curve: Curves.elasticOut,  // Bouncy entrance
        ),
      ),
    );
  }
  
  @override
  void dispose() {
    _pressController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      // WHY: Listen to THREE animations simultaneously
      // HOW: Listenable.merge() combines multiple animation streams
      animation: Listenable.merge([_pressController, widget.staggerController, widget.wiggleController]),
      builder: (context, _) {
        // ===== WIGGLE EFFECT =====
        // WHY: Gentle rotation makes letter appear to wiggle
        // HOW: Use sine wave to create smooth continuous rotation
        //   - wiggleController.value = 0 to 1 (repeating)
        //   - math.sin() creates smooth wave from -1 to 1
        //   - widget.index * 0.5 offsets each letter's wiggle phase (staggered wiggle)
        //   - * 0.02 = maximum rotation of 0.02 radians (~1.15 degrees)
        final wiggle = math.sin(widget.wiggleController.value * math.pi * 2 + widget.index * 0.5) * 0.02;
        
        return Transform.scale(
          // WHY: Combine entrance scale and press scale
          // HOW: Multiply both animations together
          //   - _entranceAnimation: 0→1 (letter appears)
          //   - _pressAnimation: 1→0.85 (letter shrinks on press)
          scale: _entranceAnimation.value * _pressAnimation.value,
          child: Transform.rotate(
            // WHY: Apply wiggle rotation
            // HOW: Rotate by wiggle angle (radians)
            angle: wiggle,
            child: GestureDetector(
              // WHY: Three-part touch handling for smooth interaction
              // HOW:
              //   - onTapDown: Start press animation (shrink)
              //   - onTapUp: End press animation (grow back), then navigate
              //   - onTapCancel: If user slides off, reverse press animation
              onTapDown: (_) => _pressController.forward(),
              onTapUp: (_) {
                _pressController.reverse();
                widget.onTap(); // Navigate to frequency screen
              },
              onTapCancel: () => _pressController.reverse(),
              child: Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  // WHY: Gradient gives depth to letter button
                  // HOW: Gradient from bright color to darker shade of same color
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [widget.color, widget.color.withValues(alpha: 0.7)], // Darker shade
                  ),
                  borderRadius: BorderRadius.circular(22),
                  // WHY: White border makes button stand out from background
                  border: Border.all(color: Colors.white.withValues(alpha: 0.6), width: 3),
                  // WHY: Shadow adds depth and makes button appear clickable
                  boxShadow: [BoxShadow(color: widget.color.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 6))],
                ),
                child: Center(
                  child: Text(
                    widget.letter,
                    style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
