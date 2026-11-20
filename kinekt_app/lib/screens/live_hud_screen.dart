import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/workout_vision_engine.dart';
import '../widgets/angle_arc_hud.dart';
import '../widgets/leap_animated_exercise.dart';
import '../widgets/skeleton_custom_painter.dart';
import 'post_set_summary_screen.dart';

/// Leap Fitness Active Workout HUD Screen (UI / UX Presentation Layer)
///
/// Pure UI/UX Layer decoupled from AI/ML vision engine:
/// - Swiss Bento HUD headers and angle arc visualization
/// - Floating picture-in-picture animated vector mannequin guide
/// - Full-screen Leap Fitness rest interval screen (+20s and Skip)
/// - Calibration countdown and finish set action
class LiveHudScreen extends StatefulWidget {
  final ExerciseType exercise;
  final ExerciseItem? exerciseItem;
  final UserConsent userConsent;
  final ConsentService consentService;

  const LiveHudScreen({
    super.key,
    required this.exercise,
    this.exerciseItem,
    required this.userConsent,
    required this.consentService,
  });

  @override
  State<LiveHudScreen> createState() => _LiveHudScreenState();
}

class _LiveHudScreenState extends State<LiveHudScreen> {
  late final WorkoutVisionEngine _visionEngine;

  // UI state
  int _calibrationCountdown = 3;
  bool _isCalibrating = true;
  Timer? _countdownTimer;

  // Leap Fitness Rest Interval State
  bool _isResting = false;
  int _restSecondsRemaining = 20;
  Timer? _restTimer;

  // PiP Guide Visibility
  bool _showPipGuide = true;

  @override
  void initState() {
    super.initState();
    _visionEngine = WorkoutVisionEngine(
      exercise: widget.exercise,
      exerciseItem: widget.exerciseItem,
      preferredLanguage: widget.userConsent.preferredLanguage,
    );

    _initWorkflow();
  }

