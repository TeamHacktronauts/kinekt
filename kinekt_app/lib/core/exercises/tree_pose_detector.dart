import 'dart:math' as math;
import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';
import 'exercise_detector.dart';

class TreePoseDetector extends ExerciseDetector {
  double? _lastFrameTimestamp;
  final List<double> _swayDeviations = [];
  Point3D? _baselineCentroid;
  final AdaptiveAngleFilter _angleFilter = AdaptiveAngleFilter();

  TreePoseDetector() : super(ExerciseType.treePose);

  double get swayStabilityScore {
    if (_swayDeviations.isEmpty) return 92.0;
    var sum = 0.0;
    for (int i = 0; i < _swayDeviations.length; i++) {
      sum += _swayDeviations[i];
    }
    final meanDev = sum / _swayDeviations.length;
    // Lower deviation -> higher stability score (0 to 100)
    final score = (100.0 - (meanDev * 500.0)).clamp(40.0, 100.0);
    return double.parse(score.toStringAsFixed(1));
  }

  @override
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds) {
    final leftHip = landmarks[23];
    final rightHip = landmarks[24];
    final leftKnee = landmarks[25];
    final rightKnee = landmarks[26];
    final leftAnkle = landmarks[27];
    final rightAnkle = landmarks[28];

    if (!VectorMath.allReliable([
      leftHip,
      rightHip,
      leftKnee,
      rightKnee,
      leftAnkle,
      rightAnkle,
    ])) {
      _lastFrameTimestamp = null;
      return ExerciseState(holdSeconds: holdSeconds, currentAngle: 180.0, isHolding: false);
    }

    final Point3D lHip = leftHip!;
    final Point3D rHip = rightHip!;
    final Point3D lKnee = leftKnee!;
    final Point3D rKnee = rightKnee!;
    final Point3D lAnkle = leftAnkle!;
    final Point3D rAnkle = rightAnkle!;

    final leftKneeAngle = VectorMath.calculateAngle(lHip, lKnee, lAnkle);
    final rightKneeAngle = VectorMath.calculateAngle(rHip, rKnee, rAnkle);

    // Standing leg is the straight one (> 168°); lifted foot rests on inner thigh/calf (< 100°)
    final bool isLeftStanding = leftKneeAngle > rightKneeAngle;
    final rawStandingLegAngle = isLeftStanding ? leftKneeAngle : rightKneeAngle;
    final standingLegAngle = _angleFilter.filter(rawStandingLegAngle, timestampSeconds);

    // Hip tilt: difference in Y coordinates between left and right hip
    final hipDy = (lHip.y - rHip.y).abs();
    final hipDx = (lHip.x - rHip.x).abs();
    final hipTiltAngle = hipDx > 1e-4 ? (math.atan2(hipDy, hipDx) * 180.0 / math.pi) : 0.0;

    final List<String> activeFaults = [];
    if (hipTiltAngle > 8.0) {
      activeFaults.add('pelvis_lateral_tilt');
      recordFault('pelvis_lateral_tilt');
    }

    // Centroid sway calculation
    final currentCentroid = Point3D(
      (lHip.x + rHip.x) / 2.0,
      (lHip.y + rHip.y) / 2.0,
      (lHip.z + rHip.z) / 2.0,
    );

    if (_baselineCentroid == null) {
      _baselineCentroid = currentCentroid;
    } else {
      final dev = VectorMath.distance(_baselineCentroid!, currentCentroid);
      _swayDeviations.add(dev);
      if (_swayDeviations.length > 150) {
        _swayDeviations.removeAt(0);
      }
    }

    final dt = _lastFrameTimestamp != null
        ? (timestampSeconds - _lastFrameTimestamp!).clamp(0.0, 0.5)
        : 0.033;
    _lastFrameTimestamp = timestampSeconds;

    // Tree pose alignment criteria: standing leg > 168° and hip tilt < 8°
    final bool isHolding = standingLegAngle >= 168.0 && hipTiltAngle <= 8.0;
    if (isHolding) {
      addHoldTime(dt);
    }

    recordPeakAngle('standing_leg_angle', standingLegAngle);
    recordPeakAngle('hip_tilt_angle', hipTiltAngle);

    return ExerciseState(
      repCount: holdSeconds.toInt(),
      holdSeconds: holdSeconds,
      currentAngle: standingLegAngle,
      activeFaults: activeFaults,
      isHolding: isHolding,
      activePhase: isHolding ? 'balanced_hold' : 'balancing',
      confidence: (lKnee.likelihood + rKnee.likelihood) / 2.0,
    );
  }

  @override
  void reset() {
    super.reset();
    _lastFrameTimestamp = null;
    _swayDeviations.clear();
    _baselineCentroid = null;
    _angleFilter.reset();
  }
}
