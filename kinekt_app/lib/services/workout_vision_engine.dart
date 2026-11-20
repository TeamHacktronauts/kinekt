import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Size;
import 'package:flutter/services.dart' show DeviceOrientation;
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../core/exercises/exercise_detector.dart';
import '../core/exercises/generic_rule_detector.dart';
import '../core/exercises/jumping_jacks_detector.dart';
import '../core/exercises/lunge_detector.dart';
import '../core/exercises/plank_detector.dart';
import '../core/exercises/pushup_detector.dart';
import '../core/exercises/squat_detector.dart';
import '../core/exercises/tree_pose_detector.dart';
import '../core/exercises/warrior_ii_detector.dart';
import '../core/math/nv21_converter.dart';
import '../core/math/vector_math.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import 'imu_calibration_service.dart';
import 'pose_detector_service.dart';
import 'runtime_log_service.dart';
import 'tts_service.dart';

/// Clean Biomechanics & Vision Engine for Kinekt.
///
/// Encapsulates:
/// 1. Camera lifecycle & frame streaming
/// 2. Google ML Kit BlazePose 33-joint extraction in volatile RAM
/// 3. OneEuro / SubjectLock coordinate filtering
/// 4. Exercise state machine (rep counts, angles, fault detections)
/// 5. Biomechanical offline simulation mode
/// 6. Vernacular audio reflex feedback
///
/// Pure separation of AI/ML concerns from the UI layer.
class WorkoutVisionEngine {
  ExerciseType exercise;
  ExerciseItem? exerciseItem;
  final String preferredLanguage;

  late ExerciseDetector _detector;
  final PoseDetectorService _poseService = PoseDetectorService();
  final ImuCalibrationService _imuService = ImuCalibrationService();
  final TtsService _ttsService = TtsService();

  CameraController? _cameraController;
  bool _isProcessingFrame = false;
  bool _isDisposed = false;
  bool _isPaused = false;

  // Reactive State Notifiers for UI to observe
  final ValueNotifier<Map<int, Point3D>> landmarksNotifier = ValueNotifier({});
  final ValueNotifier<ExerciseState> exerciseStateNotifier = ValueNotifier(const ExerciseState());
  final ValueNotifier<String> framingNotifier = ValueNotifier('Step into View (6–8 ft)');
  final ValueNotifier<bool> isCameraReadyNotifier = ValueNotifier(false);
  final ValueNotifier<bool> isBiomechanicalSimNotifier = ValueNotifier(false);
  final ValueNotifier<double> imuPitchNotifier = ValueNotifier(90.0);
  final ValueNotifier<bool> isImuCalibratedNotifier = ValueNotifier(true);

  // Peak wireframe state for post-set audit card
  Map<int, Point3D> peakWireframeLandmarks = {};
  Size peakWireframeImageSize = const Size(1, 1);
  double peakWireframeScale = 1.0;

  Size currentImageSize = const Size(1, 1);
  double currentScale = 1.0;

  Timer? _simulationLoopTimer;
  double _simTime = 0.0;
  StreamSubscription? _imuSubscription;
  int _debugFrameCount = 0;
  double _lastDebugFpsTime = 0.0;

  static const Map<DeviceOrientation, int> _deviceOrientationRotations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  WorkoutVisionEngine({
    required this.exercise,
    this.exerciseItem,
    required this.preferredLanguage,
  }) {
    _initDetector();
  }

  ExerciseDetector get detector => _detector;
  CameraController? get cameraController => _cameraController;
  TtsService get ttsService => _ttsService;
  bool get isDisposed => _isDisposed;
  double get totalDuration => _simTime > 0.5 ? _simTime : 30.0;

