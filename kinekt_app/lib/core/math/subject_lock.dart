import 'dart:math' as math;

import 'vector_math.dart';

/// Axis-aligned bounding box in isotropic normalized landmark space.
class BoundingBox {
  final double minX;
  final double minY;
  final double maxX;
  final double maxY;

  const BoundingBox({
    required this.minX,
    required this.minY,
    required this.maxX,
    required this.maxY,
  });

  double get width => maxX - minX;

  double get height => maxY - minY;

  double get area => math.max(0.0, width) * math.max(0.0, height);

  Point3D get center => Point3D(
        (minX + maxX) / 2.0,
        (minY + maxY) / 2.0,
        0.0,
      );

  bool contains(Point3D p) =>
      p.x >= minX && p.x <= maxX && p.y >= minY && p.y <= maxY;

  double calculateIoU(BoundingBox other) {
    final x1 = math.max(minX, other.minX);
    final y1 = math.max(minY, other.minY);
    final x2 = math.min(maxX, other.maxX);
    final y2 = math.min(maxY, other.maxY);

    final intersectionArea = math.max(0.0, x2 - x1) * math.max(0.0, y2 - y1);
    final unionArea = area + other.area - intersectionArea;

    if (unionArea <= 1e-6) return 0.0;
    return intersectionArea / unionArea;
  }

  /// Fraction of this box that lies inside the `[0, 1] x [0, 1]` image frame.
  double containmentInUnitFrame() {
    final x1 = math.max(minX, 0.0);
    final y1 = math.max(minY, 0.0);
    final x2 = math.min(maxX, 1.0);
    final y2 = math.min(maxY, 1.0);
    final intersectionArea = math.max(0.0, x2 - x1) * math.max(0.0, y2 - y1);
    final a = area;
    if (a <= 1e-6) return 1.0;
    return (intersectionArea / a).clamp(0.0, 1.0);
  }
}

/// Result of a subject-lock verification.
enum SubjectLockDecision { accept, reject, relock }

/// Primary Subject Lock to maintain tracking continuity and reject background
/// passersby.
///
/// The lock keeps a velocity estimate so a legitimately fast-moving user is not
/// rejected, while a genuinely different subject (large jump, no box overlap)
/// is rejected for [maxLostFrames] frames before a deliberate re-lock.
class SubjectLock {
  Point3D? _lockedTorsoCentroid;
  Point3D _velocity = const Point3D(0, 0, 0);
  BoundingBox? _lockedBox;
  int _consecutiveLostFrames = 0;

  /// Frames a rejected candidate is tolerated before re-locking.
  final int maxLostFrames;

  /// Minimum torso confidence for a candidate to be considered.
  final double minConfidence;

  SubjectLock({
    this.maxLostFrames = 12,
    this.minConfidence = 0.2,
  });

  bool get isLocked => _lockedTorsoCentroid != null;

  Point3D? get centroid => _lockedTorsoCentroid;

  /// Computes torso centroid from left/right shoulder and left/right hip.
  Point3D computeTorsoCentroid(
    Point3D leftShoulder,
    Point3D rightShoulder,
    Point3D leftHip,
    Point3D rightHip,
  ) {
    return Point3D(
      (leftShoulder.x + rightShoulder.x + leftHip.x + rightHip.x) / 4.0,
      (leftShoulder.y + rightShoulder.y + leftHip.y + rightHip.y) / 4.0,
      (leftShoulder.z + rightShoulder.z + leftHip.z + rightHip.z) / 4.0,
    );
  }

  /// Evaluates a candidate against the locked primary subject.
  ///
  /// [dt] is the time since the previous verified frame, used for velocity
  /// prediction. A `null` dt means "first frame / unknown" and accepts.
  SubjectLockDecision verify(
    Point3D candidateCentroid,
    BoundingBox candidateBox,
    double confidence,
    double? dt,
  ) {
    final locked = _lockedTorsoCentroid;
    if (locked == null) {
      _lock(candidateCentroid, candidateBox);
      return SubjectLockDecision.accept;
    }

    if (confidence < minConfidence) {
      return _reject(candidateCentroid, candidateBox);
    }

    // Passerby Scale/Area Invariance:
    // Reject background or foreground passersby whose bounding box area is
    // incompatible with the locked subject (e.g. someone walking further behind).
    final double lockedArea = _lockedBox?.area ?? 0.0;
    final double candidateArea = candidateBox.area;
    if (lockedArea > 1e-4 && candidateArea > 1e-4) {
      final double areaRatio = candidateArea / lockedArea;
      if (areaRatio < 0.45 || areaRatio > 2.20) {
        return _reject(candidateCentroid, candidateBox);
      }
    }

    double threshold = 0.28;
    Point3D? predicted;
    if (dt != null && dt > 0) {
      predicted = locked + _velocity * dt;
      threshold = math.max(
        0.28,
        _velocity.magnitude2D * dt * 1.5 + 0.06,
      );
    }

    final distance = predicted == null
        ? VectorMath.distance2D(locked, candidateCentroid)
        : VectorMath.distance2D(predicted, candidateCentroid);
    final iou = _lockedBox?.calculateIoU(candidateBox) ?? 0.0;
    final overlaps =
        (_lockedBox?.contains(candidateCentroid) ?? false) ||
            candidateBox.contains(locked);

    if (distance <= threshold || iou >= 0.15 || overlaps) {
      if (dt != null && dt > 0) {
        final instantVelocity = (candidateCentroid - locked) / dt;
        _velocity = VectorMath.lerp(_velocity, instantVelocity, 0.25);
        const maxSpeed = 8.0;
        if (_velocity.magnitude2D > maxSpeed) {
          _velocity = _velocity.normalized() * maxSpeed;
        }
      }
      _lockedTorsoCentroid =
          VectorMath.lerp(locked, candidateCentroid, 0.30);
      _lockedBox = candidateBox;
      _consecutiveLostFrames = 0;
      return SubjectLockDecision.accept;
    }

    return _reject(candidateCentroid, candidateBox);
  }

  SubjectLockDecision _reject(
    Point3D candidateCentroid,
    BoundingBox candidateBox,
  ) {
    _consecutiveLostFrames++;
    if (_consecutiveLostFrames >= maxLostFrames) {
      // The old subject is gone and a new one is persistently in frame.
      _lock(candidateCentroid, candidateBox);
      return SubjectLockDecision.relock;
    }
    return SubjectLockDecision.reject;
  }

  void _lock(Point3D centroid, BoundingBox box) {
    _lockedTorsoCentroid = centroid;
    _lockedBox = box;
    _velocity = const Point3D(0, 0, 0);
    _consecutiveLostFrames = 0;
  }

  void reset() {
    _lockedTorsoCentroid = null;
    _lockedBox = null;
    _velocity = const Point3D(0, 0, 0);
    _consecutiveLostFrames = 0;
  }
}
