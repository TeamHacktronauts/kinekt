import 'dart:async';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

import '../core/math/vector_math.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/workout_vision_engine.dart';
import '../widgets/kinetic_ui.dart';
import '../widgets/runtime_debug_sheet.dart';
import '../widgets/skeleton_custom_painter.dart';
import 'post_set_summary_screen.dart';

/// Kinetic Pulse — Live AI Workout HUD.
///
/// Camera viewport with BlazePose skeleton overlay, rep/telemetry bento card,
/// biomechanical safety diagnostics and a full rest-interval screen. All pose
/// detection, TTS and telemetry logic stays in [WorkoutVisionEngine].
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

  int _calibrationCountdown = 3;
  bool _isCalibrating = true;
  Timer? _countdownTimer;

  bool _isResting = false;
  int _restSecondsRemaining = 20;
  Timer? _restTimer;

  bool _showTelemetryCard = true;
  bool _angleGuides = true;
  bool _soundMuted = false;
  int _elapsedSeconds = 0;
  Timer? _sessionTimer;

  ExerciseItem get _exItem =>
      widget.exerciseItem ?? ExerciseCatalog.allExercises.first;

  @override
  void initState() {
    super.initState();
    _visionEngine = WorkoutVisionEngine(
      exercise: widget.exercise,
      exerciseItem: widget.exerciseItem,
      preferredLanguage: widget.userConsent.preferredLanguage,
    );

    _sessionTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() => _elapsedSeconds++);
    });

    _initWorkflow();
  }

  Future<void> _initWorkflow() async {
    await _visionEngine.initialize();

    // Quick single-sentence camera setup & body alignment audio cue on session launch
    _visionEngine.ttsService.speakReflexCue(
      'Place phone upright 2 meters away and step back until your whole body is in frame.',
      force: true,
    );

    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _visionEngine.isDisposed) {
        timer.cancel();
        return;
      }
      if (_calibrationCountdown > 1) {
        setState(() => _calibrationCountdown--);
      } else {
        timer.cancel();
        setState(() => _isCalibrating = false);
        final exName =
            widget.exerciseItem?.displayNameWithSanskrit ?? widget.exercise.displayName;
        _visionEngine.ttsService
            .speakReflexCue('Body aligned! Begin $exName', force: true);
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
      'Take a rest! Next up: ${_exItem.name}',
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
    setState(() => _restSecondsRemaining += 20);
  }

  void _setRestDuration(int seconds) {
    setState(() => _restSecondsRemaining = seconds);
  }

  void _endRest() {
    _restTimer?.cancel();
    _visionEngine.resumeProcessing();
    setState(() => _isResting = false);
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

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PostSetSummaryScreen(
          telemetry: telemetry,
          peakWireframe: _visionEngine.peakWireframeLandmarks.isNotEmpty
              ? _visionEngine.peakWireframeLandmarks
              : _visionEngine.landmarksNotifier.value,
          peakWireframeImageSize:
              _visionEngine.peakWireframeLandmarks.isNotEmpty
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

  @override
  void dispose() {
    _sessionTimer?.cancel();
    _countdownTimer?.cancel();
    _restTimer?.cancel();
    _visionEngine.dispose();
    super.dispose();
  }

  String get _timerText =>
      '${(_elapsedSeconds ~/ 60).toString().padLeft(2, '0')}:${(_elapsedSeconds % 60).toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    if (_isResting) return _buildRestScreen();

    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(streak: 5),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + bottomInset),
            children: [
              _buildSessionHeader(),
              const SizedBox(height: 10),
              _buildVisionPill(),
              const SizedBox(height: 12),
              _buildCameraViewport(),
              const SizedBox(height: 12),
              _buildCameraSetupAndAlignmentCard(),
              const SizedBox(height: 14),
              if (_showTelemetryCard) _buildTelemetryCard(),
              const SizedBox(height: 14),
              _buildUtilityRibbon(),
              const SizedBox(height: 12),
              _buildActions(),
            ],
          ),
          if (_isCalibrating) _buildCalibrationOverlay(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SESSION HEADER
  // ---------------------------------------------------------------------------
  Widget _buildSessionHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: KinektTheme.primaryContainer,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Text(
            _exItem.id,
            style: KinektTheme.labelSm.copyWith(
              color: Colors.white,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Flexible(
                    child: Text(
                      _exItem.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KinektTheme.headlineSm.copyWith(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 3),
                  const Icon(Icons.bolt_rounded,
                      size: 16, color: KinektTheme.primary),
                ],
              ),
              Text(
                _exItem.isHoldExercise
                    ? 'Target • ${_exItem.defaultTarget}'
                    : 'Target • ${_exItem.defaultTarget.replaceAll(RegExp(r'[^0-9]'), '')}x',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        _roundAction(
          icon: Icons.terminal_rounded,
          foreground: KinektTheme.primary,
          onTap: () => RuntimeDebugSheet.show(context),
        ),
        const SizedBox(width: 6),
        _roundAction(
          icon: _soundMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
          foreground: KinektTheme.primary,
          onTap: () {
            setState(() => _soundMuted = !_soundMuted);
            if (_soundMuted) _visionEngine.ttsService.stop();
          },
        ),
        const SizedBox(width: 6),
        _roundAction(
          icon: Icons.pause_rounded,
          background: KinektTheme.secondaryFixed,
          foreground: KinektTheme.onSecondaryFixed,
          onTap: _startRest,
        ),
      ],
    );
  }

  Widget _roundAction({
    required IconData icon,
    required Color foreground,
    Color background = KinektTheme.surfaceContainerLow,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(color: background, shape: BoxShape.circle),
        child: Icon(icon, size: 19, color: foreground),
      ),
    );
  }

  Widget _buildVisionPill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: const BoxDecoration(
              color: KinektTheme.primaryContainer,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'BlazePose 33-Landmark Active',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainer,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '60 FPS',
              style: KinektTheme.labelSm.copyWith(
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _timerText,
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.primary,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CAMERA VIEWPORT
  // ---------------------------------------------------------------------------
  Widget _buildCameraViewport() {
    return AspectRatio(
      aspectRatio: 4 / 5,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _cameraFeed(),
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
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x331A1C20), Colors.transparent, Color(0x991A1C20)],
                  stops: [0, 0.5, 1],
                ),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: ValueListenableBuilder<ExerciseState>(
                valueListenable: _visionEngine.exerciseStateNotifier,
                builder: (context, state, _) {
                  final fault = state.activeFaults.isNotEmpty
                      ? state.activeFaults.first.toUpperCase()
                      : 'EXCELLENT DEPTH • CHEST HIGH';
                  return Center(
                    child: Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                      decoration: BoxDecoration(
                        color: state.activeFaults.isEmpty
                            ? KinektTheme.primaryContainer.withValues(alpha: 0.95)
                            : KinektTheme.secondary.withValues(alpha: 0.95),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_rounded,
                              size: 16, color: Colors.white),
                          const SizedBox(width: 5),
                          Text(
                            fault,
                            style: KinektTheme.labelSm.copyWith(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            if (_angleGuides) ...[
              Positioned(
                right: 10,
                top: 120,
                child: _hudCallout(
                  title: 'Hip Hinge',
                  value: '48°',
                  subtitle: 'Neutral Spine',
                  alignEnd: true,
                ),
              ),
              Positioned(
                left: 10,
                bottom: 66,
                child: ValueListenableBuilder<ExerciseState>(
                  valueListenable: _visionEngine.exerciseStateNotifier,
                  builder: (context, state, _) {
                    return _hudCallout(
                      title: 'Knee Flexion',
                      value: '${state.currentAngle.toInt()}°',
                      subtitle:
                          '/ ${_exItem.minTriggerAngle.toInt()}°-${_exItem.maxTriggerAngle.toInt()}°',
                      footer: 'Optimal Depth Target',
                      highlight: true,
                    );
                  },
                ),
              ),
            ],
            Positioned(
              left: 10,
              right: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(
                  color: KinektTheme.inverseSurface.withValues(alpha: 0.82),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.graphic_eq_rounded,
                        size: 18, color: KinektTheme.primaryFixed),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        _soundMuted
                            ? 'Voice AI muted'
                            : '"Drive through your heels, knees tracking toes perfectly."',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KinektTheme.bodySm.copyWith(
                          color: KinektTheme.inverseOnSurface,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Voice AI',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.primaryFixed,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.4,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CAMERA SETUP & BODY ALIGNMENT CARD (Below Camera HUD)
  // ---------------------------------------------------------------------------
  Widget _buildCameraSetupAndAlignmentCard() {
    return ValueListenableBuilder<Map<int, Point3D>>(
      valueListenable: _visionEngine.landmarksNotifier,
      builder: (context, landmarks, _) {
        final bool isBodyVisible = landmarks.length >= 15;
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: KinektTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isBodyVisible
                  ? const Color(0xFF34A853).withValues(alpha: 0.6)
                  : KinektTheme.outlineVariant,
              width: isBodyVisible ? 1.5 : 1.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x08000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: isBodyVisible
                          ? const Color(0xFFE6F4EA)
                          : const Color(0xFFFEF7E0),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isBodyVisible
                              ? Icons.check_circle_rounded
                              : Icons.info_outline_rounded,
                          size: 13,
                          color: isBodyVisible
                              ? const Color(0xFF137333)
                              : const Color(0xFFB06000),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          isBodyVisible
                              ? 'BODY ALIGNED & READY'
                              : 'POSITIONING IN PROGRESS',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                            color: isBodyVisible
                                ? const Color(0xFF137333)
                                : const Color(0xFFB06000),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      _visionEngine.ttsService.speakReflexCue(
                        'Place phone upright 2 meters away and step back until your whole body is in frame.',
                        force: true,
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                      decoration: BoxDecoration(
                        color: KinektTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.volume_up_rounded,
                              size: 13, color: KinektTheme.primary),
                          SizedBox(width: 4),
                          Text(
                            'Play Audio',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: KinektTheme.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              // Camera Setup Message
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.phone_android_rounded,
                      size: 16, color: Color(0xFF0066FF)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Place your phone upright 2 meters away at waist level for an optimal angle.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Body Alignment Message
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.accessibility_new_rounded,
                      size: 16, color: Color(0xFF00875A)),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Step back until your head, torso, and feet are completely visible inside the camera frame.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E293B),
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _cameraFeed() {
    return ValueListenableBuilder<bool>(
      valueListenable: _visionEngine.isCameraReadyNotifier,
      builder: (context, isCameraReady, _) {
        final controller = _visionEngine.cameraController;
        if (isCameraReady && controller != null && controller.value.isInitialized) {
          final previewSize = controller.value.previewSize;
          Widget preview = CameraPreview(controller);
          if (previewSize != null) {
            preview = FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: previewSize.height,
                height: previewSize.width,
                child: preview,
              ),
            );
          }
          return preview;
        }
        return KineticNetworkImage(
          url: KineticImages.hudSquat,
          fit: BoxFit.cover,
          borderRadius: BorderRadius.zero,
          fallbackIcon: Icons.accessibility_new_rounded,
        );
      },
    );
  }

  Widget _hudCallout({
    required String title,
    required String value,
    required String subtitle,
    String? footer,
    bool alignEnd = false,
    bool highlight = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: KinektTheme.inverseSurface.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.primaryFixed,
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: KinektTheme.headlineSm.copyWith(
                  color: highlight
                      ? KinektTheme.primaryFixed
                      : KinektTheme.inverseOnSurface,
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (highlight) ...[
                const SizedBox(width: 3),
                Text(
                  subtitle,
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.surfaceDim,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ],
          ),
          if (!highlight)
            Text(
              subtitle,
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.surfaceDim,
                fontSize: 8,
              ),
            ),
          if (footer != null)
            Text(
              footer,
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.primaryFixedDim,
                fontSize: 8,
              ),
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TELEMETRY BENTO CARD
  // ---------------------------------------------------------------------------
  Widget _buildTelemetryCard() {
    return ValueListenableBuilder<ExerciseState>(
      valueListenable: _visionEngine.exerciseStateNotifier,
      builder: (context, state, _) {
        final target = _exItem.isHoldExercise ? 45 : 15;
        final progress = target == 0
            ? 0.0
            : (state.repCount / target).clamp(0.0, 1.0);
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: KinektTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(color: Color(0x0D182646), blurRadius: 16, offset: Offset(0, 4)),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    flex: 6,
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: KinektTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          KineticProgressRing(
                            progress: progress,
                            center: '${state.repCount}',
                            size: 54,
                            strokeWidth: 3.5,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'TARGET REPS',
                                  style: KinektTheme.labelSm.copyWith(
                                    color: KinektTheme.onSurfaceVariant,
                                    fontSize: 8.5,
                                    letterSpacing: 0.6,
                                  ),
                                ),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      '${state.repCount}',
                                      style: KinektTheme.statCounter.copyWith(
                                        fontSize: 24,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(width: 3),
                                    Text(
                                      '/ $target',
                                      style: KinektTheme.bodySm.copyWith(
                                        color: KinektTheme.onSurfaceVariant,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 6,
                    child: Column(
                      children: [
                        _miniMetric(
                          icon: Icons.speed_rounded,
                          label: 'Tempo',
                          value: '2.1s',
                        ),
                        const SizedBox(height: 6),
                        _miniMetric(
                          icon: Icons.verified_rounded,
                          label: 'Accuracy',
                          value: '96%',
                          valueColor: KinektTheme.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LIVE SAFETY DIAGNOSTICS',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 5),
                    _safetyRow(
                      'Knee Valgus (Inward cave)',
                      state.activeFaults.any((f) => f.toLowerCase().contains('valgus'))
                          ? 'Correct'
                          : 'Safe Track',
                    ),
                    _safetyRow(
                      'Lumbar Posture',
                      state.activeFaults.any((f) => f.toLowerCase().contains('back') ||
                              f.toLowerCase().contains('lumbar'))
                          ? 'Brace Core'
                          : 'Neutral Arc',
                    ),
                    _safetyRow('Heel Ground Contact', '100% Planted'),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _miniMetric({
    required IconData icon,
    required String label,
    required String value,
    Color valueColor = KinektTheme.onSurface,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Icon(icon, size: 16, color: KinektTheme.primary),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              label,
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.onSurfaceVariant,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Text(
            value,
            style: KinektTheme.labelMd.copyWith(
              color: valueColor,
              fontWeight: FontWeight.w800,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _safetyRow(String label, String status) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          const Icon(Icons.check_circle_rounded,
              size: 14, color: KinektTheme.primary),
          const SizedBox(width: 5),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: KinektTheme.bodySm.copyWith(
                color: KinektTheme.onSurface,
                fontSize: 10,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              status,
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.primary,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // UTILITY RIBBON & ACTIONS
  // ---------------------------------------------------------------------------
  Widget _buildUtilityRibbon() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _utilityToggle(
            icon: Icons.straighten_rounded,
            label: 'Angle Guides',
            active: _angleGuides,
            onTap: () => setState(() => _angleGuides = !_angleGuides),
          ),
          Container(
            width: 1,
            height: 12,
            color: KinektTheme.surfaceDim,
          ),
          _utilityToggle(
            icon: Icons.analytics_rounded,
            label: 'Telemetry',
            active: _showTelemetryCard,
            onTap: () =>
                setState(() => _showTelemetryCard = !_showTelemetryCard),
          ),
        ],
      ),
    );
  }

  Widget _utilityToggle({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    final color = active ? KinektTheme.primary : KinektTheme.onSurfaceVariant;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: KinektTheme.labelSm.copyWith(
                color: color,
                fontSize: 9,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 54,
            child: FilledButton.icon(
              onPressed: _startRest,
              style: FilledButton.styleFrom(
                backgroundColor: KinektTheme.primaryContainer,
                shape: const StadiumBorder(),
              ),
              icon: const Icon(Icons.check_circle_rounded, size: 20),
              label: Text(
                _exItem.isHoldExercise ? 'REST INTERVAL' : 'DONE (START REST)',
                style: KinektTheme.labelLg.copyWith(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        KineticIconCircle(
          icon: Icons.skip_next_rounded,
          background: KinektTheme.surfaceContainerHigh,
          foreground: KinektTheme.onSurface,
          size: 54,
          iconSize: 24,
          onTap: _finishSet,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // CALIBRATION OVERLAY
  // ---------------------------------------------------------------------------
  Widget _buildCalibrationOverlay() {
    return IgnorePointer(
      child: Container(
        color: Colors.black.withValues(alpha: 0.35),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 20),
          decoration: BoxDecoration(
            color: KinektTheme.surfaceContainerLowest.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: KinektTheme.primaryContainer, width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x330056F6), blurRadius: 28, offset: Offset(0, 8)),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$_calibrationCountdown',
                style: KinektTheme.timerDisplay.copyWith(
                  fontSize: 56,
                  color: KinektTheme.primaryContainer,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'GET READY!',
                style: KinektTheme.labelLg.copyWith(
                  color: KinektTheme.primary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.4,
                ),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<double>(
                valueListenable: _visionEngine.imuPitchNotifier,
                builder: (context, pitch, _) {
                  return Text(
                    'Phone: ${pitch.toStringAsFixed(0)}° (Optimal: 75°–100°)',
                    style: KinektTheme.bodySm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // REST INTERVAL SCREEN
  // ---------------------------------------------------------------------------
  Widget _buildRestScreen() {
    final next = _exItem;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(streak: 5),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, 28 + bottomInset),
        children: [
          _buildNextExerciseCard(next),
          const SizedBox(height: 10),
          _buildRestCountdownCard(next),
          const SizedBox(height: 10),
          _buildRestActivationCard(next),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton.icon(
                onPressed: () => setState(() => _soundMuted = !_soundMuted),
                style: TextButton.styleFrom(
                  foregroundColor: KinektTheme.onSurfaceVariant,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: Icon(
                  _soundMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                  size: 17,
                ),
                label: Text(
                  'Coach Voice: ${_soundMuted ? 'Off' : 'On'}',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _endRest,
                style: TextButton.styleFrom(
                  foregroundColor: KinektTheme.onSurfaceVariant,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
                icon: const Icon(Icons.pause_circle_rounded, size: 17),
                label: Text(
                  'Pause Workout',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNextExerciseCard(ExerciseItem ex) {
    return Container(
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 12, offset: Offset(0, 3)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 190,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [KinektTheme.surfaceContainerLow, KinektTheme.surfaceContainerLowest],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 34, 28, 24),
                  child: KineticNetworkImage(
                    url: KineticImages.restBicycle,
                    fit: BoxFit.contain,
                    borderRadius: BorderRadius.zero,
                    fallbackIcon: Icons.accessibility_new_rounded,
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerLowest.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: KinektTheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          'NEXT 2 / 16',
                          style: KinektTheme.labelSm.copyWith(
                            color: KinektTheme.primaryContainer,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerLowest.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bolt_rounded,
                            size: 14, color: KinektTheme.primaryContainer),
                        const SizedBox(width: 2),
                        Text(
                          'Level ${ex.difficulty.level}',
                          style: KinektTheme.labelSm.copyWith(
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 10,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: KinektTheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.videocam_rounded,
                            size: 12, color: KinektTheme.primary),
                        const SizedBox(width: 3),
                        Text(
                          'BlazePose AI Ready',
                          style: KinektTheme.labelSm.copyWith(
                            color: KinektTheme.primary,
                            fontSize: 8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              ex.name.toUpperCase(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KinektTheme.headlineSm.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Icon(Icons.info_outline_rounded,
                              size: 16, color: KinektTheme.onSurfaceVariant),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: KinektTheme.primaryFixed,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              '${ex.id} • Core',
                              style: KinektTheme.labelSm.copyWith(
                                color: KinektTheme.primaryContainer,
                                fontSize: 8.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              kineticClean(ex.defaultTarget),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KinektTheme.bodySm.copyWith(
                                color: KinektTheme.onSurfaceVariant,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '× 16',
                      style: KinektTheme.headlineMd.copyWith(
                        color: KinektTheme.primaryContainer,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'REPS',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 8,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRestCountdownCard(ExerciseItem ex) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [KinektTheme.primaryContainer, KinektTheme.primary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x330056F6), blurRadius: 20, offset: Offset(0, 6)),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.favorite_rounded,
                    size: 15, color: KinektTheme.secondaryFixedDim),
                const SizedBox(width: 5),
                Text(
                  'Recovery HR: ',
                  style: KinektTheme.labelSm.copyWith(
                    color: Colors.white,
                    fontSize: 9.5,
                  ),
                ),
                Text(
                  '118 bpm',
                  style: KinektTheme.labelSm.copyWith(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  width: 3,
                  height: 3,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.4),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Good pacing',
                  style: KinektTheme.labelSm.copyWith(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'REST',
            style: KinektTheme.headlineSm.copyWith(
              color: KinektTheme.onPrimary.withValues(alpha: 0.8),
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 2.4,
            ),
          ),
          Text(
            '00:${_restSecondsRemaining.toString().padLeft(2, '0')}',
            style: KinektTheme.timerDisplay.copyWith(
              color: Colors.white,
              fontSize: 58,
              fontWeight: FontWeight.w900,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          InkWell(
            onTap: _openRestPicker,
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    'Edit Rest Time',
                    style: KinektTheme.labelSm.copyWith(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.tips_and_updates_rounded,
                    size: 19, color: KinektTheme.tertiaryFixed),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'FORM CUE FOR NEXT SET',
                        style: KinektTheme.labelSm.copyWith(
                          color: Colors.white.withValues(alpha: 0.7),
                          fontSize: 8,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Keep lower back flat against mat. Exhale on curl up, hold 1s at peak.',
                        style: KinektTheme.bodySm.copyWith(
                          color: Colors.white,
                          fontSize: 10.5,
                          height: 1.35,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    onPressed: _addRestTime,
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    icon: const Icon(Icons.more_time_rounded, size: 19),
                    label: Text(
                      '+20s',
                      style: KinektTheme.labelLg.copyWith(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: SizedBox(
                  height: 52,
                  child: FilledButton(
                    onPressed: _endRest,
                    style: FilledButton.styleFrom(
                      backgroundColor: KinektTheme.surfaceContainerLowest,
                      foregroundColor: KinektTheme.primaryContainer,
                      shape: const StadiumBorder(),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Skip',
                          style: KinektTheme.labelLg.copyWith(
                            color: KinektTheme.primaryContainer,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.arrow_forward_rounded,
                            size: 18, color: KinektTheme.primaryContainer),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _openRestPicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 26),
        decoration: const BoxDecoration(
          color: KinektTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Edit Rest Time',
                style: KinektTheme.headlineSm.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [15, 20, 30, 45].map((seconds) {
                final selected = _restSecondsRemaining == seconds;
                return GestureDetector(
                  onTap: () {
                    _setRestDuration(seconds);
                    Navigator.of(ctx).pop();
                  },
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: selected
                          ? KinektTheme.primaryContainer
                          : KinektTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${seconds}s',
                      style: KinektTheme.labelMd.copyWith(
                        color: selected ? Colors.white : KinektTheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRestActivationCard(ExerciseItem ex) {
    final muscles = ex.targetMuscles.isEmpty
        ? const ['Rectus Abdominis (Primary)', 'Internal & External Obliques']
        : ex.targetMuscles.take(3).toList();
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 12, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.fitness_center_rounded,
                  size: 20, color: KinektTheme.primaryContainer),
              const SizedBox(width: 7),
              Text('Target Activation',
                  style: KinektTheme.headlineSm.copyWith(fontSize: 16)),
              const Spacer(),
              Text(
                'BlazePose Active Tracking',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 8.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (int i = 0; i < muscles.length; i++)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                  decoration: BoxDecoration(
                    color: i == 0
                        ? KinektTheme.primary.withValues(alpha: 0.1)
                        : KinektTheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == 0
                              ? KinektTheme.primaryContainer
                              : KinektTheme.outline,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        kineticClean(
                          i == 0 ? '${muscles[i]} (Primary)' : muscles[i],
                        ),
                        style: KinektTheme.labelSm.copyWith(
                          color: i == 0
                              ? KinektTheme.primaryContainer
                              : KinektTheme.onSurfaceVariant,
                          fontSize: 8.5,
                          fontWeight: i == 0 ? FontWeight.w600 : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: KinektTheme.primary.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_front_rounded,
                      size: 17, color: KinektTheme.primaryContainer),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Phone Alignment',
                          style: KinektTheme.labelMd.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          )),
                      Text(
                        'Side-angle 45° view recommended',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KinektTheme.bodySm.copyWith(
                          color: KinektTheme.onSurfaceVariant,
                          fontSize: 9,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle_rounded,
                    size: 19, color: KinektTheme.primaryContainer),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
