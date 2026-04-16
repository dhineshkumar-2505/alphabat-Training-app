import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:audioplayers/audioplayers.dart';
import '../services/ble_service.dart';
import '../main.dart' show languageNotifier;

/// PRACTICE SCREEN / VIDEO PLAYBACK
/// PURPOSE: Display video of letter strokes and loop it based on user's selected repetition count
/// WHY: Core learning experience - user watches correct motion to learn proper writing strokes
/// CRITICAL LOGIC:
///   1. Load and play video for selected letter
///   2. Loop video N times (based on FrequencyScreen selection)
///   3. Send STOP command to hardware when done
///   4. Handle video completion and listener cleanup carefully

class PracticeScreen extends StatefulWidget {
  const PracticeScreen({super.key});

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  /// VIDEO CONTROLLER
  /// WHY: Manages video playback (loading, playing, pausing, seeking)
  // HOW: VideoPlayerController handles all video operations
  VideoPlayerController? _controller;

  /// TAMIL AUDIO PLAYER
  /// WHY: In Tamil mode the video is muted; Tamil WAV plays via AudioPlayer
  /// HOW: AudioPlayer from audioplayers package plays asset WAV files
  final AudioPlayer _tamilPlayer = AudioPlayer();

  /// LETTER SELECTION
  /// WHY: Know which video to load (e.g., 'A' → a_stroke.mp4)
  // HOW: Received from FrequencyScreen as argument
  String letter = 'A'; // Default to 'A'
  
  /// TARGET REPETITIONS
  /// WHY: Know when to stop looping (user selected in FrequencyScreen)
  // HOW: Received as argument, starts at 1
  int targetCount = 1;
  
  /// CURRENT REPETITION
  /// WHY: Track which loop we're on (for UI display and loop completion logic)
  // HOW: Display as "2 / 5" (showing 2nd play of 5 total)
  int currentRepetition = 1;
  
  /// BLE SERVICE
  /// WHY: Send commands to hardware (letter on start, STOP on complete)
  final BleService _bleService = BleService();

