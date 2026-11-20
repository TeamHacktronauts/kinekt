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

  void incrementRep(double timestampSeconds, Map<String, double> peakAnglesForRep) {
    _repCount++;
    if (_lastRepTimestampSeconds != null) {
      final repDuration = timestampSeconds - _lastRepTimestampSeconds!;
      if (repDuration > 0.5 && repDuration < 10.0) {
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
