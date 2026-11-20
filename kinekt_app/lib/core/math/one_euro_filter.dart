import 'dart:math' as math;

import 'vector_math.dart';

/// Low-pass filter component used by [OneEuroFilter1D].
class LowPassFilter {
  double _hatXPrev = 0.0;
  bool _isInitialized = false;

  double filter(double x, double alpha) {
    if (!_isInitialized) {
      _hatXPrev = x;
      _isInitialized = true;
      return x;
    }
    final hatX = alpha * x + (1.0 - alpha) * _hatXPrev;
    _hatXPrev = hatX;
    return hatX;
  }

  double get last => _hatXPrev;

  bool get isInitialized => _isInitialized;

  void reset() {
    _isInitialized = false;
    _hatXPrev = 0.0;
  }
}

/// One-Euro Filter in Dart for 1D scalar smoothing without phase delay.
///
/// Reference: Casiez, Roussel & Vogel, CHI 2012.
/// The derivative is estimated from the previous *raw* sample and smoothed by
/// a second low-pass filter, exactly as in the reference implementation.
class OneEuroFilter1D {
  final double minCutoff;
  final double beta;
  final double dCutoff;

  /// Fallback frame interval used when timestamps are missing or go backwards.
  final double defaultDt;

  final LowPassFilter _xFilter = LowPassFilter();
  double? _lastTimestamp;
  double? _lastRaw;
  double _lastDerivative = 0.0;

  OneEuroFilter1D({
    this.minCutoff = 0.05,
    this.beta = 10.0,
    this.dCutoff = 1.0,
    this.defaultDt = 1.0 / 30.0,
  });

  double _alpha(double dt, double cutoff) {
    final tau = 1.0 / (2.0 * math.pi * math.max(cutoff, 1e-6));
    return 1.0 / (1.0 + tau / dt);
  }

  /// Filters [x] sampled at [timestamp] (seconds).
  ///
  /// [objectScale]: Scale factor (e.g. torso length in normalized units).
  ///   Normalizing velocity by scale makes jitter reduction distance-invariant.
  /// [confidence]: Landmark in-frame likelihood in [0, 1]. Attenuates innovation
  ///   when confidence drops, preventing noisy occlusions from corrupting state.
  double filter(
    double x,
    double timestamp, {
    double objectScale = 1.0,
    double confidence = 1.0,
  }) {
    if (!x.isFinite) {
      return _xFilter.isInitialized ? _xFilter.last : 0.0;
    }

    final last = _lastTimestamp;
    if (last == null) {
      _lastTimestamp = timestamp;
      _lastRaw = x;
      _lastDerivative = 0.0;
      return _xFilter.filter(x, 1.0);
    }

    var dt = timestamp - last;
    if (dt <= 0.0) {
      dt = defaultDt;
    } else if (dt > 0.5) {
      _lastTimestamp = timestamp;
      _lastRaw = x;
      _lastDerivative = 0.0;
      _xFilter.reset();
      return _xFilter.filter(x, 1.0);
    }
    dt = dt.clamp(1.0 / 240.0, 0.25);
    _lastTimestamp = timestamp;

    // Canonical derivative estimate: previous raw sample, then low-pass.
    final dx = (x - _lastRaw!) / dt;
    final alphaD = _alpha(dt, dCutoff);
    _lastDerivative = alphaD * dx + (1.0 - alphaD) * _lastDerivative;

    // Distance-invariant speed scaled by object scale (e.g. torso length)
    final safeScale = math.max(objectScale, 0.05);
    final normalizedSpeed = _lastDerivative.abs() / safeScale;

    // Adaptive cutoff based on smoothed speed.
    final cutoff = minCutoff + beta * normalizedSpeed;
    var alpha = _alpha(dt, cutoff);

    // Confidence-weighted innovation: reduce filter responsiveness if sample is noisy
    if (confidence < 1.0) {
      final confFactor = math.max(confidence * confidence, 0.05);
      alpha *= confFactor;
    }

    final smoothed = _xFilter.filter(x, alpha);
    _lastRaw = x;
    return smoothed;
  }

  /// Smoothed derivative of the signal, in units per second.
  double get derivative => _lastDerivative;

  double get lastFiltered => _xFilter.last;

  bool get isInitialized => _xFilter.isInitialized;

  void reset() {
    _xFilter.reset();
    _lastTimestamp = null;
    _lastRaw = null;
    _lastDerivative = 0.0;
  }
}

/// 3D One-Euro filter smoothing X, Y and Z coordinates of a joint landmark.
///
/// Depth (z) is filtered with a lower cutoff because ML Kit's z estimate is
/// noticeably noisier than x/y and is reported in image pixels.
class OneEuroFilter3D {
  final OneEuroFilter1D _filterX;
  final OneEuroFilter1D _filterY;
  final OneEuroFilter1D _filterZ;

  OneEuroFilter3D({
    double minCutoff = 0.05,
    double beta = 10.0,
    double dCutoff = 1.0,
    double zMinCutoff = 0.02,
    double zBeta = 2.0,
    double defaultDt = 1.0 / 30.0,
  })  : _filterX = OneEuroFilter1D(
          minCutoff: minCutoff,
          beta: beta,
          dCutoff: dCutoff,
          defaultDt: defaultDt,
        ),
        _filterY = OneEuroFilter1D(
          minCutoff: minCutoff,
          beta: beta,
          dCutoff: dCutoff,
          defaultDt: defaultDt,
        ),
        _filterZ = OneEuroFilter1D(
          minCutoff: zMinCutoff,
          beta: zBeta,
          dCutoff: dCutoff,
          defaultDt: defaultDt,
        );

  Point3D filter(
    Point3D point,
    double timestamp, {
    double objectScale = 1.0,
  }) {
    final conf = point.likelihood.clamp(0.0, 1.0);
    final x = _filterX.filter(
      point.x,
      timestamp,
      objectScale: objectScale,
      confidence: conf,
    );
    final y = _filterY.filter(
      point.y,
      timestamp,
      objectScale: objectScale,
      confidence: conf,
    );
    final z = _filterZ.filter(
      point.z,
      timestamp,
      objectScale: objectScale,
      confidence: conf,
    );
    return Point3D(x, y, z, point.likelihood, point.visible);
  }

  Point3D get velocity => Point3D(
        _filterX.derivative,
        _filterY.derivative,
        _filterZ.derivative,
      );

  Point3D get lastFiltered => Point3D(
        _filterX.lastFiltered,
        _filterY.lastFiltered,
        _filterZ.lastFiltered,
      );

  bool get isInitialized => _filterX.isInitialized;

  void reset() {
    _filterX.reset();
    _filterY.reset();
    _filterZ.reset();
  }
}