  /// VIDEO FILE MAPPING
  /// WHY: Map each letter to its corresponding video file
  /// HOW: Dictionary lookup by letter (case-insensitive)
  /// BENEFIT: Easy to add more letters or change video paths
  static const videoFiles = {
    'A': 'assets/videos/processed/a_stroke.mp4', 'B': 'assets/videos/processed/b_stroke.mp4', 'C': 'assets/videos/processed/c_stroke.mp4',
    'D': 'assets/videos/processed/d_stroke.mp4', 'E': 'assets/videos/processed/e_stroke.mp4', 'F': 'assets/videos/processed/f_stroke.mp4',
    'G': 'assets/videos/processed/g_stroke.mp4', 'H': 'assets/videos/processed/h_stroke.mp4', 'I': 'assets/videos/processed/i_stroke.mp4',
    'J': 'assets/videos/processed/j_stroke.mp4', 'K': 'assets/videos/processed/k_stroke.mp4', 'L': 'assets/videos/processed/l_stroke.mp4',
    'M': 'assets/videos/processed/m_stroke.mp4', 'N': 'assets/videos/processed/n_stroke.mp4', 'O': 'assets/videos/processed/o_stroke.mp4',
    'P': 'assets/videos/processed/p_stroke.mp4', 'Q': 'assets/videos/processed/q_stroke.mp4', 'R': 'assets/videos/processed/r_stroke.mp4',
    'S': 'assets/videos/processed/s_stroke.mp4', 'T': 'assets/videos/processed/t_stroke.mp4', 'U': 'assets/videos/processed/u_stroke.mp4',
    'V': 'assets/videos/processed/v_stroke.mp4', 'W': 'assets/videos/processed/w_stroke.mp4', 'X': 'assets/videos/processed/x_stroke.mp4',
    'Y': 'assets/videos/processed/y_stroke.mp4', 'Z': 'assets/videos/processed/z_stroke.mp4',
  };

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // WHY: Extract letter and target count from route arguments
    // HOW: ModalRoute.of(context) gets current route data
    //      .settings.arguments gets the Map passed from FrequencyScreen
    // IMPORTANT: Check (_controller == null) to only load once (not every rebuild)
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args != null && _controller == null) {
      // WHY: Extract values with null safety (default to 'A' and 1 if not provided)
      letter = args['letter'] as String? ?? 'A';
      targetCount = args['count'] as int? ?? 1;
      
      // WHY: Initialize video after getting letter and count
      _initializeVideo();
    }
  }

  /// INITIALIZE VIDEO METHOD
  /// PURPOSE: Load video file, set up listener, and start playback
  /// WHY: Must complete before video can play
  Future<void> _initializeVideo() async {
    // WHY: Look up video file path using letter (case-insensitive)
    // HOW: .toUpperCase() ensures letter is uppercase, fallback to 'A' if not found
    final path = videoFiles[letter.toUpperCase()] ?? videoFiles['A']!;
    
    // WHY: Create controller from asset (local app file)
    // HOW: VideoPlayerController.asset() loads from assets/ folder
    _controller = VideoPlayerController.asset(path);
    
    // WHY: Must initialize before playing
    // HOW: .initialize() prepares video and returns Future (async operation)
    // BENEFIT: Allows app to load while video is initializing
    await _controller!.initialize();

    // TAMIL MODE: Mute video so only Tamil WAV audio is heard
    // ENGLISH MODE: Keep video's own baked-in English audio (volume = 1)
    if (languageNotifier.value) {
      await _controller!.setVolume(0.0);
    }
    
    // WHY: Add listener to detect when video finishes
    // HOW: Listener is called every frame, checks if isCompleted
    _controller!.addListener(_videoListener);
    
    // WHY: Start playing automatically
    // HOW: .play() starts playback immediately
    await _controller!.play();

    // TAMIL MODE: Play the Tamil WAV alongside the muted video
    if (languageNotifier.value) {
      // WHY: video_player aggressively holds audio focus on Android.
      // HOW: Configure audioplayers to not request focus, so both can play simultaneously.
      await _tamilPlayer.setAudioContext(AudioContext(
        android: const AudioContextAndroid(
          audioFocus: AndroidAudioFocus.none,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: const {AVAudioSessionOptions.mixWithOthers},
        ),
      ));

      final tamilPath = 'assets/videos/tamil_voice/T_${letter.toUpperCase()}.wav';
      await _tamilPlayer.play(AssetSource(tamilPath.replaceFirst('assets/', '')));
    }
    
    // WHY: Call setState to rebuild UI with video player
    // HOW: setState rebuilds widget so video appears on screen
    // IMPORTANT: Check 'if (mounted)' because this is async - widget may be destroyed before this completes
    if (mounted) setState(() {});
  }

  /// VIDEO LISTENER - CRITICAL LOGIC FOR LOOPING
  /// PURPOSE: Detect when video finishes and handle looping
  /// WHY: Must loop video N times based on user's selection
  /// HOW LISTENER WORKS:
  ///   - Called every frame during playback (~60x per second)
  ///   - Check if video.isCompleted (reached end)
  ///   - Remove listener immediately to prevent duplicate calls (CRITICAL)
  ///   - Call _handleCompletion() to decide: loop or exit
  void _videoListener() {
    // WHY: Safety checks to prevent errors
    // HOW: Verify controller exists and is initialized
    if (_controller == null || !_controller!.value.isInitialized) return;

    // WHY: Check if video reached the end
    // HOW: isCompleted property = true when current position reaches duration
    if (_controller!.value.isCompleted) {
      // ===== CRITICAL STEP: REMOVE LISTENER IMMEDIATELY =====
      // WHY: Prevent listener from firing multiple times for same completion
      // HOW: This line is CRUCIAL - without it, listener fires 60x per second after completion
      // PROBLEM: Would cause _handleCompletion() to be called repeatedly (bugs!)
      // SOLUTION: Remove listener immediately, then re-add it later if looping
      _controller!.removeListener(_videoListener);
      
      // WHY: Handle completion logic in separate method
      // HOW: Call method to decide: should we loop or exit?
      _handleCompletion();
    }
  }

  /// VIDEO COMPLETION HANDLER
  /// PURPOSE: Decide whether to loop video again or exit to selection screen
  /// WHY: Core looping logic - must track repetitions accurately
  /// LOGIC:
  ///   - If currentRepetition < targetCount → Loop again
  ///   - If currentRepetition == targetCount → Send STOP and exit
  Future<void> _handleCompletion() async {
    // WHY: Determine if we should loop or exit
    // HOW: Compare current repetition with target count
    if (currentRepetition < targetCount) {
      // ===== LOOPING - MORE REPETITIONS NEEDED =====
      
      // WHY: Increment repetition counter for UI display
      // HOW: setState triggers rebuild to show "2 / 5" instead of "1 / 5"
      setState(() => currentRepetition++);
      
      // WHY: Reset video to beginning
      // HOW: Pause → Seek to 0:00 → Play
      
      // Step 1: Pause the video
      await _controller!.pause();
      
      // Step 2: Seek to start (Duration.zero = 0:00)
      // WHY: Must reset position before playing again
      // HOW: seekTo() positions video at specific time
      await _controller!.seekTo(Duration.zero);
      
      // Step 3: Play from start
      await _controller!.play();

      // TAMIL MODE: Restart Tamil WAV for this loop repetition
      if (languageNotifier.value) {
        await _tamilPlayer.stop();
        final tamilPath = 'assets/videos/tamil_voice/T_${letter.toUpperCase()}.wav';
        await _tamilPlayer.play(AssetSource(tamilPath.replaceFirst('assets/', '')));
      }
      
      // ===== RE-ADD LISTENER AFTER VERIFYING PLAYBACK =====
      // WHY: Now that video is playing again, we need to listen for next completion
      // HOW: Add listener back ONLY after we're sure video is playing
      // IMPORTANCE: Without this, video would play but never loop again!
      _controller!.addListener(_videoListener);
      
    } else {
      // ===== FINAL LOOP COMPLETE - EXIT TO SELECTION =====
      
      // WHY: Send STOP command to hardware to signal practice is done
      // HOW: BleService.sendCommand() sends signal to device
      // BENEFIT: Hardware can provide final feedback (beep, light, etc.)
      if (_bleService.isConnected) {
        await _bleService.sendCommand('STOP');
      }
      
      // WHY: Navigate back to selection screen
      // HOW: pushReplacementNamed replaces current route (so can't go back to this screen)
      // BENEFIT: Clean navigation - fresh start for next letter
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/selection');
      }
    }
  }

  @override
  void dispose() {
    // WHY: Clean up video resources to prevent memory leaks
    // HOW: Remove listener and dispose controller
    
    // Step 1: Remove listener (prevents errors if listener fires during dispose)
    _controller?.removeListener(_videoListener);
    
    // Step 2: Dispose controller (stops video and frees memory)
    // WHY: CRITICAL - not doing this causes memory leak and video won't stop
    _controller?.dispose();

    // Step 3: Dispose Tamil audio player
    _tamilPlayer.dispose();
    
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ===== MAIN VIDEO PLAYER =====
          // WHY: Display video in center of screen fullscreen
          // HOW: Only show if controller exists and is initialized
          if (_controller != null && _controller!.value.isInitialized)
            Center(
              child: AspectRatio(
                // WHY: Maintain video's original aspect ratio (no stretching)
                // HOW: Use video's aspectRatio property
                aspectRatio: _controller!.value.aspectRatio,
                child: VideoPlayer(_controller!),
              ),
            )
          else
            // WHY: Show loading spinner while video initializes
            // HOW: Display until controller is ready
            const Center(child: CircularProgressIndicator(color: Color(0xFF7C3AED))),

          // ===== REPETITION COUNTER =====
          // WHY: Show user which repetition they're on (e.g., "2 / 5")
          // HOW: Display as "currentRepetition / targetCount"
          // BENEFIT: Helps user know progress and when practice will end
          Positioned(
            top: 20,
            left: 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [Color(0xFF7C3AED), Color(0xFFEC4899)]),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Text(
                '$currentRepetition / $targetCount',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white),
              ),
            ),
          ),

          // ===== EXIT BUTTON =====
          // WHY: Let user stop practice early
          // HOW: Red X button in top-right corner
          Positioned(
            top: 20,
            right: 20,
            child: GestureDetector(
              onTap: () {
                // WHY: Send STOP command when user manually exits
                // HOW: Tell hardware that practice is ending
                // NOTE: This only sends STOP on manual exit, not on automatic completion
                if (_bleService.isConnected) {
                  _bleService.sendCommand('STOP');
                }
                
                // WHY: Stop Tamil audio immediately if exiting
                _tamilPlayer.stop();

                // WHY: Return to selection screen to pick another letter
                // HOW: pushReplacementNamed navigates and replaces current route
                Navigator.pushReplacementNamed(context, '/selection');
              },
              child: Container(
                width: 50,
                height: 50,
                decoration: const BoxDecoration(color: Color(0xFFFF6B6B), shape: BoxShape.circle),
                child: const Icon(Icons.close, color: Colors.white, size: 28),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
