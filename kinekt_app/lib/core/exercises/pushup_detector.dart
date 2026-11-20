import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';
import 'exercise_detector.dart';

class PushUpDetector extends ExerciseDetector {
  String _phase = 'up'; // 'up', 'descending', 'bottom', 'ascending'
  double _minElbowAngleInRep = 180.0;

  PushUpDetector() : super(ExerciseType.pushUp);

  @override
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds) {
    final leftShoulder = landmarks[11];
    final leftElbow = landmarks[13];
    final leftWrist = landmarks[15];
    final leftHip = landmarks[23];
    final leftAnkle = landmarks[27];

    final rightShoulder = landmarks[12];
    final rightElbow = landmarks[14];
    final rightWrist = landmarks[16];
    final rightHip = landmarks[24];
    final rightAnkle = landmarks[28];

    final bool leftArmReliable =
        VectorMath.allReliable([leftShoulder, leftElbow, leftWrist]);
    final bool rightArmReliable =
        VectorMath.allReliable([rightShoulder, rightElbow, rightWrist]);

    if (!leftArmReliable && !rightArmReliable) {
      return ExerciseState(repCount: repCount, currentAngle: 180.0, activePhase: _phase);
    }

    final bool useLeft = leftArmReliable &&
        (!rightArmReliable ||
            _armScore(leftShoulder!, leftElbow!, leftWrist!) >=
                _armScore(rightShoulder!, rightElbow!, rightWrist!));

    final Point3D shoulder = (useLeft ? leftShoulder : rightShoulder)!;
    final Point3D elbow = (useLeft ? leftElbow : rightElbow)!;
    final Point3D wrist = (useLeft ? leftWrist : rightWrist)!;
    final Point3D? hip = useLeft ? leftHip : rightHip;
    final Point3D? ankle = useLeft ? leftAnkle : rightAnkle;

    final elbowAngle = VectorMath.calculateAngle(shoulder, elbow, wrist);
    final List<String> activeFaults = [];

    // Body alignment check (shoulder - hip - ankle) only when both joints were
    // actually measured this frame.
    if (VectorMath.allReliable([hip, ankle])) {
      final bodyLineAngle =
          VectorMath.calculateSignedSpineAngle(shoulder, hip!, ankle!);
      if (bodyLineAngle < 155.0) {
        activeFaults.add('hip_sag');
        recordFault('hip_sag');
      } else if (bodyLineAngle > 195.0) {
        activeFaults.add('hip_pike');
        recordFault('hip_pike');
      }
    }

    _minElbowAngleInRep = elbowAngle < _minElbowAngleInRep ? elbowAngle : _minElbowAngleInRep;

    // Rep State Machine: down < 90°, up > 155°
    if (elbowAngle < 90.0) {
      if (_phase == 'up' || _phase == 'descending') {
        _phase = 'bottom';
      }
    } else if (elbowAngle < 135.0) {
      if (_phase == 'up') {
        _phase = 'descending';
      }
    } else if (elbowAngle > 155.0) {
      if (_phase == 'bottom' || _phase == 'ascending') {
        recordPeakAngle('min_elbow_angle', _minElbowAngleInRep);
        incrementRep(timestampSeconds, {'elbow_angle': _minElbowAngleInRep});
        _phase = 'up';
        _minElbowAngleInRep = 180.0;
      }
    } else if (elbowAngle > 100.0) {
      if (_phase == 'bottom') {
        _phase = 'ascending';
      }
    }

    return ExerciseState(
      repCount: repCount,
      currentAngle: elbowAngle,
      activeFaults: activeFaults,
      activePhase: _phase,
      confidence: (elbow.likelihood + shoulder.likelihood + wrist.likelihood) / 3.0,
    );
  }

  static double _armScore(Point3D shoulder, Point3D elbow, Point3D wrist) =>
      (shoulder.likelihood + elbow.likelihood + wrist.likelihood) / 3.0;

  @override
  void reset() {
    super.reset();
    _phase = 'up';
    _minElbowAngleInRep = 180.0;
  }
}
