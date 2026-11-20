import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:camera/camera.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import '../core/math/vector_math.dart';
import '../core/math/nv21_converter.dart';
import '../core/exercises/exercise_detector.dart';
import '../core/exercises/squat_detector.dart';
import '../core/exercises/pushup_detector.dart';
import '../core/exercises/lunge_detector.dart';
import '../core/exercises/plank_detector.dart';
import '../core/exercises/jumping_jacks_detector.dart';
import '../core/exercises/warrior_ii_detector.dart';
import '../core/exercises/tree_pose_detector.dart';
import '../core/exercises/generic_rule_detector.dart';
import '../models/exercise_data.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/session_telemetry.dart';
import '../services/imu_calibration_service.dart';
import '../services/pose_detector_service.dart';
import '../services/tts_service.dart';
import '../services/consent_service.dart';
import '../widgets/skeleton_custom_painter.dart';
import '../widgets/angle_arc_hud.dart';
import '../widgets/leap_animated_exercise.dart';
import 'post_set_summary_screen.dart';

/// Leap Fitness Active Workout HUD Screen
/// Features live camera feed with BlazePose 33-point skeletal overlay,
/// floating picture-in-picture animated vector mannequin guide,
/// and full-screen Leap Fitness rest interval screen with +20s and Skip controls.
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
  // Services
  late final ExerciseDetector _detector;
  final ImuCalibrationService _imuService = ImuCalibrationService();
  final PoseDetectorService _poseService = PoseDetectorService();
  final TtsService _ttsService = TtsService();

  CameraController? _cameraController;
  bool _isCameraReady = false;
  bool _isProcessingFrame = false;
  bool _isDisposed = false;
  bool _isBiomechanicalSimMode = false;

  // IMU Calibration state (3-4s pre-calibration countdown)
  int _calibrationCountdown = 3;
  bool _isCalibrating = true;
  double _imuPitch = 90.0;
  bool _isImuCalibrated = true;
  Timer? _countdownTimer;

  // Leap Fitness Rest Interval State
  bool _isResting = false;
  int _restSecondsRemaining = 20;
  Timer? _restTimer;

  // PiP Guide Visibility
  bool _showPipGuide = true;

  // Exercise tracking state
  ExerciseState _exerciseState = const ExerciseState();
  Map<int, Point3D> _currentLandmarks = {};
  Map<int, Point3D> _peakWireframeLandmarks = {};
  Size _currentImageSize = const Size(1, 1);
  double _currentScale = 1.0;
  Size _peakWireframeImageSize = const Size(1, 1);
  double _peakWireframeScale = 1.0;
  String _framingStatus = 'Step into View (6–8 ft)';
  Timer? _simulationLoopTimer;
  double _simTime = 0.0;

  static const Map<DeviceOrientation, int> _deviceOrientationRotations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  @override
  void initState() {
    super.initState();
    _initDetector();
    _initServices();
  }

  void _initDetector() {
    if (widget.exerciseItem != null) {
      final item = widget.exerciseItem!;
      switch (item.id) {
        case 'A04':
          _detector = SquatDetector();
          break;
        case 'A14':
          _detector = PushUpDetector();
          break;
        case 'A07':
          _detector = LungeDetector();
          break;
        case 'A18':
          _detector = PlankDetector();
          break;
        case 'A01':
          _detector = JumpingJacksDetector();
          break;
        case 'Y11':
          _detector = WarriorIiDetector();
          break;
        case 'Y15':
          _detector = TreePoseDetector();
          break;
        default:
          _detector = GenericRuleDetector(item);
          break;
      }
      return;
    }

    switch (widget.exercise) {
      case ExerciseType.bodyweightSquat:
        _detector = SquatDetector();
        break;
      case ExerciseType.pushUp:
        _detector = PushUpDetector();
        break;
      case ExerciseType.lunge:
        _detector = LungeDetector();
        break;
      case ExerciseType.plank:
        _detector = PlankDetector();
        break;
      case ExerciseType.jumpingJacks:
        _detector = JumpingJacksDetector();
        break;
      case ExerciseType.warriorIi:
        _detector = WarriorIiDetector();
        break;
      case ExerciseType.treePose:
        _detector = TreePoseDetector();
        break;
    }
  }

  Future<void> _initServices() async {
    // 1. Init TTS
    await _ttsService.init(widget.userConsent.preferredLanguage);

    // 2. Start IMU monitoring
    _imuService.startCalibration();
    _imuService.stateStream.listen((imu) {
      if (mounted && !_isDisposed) {
        setState(() {
          _imuPitch = imu.pitch;
          _isImuCalibrated = imu.isUpright;
        });
      }
    });

    // 3. Immediately start camera and preview stream for live pose tracking
    _startPosePipeline();

    // 4. Short Calibration Countdown
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isDisposed) {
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
        _ttsService.speakReflexCue('Ready to go! Begin $exName', force: true);
      }
    });
  }

  Future<void> _startPosePipeline() async {
    _poseService.initialize();

    try {
      final cameras = await availableCameras();
      if (cameras.isNotEmpty && !_isDisposed) {
        final frontCamera = cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.front,
          orElse: () => cameras.first,
        );

        final controller = CameraController(
          frontCamera,
          ResolutionPreset.medium,
          enableAudio: false,
          imageFormatGroup: ImageFormatGroup.nv21,
        );

        await controller.initialize();
        if (mounted && !_isDisposed) {
          _cameraController = controller;
          setState(() => _isCameraReady = true);
          _startCameraStream();
          return;
        } else {
          await controller.dispose();
        }
      }
    } catch (e) {
      debugPrint('Physical camera init exception: $e');
    }
  }

  InputImage? _inputImageFromCameraImage(CameraImage image) {
    final controller = _cameraController;
    if (controller == null) return null;

    final camera = controller.description;
    final sensorOrientation = camera.sensorOrientation;
    final isFront = camera.lensDirection == CameraLensDirection.front;

    final deviceRotation =
        _deviceOrientationRotations[controller.value.deviceOrientation] ?? 0;
    final int rotationCompensation = isFront
        ? (sensorOrientation + deviceRotation) % 360
        : (sensorOrientation - deviceRotation + 360) % 360;
    final rotation =
        InputImageRotationValue.fromRawValue(rotationCompensation) ??
            InputImageRotation.rotation0deg;

    final bytes = _extractNv21Bytes(image);
    if (bytes.isEmpty) return null;

    return InputImage.fromBytes(
      bytes: bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: InputImageFormat.nv21,
        bytesPerRow: image.planes.first.bytesPerRow,
      ),
    );
  }

  Uint8List _extractNv21Bytes(CameraImage image) {
    if (image.planes.isEmpty) return Uint8List(0);
    if (image.format.group == ImageFormatGroup.nv21) {
      return image.planes.first.bytes;
    }
    return Nv21Converter.yuv420ToNv21(image);
  }

  void _startCameraStream() {
    final controller = _cameraController;
    if (controller == null) return;

    controller.startImageStream((CameraImage image) async {
      if (_isProcessingFrame || _isDisposed || _isBiomechanicalSimMode || _isResting) return;
      _isProcessingFrame = true;

      try {
        final inputImage = _inputImageFromCameraImage(image);
        if (inputImage == null) {
          _isProcessingFrame = false;
          return;
        }

        final timestampSeconds = DateTime.now().millisecondsSinceEpoch / 1000.0;
        final isFront = _cameraController?.description.lensDirection == CameraLensDirection.front;
        final result = await _poseService.processImage(inputImage, timestampSeconds, isFrontCamera: isFront);
        if (!mounted || _isDisposed) return;

        if (result.status == PoseFrameStatus.ok && result.landmarks.isNotEmpty) {
          final newState = _detector.processFrame(result.landmarks, timestampSeconds);

          _handleDetectorAudioFeedback(newState);

          setState(() {
            _currentLandmarks = result.landmarks;
            _currentImageSize = result.imageSize;
            _currentScale = result.scale;
            _exerciseState = newState;
            _framingStatus = result.framingMessage;

            if (_exerciseState.activePhase == 'inflection' ||
                _exerciseState.activePhase == 'hold' ||
                _detector.repCount > 0) {
              _peakWireframeLandmarks = Map.from(result.landmarks);
              _peakWireframeImageSize = result.imageSize;
              _peakWireframeScale = result.scale;
            }
          });
        } else {
          setState(() {
            _framingStatus = result.framingMessage.isNotEmpty ? result.framingMessage : 'Step into View (6–8 ft)';
          });
        }
      } catch (e) {
        debugPrint('Pose pipeline frame processing exception: $e');
      } finally {
        _isProcessingFrame = false;
      }
    });
  }

  void _startSimulationStream() {
    _simulationLoopTimer?.cancel();
    _simTime = 0.0;

    _simulationLoopTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (!mounted || _isDisposed || !_isBiomechanicalSimMode || _isResting) {
        timer.cancel();
        return;
      }

      _simTime += 0.05;
      final simLandmarks = _generateBiomechanicalSkeleton(
        widget.exerciseItem?.mappedExerciseType ?? widget.exercise,
        _simTime,
      );

      final newState = _detector.processFrame(simLandmarks, _simTime);
      _handleDetectorAudioFeedback(newState);

      setState(() {
        _currentLandmarks = simLandmarks;
        _currentImageSize = const Size(1, 1);
        _currentScale = 1.0;
        _exerciseState = newState;
        _framingStatus = 'Sim Demo Active';

        if (_exerciseState.activePhase == 'inflection' || _detector.repCount > 0) {
          _peakWireframeLandmarks = Map.from(simLandmarks);
          _peakWireframeImageSize = const Size(1, 1);
          _peakWireframeScale = 1.0;
        }
      });
    });
  }

  void _handleDetectorAudioFeedback(ExerciseState newState) {
    if (newState.repCount > _exerciseState.repCount) {
      _ttsService.speakReflexCue('${newState.repCount}', force: true);
    } else if (newState.activeFaults.isNotEmpty &&
        (newState.activeFaults.first != _exerciseState.activeFaults.firstOrNull)) {
      final cue = _getVernacularCue(
        newState.activeFaults.first,
        widget.userConsent.preferredLanguage,
      );
      _ttsService.speakReflexCue(cue);
    }
  }

  String _getVernacularCue(String fault, String lang) {
    if (lang == 'hi') {
      if (fault.contains('trunk') || fault.contains('torso')) return 'छाती सीधी रखें!';
      if (fault.contains('knee')) return 'घुटनों को बाहर रखें!';
      if (fault.contains('sag')) return 'पेट को कसें, कमर सीधी रखें!';
      return 'संतुलन बनाए रखें!';
    } else if (lang == 'bn') {
      if (fault.contains('trunk') || fault.contains('torso')) return 'বুক সোজা রাখুন!';
      if (fault.contains('knee')) return 'হাঁটু ভিতরের দিকে ঢুকতে দেবেন না!';
      if (fault.contains('sag')) return 'কোমর সোজা রাখুন!';
      return 'ভারসাম্য বজায় রাখুন!';
    } else if (lang == 'hinglish') {
      if (fault.contains('trunk') || fault.contains('torso')) return 'Chest upright rakhein!';
      if (fault.contains('knee')) return 'Knees ko outwards push karein!';
      if (fault.contains('sag')) return 'Core tight, lumbar straight!';
      return 'Form stable rakhein!';
    }
    if (fault.contains('trunk') || fault.contains('torso')) return 'Keep chest proud!';
    if (fault.contains('knee')) return 'Drive knees outward!';
    if (fault.contains('sag')) return 'Brace core, prevent sag!';
    return 'Hold strong alignment!';
  }

  // --- LEAP FITNESS REST INTERVAL CONTROLS ---
  void _startRest() {
    setState(() {
      _isResting = true;
      _restSecondsRemaining = 20;
    });

    _ttsService.speakReflexCue('Take a rest! Next up: ${widget.exerciseItem?.name ?? widget.exercise.displayName}', force: true);

    _restTimer?.cancel();
    _restTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _isDisposed) {
        timer.cancel();
        return;
      }
      if (_restSecondsRemaining > 1) {
        setState(() => _restSecondsRemaining--);
        if (_restSecondsRemaining == 3) {
          _ttsService.speakReflexCue('3, 2, 1, Go!', force: true);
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
    setState(() {
      _isResting = false;
    });
    _ttsService.speakReflexCue('Start now!', force: true);
  }

  Future<void> _safeStopCamera() async {
    _isDisposed = true;
    _countdownTimer?.cancel();
    _simulationLoopTimer?.cancel();
    _restTimer?.cancel();

    final controller = _cameraController;
    _cameraController = null;

    if (controller != null) {
      try {
        if (controller.value.isStreamingImages) {
          await controller.stopImageStream();
        }
      } catch (_) {}
      try {
        await controller.dispose();
      } catch (_) {}
    }

    _poseService.pause();
    await _ttsService.stop();
  }

  Future<void> _finishSet() async {
    await _safeStopCamera();

    final totalDuration = _simTime > 0.5 ? _simTime : 30.0;
    final userId = await widget.consentService.getOrCreateUserId();
    final isHold = widget.exerciseItem?.isHoldExercise ?? widget.exercise.isHoldExercise;

    final telemetry = SessionTelemetry(
      sessionId: 'sess_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}',
      userId: userId,
      exercise: widget.exerciseItem?.mappedExerciseType ?? widget.exercise,
      totalReps: _detector.repCount,
      durationSeconds: double.parse(totalDuration.toStringAsFixed(1)),
      avgTempoSeconds: double.parse(_detector.avgTempoSeconds.toStringAsFixed(2)),
      holdDurationSeconds: isHold ? _detector.holdSeconds : null,
      swayStabilityScore: _detector is TreePoseDetector
          ? _detector.swayStabilityScore
          : null,
      detectedFaultsSummary: _detector.faultCounts,
      peakRepAngles: _detector.peakAngles,
      keyFrames: _detector.recordedFrames,
      language: widget.userConsent.preferredLanguage,
      coachCode: widget.userConsent.linkedCoachCode,
    );

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => PostSetSummaryScreen(
            telemetry: telemetry,
            peakWireframe: _peakWireframeLandmarks.isNotEmpty ? _peakWireframeLandmarks : _currentLandmarks,
            peakWireframeImageSize: _peakWireframeLandmarks.isNotEmpty
                ? _peakWireframeImageSize
                : _currentImageSize,
            peakWireframeScale: _peakWireframeLandmarks.isNotEmpty
                ? _peakWireframeScale
                : _currentScale,
            userConsent: widget.userConsent,
            consentService: widget.consentService,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _safeStopCamera();
    _imuService.dispose();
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
          // Background Camera or Dark Surface
          if (_isCameraReady && _cameraController != null && _cameraController!.value.isInitialized)
            CameraPreview(_cameraController!)
          else
            Container(
              color: const Color(0xFF0C0E14),
              child: const Center(
                child: Text(
                  'Edge-AI BlazePose RAM Processing\n[Zero Video Recorded]',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white24, fontSize: 13, fontFamily: 'monospace'),
                ),
              ),
            ),

          // 33-point Skeletal Wireframe Overlay
          if (!_isResting)
            CustomPaint(
              painter: SkeletonCustomPainter(
                landmarks: _currentLandmarks,
                activeFaults: _exerciseState.activeFaults,
                isNormalized: true,
                imageSize: _currentImageSize,
                scale: _currentScale,
              ),
            ),

          // Live Skeletal HUD Console
          if (!_isResting)
            SafeArea(
              child: Column(
                children: [
                  AngleArcHud(
                    currentAngle: _exerciseState.currentAngle,
                    repCount: _exerciseState.repCount,
                    holdSeconds: _exerciseState.holdSeconds,
                    isHoldExercise: widget.exerciseItem?.isHoldExercise ?? widget.exercise.isHoldExercise,
                    activeFaults: _exerciseState.activeFaults,
                    imuPitch: _imuPitch,
                    isImuCalibrated: _isImuCalibrated,
                    framingStatus: _isBiomechanicalSimMode ? 'Sim Demo Active' : _framingStatus,
                    activePhase: _exerciseState.activePhase,
                    exerciseName: widget.exerciseItem?.name ?? widget.exercise.displayName,
                    onRestTap: _startRest,
                  ),

                  const Spacer(),

                  // Bottom Action Buttons
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                    child: Row(
                      children: [
                        // Sim / Live Toggle Pill
                        Expanded(
                          child: InkWell(
                            onTap: () {
                              setState(() {
                                _isBiomechanicalSimMode = !_isBiomechanicalSimMode;
                                _currentLandmarks = {};
                                _peakWireframeLandmarks = {};
                                _currentImageSize = const Size(1, 1);
                                _currentScale = 1.0;
                                _peakWireframeImageSize = const Size(1, 1);
                                _peakWireframeScale = 1.0;
                                if (_isBiomechanicalSimMode) {
                                  _framingStatus = 'Sim Demo Active';
                                  _startSimulationStream();
                                } else {
                                  _simulationLoopTimer?.cancel();
                                  _framingStatus = 'Step into View (6–8 ft)';
                                }
                              });
                            },
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                color: KinektTheme.hudOverlayBg,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _isBiomechanicalSimMode ? KinektTheme.leapCyan : Colors.white24,
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    _isBiomechanicalSimMode ? Icons.auto_awesome : Icons.camera_alt_outlined,
                                    size: 16,
                                    color: _isBiomechanicalSimMode ? KinektTheme.leapCyan : Colors.white70,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _isBiomechanicalSimMode ? 'SIM ACTIVE' : 'LIVE CAMERA',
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
                      // Top header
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

                      // +20s Button (Hallmark Leap Fitness Rest Screen feature)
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
                        Text(
                          'Phone: ${_imuPitch.toStringAsFixed(0)}° (Optimal: 75°–100°)',
                          style: const TextStyle(fontSize: 12, color: Colors.white70),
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

  Map<int, Point3D> _generateBiomechanicalSkeleton(ExerciseType exercise, double t) {
    final Map<int, Point3D> lm = {};
    const double cx = 0.50;
    const double cy = 0.45;

    lm[0] = Point3D(cx, cy - 0.28, 0.0);
    lm[11] = Point3D(cx - 0.12, cy - 0.18, 0.0);
    lm[12] = Point3D(cx + 0.12, cy - 0.18, 0.0);
    lm[23] = Point3D(cx - 0.08, cy + 0.05, 0.0);
    lm[24] = Point3D(cx + 0.08, cy + 0.05, 0.0);

    if (exercise == ExerciseType.bodyweightSquat) {
      final cycle = (t % 2.4) / 2.4;
      final depth = (math.sin(cycle * 2 * math.pi - math.pi / 2) + 1) / 2.0;
      final kneeY = cy + 0.22 + (depth * 0.08);
      final kneeXLeft = cx - 0.09 - (depth * 0.02);
      final kneeXRight = cx + 0.09 + (depth * 0.02);

      lm[25] = Point3D(kneeXLeft, kneeY, 0.0);
      lm[26] = Point3D(kneeXRight, kneeY, 0.0);
      lm[27] = Point3D(cx - 0.10, cy + 0.42, 0.0);
      lm[28] = Point3D(cx + 0.10, cy + 0.42, 0.0);

      lm[13] = Point3D(cx - 0.14, cy - 0.05, 0.0);
      lm[14] = Point3D(cx + 0.14, cy - 0.05, 0.0);
      lm[15] = Point3D(cx - 0.14, cy + 0.02, 0.0);
      lm[16] = Point3D(cx + 0.14, cy + 0.02, 0.0);
    } else if (exercise == ExerciseType.plank) {
      lm[11] = Point3D(cx - 0.25, cy - 0.05, 0.0);
      lm[12] = Point3D(cx - 0.25, cy - 0.05, 0.0);
      lm[13] = Point3D(cx - 0.25, cy + 0.15, 0.0);
      lm[14] = Point3D(cx - 0.25, cy + 0.15, 0.0);
      lm[15] = Point3D(cx - 0.25, cy + 0.25, 0.0);
      lm[16] = Point3D(cx - 0.25, cy + 0.25, 0.0);
      lm[23] = Point3D(cx + 0.05, cy - 0.03, 0.0);
      lm[24] = Point3D(cx + 0.05, cy - 0.03, 0.0);
      lm[25] = Point3D(cx + 0.20, cy + 0.02, 0.0);
      lm[26] = Point3D(cx + 0.20, cy + 0.02, 0.0);
      lm[27] = Point3D(cx + 0.35, cy + 0.06, 0.0);
      lm[28] = Point3D(cx + 0.35, cy + 0.06, 0.0);
    } else if (exercise == ExerciseType.warriorIi) {
      lm[13] = Point3D(cx - 0.26, cy - 0.18, 0.0);
      lm[15] = Point3D(cx - 0.40, cy - 0.18, 0.0);
      lm[14] = Point3D(cx + 0.26, cy - 0.18, 0.0);
      lm[16] = Point3D(cx + 0.40, cy - 0.18, 0.0);

      lm[25] = Point3D(cx - 0.18, cy + 0.24, 0.0);
      lm[27] = Point3D(cx - 0.18, cy + 0.44, 0.0);
      lm[26] = Point3D(cx + 0.16, cy + 0.24, 0.0);
      lm[28] = Point3D(cx + 0.26, cy + 0.44, 0.0);
    } else if (exercise == ExerciseType.treePose) {
      lm[13] = Point3D(cx - 0.08, cy - 0.34, 0.0);
      lm[14] = Point3D(cx + 0.08, cy - 0.34, 0.0);
      lm[15] = Point3D(cx - 0.02, cy - 0.42, 0.0);
      lm[16] = Point3D(cx + 0.02, cy - 0.42, 0.0);

      lm[25] = Point3D(cx - 0.04, cy + 0.24, 0.0);
      lm[27] = Point3D(cx - 0.04, cy + 0.44, 0.0);
      lm[26] = Point3D(cx + 0.12, cy + 0.20, 0.0);
      lm[28] = Point3D(cx - 0.02, cy + 0.22, 0.0);
    } else {
      lm[13] = Point3D(cx - 0.16, cy - 0.06, 0.0);
      lm[14] = Point3D(cx + 0.16, cy - 0.06, 0.0);
      lm[15] = Point3D(cx - 0.18, cy + 0.08, 0.0);
      lm[16] = Point3D(cx + 0.18, cy + 0.08, 0.0);
      lm[25] = Point3D(cx - 0.08, cy + 0.24, 0.0);
      lm[26] = Point3D(cx + 0.08, cy + 0.24, 0.0);
      lm[27] = Point3D(cx - 0.09, cy + 0.44, 0.0);
      lm[28] = Point3D(cx + 0.09, cy + 0.44, 0.0);
    }

    return lm;
  }
}
