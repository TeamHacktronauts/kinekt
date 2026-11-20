import 'dart:math' as math;

/// 3D vector representation for BlazePose landmarks.
///
/// Coordinates are kept in an *isotropic normalized* space: the detector's
/// rotated image is divided by a single scale (the larger of its width and
/// height) so that x, y and z share the same unit. This keeps 2D/3D angles
/// metrically correct (no aspect-ratio distortion) and keeps z comparable to
/// x/y, which ML Kit reports in image pixels.
class Point3D {
  final double x;
  final double y;
  final double z;

  /// ML Kit in-frame likelihood in `[0, 1]`.
  ///
  /// This is *not* a generic detection confidence: it measures the probability
  /// that the landmark is inside the image frame. It is used for visibility
  /// gating and as a quality signal, never as an angle-correctness score.
  final double likelihood;

  /// True when this sample was measured on the current frame. Predicted /
  /// coasted samples during occlusion or out-of-frame periods are marked
  /// `visible = false` so downstream biomechanical logic can ignore them.
  final bool visible;

  const Point3D(
    this.x,
    this.y, [
    this.z = 0.0,
    this.likelihood = 1.0,
    this.visible = true,
  ]);

  /// True when all three coordinates are finite real numbers.
  bool get isFinite => x.isFinite && y.isFinite && z.isFinite;

  /// A landmark is reliable enough for biomechanical math only when it was
  /// actually observed and its in-frame likelihood is high.
  bool get isReliable => visible && likelihood >= 0.5;

  Point3D operator -(Point3D other) => Point3D(
        x - other.x,
        y - other.y,
        z - other.z,
        (likelihood + other.likelihood) / 2.0,
        visible && other.visible,
      );

  Point3D operator +(Point3D other) => Point3D(
        x + other.x,
        y + other.y,
        z + other.z,
        (likelihood + other.likelihood) / 2.0,
        visible && other.visible,
      );

  Point3D operator *(double scale) => Point3D(
        x * scale,
        y * scale,
        z * scale,
        likelihood,
        visible,
      );

  Point3D operator /(double scale) {
    if (scale.abs() < 1e-12) return this;
    return Point3D(x / scale, y / scale, z / scale, likelihood, visible);
  }

  double dot(Point3D other) => x * other.x + y * other.y + z * other.z;

  double get magnitude => math.sqrt(x * x + y * y + z * z);

  double get magnitude2D => math.sqrt(x * x + y * y);

  Point3D normalized() {
    final m = magnitude;
    if (m < 1e-9) return Point3D(0, 0, 0, likelihood, visible);
    return Point3D(x / m, y / m, z / m, likelihood, visible);
  }

  Point3D copyWith({
    double? x,
    double? y,
    double? z,
    double? likelihood,
    bool? visible,
  }) =>
      Point3D(
        x ?? this.x,
        y ?? this.y,
        z ?? this.z,
        likelihood ?? this.likelihood,
        visible ?? this.visible,
      );

  @override
  String toString() =>
      'Point3D(${x.toStringAsFixed(2)}, ${y.toStringAsFixed(2)}, ${z.toStringAsFixed(2)})';
}

/// Deterministic 3D vector math for biomechanical landmark alignment.
class VectorMath {
  /// Computes the 3D interior angle (in degrees) at joint vertex [b] formed by
  /// points [a]-[b]-[c]. Uses the arccos dot-product formulation clamped to
  /// `[-1.0, 1.0]`. Degenerate (zero-length) vectors return `180.0`.
  static double calculateAngle(Point3D a, Point3D b, Point3D c) {
    final v1 = a - b;
    final v2 = c - b;

    final mag1 = v1.magnitude;
    final mag2 = v2.magnitude;

    if (mag1 < 1e-9 || mag2 < 1e-9) {
      return 180.0;
    }

    final dot = v1.dot(v2);
    final cosAngle = (dot / (mag1 * mag2)).clamp(-1.0, 1.0);
    return math.acos(cosAngle) * 180.0 / math.pi;
  }

  /// Calculates trunk lean relative to the vertical gravity vector
  /// (0° = strictly upright). Uses absolute offsets so the magnitude is
  /// direction-agnostic.
  static double calculateTrunkLean(Point3D shoulder, Point3D hip) {
    final dx = (shoulder.x - hip.x).abs();
    final dy = (shoulder.y - hip.y).abs();
    if (dy < 1e-9) return 90.0;
    return math.atan2(dx, dy) * 180.0 / math.pi;
  }

  /// Calculates knee inward drift (valgus deviation in degrees).
  /// Measures the angle between the hip-ankle vector and hip-knee vector in the
  /// coronal (image) plane.
  static double calculateKneeValgus(Point3D hip, Point3D knee, Point3D ankle) {
    final legVector = ankle - hip;
    final kneeVector = knee - hip;

    final magLeg = legVector.magnitude2D;
    final magKnee = kneeVector.magnitude2D;

    if (magLeg < 1e-9 || magKnee < 1e-9) return 0.0;

    final dot2d = legVector.x * kneeVector.x + legVector.y * kneeVector.y;
    final cosVal = (dot2d / (magLeg * magKnee)).clamp(-1.0, 1.0);
    return math.acos(cosVal) * 180.0 / math.pi;
  }

  /// Euclidean distance between two points in normalized 3D space.
  static double distance(Point3D p1, Point3D p2) => (p1 - p2).magnitude;

  /// Euclidean distance between two points in the image plane (x/y only).
  static double distance2D(Point3D p1, Point3D p2) => (p1 - p2).magnitude2D;

  /// Horizontal angle of arm from shoulder to wrist relative to a horizontal
  /// line. 0° means perfectly horizontal.
  static double calculateHorizontalAlignment(Point3D shoulder, Point3D wrist) {
    final dx = (wrist.x - shoulder.x).abs();
    final dy = (wrist.y - shoulder.y).abs();
    if (dx < 1e-9) return 90.0;
    return math.atan2(dy, dx) * 180.0 / math.pi;
  }

  /// Linear interpolation between two points. Visibility is the AND of both
  /// inputs, likelihood the mean.
  static Point3D lerp(Point3D a, Point3D b, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return Point3D(
      a.x + (b.x - a.x) * clamped,
      a.y + (b.y - a.y) * clamped,
      a.z + (b.z - a.z) * clamped,
      a.likelihood + (b.likelihood - a.likelihood) * clamped,
      a.visible && b.visible,
    );
  }

  /// True only when every point in [points] is non-null and reliable.
  static bool allReliable(List<Point3D?> points) =>
      points.every((p) => p != null && p.isReliable);
}