  Future<void> _initWorkflow() async {
    await _visionEngine.initialize();

    // Calibration countdown
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _visionEngine.isDisposed) {
        timer.cancel();
        return;
      }
      if (_calibrationCountdown > 1) {
        setState(() => _calibrationCountdown--);
      } else {
        timer.cancel();
        setState(() {
          _isCalibrating = false;
        });
        final exName = widget.exerciseItem?.displayNameWithSanskrit ?? widget.exercise.displayName;
        _visionEngine.ttsService.speakReflexCue('Ready to go! Begin $exName', force: true);
      }
    });
  }

  // --- REST INTERVAL CONTROLS ---
  void _startRest() {
    setState(() {
      _isResting = true;
      _restSecondsRemaining = 20;
    });

    _visionEngine.pauseProcessing();
    _visionEngine.ttsService.speakReflexCue(
      'Take a rest! Next up: ${widget.exerciseItem?.name ?? widget.exercise.displayName}',
      force: true,
    );

    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _visionEngine.isDisposed) {
        timer.cancel();
        return;
      }
      if (_restSecondsRemaining > 1) {
        setState(() => _restSecondsRemaining--);
        if (_restSecondsRemaining == 3) {
          _visionEngine.ttsService.speakReflexCue('3, 2, 1, Go!', force: true);
        }
      } else {
        _endRest();
      }
    });
  }

  void _addRestTime() {
    setState(() {
      _restSecondsRemaining += 20;
    });
  }

  void _endRest() {
    _restTimer?.cancel();
    _visionEngine.resumeProcessing();
    setState(() {
      _isResting = false;
    });
    _visionEngine.ttsService.speakReflexCue('Start now!', force: true);
  }

  Future<void> _finishSet() async {
    _countdownTimer?.cancel();
    _restTimer?.cancel();

    await _visionEngine.stop();

    final userId = await widget.consentService.getOrCreateUserId();
    final telemetry = _visionEngine.buildSessionTelemetry(
      userId: userId,
      coachCode: widget.userConsent.linkedCoachCode,
    );

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PostSetSummaryScreen(
            telemetry: telemetry,
            peakWireframe: _visionEngine.peakWireframeLandmarks.isNotEmpty
                ? _visionEngine.peakWireframeLandmarks
                : _visionEngine.landmarksNotifier.value,
            peakWireframeImageSize: _visionEngine.peakWireframeLandmarks.isNotEmpty
                ? _visionEngine.peakWireframeImageSize
                : _visionEngine.currentImageSize,
            peakWireframeScale: _visionEngine.peakWireframeLandmarks.isNotEmpty
                ? _visionEngine.peakWireframeScale
                : _visionEngine.currentScale,
            userConsent: widget.userConsent,
            consentService: widget.consentService,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    _restTimer?.cancel();
    _visionEngine.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final exItem = widget.exerciseItem ?? ExerciseCatalog.allExercises.first;

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background Camera or Zero-Video Dark Surface
          ValueListenableBuilder<bool>(
            valueListenable: _visionEngine.isCameraReadyNotifier,
            builder: (context, isCameraReady, _) {
              final controller = _visionEngine.cameraController;
              if (isCameraReady && controller != null && controller.value.isInitialized) {
                return CameraPreview(controller);
              }
              return Container(
                color: const Color(0xFF0C0E14),
                child: const Center(
                  child: Text(
                    'Edge-AI BlazePose RAM Processing\n[Zero Video Recorded]',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white24, fontSize: 13, fontFamily: 'monospace'),
                  ),
                ),
              );
            },
          ),

          // 33-point Skeletal Wireframe Overlay
          if (!_isResting)
            ValueListenableBuilder(
              valueListenable: _visionEngine.landmarksNotifier,
              builder: (context, landmarks, _) {
                return ValueListenableBuilder<ExerciseState>(
                  valueListenable: _visionEngine.exerciseStateNotifier,
                  builder: (context, state, _) {
                    return CustomPaint(
                      painter: SkeletonCustomPainter(
                        landmarks: landmarks,
                        activeFaults: state.activeFaults,
                        isNormalized: true,
                        imageSize: _visionEngine.currentImageSize,
                        scale: _visionEngine.currentScale,
                      ),
                    );
                  },
                );
              },
            ),

          // Live Skeletal HUD Console
          if (!_isResting)
            SafeArea(
              child: Column(
                children: [
                  ValueListenableBuilder<ExerciseState>(
                    valueListenable: _visionEngine.exerciseStateNotifier,
                    builder: (context, state, _) {
                      return ValueListenableBuilder<String>(
                        valueListenable: _visionEngine.framingNotifier,
                        builder: (context, framing, _) {
                          return ValueListenableBuilder<double>(
                            valueListenable: _visionEngine.imuPitchNotifier,
                            builder: (context, imuPitch, _) {
                              return ValueListenableBuilder<bool>(
                                valueListenable: _visionEngine.isImuCalibratedNotifier,
                                builder: (context, isImuCalibrated, _) {
                                  return AngleArcHud(
                                    currentAngle: state.currentAngle,
                                    repCount: state.repCount,
                                    holdSeconds: state.holdSeconds,
                                    isHoldExercise: widget.exerciseItem?.isHoldExercise ?? widget.exercise.isHoldExercise,
                                    activeFaults: state.activeFaults,
                                    imuPitch: imuPitch,
                                    isImuCalibrated: isImuCalibrated,
                                    framingStatus: framing,
                                    activePhase: state.activePhase,
                                    exerciseName: widget.exerciseItem?.name ?? widget.exercise.displayName,
                                    onRestTap: _startRest,
                                  );
                                },
                              );
                            },
                          );
                        },
                      );
                    },
                  ),

                  const Spacer(),

                  // Bottom Action Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    child: Row(
                      children: [
                        // Sim / Live Toggle Pill
                        Expanded(
                          child: ValueListenableBuilder<bool>(
                            valueListenable: _visionEngine.isBiomechanicalSimNotifier,
                            builder: (context, isSim, _) {
                              return InkWell(
                                onTap: _visionEngine.toggleSimulationMode,
                                borderRadius: BorderRadius.circular(16),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 12),
                                  decoration: BoxDecoration(
                                    color: KinektTheme.hudOverlayBg,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: isSim ? KinektTheme.leapCyan : Colors.white24,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        isSim ? Icons.auto_awesome : Icons.camera_alt_outlined,
                                        size: 16,
                                        color: isSim ? KinektTheme.leapCyan : Colors.white70,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        isSim ? 'SIM ACTIVE' : 'LIVE CAMERA',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 0.8,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Finish Set Button (Leap Flame Action)
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              padding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            ),
                            onPressed: _finishSet,
                            child: Ink(
                              decoration: BoxDecoration(
                                gradient: KinektTheme.flameGradient,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: KinektTheme.leapFlame.withValues(alpha: 0.4),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Container(
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                child: const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle_outline, color: Colors.white, size: 18),
                                    SizedBox(width: 6),
                                    Text(
                                      'FINISH SET & AUDIT',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w900,
                                        fontSize: 12,
                                        letterSpacing: 0.8,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // --- LEAP FITNESS FLOATING PiP ANIMATED MANNEQUIN GUIDE ---
          if (!_isResting && _showPipGuide)
            Positioned(
              top: 110,
              right: 16,
              child: Container(
                width: 110,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.85),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: KinektTheme.leapCyan.withValues(alpha: 0.5), width: 1.2),
                  boxShadow: const [
                    BoxShadow(color: Colors.black54, blurRadius: 10, offset: Offset(0, 4)),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(8, 6, 4, 2),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'FORM GUIDE',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.5,
                              color: KinektTheme.leapCyan,
                            ),
                          ),
                          InkWell(
                            onTap: () => setState(() => _showPipGuide = false),
                            child: const Icon(Icons.close, size: 12, color: Colors.white54),
                          ),
                        ],
                      ),
                    ),
                    ClipRRect(
                      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(13)),
                      child: SizedBox(
                        height: 95,
                        child: LeapAnimatedExerciseView(
                          exercise: exItem,
                          height: 95,
                          isThumbnail: true,
                          showMuscleHighlights: false,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

          // Re-open PiP button if hidden
          if (!_isResting && !_showPipGuide)
            Positioned(
              top: 110,
              right: 16,
              child: InkWell(
                onTap: () => setState(() => _showPipGuide = true),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: KinektTheme.leapCyan.withValues(alpha: 0.4)),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.visibility, size: 12, color: KinektTheme.leapCyan),
                      SizedBox(width: 4),
                      Text('FORM', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.white)),
                    ],
                  ),
                ),
              ),
            ),

          // --- LEAP FITNESS SIGNATURE REST INTERVAL OVERLAY ---
          if (_isResting)
            Container(
              color: const Color(0xFF0A0C12),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.favorite, color: KinektTheme.leapRed, size: 18),
                              SizedBox(width: 6),
                              Text(
                                'REST & RECOVER',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                          InkWell(
                            onTap: _endRest,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white12,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Text('SKIP REST', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Giant Rest Countdown Display
                      Container(
                        width: 170,
                        height: 170,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFF141924),
                          border: Border.all(color: KinektTheme.leapFlame, width: 4),
                          boxShadow: [
                            BoxShadow(
                              color: KinektTheme.leapFlame.withValues(alpha: 0.35),
                              blurRadius: 24,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '00:${_restSecondsRemaining.toString().padLeft(2, '0')}',
                                style: const TextStyle(
                                  fontSize: 44,
                                  fontWeight: FontWeight.w900,
                                  fontFamily: 'monospace',
                                  color: Colors.white,
                                ),
                              ),
                              const Text(
                                'SECONDS',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: KinektTheme.leapOrange, letterSpacing: 1.0),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // +20s Button
                      SizedBox(
                        width: 160,
                        height: 42,
                        child: OutlinedButton(
                          onPressed: _addRestTime,
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: KinektTheme.leapOrange, width: 1.5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add, size: 16, color: KinektTheme.leapOrange),
                              SizedBox(width: 4),
                              Text(
                                '+20 SECONDS',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const Spacer(),

                      // NEXT UP CARD (Animated Mannequin Demonstration)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: KinektTheme.darkSurface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: KinektTheme.darkBorder),
                        ),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: SizedBox(
                                width: 70,
                                height: 70,
                                child: LeapAnimatedExerciseView(
                                  exercise: exItem,
                                  height: 70,
                                  isThumbnail: true,
                                  showMuscleHighlights: false,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'COMING UP NEXT',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: KinektTheme.leapCyan, letterSpacing: 0.8),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    exItem.name,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Target: ${exItem.defaultTarget} • ${exItem.cameraOrientation} View',
                                    style: const TextStyle(fontSize: 11, color: Colors.white60),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ),

          // Calibration Countdown Overlay
          if (_isCalibrating)
            IgnorePointer(
              child: Container(
                color: Colors.black.withValues(alpha: 0.40),
                child: Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.85),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: KinektTheme.leapFlame, width: 2),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$_calibrationCountdown',
                          style: const TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: Colors.white),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'GET READY!',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.leapFlame,
                            letterSpacing: 1.2,
                          ),
                        ),
                        ValueListenableBuilder<double>(
                          valueListenable: _visionEngine.imuPitchNotifier,
                          builder: (context, pitch, _) {
                            return Text(
                              'Phone: ${pitch.toStringAsFixed(0)}° (Optimal: 75°–100°)',
                              style: const TextStyle(fontSize: 12, color: Colors.white70),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
