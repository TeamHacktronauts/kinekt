import 'dart:math' as math;

import 'one_euro_filter.dart';
import 'vector_math.dart';

/// Reasons a landmark sample may be coasted instead of measured.
enum LandmarkCoastReason { missing, outOfFrame, outlier }

/// Per-landmark temporal tracker.
///
/// Responsibilities:
///  * hysteresis-based in-frame visibility (ML Kit likelihood is an in-frame
///    probability, not a generic confidence),
///  * innovation gating: reject implausible jumps caused by occlusion or by a
///    different person, then re-acquire only after the raw signal is stable,
///  * velocity prediction / coasting while a joint is hidden or out of frame,
///  * One-Euro smoothing of x/y/z with independent depth tuning.
///
/// All coordinates are in the isotropic normalized space produced by
/// `PoseCoordinateSpace`.
class LandmarkTracker {
  final int index;

  final OneEuroFilter3D _filter;

  /// Likelihood at which an invisible landmark becomes visible again.
  final double visibilityEnter;

  /// Likelihood at which a visible landmark becomes invisible.
  final double visibilityExit;

  /// Maximum plausible jump (normalized units) between consecutive frames.
  final double maxJump;

  /// Frames a landmark may be predicted while hidden before it is frozen.
  final int maxCoastFrames;

  /// Consecutive stable raw frames required to re-acquire after a jump.
  final int reacquireFrames;

  /// Fallback frame interval for out-of-order timestamps.
  final double defaultDt;

  double? _lastTimestamp;
  Point3D? _lastFiltered;
  Point3D _velocity = const Point3D(0, 0, 0);
  double _smoothedLikelihood = 1.0;
  bool _visible = false;
  int _invisibleFrames = 0;
  int _outlierFrames = 0;
  final List<Point3D> _recentRaw = [];

  LandmarkTracker({
    required this.index,
    double minCutoff = 0.05,
    double beta = 10.0,
    double dCutoff = 1.0,
    double zMinCutoff = 0.02,
    double zBeta = 2.0,
    this.visibilityEnter = 0.55,
    this.visibilityExit = 0.35,
    this.maxJump = 0.25,
    this.maxCoastFrames = 12,
    this.reacquireFrames = 3,
    this.defaultDt = 1.0 / 30.0,
  }) : _filter = OneEuroFilter3D(
          minCutoff: minCutoff,
          beta: beta,
          dCutoff: dCutoff,
          zMinCutoff: zMinCutoff,
          zBeta: zBeta,
          defaultDt: defaultDt,
        );

  /// Creates a tracker with biomechanically tuned parameters for a specific joint.
  ///
  ///  - **Torso / Pelvis (11, 12, 23, 24):** High mass, anchor baseline (`minCutoff = 0.03`, `beta = 5.0`).
  ///  - **Face / Head (0..10):** Optical noise suppression (`minCutoff = 0.035`, `beta = 6.0`).
  ///  - **Hinges (13, 14, 25, 26):** Elbows & knees, balanced for exercise flexion (`minCutoff = 0.05`, `beta = 10.0`).
  ///  - **Distal Extremities (15..22, 27..32):** Wrists, hands, ankles, feet, high speed (`minCutoff = 0.06`, `beta = 15.0`).
  factory LandmarkTracker.forJoint(int index, {double defaultDt = 1.0 / 30.0}) {
    if (index >= 0 && index <= 10) {
      return LandmarkTracker(
        index: index,
        minCutoff: 0.035,
        beta: 6.0,
        zMinCutoff: 0.02,
        zBeta: 2.0,
        maxJump: 0.20,
        defaultDt: defaultDt,
      );
    } else if (index == 11 || index == 12 || index == 23 || index == 24) {
      return LandmarkTracker(
        index: index,
        minCutoff: 0.03,
        beta: 5.0,
        zMinCutoff: 0.02,
        zBeta: 1.5,
        maxJump: 0.20,
        defaultDt: defaultDt,
      );
    } else if (index == 13 || index == 14 || index == 25 || index == 26) {
      return LandmarkTracker(
        index: index,
        minCutoff: 0.05,
        beta: 10.0,
        zMinCutoff: 0.025,
        zBeta: 2.0,
        maxJump: 0.25,
        defaultDt: defaultDt,
      );
    } else {
      return LandmarkTracker(
        index: index,
        minCutoff: 0.06,
        beta: 15.0,
        zMinCutoff: 0.03,
        zBeta: 2.5,
        maxJump: 0.35,
        defaultDt: defaultDt,
      );
    }
  }

