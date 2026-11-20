import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';
import '../../models/exercise_data.dart';
import 'exercise_detector.dart';

/// Generic rule-based BlazePose exercise detector for all 50 exercises.
/// Evaluates joint angles, hold timers, and form fault thresholds from ExerciseItem specifications.
class GenericRuleDetector extends ExerciseDetector {
  final ExerciseItem exerciseItem;

  bool _isInInflection = false;
  double? _lastTimestamp;
  String _currentPhase = 'start';
  final Map<String, double> _currentRepPeakAngles = {};
  final AdaptiveAngleFilter _angleFilter = AdaptiveAngleFilter();

  GenericRuleDetector(this.exerciseItem) : super(exerciseItem.mappedExerciseType);

  @override
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds) {
    if (landmarks.isEmpty) {
      return ExerciseState(
        repCount: repCount,
        holdSeconds: holdSeconds,
        currentAngle: 180.0,
        activeFaults: const ['Step into View'],
        isHolding: false,
        activePhase: 'searching',
        confidence: 0.0,
      );
    }

    final delta = _lastTimestamp != null ? (timestampSeconds - _lastTimestamp!) : 0.033;
    _lastTimestamp = timestampSeconds;

    final rawAngle = _computeKeyJointAngle(landmarks);
    final evaluatedAngle = _angleFilter.filter(rawAngle, timestampSeconds);
    final activeFaults = <String>[];

    if (exerciseItem.isHoldExercise) {
      // Hold Exercise Logic (e.g. Plank, Yoga asanas)
      final isInHoldRange = evaluatedAngle >= exerciseItem.minTriggerAngle &&
          evaluatedAngle <= exerciseItem.maxTriggerAngle;

      if (isInHoldRange) {
        addHoldTime(delta);
        _currentPhase = 'holding';
        recordPeakAngle('${exerciseItem.triggerJoint}_angle', evaluatedAngle);
      } else {
        _currentPhase = 'adjusting';
        if (holdSeconds > 0 && exerciseItem.mistakes.isNotEmpty) {
          activeFaults.add(exerciseItem.mistakes.first);
          recordFault(exerciseItem.mistakes.first);
        }
      }

      return ExerciseState(
        repCount: 0,
        holdSeconds: holdSeconds,
        currentAngle: evaluatedAngle,
        activeFaults: activeFaults,
        isHolding: isInHoldRange,
        activePhase: _currentPhase,
        confidence: 0.95,
      );
    } else {
      // Repetition Exercise Logic (e.g. Squat, Pushup, Jacks)
      final isInTriggerZone = evaluatedAngle >= exerciseItem.minTriggerAngle &&
          evaluatedAngle <= exerciseItem.maxTriggerAngle;

      final isNearRestZone = exerciseItem.restAngle >= 140.0
          ? evaluatedAngle >= (exerciseItem.restAngle - 25.0)
          : (evaluatedAngle - exerciseItem.restAngle).abs() <= 35.0;

      if (isInTriggerZone && !_isInInflection) {
        _isInInflection = true;
        _currentPhase = 'bottom';
        _currentRepPeakAngles['${exerciseItem.triggerJoint}_peak'] = evaluatedAngle;
        recordPeakAngle('${exerciseItem.triggerJoint}_peak', evaluatedAngle);
      } else if (isNearRestZone && _isInInflection) {
        _isInInflection = false;
        _currentPhase = 'top';
        incrementRep(timestampSeconds, _currentRepPeakAngles);
        _currentRepPeakAngles.clear();
      }

      // Check form faults
      if (_isInInflection && exerciseItem.mistakes.isNotEmpty) {
        final shoulder = landmarks[11] ?? landmarks[12];
        final hip = landmarks[23] ?? landmarks[24];
        if (shoulder != null && hip != null && exerciseItem.bodyFocus == BodyFocusCategory.glutesAndLegs) {
          final lean = VectorMath.calculateTrunkLean(shoulder, hip);
          if (lean > 45.0) {
            activeFaults.add('Keep chest tall');
            recordFault('excessive_trunk_lean');
          }
        }
      }

      return ExerciseState(
        repCount: repCount,
        holdSeconds: 0.0,
        currentAngle: evaluatedAngle,
        activeFaults: activeFaults,
        isHolding: false,
        activePhase: _currentPhase,
        confidence: 0.95,
      );
    }
  }

  double _computeKeyJointAngle(Map<int, Point3D> landmarks) {
    switch (exerciseItem.triggerJoint.toLowerCase()) {
      case 'knee':
        // Hip -> Knee -> Ankle
        final lHip = landmarks[23];
        final lKnee = landmarks[25];
        final lAnkle = landmarks[27];
        final rHip = landmarks[24];
        final rKnee = landmarks[26];
        final rAnkle = landmarks[28];

        final leftKnee = (lHip != null && lKnee != null && lAnkle != null)
            ? VectorMath.calculateAngle(lHip, lKnee, lAnkle)
            : null;
        final rightKnee = (rHip != null && rKnee != null && rAnkle != null)
            ? VectorMath.calculateAngle(rHip, rKnee, rAnkle)
            : null;

        if (leftKnee != null && rightKnee != null) {
          return (leftKnee + rightKnee) / 2.0;
        }
        return leftKnee ?? rightKnee ?? 180.0;

      case 'elbow':
        // Shoulder -> Elbow -> Wrist
        final lSh = landmarks[11];
        final lEl = landmarks[13];
        final lWr = landmarks[15];
        final rSh = landmarks[12];
        final rEl = landmarks[14];
        final rWr = landmarks[16];

        final leftElbow = (lSh != null && lEl != null && lWr != null)
            ? VectorMath.calculateAngle(lSh, lEl, lWr)
            : null;
        final rightElbow = (rSh != null && rEl != null && rWr != null)
            ? VectorMath.calculateAngle(rSh, rEl, rWr)
            : null;

        if (leftElbow != null && rightElbow != null) {
          return (leftElbow + rightElbow) / 2.0;
        }
        return leftElbow ?? rightElbow ?? 180.0;

      case 'hip':
        // Shoulder -> Hip -> Knee
        final lSh = landmarks[11];
        final lHip = landmarks[23];
        final lKn = landmarks[25];
        final rSh = landmarks[12];
        final rHip = landmarks[24];
        final rKn = landmarks[26];

        final leftHip = (lSh != null && lHip != null && lKn != null)
            ? VectorMath.calculateAngle(lSh, lHip, lKn)
            : null;
        final rightHip = (rSh != null && rHip != null && rKn != null)
            ? VectorMath.calculateAngle(rSh, rHip, rKn)
            : null;

        if (leftHip != null && rightHip != null) {
          return (leftHip + rightHip) / 2.0;
        }
        return leftHip ?? rightHip ?? 180.0;

      case 'shoulder':
        // Hip -> Shoulder -> Wrist
        final lHip = landmarks[23];
        final lSh = landmarks[11];
        final lWr = landmarks[15];
        final rHip = landmarks[24];
        final rSh = landmarks[12];
        final rWr = landmarks[16];

        final leftSh = (lHip != null && lSh != null && lWr != null)
            ? VectorMath.calculateAngle(lHip, lSh, lWr)
            : null;
        final rightSh = (rHip != null && rSh != null && rWr != null)
            ? VectorMath.calculateAngle(rHip, rSh, rWr)
            : null;

        if (leftSh != null && rightSh != null) {
          return (leftSh + rightSh) / 2.0;
        }
        return leftSh ?? rightSh ?? 180.0;

      case 'arm':
        // Wrist -> Shoulder -> Other wrist
        final lWr = landmarks[15];
        final lSh = landmarks[11];
        final rWr = landmarks[16];
        if (lWr != null && lSh != null && rWr != null) {
          return VectorMath.calculateAngle(lWr, lSh, rWr);
        }
        return 180.0;

      case 'spine':
      default:
        // Shoulder -> Hip -> Ankle plumb line
        final lSh = landmarks[11];
        final lHip = landmarks[23];
        final lAnkle = landmarks[27];
        if (lSh != null && lHip != null && lAnkle != null) {
          return VectorMath.calculateAngle(lSh, lHip, lAnkle);
        }
        return 180.0;
    }
  }

  @override
  void reset() {
    super.reset();
    _isInInflection = false;
    _lastTimestamp = null;
    _currentPhase = 'start';
    _currentRepPeakAngles.clear();
    _angleFilter.reset();
  }
}