  void _initDetector() {
    if (exerciseItem != null) {
      final item = exerciseItem!;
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

    switch (exercise) {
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

  /// Initializes hardware sensors, TTS, and camera pipeline
  Future<void> initialize() async {
    RuntimeLogService().log('SYSTEM', 'Initializing WorkoutVisionEngine for ${exercise.displayName} (Vernacular: $preferredLanguage)');
    await _ttsService.init(preferredLanguage);

    _imuService.startCalibration();
    _imuSubscription = _imuService.stateStream.listen((imu) {
      if (!_isDisposed) {
        imuPitchNotifier.value = imu.pitch;
        isImuCalibratedNotifier.value = imu.isUpright;
      }
    });

    await _startPosePipeline();
  }

  Future<void> _startPosePipeline() async {
    _poseService.initialize();
    RuntimeLogService().log('BLAZEPOSE', 'ML Kit BlazePose initialized (Stream mode, volatile RAM)');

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
        if (!_isDisposed) {
          _cameraController = controller;
          isCameraReadyNotifier.value = true;
          RuntimeLogService().log('SYSTEM', 'Camera controller ready: ${frontCamera.name} (NV21, Medium)');
          _startCameraStream();
          return;
        } else {
          await controller.dispose();
        }
      }
    } catch (e) {
      RuntimeLogService().log('SYSTEM', 'Camera init exception: $e', level: LogLevel.error);
    }
  }

  void _startCameraStream() {
    final controller = _cameraController;
    if (controller == null) return;

    controller.startImageStream((CameraImage image) async {
      if (_isProcessingFrame || _isDisposed || isBiomechanicalSimNotifier.value || _isPaused) {
        return;
      }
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
        if (_isDisposed) return;

        if (result.status == PoseFrameStatus.ok && result.landmarks.isNotEmpty) {
          _debugFrameCount++;
          if (timestampSeconds - _lastDebugFpsTime >= 2.0) {
            final fps = _debugFrameCount / (timestampSeconds - _lastDebugFpsTime);
            RuntimeLogService().log(
              'BLAZEPOSE',
              'Tracking 33 landmarks @ ${fps.toStringAsFixed(1)} FPS (Angle: ${exerciseStateNotifier.value.currentAngle.toStringAsFixed(0)}°)',
              level: LogLevel.info,
            );
            _debugFrameCount = 0;
            _lastDebugFpsTime = timestampSeconds;
          }

          final newState = _detector.processFrame(result.landmarks, timestampSeconds);
          _handleDetectorAudioFeedback(newState);

          currentImageSize = result.imageSize;
          currentScale = result.scale;
          landmarksNotifier.value = result.landmarks;
          exerciseStateNotifier.value = newState;
          framingNotifier.value = result.framingMessage;

          if (newState.activePhase == 'inflection' ||
              newState.activePhase == 'hold' ||
              _detector.repCount > 0) {
            peakWireframeLandmarks = Map.from(result.landmarks);
            peakWireframeImageSize = result.imageSize;
            peakWireframeScale = result.scale;
          }
        } else {
          framingNotifier.value = result.framingMessage.isNotEmpty
              ? result.framingMessage
              : 'Step into View (6–8 ft)';
        }
      } catch (e) {
        debugPrint('Pose pipeline frame processing exception: $e');
      } finally {
        _isProcessingFrame = false;
      }
    });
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

  /// Toggle Biomechanical Offline Simulation Mode
  void toggleSimulationMode() {
    final next = !isBiomechanicalSimNotifier.value;
    isBiomechanicalSimNotifier.value = next;
    landmarksNotifier.value = {};
    peakWireframeLandmarks = {};
    currentImageSize = const Size(1, 1);
    currentScale = 1.0;
    peakWireframeImageSize = const Size(1, 1);
    peakWireframeScale = 1.0;

    if (next) {
      framingNotifier.value = 'Sim Demo Active';
      _startSimulationStream();
    } else {
      _simulationLoopTimer?.cancel();
      framingNotifier.value = 'Step into View (6–8 ft)';
    }
  }

  void _startSimulationStream() {
    _simulationLoopTimer?.cancel();
    _simTime = 0.0;

    _simulationLoopTimer = Timer.periodic(const Duration(milliseconds: 50), (timer) {
      if (_isDisposed || !isBiomechanicalSimNotifier.value || _isPaused) {
        timer.cancel();
        return;
      }

      _simTime += 0.05;
      final targetExercise = exerciseItem?.mappedExerciseType ?? exercise;
      final simLandmarks = _generateBiomechanicalSkeleton(targetExercise, _simTime);

      final newState = _detector.processFrame(simLandmarks, _simTime);
      _handleDetectorAudioFeedback(newState);

      currentImageSize = const Size(1, 1);
      currentScale = 1.0;
      landmarksNotifier.value = simLandmarks;
      exerciseStateNotifier.value = newState;
      framingNotifier.value = 'Sim Demo Active';

      if (newState.activePhase == 'inflection' || _detector.repCount > 0) {
        peakWireframeLandmarks = Map.from(simLandmarks);
        peakWireframeImageSize = const Size(1, 1);
        peakWireframeScale = 1.0;
      }
    });
  }

  void pauseProcessing() {
    _isPaused = true;
  }

  void resumeProcessing() {
    _isPaused = false;
  }

  void _handleDetectorAudioFeedback(ExerciseState newState) {
    final oldState = exerciseStateNotifier.value;
    if (newState.repCount > oldState.repCount) {
      _ttsService.speakReflexCue('${newState.repCount}', force: true);
      RuntimeLogService().log(
        'BIOMECHANICS',
        'Rep #${newState.repCount} complete! Angle: ${newState.currentAngle.toStringAsFixed(1)}°',
        level: LogLevel.success,
      );
    } else if (newState.activeFaults.isNotEmpty &&
        (newState.activeFaults.first != oldState.activeFaults.firstOrNull)) {
      final cue = _getVernacularCue(newState.activeFaults.first, preferredLanguage);
      _ttsService.speakReflexCue(cue);
      RuntimeLogService().log(
        'FAULT',
        'Fault triggered: "${newState.activeFaults.first}" -> Sticks RED + Dotted Alignment Guide shown',
        level: LogLevel.warning,
      );
      RuntimeLogService().log(
        'TTS',
        'Reflex cue spoken: "$cue" ($preferredLanguage)',
        level: LogLevel.info,
      );
    }
  }

  String _getVernacularCue(String fault, String lang) {
    if (lang == 'hi') {
      if (fault.contains('trunk') || fault.contains('torso')) return 'छाती सीधी रखें!';
      if (fault.contains('knee')) return 'घुटनों को बाहर रखें!';
      if (fault.contains('sag')) return 'पेट को कसें, कमर सीधी रखें!';
      return 'संतুলन बनाए रखें!';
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

  /// Switch exercise in an ongoing workout routine without restarting camera
  void switchExercise(ExerciseItem newItem) {
    exerciseItem = newItem;
    exercise = newItem.mappedExerciseType;
    _initDetector();
    exerciseStateNotifier.value = const ExerciseState();
    peakWireframeLandmarks.clear();
    RuntimeLogService().log('SYSTEM', 'Switched exercise detector to: ${newItem.name} (${newItem.id})');
  }

  /// Builds the 2KB SessionTelemetry object adhering to zero-video architecture
  SessionTelemetry buildSessionTelemetry({
    required String userId,
    String? coachCode,
  }) {
    final isHold = exerciseItem?.isHoldExercise ?? exercise.isHoldExercise;
    final activeWireframe = peakWireframeLandmarks.isNotEmpty
        ? peakWireframeLandmarks
        : landmarksNotifier.value;

    return SessionTelemetry(
      sessionId: 'sess_${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}',
      userId: userId,
      exercise: exerciseItem?.mappedExerciseType ?? exercise,
      totalReps: _detector.repCount,
      durationSeconds: double.parse(totalDuration.toStringAsFixed(1)),
      avgTempoSeconds: double.parse(_detector.avgTempoSeconds.toStringAsFixed(2)),
      holdDurationSeconds: isHold ? _detector.holdSeconds : null,
      swayStabilityScore: _detector is TreePoseDetector
          ? (_detector as TreePoseDetector).swayStabilityScore
          : null,
      detectedFaultsSummary: _detector.faultCounts,
      peakRepAngles: _detector.peakAngles,
      peakSkeletonLandmarks: activeWireframe.isNotEmpty
          ? SessionTelemetry.landmarksToJson(activeWireframe)
          : null,
      keyFrames: _detector.recordedFrames,
      language: preferredLanguage,
      coachCode: coachCode,
    );
  }

  /// Stop camera and sensors safely to release RAM
  Future<void> stop() async {
    _isDisposed = true;
    _simulationLoopTimer?.cancel();
    await _imuSubscription?.cancel();
    _imuSubscription = null;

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

  void dispose() {
    stop();
    _imuService.dispose();
    landmarksNotifier.dispose();
    exerciseStateNotifier.dispose();
    framingNotifier.dispose();
    isCameraReadyNotifier.dispose();
    isBiomechanicalSimNotifier.dispose();
    imuPitchNotifier.dispose();
    isImuCalibratedNotifier.dispose();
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
