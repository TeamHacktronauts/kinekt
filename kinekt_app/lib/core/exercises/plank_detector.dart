import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';
import 'exercise_detector.dart';

class PlankDetector extends ExerciseDetector {
  double? _lastFrameTimestamp;
  bool _lastUseLeft = true;
  final AdaptiveAngleFilter _angleFilter = AdaptiveAngleFilter();

  PlankDetector() : super(ExerciseType.plank);

  @override
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds) {
    final leftShoulder = landmarks[11];
    final leftHip = landmarks[23];
    final leftAnkle = landmarks[27];

    final rightShoulder = landmarks[12];
    final rightHip = landmarks[24];
    final rightAnkle = landmarks[28];

    final bool leftSideReliable =
        VectorMath.allReliable([leftShoulder, leftHip, leftAnkle]);
    final bool rightSideReliable =
        VectorMath.allReliable([rightShoulder, rightHip, rightAnkle]);

    if (!leftSideReliable && !rightSideReliable) {
      // Do not accrue hold time while the body line is unobserved, and restart
      // the dt clock so the next measured frame cannot credit a phantom hold.
      _lastFrameTimestamp = null;
      return ExerciseState(holdSeconds: holdSeconds, currentAngle: 180.0, isHolding: false);
    }

    final double leftScore = leftSideReliable
        ? _sideScore(leftShoulder!, leftHip!, leftAnkle!)
        : -1.0;
    final double rightScore = rightSideReliable
        ? _sideScore(rightShoulder!, rightHip!, rightAnkle!)
        : -1.0;

    // Hysteresis bias of +0.10 to currently tracked side prevents frame-by-frame limb flipping
    final bool useLeft;
    if (leftSideReliable && rightSideReliable) {
      useLeft = _lastUseLeft
          ? (leftScore + 0.10 >= rightScore)
          : (leftScore > rightScore + 0.10);
    } else {
      useLeft = leftSideReliable;
    }
    _lastUseLeft = useLeft;

    final Point3D shoulder = (useLeft ? leftShoulder : rightShoulder)!;
    final Point3D hip = (useLeft ? leftHip : rightHip)!;
    final Point3D ankle = (useLeft ? leftAnkle : rightAnkle)!;

    final rawSpineAngle = VectorMath.calculateSignedSpineAngle(shoulder, hip, ankle);
    final spineAngle = _angleFilter.filter(rawSpineAngle, timestampSeconds);
    final List<String> activeFaults = [];
    bool isHolding = false;

    final dt = _lastFrameTimestamp != null
        ? (timestampSeconds - _lastFrameTimestamp!).clamp(0.0, 0.5)
        : 0.033;
    _lastFrameTimestamp = timestampSeconds;

    // Plank alignment rule: 165°–185°
    if (spineAngle >= 165.0 && spineAngle <= 185.0) {
      isHolding = true;
      addHoldTime(dt);
    } else if (spineAngle < 160.0) {
      activeFaults.add('lumbar_sag_too_low');
      recordFault('lumbar_sag_too_low');
    } else if (spineAngle > 190.0) {
      activeFaults.add('hips_piked_too_high');
      recordFault('hips_piked_too_high');
    }

    recordPeakAngle('plank_spine_angle', spineAngle);

    return ExerciseState(
      repCount: holdSeconds.toInt(),
      holdSeconds: holdSeconds,
      currentAngle: spineAngle,
      activeFaults: activeFaults,
      isHolding: isHolding,
      activePhase: isHolding ? 'holding' : 'out_of_alignment',
      confidence: (shoulder.likelihood + hip.likelihood + ankle.likelihood) / 3.0,
    );
  }

  static double _sideScore(Point3D shoulder, Point3D hip, Point3D ankle) =>
      (shoulder.likelihood + hip.likelihood + ankle.likelihood) / 3.0;

  @override
  void reset() {
    super.reset();
    _lastFrameTimestamp = null;
    _angleFilter.reset();
    _lastUseLeft = true;
  }
}
