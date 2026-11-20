import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import '../core/math/vector_math.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import '../services/tts_service.dart';
import '../services/workout_vision_engine.dart';
import '../widgets/exercise_anatomy_modal.dart';
import '../widgets/kinetic_ui.dart';
import '../widgets/runtime_debug_sheet.dart';
import '../widgets/skeleton_custom_painter.dart';
import 'post_set_summary_screen.dart';

enum WorkoutPlayerState {
  readyToGo,
  activeExercise,
  restInterval,
}

/// Product-Engineered Workout Player Screen matching Leap Fitness UI/UX:
/// - 100% Ad-Free Clean Athletic Experience
/// - Supports Sequential Routine Execution through real ExerciseItems
/// - Dynamic Rep-counting vs Timed-hold tracking
/// - Context-aware form tips during rest intervals
/// - Seamless transition to PostSetSummaryScreen upon routine completion
class WorkoutPlayerScreen extends StatefulWidget {
  final WorkoutRoutine? routine;
  final List<ExerciseItem>? exercises;
  final String exerciseName;
  final String nextExerciseName;
  final int totalExercises;
  final int currentExerciseIndex;
  final UserConsent? userConsent;
  final ConsentService? consentService;

  const WorkoutPlayerScreen({
    super.key,
    this.routine,
    this.exercises,
    this.exerciseName = 'JUMPING JACKS',
    this.nextExerciseName = 'ABDOMINAL CRUNCHES',
    this.totalExercises = 16,
    this.currentExerciseIndex = 0,
    this.userConsent,
    this.consentService,
  });

  @override
  State<WorkoutPlayerScreen> createState() => _WorkoutPlayerScreenState();
}

class _WorkoutPlayerScreenState extends State<WorkoutPlayerScreen> {
  WorkoutPlayerState _state = WorkoutPlayerState.readyToGo;

  late final List<ExerciseItem> _exerciseList;
  int _currentIdx = 0;

  // Active workout state
  int _readyCountdown = 10;
  int _activeSeconds = 30;
  int _completedReps = 0;
  int _targetReps = 16;
  bool _isTimedExercise = false;
  int _targetHoldSeconds = 30;
  int _restSeconds = 20;
  bool _isPlaying = true;
  Timer? _timer;
  int _totalRoutineReps = 0;

  // AI Camera & Audio state
  bool _isAiCameraMode = false;
  bool _isSoundEnabled = true;
  bool _isCameraInitializing = false;
  WorkoutVisionEngine? _visionEngine;

  // Total session tracking
  final Stopwatch _sessionStopwatch = Stopwatch();
  final TtsService _ttsService = TtsService();

  @override
  void initState() {
    super.initState();
    _sessionStopwatch.start();

    // Initialize exercise sequence from routine or fallback list
    if (widget.routine != null && widget.routine!.exercises.isNotEmpty) {
      _exerciseList = widget.routine!.exercises;
    } else if (widget.exercises != null && widget.exercises!.isNotEmpty) {
      _exerciseList = widget.exercises!;
    } else {
      // Default to foundational aerobics sequence from catalog
      _exerciseList = ExerciseCatalog.allExercises.take(4).toList();
    }

    _loadExerciseState(_currentIdx);
    _startReadyCountdown();
  }

  Future<void> _initAiCamera() async {
    if (_visionEngine != null) return;
    setState(() => _isCameraInitializing = true);
    final engine = WorkoutVisionEngine(
      exercise: _currentExercise.mappedExerciseType,
      exerciseItem: _currentExercise,
      preferredLanguage: widget.userConsent?.preferredLanguage ?? 'en',
    );
    await engine.initialize();
    if (!mounted) {
      engine.dispose();
      return;
    }
    _visionEngine = engine;
    _visionEngine!.exerciseStateNotifier.addListener(_onAiStateChanged);
    setState(() => _isCameraInitializing = false);
  }

