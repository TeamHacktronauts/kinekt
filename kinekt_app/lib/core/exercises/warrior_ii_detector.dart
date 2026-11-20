import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';
import 'exercise_detector.dart';

class WarriorIiDetector extends ExerciseDetector {
  double? _lastFrameTimestamp;
  final AdaptiveAngleFilter _kneeFilter = AdaptiveAngleFilter();
  final AdaptiveAngleFilter _armFilter = AdaptiveAngleFilter();

  WarriorIiDetector() : super(ExerciseType.warriorIi);

  @override
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds) {
    final leftShoulder = landmarks[11];
    final rightShoulder = landmarks[12];
    final leftWrist = landmarks[15];
    final rightWrist = landmarks[16];
    final leftHip = landmarks[23];
    final rightHip = landmarks[24];
    final leftKnee = landmarks[25];
    final rightKnee = landmarks[26];
    final leftAnkle = landmarks[27];
    final rightAnkle = landmarks[28];

    if (!VectorMath.allReliable([
      leftShoulder,
      rightShoulder,
      leftWrist,
      rightWrist,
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

    final Point3D lShoulder = leftShoulder!;
    final Point3D rShoulder = rightShoulder!;
    final Point3D lWrist = leftWrist!;
    final Point3D rWrist = rightWrist!;
    final Point3D lHip = leftHip!;
    final Point3D rHip = rightHip!;
    final Point3D lKnee = leftKnee!;
    final Point3D rKnee = rightKnee!;
    final Point3D lAnkle = leftAnkle!;
    final Point3D rAnkle = rightAnkle!;

    final leftKneeAngle = VectorMath.calculateAngle(lHip, lKnee, lAnkle);
    final rightKneeAngle = VectorMath.calculateAngle(rHip, rKnee, rAnkle);

    // Identify front leg (the bent one, 85-105°) vs back leg (>165°)
    final bool isLeftFront = leftKneeAngle < rightKneeAngle;
    final rawFrontKneeAngle = isLeftFront ? leftKneeAngle : rightKneeAngle;
    final frontKneeAngle = _kneeFilter.filter(rawFrontKneeAngle, timestampSeconds);
    final backKneeAngle = isLeftFront ? rightKneeAngle : leftKneeAngle;

    // Arm horizontal alignment (left wrist - midpoint shoulders - right wrist)
    final midShoulder = Point3D(
      (lShoulder.x + rShoulder.x) / 2.0,
      (lShoulder.y + rShoulder.y) / 2.0,
      (lShoulder.z + rShoulder.z) / 2.0,
    );
    final rawArmSpanAngle = VectorMath.calculateAngle(lWrist, midShoulder, rWrist);
    final armSpanAngle = _armFilter.filter(rawArmSpanAngle, timestampSeconds);

    // Torso vertical alignment
    final midHip = Point3D(
      (lHip.x + rHip.x) / 2.0,
      (lHip.y + rHip.y) / 2.0,
      (lHip.z + rHip.z) / 2.0,
    );
    final torsoLean = VectorMath.calculateTrunkLean(midShoulder, midHip);

    final List<String> activeFaults = [];
    if (torsoLean > 15.0) {
      activeFaults.add('torso_lateral_tilt');
      recordFault('torso_lateral_tilt');
    }
    if (armSpanAngle < 165.0 || armSpanAngle > 185.0) {
      activeFaults.add('arms_not_horizontal');
      recordFault('arms_not_horizontal');
    }

    final dt = _lastFrameTimestamp != null
        ? (timestampSeconds - _lastFrameTimestamp!).clamp(0.0, 0.5)
        : 0.033;
    _lastFrameTimestamp = timestampSeconds;

    // Check if pose aligns with Warrior II criteria:
    // Front knee 85°-105°, back knee > 165°, arms horizontal 165°-185°
    final bool isFrontKneeAligned = frontKneeAngle >= 85.0 && frontKneeAngle <= 105.0;
    final bool isBackKneeAligned = backKneeAngle >= 165.0;
    final bool isArmSpanAligned = armSpanAngle >= 165.0 && armSpanAngle <= 185.0;

    final isHolding = isFrontKneeAligned && isBackKneeAligned && isArmSpanAligned;
    if (isHolding) {
      addHoldTime(dt);
    }

    recordPeakAngle('front_knee_angle', frontKneeAngle);
    recordPeakAngle('arm_span_angle', armSpanAngle);

    return ExerciseState(
      repCount: holdSeconds.toInt(),
      holdSeconds: holdSeconds,
      currentAngle: frontKneeAngle,
      activeFaults: activeFaults,
      isHolding: isHolding,
      activePhase: isHolding ? 'aligned_hold' : 'adjusting',
      confidence: (lKnee.likelihood +
              rKnee.likelihood +
              lWrist.likelihood +
              rWrist.likelihood) /
          4.0,
    );
  }

  @override
  void reset() {
    super.reset();
    _lastFrameTimestamp = null;
    _kneeFilter.reset();
    _armFilter.reset();
  }
}
