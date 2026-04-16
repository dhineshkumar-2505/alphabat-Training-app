import 'package:flutter/material.dart';
import '../services/ble_service.dart';

/// FREQUENCY SCREEN / REPETITION SELECTOR
/// PURPOSE: User selects how many times to repeat the letter video (1-99 times)
/// WHY: Gives control over practice intensity and allows gradual progression
/// LOGIC: 
///   1. Connects to Bluetooth device and shows status
///   2. Allows selection of repetition count via buttons or quick select
///   3. Sends letter command to hardware when "Start Practice" is pressed
///   4. Navigates to practice screen with letter and count

class FrequencyScreen extends StatefulWidget {
  const FrequencyScreen({super.key});

  @override
  State<FrequencyScreen> createState() => _FrequencyScreenState();
}

class _FrequencyScreenState extends State<FrequencyScreen> with TickerProviderStateMixin {
  /// STATE VARIABLES
  
  // WHY: User can adjust count from 1 to 99
  // HOW: Increment/decrement via buttons
  int count = 3; // Default to 3 repetitions
  
  // WHY: Store the selected letter from selection screen
  // HOW: Received via Navigator arguments from SelectionScreen
  String? letter;
  
  // WHY: Prevent multiple simultaneous BLE sends
  // HOW: Set to true while sending, prevents user from tapping button twice
  bool _isSending = false;
  
  // WHY: Pulse animation on "Start Practice" button
  // HOW: AnimationController manages timing
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  // WHY: Create BLE service instance for hardware communication
  // HOW: Manages Bluetooth scanning, connecting, and command sending
  final BleService _bleService = BleService();

  @override
  void initState() {
    super.initState();
    
    // ===== SETUP PULSE ANIMATION =====
    // WHY: "Start Practice" button pulses to draw attention
    // HOW: Scale from 1.0 (normal) to 1.1 (10% larger) continuously
    _pulseController = AnimationController(duration: const Duration(milliseconds: 1200), vsync: this)..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(_pulseController);
    
    // WHY: Auto-connect to Bluetooth device when screen opens
    // HOW: Call async _connectBle() function
    // BENEFIT: Users don't have to manually connect - seamless experience
    _connectBle();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // WHY: Extract letter from route arguments (passed from SelectionScreen)
    // HOW: ModalRoute.of(context) gets current route, .settings.arguments gets passed data
    // ??= operator means: only assign if letter is null (don't override if already set)
    letter ??= ModalRoute.of(context)?.settings.arguments as String?;
  }

  @override
  void dispose() {
    // WHY: Stop pulse animation and free memory
    _pulseController.dispose();
    super.dispose();
  }