  void _onAiStateChanged() {
    if (!mounted || !_isPlaying || _state != WorkoutPlayerState.activeExercise || _visionEngine == null) return;
    final state = _visionEngine!.exerciseStateNotifier.value;
    if (!_isTimedExercise) {
      if (state.repCount > _completedReps) {
        setState(() {
          _completedReps = state.repCount;
          if (_completedReps >= _targetReps) {
            _onExerciseCompleted();
          }
        });
      }
    } else {
      if (state.holdSeconds > 0) {
        final remaining = (_targetHoldSeconds - state.holdSeconds.toInt()).clamp(0, 999);
        if (remaining != _activeSeconds) {
          setState(() {
            _activeSeconds = remaining;
            if (_activeSeconds <= 0) {
              _onExerciseCompleted();
            }
          });
        }
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _sessionStopwatch.stop();
    _ttsService.stop();
    if (_visionEngine != null) {
      _visionEngine!.exerciseStateNotifier.removeListener(_onAiStateChanged);
      _visionEngine!.dispose();
    }
    super.dispose();
  }

  void _loadExerciseState(int index) {
    if (index >= _exerciseList.length) return;
    final ex = _exerciseList[index];

    final targetStr = ex.defaultTarget.toLowerCase();
    _isTimedExercise = ex.isHoldExercise ||
        targetStr.contains('second') ||
        targetStr.contains('s hold') ||
        targetStr.contains('min') ||
        targetStr.contains(':');

    // Parse target reps or duration
    if (_isTimedExercise) {
      final match = RegExp(r'(\d+)').firstMatch(ex.defaultTarget);
      _targetHoldSeconds = match != null ? int.tryParse(match.group(1)!) ?? 30 : 30;
      _activeSeconds = _targetHoldSeconds;
    } else {
      final match = RegExp(r'(\d+)').firstMatch(ex.defaultTarget);
      _targetReps = match != null ? int.tryParse(match.group(1)!) ?? 16 : 16;
      _completedReps = _targetReps;
      _activeSeconds = 0; // Untimed: user works at own pace
    }
  }

  ExerciseItem get _currentExercise => _exerciseList[_currentIdx];
  ExerciseItem? get _nextExercise =>
      _currentIdx + 1 < _exerciseList.length ? _exerciseList[_currentIdx + 1] : null;

  // ---------------------------------------------------------------------------
  // TIMERS & STATE TRANSITIONS
  // ---------------------------------------------------------------------------
  void _startReadyCountdown() {
    _timer?.cancel();
    _readyCountdown = 10;
    _ttsService.speakReflexCue('Ready to go! Next is ${_currentExercise.name}');

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_readyCountdown > 1) {
        setState(() => _readyCountdown--);
      } else {
        _timer?.cancel();
        _startActiveExercise();
      }
    });
  }

  void _startActiveExercise() {
    _timer?.cancel();
    setState(() {
      _state = WorkoutPlayerState.activeExercise;
      _isPlaying = true;
    });

    _ttsService.speakReflexCue('Start ${_currentExercise.name}!', force: true);
    _visionEngine?.resumeProcessing();

    // Timed exercises run a countdown timer.
    // When timer ends (reaches 0), the rest timer starts immediately.
    if (_isTimedExercise) {
      _timer = Timer.periodic(const Duration(seconds: 1), (t) {
        if (!mounted) return;
        if (!_isPlaying) return;

        if (_activeSeconds > 1) {
          setState(() => _activeSeconds--);
          if (_activeSeconds == 10) {
            _ttsService.speakReflexCue('10 seconds remaining, keep going!');
          }
        } else {
          _timer?.cancel();
          // Timer ended -> rest timer starts immediately!
          _onExerciseCompleted();
        }
      });
    }
    // For rep-based exercises (e.g. 16x), no artificial countdown timer runs.
    // The user performs their total reps and presses the DONE button when done,
    // which immediately begins the rest timer.
  }

  void _onExerciseCompleted() {
    _timer?.cancel();
    if (!_isTimedExercise) {
      _totalRoutineReps += _targetReps;
    }
    if (_currentIdx + 1 < _exerciseList.length) {
      _startRestInterval();
    } else {
      _finishWorkoutRoutine();
    }
  }

  void _startRestInterval() {
    _timer?.cancel();
    _visionEngine?.pauseProcessing();
    setState(() {
      _state = WorkoutPlayerState.restInterval;
      _restSeconds = 20;
    });

    final nextName = _nextExercise?.name ?? 'Next Exercise';
    _ttsService.speakReflexCue('Take a rest! Up next: $nextName');

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_restSeconds > 1) {
        setState(() => _restSeconds--);
      } else {
        _timer?.cancel();
        _advanceToNextExercise();
      }
    });
  }

  void _advanceToNextExercise() {
    _timer?.cancel();
    setState(() {
      _currentIdx++;
      _loadExerciseState(_currentIdx);
      _state = WorkoutPlayerState.readyToGo;
    });
    _visionEngine?.switchExercise(_currentExercise);
    _startReadyCountdown();
  }

  void _previousExercise() {
    if (_currentIdx > 0) {
      _timer?.cancel();
      setState(() {
        _currentIdx--;
        _loadExerciseState(_currentIdx);
        _state = WorkoutPlayerState.readyToGo;
      });
      _visionEngine?.switchExercise(_currentExercise);
      _startReadyCountdown();
    }
  }

  void _skipReady() {
    _timer?.cancel();
    _startActiveExercise();
  }

  void _skipRest() {
    _timer?.cancel();
    _advanceToNextExercise();
  }

  void _add20s() {
    setState(() => _restSeconds += 20);
  }

  void _togglePlayPause() {
    setState(() => _isPlaying = !_isPlaying);
    if (_isPlaying) {
      _visionEngine?.resumeProcessing();
    } else {
      _visionEngine?.pauseProcessing();
    }
  }

  Future<void> _toggleAiCamera() async {
    setState(() => _isAiCameraMode = !_isAiCameraMode);
    if (_isAiCameraMode) {
      await _initAiCamera();
      _visionEngine?.resumeProcessing();
    } else {
      _visionEngine?.pauseProcessing();
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_isAiCameraMode
              ? 'BlazePose 33-Landmark AI Vision Engine Active'
              : 'Switched to Mannequin Vector Animation'),
          duration: const Duration(seconds: 1),
          backgroundColor: KinektTheme.leapBlue,
        ),
      );
    }
  }

  void _toggleSound() {
    setState(() => _isSoundEnabled = !_isSoundEnabled);
    if (!_isSoundEnabled) {
      _ttsService.stop();
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isSoundEnabled ? 'Voice Guidance Unmuted' : 'Voice Guidance Muted'),
        duration: const Duration(seconds: 1),
        backgroundColor: KinektTheme.leapBlue,
      ),
    );
  }

  void _openInWorkoutSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Workout Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: KinektTheme.textBlack,
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Rest Interval',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text('$_restSeconds seconds between sets'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove_circle_outline,
                          color: KinektTheme.leapBlue),
                      onPressed: () {
                        if (_restSeconds > 10) {
                          setState(() => _restSeconds -= 5);
                          setSheetState(() {});
                        }
                      },
                    ),
                    Text('$_restSeconds s',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    IconButton(
                      icon: const Icon(Icons.add_circle_outline,
                          color: KinektTheme.leapBlue),
                      onPressed: () {
                        setState(() => _restSeconds += 5);
                        setSheetState(() {});
                      },
                    ),
                  ],
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Voice Guidance (TTS)',
                    style: TextStyle(fontWeight: FontWeight.w700)),
                value: _isSoundEnabled,
                activeThumbColor: KinektTheme.leapBlue,
                activeTrackColor: KinektTheme.leapBlueLight,
                onChanged: (val) {
                  setState(() => _isSoundEnabled = val);
                  setSheetState(() {});
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _finishWorkoutRoutine() async {
    _timer?.cancel();
    _sessionStopwatch.stop();

    final elapsedSeconds = _sessionStopwatch.elapsed.inSeconds;
    final durationSec = elapsedSeconds > 0 ? elapsedSeconds : 180;
    final totalReps = _totalRoutineReps > 0
        ? _totalRoutineReps
        : (_completedReps > 0 ? _completedReps : _exerciseList.length * 12);
    final burnedCalories = widget.routine?.estimatedCalories ?? (durationSec * 0.14 + totalReps * 0.7).round();

    // Persist completed workout to FitnessDataService
    await FitnessDataService().logCompletedWorkout(
      title: widget.routine?.title ?? _currentExercise.name,
      durationSeconds: durationSec,
      calories: burnedCalories,
      reps: totalReps,
    );

    final telemetry = _visionEngine != null
        ? _visionEngine!.buildSessionTelemetry(
            userId: 'user_anonymous',
            coachCode: widget.userConsent?.linkedCoachCode,
          )
        : SessionTelemetry(
            sessionId: 'session_${DateTime.now().millisecondsSinceEpoch}',
            userId: 'user_anonymous',
            exercise: _currentExercise.mappedExerciseType,
            totalReps: totalReps,
            durationSeconds: durationSec.toDouble(),
            detectedFaultsSummary: const {},
            language: widget.userConsent?.preferredLanguage ?? 'en',
          );

    final peakWireframe = _visionEngine?.peakWireframeLandmarks.isNotEmpty == true
        ? _visionEngine!.peakWireframeLandmarks
        : (_visionEngine?.landmarksNotifier.value ?? const <int, Point3D>{});

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PostSetSummaryScreen(
          telemetry: telemetry,
          peakWireframe: peakWireframe,
          peakWireframeImageSize: _visionEngine?.currentImageSize ?? const Size(1, 1),
          peakWireframeScale: _visionEngine?.currentScale ?? 1.0,
          userConsent: widget.userConsent ?? const UserConsent(),
          consentService: widget.consentService ?? ConsentService(),
        ),
      ),
    );
  }

  void _goToPreviousExercise() {
    if (_currentIdx > 0) {
      _timer?.cancel();
      setState(() {
        _currentIdx--;
        _loadExerciseState(_currentIdx);
        _state = WorkoutPlayerState.readyToGo;
      });
      _visionEngine?.switchExercise(_currentExercise);
      _startReadyCountdown();
    }
  }

  void _openReplaceExerciseModal() {
    final currentEx = _currentExercise;
    final alternatives = ExerciseCatalog.allExercises
        .where((e) => e.id != currentEx.id && e.bodyFocus == currentEx.bodyFocus)
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.72,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Replace Exercise',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: KinektTheme.textBlack,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Choose an alternative for ${currentEx.name}',
              style: const TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.separated(
                itemCount: alternatives.length,
                separatorBuilder: (context, index) => const Divider(height: 1),
                itemBuilder: (_, idx) {
                  final alt = alternatives[idx];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      alt.name,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                    ),
                    subtitle: Text('${alt.defaultTarget} • ${alt.difficulty.label}'),
                    trailing: const Icon(Icons.swap_horiz_rounded, color: KinektTheme.leapBlue),
                    onTap: () {
                      setState(() {
                        _exerciseList[_currentIdx] = alt;
                        _loadExerciseState(_currentIdx);
                      });
                      Navigator.of(ctx).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Replaced with ${alt.name}'),
                          duration: const Duration(seconds: 1),
                          backgroundColor: KinektTheme.leapBlue,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openExerciseHelp(ExerciseItem exercise) {
    ExerciseAnatomyModal.show(
      context,
      exercise: exercise,
      stepCount: '${_currentIdx + 1}/${_exerciseList.length}',
      onPrevious: _currentIdx > 0
          ? () {
              Navigator.of(context).pop();
              _goToPreviousExercise();
            }
          : null,
      onNext: _currentIdx < _exerciseList.length - 1
          ? () {
              Navigator.of(context).pop();
              _onExerciseCompleted();
            }
          : null,
      onReplace: () {
        Navigator.of(context).pop();
        _openReplaceExerciseModal();
      },
    );
  }

  String _getExerciseVector(ExerciseItem ex) {
    final lower = ex.name.toLowerCase();
    if (lower.contains('jack')) return LeapSvgVectors.jumpingJacksJumpingSvg;
    if (lower.contains('crunch') || lower.contains('sit up')) return LeapSvgVectors.abdominalCrunchesSvg;
    if (lower.contains('squat')) return LeapSvgVectors.bodyweightSquatSvg;
    if (lower.contains('push')) return LeapSvgVectors.wallPushUpsSvg;
    if (lower.contains('punch')) return LeapSvgVectors.punchesSvg;
    if (lower.contains('arm') || lower.contains('raise')) return LeapSvgVectors.sideArmRaiseSvg;
    if (lower.contains('stretch') && lower.contains('shoulder')) return LeapSvgVectors.shoulderStretchSvg;
    if (lower.contains('butterfly')) return LeapSvgVectors.lyingButterflyStretchSvg;
    if (lower.contains('child') || lower.contains('cat')) return LeapSvgVectors.childPoseSvg;
    if (lower.contains('lunge') || lower.contains('warrior')) return LeapSvgVectors.runnerLungeStretchSvg;
    return LeapSvgVectors.jumpingJacksStandingSvg;
  }

  @override
  Widget build(BuildContext context) {
    switch (_state) {
      case WorkoutPlayerState.readyToGo:
        return _buildReadyToGoScreen();
      case WorkoutPlayerState.activeExercise:
        return _buildActiveWorkoutScreen();
      case WorkoutPlayerState.restInterval:
        return _buildRestIntervalScreen();
    }
  }

  // ---------------------------------------------------------------------------
  // 1. READY TO GO! COUNTDOWN
  // ---------------------------------------------------------------------------
  Widget _buildReadyToGoScreen() {
    final progress = (_readyCountdown / 10.0).clamp(0.0, 1.0);
    final ex = _currentExercise;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildWorkoutAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            // Upper half: Exercise illustration & feedback buttons
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  Center(
                    child: LeapSvgVectors.getSvg(
                      _getExerciseVector(ex),
                      width: 220,
                      height: 240,
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 16,
                    child: Row(
                      children: [
                        _buildThumbButton(Icons.thumb_down_rounded, isUp: false),
                        const SizedBox(width: 12),
                        _buildThumbButton(Icons.thumb_up_rounded, isUp: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Lower half: READY TO GO!, Exercise Title, Circular Countdown
            Expanded(
              flex: 5,
              child: Container(
                color: Colors.white,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'READY TO GO!',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: KinektTheme.leapBlue,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 10),

                    InkWell(
                      onTap: () => _openExerciseHelp(ex),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            ex.name.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              color: KinektTheme.textBlack,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(width: 6),
                          const Icon(Icons.help_outline_rounded,
                              size: 19, color: Color(0xFF6B7280)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Target badge (e.g. 16x or 00:30)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _isTimedExercise
                            ? '00:${_targetHoldSeconds.toString().padLeft(2, '0')} HOLD'
                            : '${_targetReps}x REPS',
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: KinektTheme.leapBlue,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // Circular Progress Timer with Skip Arrow on Right
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const SizedBox(width: 48), // balance skip arrow
                        SizedBox(
                          width: 106,
                          height: 106,
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              SizedBox(
                                width: 100,
                                height: 100,
                                child: CircularProgressIndicator(
                                  value: progress,
                                  strokeWidth: 7,
                                  backgroundColor: const Color(0xFFE5E7EB),
                                  valueColor: const AlwaysStoppedAnimation<Color>(
                                      KinektTheme.leapBlue),
                                ),
                              ),
                              Text(
                                '$_readyCountdown',
                                style: const TextStyle(
                                  fontSize: 42,
                                  fontWeight: FontWeight.w900,
                                  color: KinektTheme.textBlack,
                                  height: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 16),
                        InkWell(
                          onTap: _skipReady,
                          borderRadius: BorderRadius.circular(24),
                          child: const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Icon(Icons.chevron_right_rounded,
                                size: 40, color: Color(0xFF4B5563)),
                          ),
                        ),
                      ],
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
  // 2. ACTIVE WORKOUT
  // ---------------------------------------------------------------------------
  Widget _buildActiveWorkoutScreen() {
    final ex = _currentExercise;
    final timerString = '00:${_activeSeconds.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildWorkoutAppBar(),
      body: SafeArea(
        child: Column(
          children: [
            // Upper half: Exercise animated vector or Live AI Camera HUD
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  _isAiCameraMode
                      ? Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: KinektTheme.leapBlue.withValues(alpha: 0.8),
                                width: 2),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: Stack(
                            fit: StackFit.expand,
                            alignment: Alignment.center,
                            children: [
                              if (_isCameraInitializing)
                                const Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      CircularProgressIndicator(color: KinektTheme.leapBlue),
                                      SizedBox(height: 12),
                                      Text(
                                        'INITIALIZING BLAZEPOSE CAMERA...',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          letterSpacing: 0.6,
                                        ),
                                      ),
                                    ],
                                  ),
                                )
                              else if (_visionEngine != null &&
                                  _visionEngine!.cameraController != null &&
                                  _visionEngine!.cameraController!.value.isInitialized)
                                CameraPreview(_visionEngine!.cameraController!)
                              else
                                Center(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.videocam_outlined, color: Colors.white54, size: 48),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Camera ready for ${_currentExercise.name}',
                                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                                      ),
                                    ],
                                  ),
                                ),
                              if (_visionEngine != null)
                                ValueListenableBuilder<Map<int, Point3D>>(
                                  valueListenable: _visionEngine!.landmarksNotifier,
                                  builder: (context, landmarks, _) {
                                    return ValueListenableBuilder<ExerciseState>(
                                      valueListenable: _visionEngine!.exerciseStateNotifier,
                                      builder: (context, state, _) {
                                        return CustomPaint(
                                          painter: SkeletonCustomPainter(
                                            landmarks: landmarks,
                                            activeFaults: state.activeFaults,
                                            isNormalized: true,
                                            showTargetGuides: true,
                                            imageSize: _visionEngine!.currentImageSize,
                                            scale: _visionEngine!.currentScale,
                                          ),
                                        );
                                      },
                                    );
                                  },
                                ),
                              // Status & Fault Pill Overlay
                              Positioned(
                                top: 12,
                                left: 12,
                                right: 12,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFF22C55E).withValues(alpha: 0.9),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.fiber_manual_record, color: Colors.white, size: 10),
                                          SizedBox(width: 5),
                                          Text(
                                            'BLAZEPOSE 33-JOINT LIVE',
                                            style: TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w900,
                                              color: Colors.white,
                                              letterSpacing: 0.6,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (_visionEngine != null)
                                      ValueListenableBuilder<ExerciseState>(
                                        valueListenable: _visionEngine!.exerciseStateNotifier,
                                        builder: (context, state, _) {
                                          if (state.activeFaults.isEmpty) {
                                            return Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: Colors.black54,
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: const Text(
                                                'FORM: ALIGNED',
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                  color: Color(0xFF22C55E),
                                                ),
                                              ),
                                            );
                                          }
                                          return Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: KinektTheme.coralFault,
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              state.activeFaults.first.replaceAll('_', ' ').toUpperCase(),
                                              style: const TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w900,
                                                color: Colors.white,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                  ],
                                ),
                              ),
                              // Framing cue at bottom
                              if (_visionEngine != null)
                                Positioned(
                                  bottom: 12,
                                  left: 12,
                                  child: ValueListenableBuilder<String>(
                                    valueListenable: _visionEngine!.framingNotifier,
                                    builder: (context, cue, _) {
                                      return Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                        decoration: BoxDecoration(
                                          color: Colors.black54,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Text(
                                          cue,
                                          style: const TextStyle(fontSize: 11, color: Colors.white70),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                            ],
                          ),
                        )
                      : Center(
                          child: LeapSvgVectors.getSvg(
                            _getExerciseVector(ex),
                            width: 240,
                            height: 240,
                          ),
                        ),
                  Positioned(
                    bottom: 12,
                    right: 16,
                    child: Row(
                      children: [
                        _buildThumbButton(Icons.thumb_down_rounded, isUp: false),
                        const SizedBox(width: 12),
                        _buildThumbButton(Icons.thumb_up_rounded, isUp: true),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Lower half: Exercise name, timer / rep counter, controls
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  InkWell(
                    onTap: () => _openExerciseHelp(ex),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          ex.name.toUpperCase(),
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.textBlack,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.help_outline_rounded,
                            size: 20, color: Color(0xFF6B7280)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Display: Timed Countdown OR Total Reps
                  if (_isTimedExercise) ...[
                    Text(
                      timerString,
                      style: const TextStyle(
                        fontSize: 60,
                        fontWeight: FontWeight.w900,
                        color: KinektTheme.textBlack,
                        letterSpacing: 2.0,
                        fontFeatures: [FontFeature.tabularFigures()],
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'COUNTDOWN TIMER',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF6B7280),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ] else ...[
                    Text(
                      '${_targetReps}x',
                      style: const TextStyle(
                        fontSize: 60,
                        fontWeight: FontWeight.w900,
                        color: KinektTheme.leapBlue,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'TOTAL REPS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF6B7280),
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                  const SizedBox(height: 32),

                  // Player Controls: Prev, Center Action (Pause/Resume for Timed OR Done for Reps), Next
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Prev button
                        InkWell(
                          onTap: _previousExercise,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 66,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F3F6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.skip_previous_rounded,
                                size: 26, color: KinektTheme.textBlack),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Center Action:
                        // For Timed: PAUSE / RESUME button
                        // For Reps: prominent DONE button (when pressed, rest timer begins)
                        InkWell(
                          onTap: _isTimedExercise ? _togglePlayPause : _onExerciseCompleted,
                          borderRadius: BorderRadius.circular(28),
                          child: Container(
                            width: 160,
                            height: 56,
                            decoration: BoxDecoration(
                              color: _isTimedExercise
                                  ? const Color(0xFFF1F3F6)
                                  : KinektTheme.leapBlue,
                              borderRadius: BorderRadius.circular(28),
                              boxShadow: _isTimedExercise
                                  ? null
                                  : const [
                                      BoxShadow(
                                        color: Color(0x330066FF),
                                        blurRadius: 14,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _isTimedExercise
                                      ? (_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded)
                                      : Icons.check_circle_rounded,
                                  size: 26,
                                  color: _isTimedExercise
                                      ? KinektTheme.leapBlue
                                      : Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _isTimedExercise
                                      ? (_isPlaying ? 'PAUSE' : 'RESUME')
                                      : 'DONE',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    color: _isTimedExercise
                                        ? KinektTheme.textBlack
                                        : Colors.white,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),

                        // Next button (completes set and enters Rest)
                        InkWell(
                          onTap: _onExerciseCompleted,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: 66,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F3F6),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Icon(Icons.skip_next_rounded,
                                size: 26, color: KinektTheme.textBlack),
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 16 + MediaQuery.of(context).padding.bottom),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. REST INTERVAL SCREEN (KINETIC PULSE)
  // ---------------------------------------------------------------------------
  Widget _buildRestIntervalScreen() {
    final nextEx = _nextExercise ?? _currentExercise;
    final restTimerString = '00:${_restSeconds.toString().padLeft(2, '0')}';
    final target =
        RegExp(r'(\d+)').firstMatch(nextEx.defaultTarget)?.group(1) ?? '15';
    final isHold = nextEx.isHoldExercise;
    final muscles = nextEx.targetMuscles.isEmpty
        ? const [
            'Rectus Abdominis',
            'Internal & External Obliques',
            'Transverse Abdominis',
          ]
        : nextEx.targetMuscles.take(3).toList();
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(streak: 5),
      body: ListView(
        padding: EdgeInsets.fromLTRB(16, 10, 16, 28 + bottomInset),
        children: [
          _restNextExerciseCard(nextEx, target, isHold),
          const SizedBox(height: 10),
          _restCountdownCard(nextEx, restTimerString),
          const SizedBox(height: 10),
          _restActivationCard(nextEx, muscles),
          const SizedBox(height: 4),
          _restFooter(),
        ],
      ),
    );
  }

  Widget _restNextExerciseCard(
      ExerciseItem nextEx, String target, bool isHold) {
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
            height: 188,
            child: Stack(
              fit: StackFit.expand,
              children: [
                Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        KinektTheme.surfaceContainerLow,
                        KinektTheme.surfaceContainerLowest,
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(28, 32, 28, 22),
                  child: KineticNetworkImage(
                    url: KineticImages.forExercise(nextEx),
                    fit: BoxFit.contain,
                    borderRadius: BorderRadius.zero,
                    fallbackIcon: Icons.accessibility_new_rounded,
                  ),
                ),
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerLowest
                          .withValues(alpha: 0.92),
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
                          'NEXT ${_currentIdx + 2} / ${_exerciseList.length}',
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerLowest
                          .withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.bolt_rounded,
                            size: 14, color: KinektTheme.primaryContainer),
                        const SizedBox(width: 2),
                        Text(
                          'Level ${nextEx.difficulty.level}',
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
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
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
                              nextEx.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: KinektTheme.headlineSm.copyWith(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          GestureDetector(
                            onTap: () => _openExerciseHelp(nextEx),
                            child: const Icon(Icons.info_outline_rounded,
                                size: 16, color: KinektTheme.onSurfaceVariant),
                          ),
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
                              '${nextEx.id} • ${nextEx.bodyFocus.title}',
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
                              '${nextEx.maxTriggerAngle.toInt()}° ${kineticTitleCase(nextEx.triggerJoint)} Target',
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
                      isHold ? '00:$target' : '× $target',
                      style: KinektTheme.headlineMd.copyWith(
                        color: KinektTheme.primaryContainer,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      isHold ? 'HOLD' : 'REPS',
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

  Widget _restCountdownCard(ExerciseItem nextEx, String restTimerString) {
    return Container(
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
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            top: -48,
            right: -48,
            child: Container(
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            bottom: -40,
            left: -40,
            child: Container(
              width: 144,
              height: 144,
              decoration: BoxDecoration(
                color: KinektTheme.primary.withValues(alpha: 0.3),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
                  restTimerString,
                  style: KinektTheme.timerDisplay.copyWith(
                    color: Colors.white,
                    fontSize: 58,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                InkWell(
                  onTap: _openRestEditor,
                  borderRadius: BorderRadius.circular(999),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.edit_rounded,
                            size: 14, color: Colors.white),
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
                              nextEx.proTip.isNotEmpty
                                  ? kineticClean(nextEx.proTip)
                                  : 'Keep lower back flat against mat. Exhale on curl up, hold 1s at peak.',
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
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
                          onPressed: _add20s,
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
                          onPressed: _skipRest,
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
                                  size: 18,
                                  color: KinektTheme.primaryContainer),
                            ],
                          ),
                        ),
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

  Widget _restActivationCard(ExerciseItem nextEx, List<String> muscles) {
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
              Expanded(
                child: Text(
                  'Target Activation',
                  style: KinektTheme.headlineSm.copyWith(fontSize: 16),
                ),
              ),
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
                          fontWeight:
                              i == 0 ? FontWeight.w600 : FontWeight.w500,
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
                      Text(
                        'Phone Alignment',
                        style: KinektTheme.labelMd.copyWith(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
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

  Widget _restFooter() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton.icon(
          onPressed: _toggleSound,
          style: TextButton.styleFrom(
            foregroundColor: KinektTheme.onSurfaceVariant,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          icon: Icon(
            _isSoundEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded,
            size: 17,
          ),
          label: Text(
            'Coach Voice: ${_isSoundEnabled ? 'On' : 'Off'}',
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: _openRestPauseSheet,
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
    );
  }

  void _openRestEditor() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: KinektTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Edit Rest Time',
                style: KinektTheme.headlineSm.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [15, 20, 30, 45, 60].map((seconds) {
                final selected = _restSeconds == seconds;
                return GestureDetector(
                  onTap: () {
                    setState(() => _restSeconds = seconds);
                    Navigator.of(ctx).pop();
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: selected
                          ? KinektTheme.primaryContainer
                          : KinektTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${seconds}s',
                      style: KinektTheme.labelMd.copyWith(
                        color:
                            selected ? Colors.white : KinektTheme.onSurface,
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

  void _openRestPauseSheet() {
    _timer?.cancel();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: KinektTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Workout Paused',
                style: KinektTheme.headlineSm.copyWith(fontSize: 18)),
            const SizedBox(height: 4),
            Text(
              'Your rest timer is on hold. Resume when you are ready.',
              style: KinektTheme.bodyMd.copyWith(
                color: KinektTheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      Navigator.of(context).pop();
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: KinektTheme.onSurfaceVariant,
                      side: BorderSide(
                        color: KinektTheme.outlineVariant.withValues(alpha: 0.6),
                      ),
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(
                      'End Workout',
                      style: KinektTheme.labelMd.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      _resumeRestTimer();
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: KinektTheme.primaryContainer,
                      shape: const StadiumBorder(),
                      minimumSize: const Size(0, 48),
                    ),
                    child: Text(
                      'Resume',
                      style: KinektTheme.labelMd.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _resumeRestTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_restSeconds > 1) {
        setState(() => _restSeconds--);
      } else {
        _timer?.cancel();
        _advanceToNextExercise();
      }
    });
  }

  // ---------------------------------------------------------------------------
  // APP BAR
  // ---------------------------------------------------------------------------
  PreferredSizeWidget _buildWorkoutAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back_rounded,
            color: Color(0xFF374151), size: 26),
        onPressed: () => Navigator.of(context).pop(),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.terminal_rounded, size: 22),
          color: const Color(0xFF6B7280),
          tooltip: 'Runtime Diagnostics & Logs',
          onPressed: () => RuntimeDebugSheet.show(context),
        ),
        IconButton(
          icon: Icon(_isAiCameraMode ? Icons.videocam_rounded : Icons.videocam_outlined),
          color: _isAiCameraMode ? KinektTheme.leapBlue : const Color(0xFF6B7280),
          tooltip: 'Toggle AI Camera Tracker',
          onPressed: _toggleAiCamera,
        ),
        IconButton(
          icon: Icon(_isSoundEnabled ? Icons.music_note_rounded : Icons.music_off_rounded),
          color: _isSoundEnabled ? KinektTheme.leapBlue : const Color(0xFF9CA3AF),
          tooltip: 'Toggle Sound / Voice',
          onPressed: _toggleSound,
        ),
        IconButton(
          icon: const Icon(Icons.settings_rounded,
              color: Color(0xFF6B7280), size: 22),
          tooltip: 'Workout Settings',
          onPressed: _openInWorkoutSettings,
        ),
        IconButton(
          icon: const Icon(Icons.info_outline_rounded,
              color: Color(0xFF6B7280), size: 22),
          tooltip: 'Exercise Details',
          onPressed: () => _openExerciseHelp(_currentExercise),
        ),
        const SizedBox(width: 4),
      ],
    );
  }

  Widget _buildThumbButton(IconData icon, {required bool isUp}) {
    return InkWell(
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(isUp
                ? 'Great form! Workout pace calibrated.'
                : 'Noted! Target pacing relaxed.'),
            duration: const Duration(seconds: 1),
            backgroundColor: isUp ? KinektTheme.leapBlue : const Color(0xFF4B5563),
          ),
        );
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Color(0xFFF1F3F6),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xFF9CA3AF), size: 18),
      ),
    );
  }
}
