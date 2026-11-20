import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';
import 'exercise_detector.dart';

class LungeDetector extends ExerciseDetector {
  String _phase = 'up';
  double _minKneeAngleInRep = 180.0;
  bool _lastFrontIsLeft = true;
  final AdaptiveAngleFilter _angleFilter = AdaptiveAngleFilter();

  LungeDetector() : super(ExerciseType.lunge);

  @override
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds) {
    final leftHip = landmarks[23];
    final leftKnee = landmarks[25];
    final leftAnkle = landmarks[27];
    final leftShoulder = landmarks[11];

    final rightHip = landmarks[24];
    final rightKnee = landmarks[26];
    final rightAnkle = landmarks[28];
    final rightShoulder = landmarks[12];

    final bool leftLegReliable =
        VectorMath.allReliable([leftHip, leftKnee, leftAnkle]);
    final bool rightLegReliable =
        VectorMath.allReliable([rightHip, rightKnee, rightAnkle]);

    if (!leftLegReliable && !rightLegReliable) {
      return ExerciseState(repCount: repCount, currentAngle: 180.0, activePhase: _phase);
    }

    final double? leftKneeAngle = leftLegReliable
        ? VectorMath.calculateAngle(leftHip!, leftKnee!, leftAnkle!)
        : null;
    final double? rightKneeAngle = rightLegReliable
        ? VectorMath.calculateAngle(rightHip!, rightKnee!, rightAnkle!)
        : null;

    // Active working leg is the reliable leg flexing deeper.
    // Hysteresis of 6° prevents fluttering between legs near symmetrical depths.
    final bool frontIsLeft;
    final double rawFrontKneeAngle;
    if (leftKneeAngle != null && rightKneeAngle != null) {
      if ((leftKneeAngle - rightKneeAngle).abs() <= 6.0) {
        frontIsLeft = _lastFrontIsLeft;
      } else {
        frontIsLeft = leftKneeAngle < rightKneeAngle;
      }
      rawFrontKneeAngle = frontIsLeft ? leftKneeAngle : rightKneeAngle;
    } else if (leftKneeAngle != null) {
      frontIsLeft = true;
      rawFrontKneeAngle = leftKneeAngle;
    } else {
      frontIsLeft = false;
      rawFrontKneeAngle = rightKneeAngle!;
    }
    _lastFrontIsLeft = frontIsLeft;

    final frontKneeAngle = _angleFilter.filter(rawFrontKneeAngle, timestampSeconds);

    final Point3D frontHip = frontIsLeft ? leftHip! : rightHip!;
    final Point3D? sameSideShoulder =
        frontIsLeft ? leftShoulder : rightShoulder;
    final Point3D? otherSideShoulder =
        frontIsLeft ? rightShoulder : leftShoulder;
    final Point3D? shoulder = sameSideShoulder?.isReliable == true
        ? sameSideShoulder
        : (otherSideShoulder?.isReliable == true ? otherSideShoulder : null);

    final List<String> activeFaults = [];

    // Torso lean check
    if (shoulder != null) {
      final torsoLean = VectorMath.calculateTrunkLean(shoulder, frontHip);
      if (torsoLean > 20.0) {
        activeFaults.add('torso_forward_lean');
        recordFault('torso_forward_lean');
      }
    }

    _minKneeAngleInRep = frontKneeAngle < _minKneeAngleInRep ? frontKneeAngle : _minKneeAngleInRep;

    // Rep State Machine: down 80-105°, up > 160°
    if (frontKneeAngle <= 105.0) {
      if (_phase == 'up' || _phase == 'descending') {
        _phase = 'bottom';
      }
    } else if (frontKneeAngle < 135.0) {
      if (_phase == 'up') {
        _phase = 'descending';
      }
    } else if (frontKneeAngle > 160.0) {
      if (_phase == 'bottom' || _phase == 'ascending') {
        recordPeakAngle('min_lunge_angle', _minKneeAngleInRep);
        incrementRep(timestampSeconds, {'front_knee_angle': _minKneeAngleInRep});
        _phase = 'up';
        _minKneeAngleInRep = 180.0;
      }
    } else if (frontKneeAngle > 115.0) {
      if (_phase == 'bottom') {
        _phase = 'ascending';
      }
    }

    final List<Point3D> reliableKnees = [
      if (leftLegReliable) leftKnee!,
      if (rightLegReliable) rightKnee!,
    ];
    var likelihoodSum = 0.0;
    for (int i = 0; i < reliableKnees.length; i++) {
      likelihoodSum += reliableKnees[i].likelihood;
    }
    final double confidence =
        reliableKnees.isEmpty ? 0.0 : likelihoodSum / reliableKnees.length;

    return ExerciseState(
      repCount: repCount,
      currentAngle: frontKneeAngle,
      activeFaults: activeFaults,
      activePhase: _phase,
      confidence: confidence,
    );
  }

  @override
  void reset() {
    super.reset();
    _phase = 'up';
    _minKneeAngleInRep = 180.0;
    _angleFilter.reset();
    _lastFrontIsLeft = true;
  }
}