  /// BLUETOOTH CONNECTION METHOD
  /// PURPOSE: Scan for and connect to Bluetooth hardware
  /// WHY: Must connect early so we can send commands when user starts practice
  Future<void> _connectBle() async {
    // WHY: Call BLE service to scan and connect
    // HOW: BleService.scanAndConnect() handles all scanning and pairing logic
    final connected = await _bleService.scanAndConnect();
    
    // WHY: Show warning if hardware not found
    // HOW: Display snackbar but allow app to continue (graceful degradation)
    // BENEFIT: Users can still practice even if hardware isn't available
    if (!connected && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Hardware not connected. Video will still play.'),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  /// START PRACTICE METHOD
  /// PURPOSE: Called ONLY when user presses "Start Practice" button
  /// WHY: Not called on video init - only on explicit user action
  /// LOGIC:
  ///   1. Prevent duplicate starts (check _isSending flag)
  ///   2. Send letter command to hardware (if connected)
  ///   3. Navigate to practice screen with letter and repetition count
  Future<void> startPractice() async {
    // WHY: Exit early if already sending
    // HOW: Check _isSending flag and prevent multiple simultaneous sends
    if (_isSending) return;
    _isSending = true;
    
    // WHY: Send letter command to hardware BEFORE navigating
    // HOW: BleService.sendCommand() sends letter (e.g., 'A') to device
    // BENEFIT: Hardware starts preparing immediately while video loads
    if (_bleService.isConnected && letter != null) {
      await _bleService.sendCommand(letter!);
    }
    
    // WHY: Navigate to practice screen with letter and count arguments
    // HOW: pushNamed passes map with {'letter': letter, 'count': count}
    // BENEFIT: PracticeScreen knows what video to play and how many repetitions
    if (mounted) {
      Navigator.pushNamed(context, '/practice', arguments: {'letter': letter, 'count': count});
    }
    
    // WHY: Reset flag after navigation completes
    // HOW: Set _isSending back to false
    _isSending = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // WHY: Green-tinted gradient for this screen (different from others for variety)
        decoration: const BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE8F5E9), Color(0xFFFFF8E7), Color(0xFFE3F2FD)]),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // ===== HEADER WITH BACK BUTTON & BLE STATUS =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(children: [
                  // Back button
                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.chevron_left, size: 24),
                    label: const Text('Back', style: TextStyle(fontWeight: FontWeight.bold)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFFFD43B),
                      foregroundColor: const Color(0xFF1F2937),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                  ),
                  const Spacer(),
                  
                  // ===== BLUETOOTH STATUS INDICATOR =====
                  // WHY: Show user whether hardware is connected or searching
                  // HOW: Display icon and text based on _bleService.isConnected
                  //   - Green + "Board Connected" = ready
                  //   - Orange + "Searching..." = connecting
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      // WHY: Color background indicates status
                      color: _bleService.isConnected ? Colors.green.withAlpha(50) : Colors.orange.withAlpha(50),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          _bleService.isConnected ? Icons.bluetooth_connected : Icons.bluetooth_searching,
                          size: 16,
                          color: _bleService.isConnected ? Colors.green : Colors.orange,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _bleService.isConnected ? 'Board Connected' : 'Searching...',
                          style: TextStyle(
                            fontSize: 12,
                            color: _bleService.isConnected ? Colors.green : Colors.orange,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ]),
              ),
              
              // ===== SCROLLABLE CONTENT =====
              // WHY: Make content scrollable in case it exceeds screen height
              // HOW: SingleChildScrollView allows scrolling if needed
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 10),
                      
                      // ===== LETTER DISPLAY =====
                      // WHY: Show which letter user selected (big, clear, visual reminder)
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFFEC4899)]),
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Colors.purple.withAlpha(100), blurRadius: 15, offset: const Offset(0, 6))],
                        ),
                        child: Center(
                          child: Text(
                            letter ?? 'A', // Default to 'A' if no letter received
                            style: const TextStyle(fontSize: 56, fontWeight: FontWeight.w900, color: Colors.white),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      
                      // ===== TITLE =====
                      const Text('🔁 How Many Times? 🔁', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF1F2937))),
                      const SizedBox(height: 20),
                      
                      // ===== COUNTER CONTROLS =====
                      // WHY: Give users multiple ways to set count (buttons, number input, quick select)
                      // HOW: Row with minus, count display, and plus buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // MINUS BUTTON
                          // WHY: Decrease count by 1 (minimum 1)
                          // HOW: GestureDetector with onTap callback
                          GestureDetector(
                            onTap: () {
                              // WHY: Only allow decrease if count > 1
                              // HOW: Check count before decrementing
                              if (count > 1) setState(() => count--);
                            },
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: const Color(0xFFFF6B6B), // Red
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Colors.red.withAlpha(100), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              child: const Icon(Icons.remove, color: Colors.white, size: 32),
                            ),
                          ),
                          const SizedBox(width: 20),
                          
                          // COUNT DISPLAY
                          // WHY: Show current count prominently
                          // HOW: AnimatedSwitcher creates smooth scale animation when count changes
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 200),
                            transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                            child: Container(
                              // WHY: key with ValueKey(count) forces widget rebuild when count changes
                              // HOW: AnimatedSwitcher detects key change and animates the transition
                              key: ValueKey(count),
                              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: const Color(0xFFA78BFA), width: 3), // Purple border
                              ),
                              child: Text('$count', style: const TextStyle(fontSize: 44, fontWeight: FontWeight.w900, color: Color(0xFF5B21B6))),
                            ),
                          ),
                          const SizedBox(width: 20),
                          
                          // PLUS BUTTON
                          // WHY: Increase count by 1 (maximum 99)
                          // HOW: GestureDetector with onTap callback
                          GestureDetector(
                            onTap: () {
                              // WHY: Only allow increase if count < 99
                              // HOW: Check count before incrementing
                              if (count < 99) setState(() => count++);
                            },
                            child: Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: const Color(0xFF51CF66), // Green
                                shape: BoxShape.circle,
                                boxShadow: [BoxShadow(color: Colors.green.withAlpha(100), blurRadius: 10, offset: const Offset(0, 4))],
                              ),
                              child: const Icon(Icons.add, color: Colors.white, size: 32),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      // ===== QUICK SELECT BUTTONS =====
                      // WHY: Let users quickly select common values (1, 3, 5, 10) without manual entry
                      // HOW: Pre-configured buttons for frequent choices
                      const Text('⚡ Quick Pick:', style: TextStyle(fontSize: 16, color: Color(0xFF6B7280), fontWeight: FontWeight.w600)),
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [1, 3, 5, 10].asMap().entries.map((e) {
                          // WHY: Assign different color to each quick button
                          final colors = [Color(0xFFFFA94D), Color(0xFF38D9A9), Color(0xFF9775FA), Color(0xFFF783AC)];
                          
                          // WHY: Check if this value is currently selected
                          // HOW: Compare e.value with current count
                          final isSelected = count == e.value;
                          
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: GestureDetector(
                              onTap: () => setState(() => count = e.value),
                              child: AnimatedContainer(
                                // WHY: Smooth color animation when button is selected/deselected
                                // HOW: AnimatedContainer animates over 200ms
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                decoration: BoxDecoration(
                                  // WHY: Highlight selected button with color, deselected with gray
                                  color: isSelected ? colors[e.key] : const Color(0xFFE2E8F0),
                                  borderRadius: BorderRadius.circular(25),
                                  boxShadow: [BoxShadow(color: Colors.black.withAlpha(50), blurRadius: 6, offset: const Offset(0, 3))],
                                ),
                                child: Text(
                                  '${e.value}x',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w800,
                                    color: isSelected ? Colors.white : const Color(0xFF6B7280),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 24),
                      
                      // ===== START PRACTICE BUTTON =====
                      // WHY: Main call-to-action button to begin video practice
                      // HOW: Pulsing green button that calls startPractice()
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            // WHY: Button pulses (grows 10%) to draw attention
                            // HOW: Scale animation from 1.0 to 1.1
                            scale: _pulseAnimation.value,
                            child: GestureDetector(
                              onTap: startPractice,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]),
                                  borderRadius: BorderRadius.circular(40),
                                  boxShadow: [BoxShadow(color: Colors.green.withAlpha(100), blurRadius: 15, offset: const Offset(0, 6))],
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('🚀', style: TextStyle(fontSize: 22)),
                                    SizedBox(width: 10),
                                    Text('Start Practice', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
                                    SizedBox(width: 10),
                                    Text('🚀', style: TextStyle(fontSize: 22)),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                    ],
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
