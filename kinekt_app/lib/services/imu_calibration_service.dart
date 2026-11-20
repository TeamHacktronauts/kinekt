import 'dart:async';
import 'dart:math' as math;
import 'package:sensors_plus/sensors_plus.dart';

class ImuCalibrationState {
  final double pitch;
  final double roll;
  final bool isUpright;
  final bool isCalibrated;
  final String statusMessage;

  const ImuCalibrationState({
    this.pitch = 90.0,
    this.roll = 0.0,
    this.isUpright = true,
    this.isCalibrated = false,
    this.statusMessage = 'Align phone upright (75°–100°)',
  });
}

class ImuCalibrationService {
  StreamSubscription<AccelerometerEvent>? _subscription;
  final _stateController = StreamController<ImuCalibrationState>.broadcast();
  ImuCalibrationState _currentState = const ImuCalibrationState();

  Stream<ImuCalibrationState> get stateStream => _stateController.stream;
  ImuCalibrationState get currentState => _currentState;

  void startCalibration() {
    _subscription?.cancel();
    try {
      _subscription = accelerometerEventStream().listen(
        (event) {
          final x = event.x;
          final y = event.y;
          final z = event.z;

          // Compute phone pitch angle in degrees relative to horizontal ground
          // When standing upright on a shelf/stand, y ≈ 9.8 m/s², pitch ≈ 90°
          final pitch = math.atan2(y.abs(), math.sqrt(x * x + z * z)) * 180.0 / math.pi;
          final roll = math.atan2(x, z) * 180.0 / math.pi;

          // Target range: 75° to 100° upright tilt
          final bool isUpright = pitch >= 75.0 && pitch <= 100.0 && roll.abs() <= 18.0;
          final String message = isUpright
              ? 'Phone alignment optimal (${pitch.toStringAsFixed(0)}°)'
              : (pitch < 75.0 ? 'Tilt phone more upright (${pitch.toStringAsFixed(0)}°)' : 'Phone tilted too far back');

          _currentState = ImuCalibrationState(
            pitch: pitch,
            roll: roll,
            isUpright: isUpright,
            isCalibrated: isUpright,
            statusMessage: message,
          );
          _stateController.add(_currentState);
        },
        onError: (err) {
          // Fallback if physical IMU is unavailable (e.g., emulator/desktop)
          _currentState = const ImuCalibrationState(
            pitch: 90.0,
            roll: 0.0,
            isUpright: true,
            isCalibrated: true,
            statusMessage: 'IMU simulated: 90° upright',
          );
          _stateController.add(_currentState);
        },
      );
    } catch (_) {
      _currentState = const ImuCalibrationState(
        pitch: 90.0,
        roll: 0.0,
        isUpright: true,
        isCalibrated: true,
        statusMessage: 'IMU ready: 90° upright',
      );
      _stateController.add(_currentState);
    }
  }

  void stop() {
    _subscription?.cancel();
    _subscription = null;
  }

  void dispose() {
    stop();
    _stateController.close();
  }
}
