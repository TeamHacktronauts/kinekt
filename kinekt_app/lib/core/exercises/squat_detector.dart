import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';
import 'exercise_detector.dart';

class SquatDetector extends ExerciseDetector {
  String _phase = 'up'; // 'up', 'descending', 'bottom', 'ascending'
  double _minKneeAngleInRep = 180.0;
  double _maxTrunkLeanInRep = 0.0;
  double _maxValgusInRep = 0.0;
  bool _lastUseLeft = true;
  final AdaptiveAngleFilter _angleFilter = AdaptiveAngleFilter();

  SquatDetector() : super(ExerciseType.bodyweightSquat);

  @override
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds) {
    // Left or right leg (use the side with higher average confidence)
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

    final double leftScore = leftLegReliable ? _legScore(leftHip!, leftKnee!, leftAnkle!) : -1.0;
    final double rightScore = rightLegReliable ? _legScore(rightHip!, rightKnee!, rightAnkle!) : -1.0;

    // Hysteresis bias of +0.10 to currently tracked leg prevents frame-by-frame leg flipping
    final bool useLeft;
    if (leftLegReliable && rightLegReliable) {
      useLeft = _lastUseLeft ? (leftScore + 0.10 >= rightScore) : (leftScore > rightScore + 0.10);
    } else {
      useLeft = leftLegReliable;
    }
    _lastUseLeft = useLeft;

    final Point3D hip = (useLeft ? leftHip : rightHip)!;
    final Point3D knee = (useLeft ? leftKnee : rightKnee)!;
    final Point3D ankle = (useLeft ? leftAnkle : rightAnkle)!;
    final Point3D? shoulder = useLeft
        ? (leftShoulder?.isReliable == true ? leftShoulder : rightShoulder)
        : (rightShoulder?.isReliable == true ? rightShoulder : leftShoulder);
    final Point3D? reliableShoulder =
        shoulder?.isReliable == true ? shoulder : null;

    final rawKneeAngle = VectorMath.calculateAngle(hip, knee, ankle);
    final kneeAngle = _angleFilter.filter(rawKneeAngle, timestampSeconds);
    final double? trunkLean = reliableShoulder == null
        ? null
        : VectorMath.calculateTrunkLean(reliableShoulder, hip);
    final valgus = VectorMath.calculateKneeValgus(hip, knee, ankle);

    final List<String> activeFaults = [];

    // Check faults
    if (trunkLean != null && trunkLean > 45.0) {
      activeFaults.add('trunk_excessive_lean');
      recordFault('trunk_excessive_lean');
    }
    if (valgus > 12.0) {
      activeFaults.add('knee_inward_drift');
      recordFault('knee_inward_drift');
    }

    _minKneeAngleInRep = kneeAngle < _minKneeAngleInRep ? kneeAngle : _minKneeAngleInRep;
    _maxTrunkLeanInRep = trunkLean != null && trunkLean > _maxTrunkLeanInRep
        ? trunkLean
        : _maxTrunkLeanInRep;
    _maxValgusInRep = valgus > _maxValgusInRep ? valgus : _maxValgusInRep;

    // Rep State Machine: down < 100°, up > 160°
    if (kneeAngle < 100.0) {
      if (_phase == 'up' || _phase == 'descending') {
        _phase = 'bottom';
      }
    } else if (kneeAngle < 140.0) {
      if (_phase == 'up') {
        _phase = 'descending';
      }
    } else if (kneeAngle > 160.0) {
      if (_phase == 'bottom' || _phase == 'ascending') {
        recordPeakAngle('min_knee_angle', _minKneeAngleInRep);
        recordPeakAngle('max_trunk_lean', _maxTrunkLeanInRep);
        incrementRep(timestampSeconds, {
          'knee_angle': _minKneeAngleInRep,
          'trunk_lean': _maxTrunkLeanInRep,
          'valgus_drift': _maxValgusInRep,
        });

        _phase = 'up';
        _minKneeAngleInRep = 180.0;
        _maxTrunkLeanInRep = 0.0;
        _maxValgusInRep = 0.0;
      }
    } else if (kneeAngle > 110.0) {
      if (_phase == 'bottom') {
        _phase = 'ascending';
      }
    }

    return ExerciseState(
      repCount: repCount,
      currentAngle: kneeAngle,
      activeFaults: activeFaults,
      activePhase: _phase,
      confidence: (knee.likelihood + hip.likelihood + ankle.likelihood) / 3.0,
    );
  }

  static double _legScore(Point3D hip, Point3D knee, Point3D ankle) =>
      (hip.likelihood + knee.likelihood + ankle.likelihood) / 3.0;

  @override
  void reset() {
    super.reset();
    _phase = 'up';
    _minKneeAngleInRep = 180.0;
    _maxTrunkLeanInRep = 0.0;
    _maxValgusInRep = 0.0;
    _angleFilter.reset();
    _lastUseLeft = true;
  }
}
