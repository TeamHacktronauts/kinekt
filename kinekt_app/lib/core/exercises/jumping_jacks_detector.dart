import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';
import 'exercise_detector.dart';

class JumpingJacksDetector extends ExerciseDetector {
  bool _isOpen = false;
  final AdaptiveAngleFilter _angleFilter = AdaptiveAngleFilter();

  JumpingJacksDetector() : super(ExerciseType.jumpingJacks);

  @override
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds) {
    final leftShoulder = landmarks[11];
    final rightShoulder = landmarks[12];
    final leftWrist = landmarks[15];
    final rightWrist = landmarks[16];
    final leftHip = landmarks[23];
    final rightHip = landmarks[24];
    final leftAnkle = landmarks[27];
    final rightAnkle = landmarks[28];

    // Jumping jacks are symmetric: every referenced joint must be measured
    // this frame (predicted/coasted joints are excluded).
    if (!VectorMath.allReliable([
      leftShoulder,
      rightShoulder,
      leftWrist,
      rightWrist,
      leftHip,
      rightHip,
      leftAnkle,
      rightAnkle,
    ])) {
      return ExerciseState(repCount: repCount, currentAngle: 0.0);
    }

    final Point3D lShoulder = leftShoulder!;
    final Point3D rShoulder = rightShoulder!;
    final Point3D lWrist = leftWrist!;
    final Point3D rWrist = rightWrist!;
    final Point3D lHip = leftHip!;
    final Point3D rHip = rightHip!;
    final Point3D lAnkle = leftAnkle!;
    final Point3D rAnkle = rightAnkle!;

    // Arm elevation angles: hip-shoulder-wrist
    final leftArmAngle = VectorMath.calculateAngle(lHip, lShoulder, lWrist);
    final rightArmAngle = VectorMath.calculateAngle(rHip, rShoulder, rWrist);
    final rawAvgArmAngle = (leftArmAngle + rightArmAngle) / 2.0;
    final avgArmAngle = _angleFilter.filter(rawAvgArmAngle, timestampSeconds);

    // Ankle spread vs shoulder width ratio
    final shoulderDist = VectorMath.distance(lShoulder, rShoulder);
    final ankleDist = VectorMath.distance(lAnkle, rAnkle);
    final spreadRatio = shoulderDist > 1e-4 ? ankleDist / shoulderDist : 1.0;

    final List<String> activeFaults = [];

    // Asymmetry check > 15°
    if ((leftArmAngle - rightArmAngle).abs() > 15.0) {
      activeFaults.add('arm_elevation_asymmetry');
      recordFault('arm_elevation_asymmetry');
    }

    // Rep transition logic
    // Open position: Arms > 145° & ankle spread > 1.4x
    if (!_isOpen && avgArmAngle > 145.0 && spreadRatio > 1.4) {
      _isOpen = true;
    } else if (_isOpen && avgArmAngle < 60.0 && spreadRatio < 1.15) {
      // Returned to neutral standing
      _isOpen = false;
      recordPeakAngle('peak_arm_elevation', avgArmAngle);
      incrementRep(timestampSeconds, {
        'avg_arm_angle': avgArmAngle,
        'spread_ratio': spreadRatio,
      });
    }

    return ExerciseState(
      repCount: repCount,
      currentAngle: avgArmAngle,
      activeFaults: activeFaults,
      activePhase: _isOpen ? 'expanded' : 'neutral',
      confidence: (lShoulder.likelihood +
              rShoulder.likelihood +
              lWrist.likelihood +
              rWrist.likelihood) /
          4.0,
    );
  }

  @override
  void reset() {
    super.reset();
    _isOpen = false;
    _angleFilter.reset();
  }
}
