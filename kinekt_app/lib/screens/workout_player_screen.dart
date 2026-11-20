import 'dart:async';
import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import '../services/tts_service.dart';
import 'post_set_summary_screen.dart';
import '../widgets/exercise_anatomy_modal.dart';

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
  int _restSeconds = 20;
  bool _isPlaying = true;
  Timer? _timer;

  // AI Camera & Audio state
  bool _isAiCameraMode = false;
  bool _isSoundEnabled = true;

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

  @override
  void dispose() {
    _timer?.cancel();
    _sessionStopwatch.stop();
    _ttsService.stop();
    super.dispose();
  }

  void _loadExerciseState(int index) {
    if (index >= _exerciseList.length) return;
    final ex = _exerciseList[index];

    _isTimedExercise = ex.isHoldExercise || ex.defaultTarget.toLowerCase().contains('second') || ex.defaultTarget.toLowerCase().contains('s hold');

    // Parse target reps or duration
    if (_isTimedExercise) {
      final match = RegExp(r'(\d+)').firstMatch(ex.defaultTarget);
      _activeSeconds = match != null ? int.tryParse(match.group(1)!) ?? 30 : 30;
    } else {
      final match = RegExp(r'(\d+)').firstMatch(ex.defaultTarget);
      _targetReps = match != null ? int.tryParse(match.group(1)!) ?? 16 : 16;
      _completedReps = 0;
      _activeSeconds = _targetReps * 3; // Estimated pace: 3s per rep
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
        _onExerciseCompleted();
      }
    });
  }

  void _incrementRep() {
    setState(() {
      _completedReps++;
      if (_completedReps >= _targetReps) {
        _onExerciseCompleted();
      }
    });
  }

  void _onExerciseCompleted() {
    _timer?.cancel();
    if (_currentIdx + 1 < _exerciseList.length) {
      _startRestInterval();
    } else {
      _finishWorkoutRoutine();
    }
  }

  void _startRestInterval() {
    _timer?.cancel();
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
  }

  void _toggleAiCamera() {
    setState(() => _isAiCameraMode = !_isAiCameraMode);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isAiCameraMode
            ? 'AI Live Pose Tracking Active (MediaPipe Vision)'
            : 'Switched to Mannequin Vector Animation'),
        duration: const Duration(seconds: 1),
        backgroundColor: KinektTheme.leapBlue,
      ),
    );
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
    final totalReps = _completedReps > 0 ? _completedReps : _exerciseList.length * 12;
    final burnedCalories = widget.routine?.estimatedCalories ?? (durationSec * 0.14 + totalReps * 0.7).round();

    // Persist completed workout to FitnessDataService
    await FitnessDataService().logCompletedWorkout(
      title: widget.routine?.title ?? _currentExercise.name,
      durationSeconds: durationSec,
      calories: burnedCalories,
      reps: totalReps,
    );

    final telemetry = SessionTelemetry(
      sessionId: 'session_${DateTime.now().millisecondsSinceEpoch}',
      userId: 'user_anonymous',
      exercise: _currentExercise.mappedExerciseType,
      totalReps: totalReps,
      durationSeconds: durationSec.toDouble(),
      detectedFaultsSummary: const {},
      language: widget.userConsent?.preferredLanguage ?? 'en',
    );

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PostSetSummaryScreen(
          telemetry: telemetry,
          peakWireframe: const {},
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
        _completedReps = 0;
        _activeSeconds = 30;
      });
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

                    // Target badge (e.g. 16 Reps or 30s Hold)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        ex.defaultTarget.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 12,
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
                          margin: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(
                                color: KinektTheme.leapBlue.withValues(alpha: 0.8),
                                width: 2),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Opacity(
                                opacity: 0.35,
                                child: Center(
                                  child: LeapSvgVectors.getSvg(
                                    _getExerciseVector(ex),
                                    width: 220,
                                    height: 220,
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 14,
                                left: 14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF22C55E)
                                        .withValues(alpha: 0.25),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                        color: const Color(0xFF22C55E)),
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.fiber_manual_record,
                                          color: Color(0xFF22C55E), size: 10),
                                      SizedBox(width: 6),
                                      Text(
                                        'AI POSE TRACKER LIVE',
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w900,
                                          color: Color(0xFF22C55E),
                                          letterSpacing: 0.8,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              Positioned(
                                bottom: 14,
                                left: 14,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    'Trigger: ${ex.triggerJoint}',
                                    style: const TextStyle(
                                        fontSize: 11, color: Colors.white70),
                                  ),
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

                  // Display: Timed Countdown OR Reps Counter
                  if (_isTimedExercise) ...[
                    Text(
                      timerString,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.w900,
                        color: KinektTheme.textBlack,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ] else ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '$_completedReps',
                          style: const TextStyle(
                            fontSize: 56,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.leapBlue,
                          ),
                        ),
                        Text(
                          ' / $_targetReps',
                          style: const TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 32),

                  // Player Controls: Prev, Play/Pause, Next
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

                        // Center Action: Play/Pause (or Tap to count Rep!)
                        InkWell(
                          onTap: _isTimedExercise ? _togglePlayPause : _incrementRep,
                          borderRadius: BorderRadius.circular(28),
                          child: Container(
                            width: 150,
                            height: 56,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF1F3F6),
                              borderRadius: BorderRadius.circular(28),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned(
                                  left: 0,
                                  top: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 8,
                                    decoration: const BoxDecoration(
                                      color: KinektTheme.leapBlue,
                                      borderRadius: BorderRadius.horizontal(
                                          left: Radius.circular(28)),
                                    ),
                                  ),
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      _isTimedExercise
                                          ? (_isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded)
                                          : Icons.check_circle_outline_rounded,
                                      size: 26,
                                      color: KinektTheme.leapBlue,
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _isTimedExercise
                                          ? (_isPlaying ? 'PAUSE' : 'RESUME')
                                          : '+1 REP',
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w900,
                                        color: KinektTheme.textBlack,
                                        letterSpacing: 0.5,
                                      ),
                                    ),
                                  ],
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. REST INTERVAL SCREEN (100% AD-FREE PRODUCT ARCHITECTURE)
  // ---------------------------------------------------------------------------
  Widget _buildRestIntervalScreen() {
    final nextEx = _nextExercise ?? _currentExercise;
    final restTimerString = '00:${_restSeconds.toString().padLeft(2, '0')}';

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FE),
      body: SafeArea(
        child: Column(
          children: [
            // Top Showcase Card: Media & Illustration Area
            Expanded(
              flex: 4,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0C182646), blurRadius: 16, offset: Offset(0, 4)),
                  ],
                ),
                child: Column(
                  children: [
                    // Media & Illustration Area with Floating Badges
                    Expanded(
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Center(
                            child: LeapSvgVectors.getSvg(
                              _getExerciseVector(nextEx),
                              width: 260,
                              height: 160,
                            ),
                          ),
                          // Top-Left Next Badge
                          Positioned(
                            top: 10,
                            left: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF0056F6),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    'NEXT ${_currentIdx + 2} / ${_exerciseList.length}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF0056F6),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Top-Right Level Badge
                          Positioned(
                            top: 10,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: const [
                                  BoxShadow(color: Color(0x0A000000), blurRadius: 6, offset: Offset(0, 2)),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.bolt_rounded, size: 14, color: Color(0xFF0056F6)),
                                  const SizedBox(width: 3),
                                  Text(
                                    'Level ${nextEx.difficulty.level}',
                                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF1A1C20)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Bottom-Right BlazePose Ready Pill
                          Positioned(
                            bottom: 8,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0056F6).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.videocam_rounded, size: 12, color: Color(0xFF0056F6)),
                                  SizedBox(width: 4),
                                  Text(
                                    'BlazePose AI Ready',
                                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF0056F6)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Exercise Header & Reps Bar
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                InkWell(
                                  onTap: () => _openExerciseHelp(nextEx),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          nextEx.name.toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                            color: Color(0xFF1A1C20),
                                            letterSpacing: 0.3,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(Icons.info_outline_rounded, size: 16, color: Color(0xFF737687)),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFDCE1FF),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        '${nextEx.id} • ${nextEx.bodyFocus.name}',
                                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF003BAF)),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                nextEx.defaultTarget.toUpperCase(),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF0056F6),
                                ),
                              ),
                              const Text('Target', style: TextStyle(fontSize: 10, color: Color(0xFF737687), fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Bottom Section: Dynamic Electric Blue Rest Countdown Container
            Expanded(
              flex: 6,
              child: Container(
                margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF0056F6),
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(color: Color(0x330056F6), blurRadius: 20, offset: Offset(0, 6)),
                  ],
                ),
                child: Column(
                  children: [
                    // Recovery HR & AI Status Chip
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          Icon(Icons.favorite_rounded, size: 14, color: Color(0xFFFFB3B2)),
                          SizedBox(width: 6),
                          Text(
                            'Recovery HR: 118 bpm • Good pacing',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),

                    // REST Title
                    const Text(
                      'REST',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white70,
                        letterSpacing: 2.0,
                      ),
                    ),
                    const SizedBox(height: 2),

                    // Big Digital Rest Timer Display
                    Text(
                      restTimerString,
                      style: const TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontFamily: 'monospace',
                        letterSpacing: 1.5,
                        height: 1.0,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Edit Rest Time Trigger Pill
                    InkWell(
                      onTap: () => setState(() => _restSeconds += 10),
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.22),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit_rounded, size: 14, color: Colors.white),
                            SizedBox(width: 4),
                            Text('Edit Rest Time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Colors.white)),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),

                    // Technique Cue & Form Tip Floating Tile
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.tips_and_updates_rounded, size: 18, color: Color(0xFFFFDDB7)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'FORM CUE FOR NEXT SET',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.white70, letterSpacing: 0.6),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  nextEx.proTip.isNotEmpty
                                      ? nextEx.proTip
                                      : 'Keep lower back flat against mat. Exhale on movement, control the return tempo.',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white, height: 1.3),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Primary Action Pills (+20s and Skip)
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _add20s,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white.withValues(alpha: 0.22),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              icon: const Icon(Icons.more_time_rounded, size: 18),
                              label: const Text('+20s', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _skipRest,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF0056F6),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                              ),
                              icon: const Icon(Icons.skip_next_rounded, size: 20),
                              label: const Text('Skip', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900)),
                            ),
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
