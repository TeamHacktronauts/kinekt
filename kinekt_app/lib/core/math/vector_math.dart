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
  ///
  /// Zero-allocation scalar implementation with foreshortening singularity
  /// regularization: prevents wild 3D angle spikes when a limb points directly
  /// toward or away from the camera optical axis.
  static double calculateAngle(Point3D a, Point3D b, Point3D c) {
    final v1x = a.x - b.x;
    final v1y = a.y - b.y;
    var v1z = a.z - b.z;

    final v2x = c.x - b.x;
    final v2y = c.y - b.y;
    var v2z = c.z - b.z;

    final mag1Sq2D = v1x * v1x + v1y * v1y;
    final mag2Sq2D = v2x * v2x + v2y * v2y;
    final mag1Sq3D = mag1Sq2D + v1z * v1z;
    final mag2Sq3D = mag2Sq2D + v2z * v2z;

    if (mag1Sq3D < 1e-12 || mag2Sq3D < 1e-12) {
      return 180.0;
    }

    // Foreshortening Regularization:
    // If a limb points directly into the camera lens (2D projection < 18% of length),
    // monocular Z noise causes massive spurious 3D angle swings. We smoothly dampen
    // the noisy Z component to prevent mathematical singularity spikes.
    if (mag1Sq2D < 0.0324 * mag1Sq3D) {
      final damping1 = math.sqrt(mag1Sq2D / (0.0324 * mag1Sq3D));
      v1z *= damping1;
    }
    if (mag2Sq2D < 0.0324 * mag2Sq3D) {
      final damping2 = math.sqrt(mag2Sq2D / (0.0324 * mag2Sq3D));
      v2z *= damping2;
    }

    final effMag1Sq = v1x * v1x + v1y * v1y + v1z * v1z;
    final effMag2Sq = v2x * v2x + v2y * v2y + v2z * v2z;
    if (effMag1Sq < 1e-12 || effMag2Sq < 1e-12) return 180.0;

    final denom = math.sqrt(effMag1Sq * effMag2Sq);
    if (!denom.isFinite || denom < 1e-12) return 180.0;
    final dot = v1x * v2x + v1y * v2y + v1z * v2z;
    final ratio = dot / denom;
    if (!ratio.isFinite) return 180.0;
    final cosAngle = ratio.clamp(-1.0, 1.0);
    final rad = math.acos(cosAngle);
    if (!rad.isFinite) return 180.0;
    return rad * 180.0 / math.pi;
  }

  /// Computes the signed spine / body line angle in degrees (180° = aligned).
  ///
  /// In camera screen coordinates (+Y points toward the floor):
  /// - Hip sagging toward the floor produces an angle < 180° (e.g. 150°).
  /// - Hip piking toward the ceiling produces an angle > 180° (e.g. 205°).
  static double calculateSignedSpineAngle(Point3D shoulder, Point3D hip, Point3D ankle) {
    final rawAngle = calculateAngle(shoulder, hip, ankle);
    final dev = (180.0 - rawAngle).abs();
    if (dev < 1.0) return 180.0;

    // Midpoint height of the shoulder-ankle reference line
    final midY = (shoulder.y + ankle.y) * 0.5;

    // In screen coordinates (+Y down), hip.y > midY means hip is sagging toward floor
    if (hip.y > midY) {
      return 180.0 - dev;
    } else {
      // hip.y < midY means hip is piking toward ceiling
      return 180.0 + dev;
    }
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
  /// coronal (image) plane without temporary Point3D allocations.
  static double calculateKneeValgus(Point3D hip, Point3D knee, Point3D ankle) {
    final legX = ankle.x - hip.x;
    final legY = ankle.y - hip.y;
    final kneeX = knee.x - hip.x;
    final kneeY = knee.y - hip.y;

    final magLegSq = legX * legX + legY * legY;
    final magKneeSq = kneeX * kneeX + kneeY * kneeY;

    if (magLegSq < 1e-12 || magKneeSq < 1e-12) return 0.0;

    final dot2d = legX * kneeX + legY * kneeY;
    final denom = math.sqrt(magLegSq * magKneeSq);
    if (!denom.isFinite || denom < 1e-12) return 0.0;
    final ratio = dot2d / denom;
    if (!ratio.isFinite) return 0.0;
    final cosVal = ratio.clamp(-1.0, 1.0);
    final rad = math.acos(cosVal);
    if (!rad.isFinite) return 0.0;
    return rad * 180.0 / math.pi;
  }

  /// Euclidean distance between two points in normalized 3D space.
  static double distance(Point3D p1, Point3D p2) {
    final dx = p1.x - p2.x;
    final dy = p1.y - p2.y;
    final dz = p1.z - p2.z;
    return math.sqrt(dx * dx + dy * dy + dz * dz);
  }

  /// Euclidean distance between two points in the image plane (x/y only).
  static double distance2D(Point3D p1, Point3D p2) {
    final dx = p1.x - p2.x;
    final dy = p1.y - p2.y;
    return math.sqrt(dx * dx + dy * dy);
  }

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
