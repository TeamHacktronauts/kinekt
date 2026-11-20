import '../math/vector_math.dart';
import '../../models/session_telemetry.dart';

/// Base interface for deterministic on-device reflex exercise detectors.
abstract class ExerciseDetector {
  final ExerciseType exerciseType;
  int _repCount = 0;
  double _holdSeconds = 0.0;
  final Map<String, int> _faultCounts = {};
  final Map<String, double> _peakAngles = {};
  final List<LandmarkFrame> _recordedFrames = [];
  double? _lastRepTimestampSeconds;
  double _totalRepDurationSum = 0.0;

  ExerciseDetector(this.exerciseType);

  int get repCount => _repCount;
  double get holdSeconds => _holdSeconds;
  Map<String, int> get faultCounts => Map.unmodifiable(_faultCounts);
  Map<String, double> get peakAngles => Map.unmodifiable(_peakAngles);
  List<LandmarkFrame> get recordedFrames => List.unmodifiable(_recordedFrames);

  double get avgTempoSeconds =>
      _repCount > 0 ? _totalRepDurationSum / _repCount : 2.5;

  void recordFault(String faultKey) {
    _faultCounts[faultKey] = (_faultCounts[faultKey] ?? 0) + 1;
  }

  void recordPeakAngle(String angleKey, double value) {
    final current = _peakAngles[angleKey];
    if (current == null) {
      _peakAngles[angleKey] = value;
    } else {
      // Keep most extreme angle
      _peakAngles[angleKey] = value < current ? value : current;
    }
  }

  bool incrementRep(double timestampSeconds, Map<String, double> peakAnglesForRep) {
    // Rep debounce: reject double-triggers from noisy signal chatter (<450 ms interval)
    if (_lastRepTimestampSeconds != null &&
        (timestampSeconds - _lastRepTimestampSeconds!) < 0.45) {
      return false;
    }

    _repCount++;
    if (_lastRepTimestampSeconds != null) {
      final repDuration = timestampSeconds - _lastRepTimestampSeconds!;
      if (repDuration >= 0.45 && repDuration < 10.0) {
        _totalRepDurationSum += repDuration;
      }
    }
    _lastRepTimestampSeconds = timestampSeconds;

    // Record downsampled key frame for the 2KB telemetry
    if (_recordedFrames.length < 10) {
      _recordedFrames.add(
        LandmarkFrame(
          timestampMs: (timestampSeconds * 1000).toInt(),
          repNumber: _repCount,
          phase: 'peak',
          angles: Map.from(peakAnglesForRep),
        ),
      );
    }
    return true;
  }

  void addHoldTime(double deltaSeconds) {
    _holdSeconds += deltaSeconds;
  }

  /// Processes a frame with 33 BlazePose landmarks.
  /// Returns updated [ExerciseState] with angle, phase, and active fault cues.
  ExerciseState processFrame(Map<int, Point3D> landmarks, double timestampSeconds);

  void reset() {
    _repCount = 0;
    _holdSeconds = 0.0;
    _faultCounts.clear();
    _peakAngles.clear();
    _recordedFrames.clear();
    _lastRepTimestampSeconds = null;
    _totalRepDurationSum = 0.0;
  }
}

/// Adaptive angle filter that eliminates HUD angle flicker during stationary holds
/// while maintaining zero phase lag during dynamic movement.
class AdaptiveAngleFilter {
  double _filtered = 180.0;
  double? _lastTimestamp;
  bool _initialized = false;

  double filter(double rawAngle, [double? timestampSeconds]) {
    if (!rawAngle.isFinite) {
      return _filtered;
    }
    if (!_initialized) {
      _filtered = rawAngle;
      _lastTimestamp = timestampSeconds;
      _initialized = true;
      return rawAngle;
    }

    // Discontinuity / pause / test frame check:
    // If the gap between frames is >= 0.25s or negative, snap immediately
    // so discrete test frames and resumed streams do not lag.
    if (timestampSeconds != null && _lastTimestamp != null) {
      final dt = timestampSeconds - _lastTimestamp!;
      _lastTimestamp = timestampSeconds;
      if (dt >= 0.25 || dt < 0.0) {
        _filtered = rawAngle;
        return rawAngle;
      }
    } else if (timestampSeconds != null) {
      _lastTimestamp = timestampSeconds;
    }

    final diff = (rawAngle - _filtered).abs();
    // High velocity/jump (>8°): snap quickly (alpha=0.75) to prevent lag.
    // Moderate motion (3°–8°): smooth moderately (alpha=0.45).
    // Stationary hold (<3°): heavy smoothing (alpha=0.20) to eliminate jitter.
    final alpha = diff > 8.0 ? 0.75 : (diff > 3.0 ? 0.45 : 0.20);
    _filtered += (rawAngle - _filtered) * alpha;
    return _filtered;
  }

  void reset([double initial = 180.0]) {
    _filtered = initial;
    _lastTimestamp = null;
    _initialized = false;
  }
}