  bool get isInitialized => _lastFiltered != null;

  Point3D? get lastFiltered => _lastFiltered;

  bool get isVisible => _visible;

  double get smoothedLikelihood => _smoothedLikelihood;

  /// Processes a raw landmark sample measured at [timestamp] (seconds).
  ///
  /// The returned point always has `visible` and `likelihood` set so callers
  /// can distinguish measured samples from predictions.
  Point3D update(Point3D raw, double timestamp, {double objectScale = 1.0}) {
    if (!raw.isFinite) {
      return _currentEstimate(predicted: true);
    }

    final dt = _resolveDt(timestamp);
    final likelihood = raw.likelihood.clamp(0.0, 1.0);
    // Recover confidence quickly after an occlusion but still smooth spurious
    // downward spikes.
    final double likelihoodAlpha =
        likelihood > _smoothedLikelihood ? 0.6 : 0.30;
    _smoothedLikelihood =
        _lerpDouble(_smoothedLikelihood, likelihood, likelihoodAlpha);

    if (dt == null) {
      _initialize(raw);
      return _emit(raw, predicted: false);
    }

    final bool inFrame =
        _visible ? likelihood >= visibilityExit : likelihood >= visibilityEnter;
    final bool sane = _withinExtendedFrame(raw);

    if (!inFrame || !sane) {
      _outlierFrames = 0;
      _recentRaw.clear();
      return _coast(dt, LandmarkCoastReason.outOfFrame);
    }

    final safeScale = math.max(objectScale, 0.1);

    // Physiological Z-clamping prevents monocular depth regression spikes
    // from distorting the tracking filter.
    final maxZ = safeScale * 2.5;
    final boundedZ = raw.z.clamp(-maxZ, maxZ);
    final boundedRaw = Point3D(raw.x, raw.y, boundedZ, likelihood, raw.visible);

    // Innovation gating against the predicted position with object scale.
    final predicted = _predict(dt);
    if (predicted != null) {
      final jump = VectorMath.distance2D(predicted, boundedRaw);
      final threshold = math.max(
        maxJump * safeScale,
        _velocity.magnitude2D * dt * 1.5 + 0.04 * safeScale,
      );
      if (jump > threshold) {
        _outlierFrames++;
        _recentRaw.add(boundedRaw);
        if (_recentRaw.length > reacquireFrames) {
          _recentRaw.removeAt(0);
        }
        if (_outlierFrames >= reacquireFrames && _rawIsStable(safeScale)) {
          // The raw signal has been stable at a new location for long enough:
          // this is a genuine re-acquisition, not an occlusion glitch.
          _initialize(boundedRaw);
          return _emit(boundedRaw, predicted: false);
        }
        return _coast(dt, LandmarkCoastReason.outlier);
      }
    }

    _outlierFrames = 0;
    _recentRaw.clear();

    final filtered = _filter.filter(boundedRaw, timestamp, objectScale: objectScale);
    final last = _lastFiltered;
    if (last != null) {
      final instantVelocity = (filtered - last) / dt;
      _velocity = VectorMath.lerp(_velocity, instantVelocity, 0.25);
      const maxSpeed = 8.0;
      if (_velocity.magnitude2D > maxSpeed) {
        _velocity = _velocity.normalized() * maxSpeed;
      }
    }

    _lastFiltered = filtered;
    _invisibleFrames = 0;
    _visible = true;
    return _emit(filtered, predicted: false);
  }

  /// Advances the tracker without a measurement (no pose / subject rejected).
  Point3D coast(double timestamp) {
    if (!isInitialized) {
      return _currentEstimate(predicted: true);
    }
    final dt = _resolveDt(timestamp);
    if (dt == null) {
      return _currentEstimate(predicted: true);
    }
    return _coast(dt, LandmarkCoastReason.missing);
  }

  void reset() {
    _filter.reset();
    _lastTimestamp = null;
    _lastFiltered = null;
    _velocity = const Point3D(0, 0, 0);
    _smoothedLikelihood = 1.0;
    _visible = false;
    _invisibleFrames = 0;
    _outlierFrames = 0;
    _recentRaw.clear();
  }

  double? _resolveDt(double timestamp) {
    final last = _lastTimestamp;
    _lastTimestamp = timestamp;
    if (last == null) return null;
    final dt = timestamp - last;
    if (dt <= 0.0) return defaultDt;
    if (dt > 0.5) return null; // long gap: caller re-initialises
    return dt.clamp(1.0 / 240.0, 0.25);
  }

  void _initialize(Point3D raw) {
    _filter.reset();
    _lastFiltered = raw;
    _velocity = const Point3D(0, 0, 0);
    _smoothedLikelihood = raw.likelihood.clamp(0.0, 1.0);
    _visible = _smoothedLikelihood >= visibilityEnter;
    _invisibleFrames = 0;
    _outlierFrames = 0;
    _recentRaw.clear();
    _filter.filter(raw, _lastTimestamp ?? 0.0);
  }

  Point3D? _predict(double dt) {
    final last = _lastFiltered;
    if (last == null) return null;
    return last + _velocity * dt;
  }

  Point3D _coast(double dt, LandmarkCoastReason reason) {
    _invisibleFrames++;
    _visible = false;

    final last = _lastFiltered!;
    // Keep the re-acquisition state intact: an outlier coast is precisely what
    // lets [_rawIsStable] count consecutive stable samples.
    final predicted = last + _velocity * dt;
    // Bleed off velocity while unobserved so a long occlusion cannot fling the
    // prediction far away from where the joint really is.
    _velocity = _velocity * 0.85;

    if (_invisibleFrames <= maxCoastFrames) {
      final decay = _invisibleFrames > 3 ? 0.60 : (reason == LandmarkCoastReason.outlier ? 0.80 : 0.90);
      return Point3D(
        predicted.x.clamp(-0.5, 1.5),
        predicted.y.clamp(-0.5, 1.5),
        predicted.z.clamp(-1.0, 1.0),
        _smoothedLikelihood * decay,
        false,
      );
    }
    // Too long without a measurement: freeze rather than drift.
    return Point3D(last.x, last.y, last.z, 0.0, false);
  }

  Point3D _currentEstimate({required bool predicted}) {
    final last = _lastFiltered;
    if (last == null) {
      return const Point3D(0, 0, 0, 0.0, false);
    }
    return Point3D(
      last.x,
      last.y,
      last.z,
      predicted ? _smoothedLikelihood * 0.9 : _smoothedLikelihood,
      !predicted && _visible,
    );
  }

  Point3D _emit(Point3D point, {required bool predicted}) {
    return Point3D(
      point.x,
      point.y,
      point.z,
      _smoothedLikelihood,
      !predicted && _visible,
    );
  }

  bool _withinExtendedFrame(Point3D p) =>
      p.x > -0.6 && p.x < 1.6 && p.y > -0.6 && p.y < 1.6;

  bool _rawIsStable([double safeScale = 1.0]) {
    if (_recentRaw.length < reacquireFrames) return false;
    final maxDist = 0.04 * safeScale;
    for (int i = 0; i < _recentRaw.length; i++) {
      for (int j = i + 1; j < _recentRaw.length; j++) {
        if (VectorMath.distance2D(_recentRaw[i], _recentRaw[j]) > maxDist) {
          return false;
        }
      }
    }
    return true;
  }

  static double _lerpDouble(double a, double b, double t) =>
      a + (b - a) * t.clamp(0.0, 1.0);
}
