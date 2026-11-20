import 'vector_math.dart';

/// Soft skeletal rigidity solver that prevents optical bone stretching, joint
/// popping, and unnatural limb compression while preserving 3D orientation.
///
/// Natural human biomechanics enforces rigid bone lengths between parent-child
/// joint pairs. Monocular pose estimation (such as BlazePose) occasionally
/// experiences optical depth confusion or motion-blur artifacts where a limb
/// appears to stretch or shrink by 20%+.
///
/// This solver:
///  1. Computes an exponential moving average (EMA) of resting 3D bone lengths
///     when joints are measured with high confidence (>=0.65).
///  2. Permits normal perspective foreshortening variations (+-14%).
///  3. Softly nudges child joints along the parent-child unit ray when extreme
///     anomalies occur, eliminating rubber-band limb stretching.
class SkeletalRigiditySolver {
  final Map<int, double> _nominalLengths = {};

  static const List<List<int>> _kinematicChains = [
    // Torso box
    [11, 12], // Left shoulder -> Right shoulder
    [23, 24], // Left hip -> Right hip
    [11, 23], // Left shoulder -> Left hip
    [12, 24], // Right shoulder -> Right hip
    // Arms
    [11, 13], // Left shoulder -> Left elbow
    [13, 15], // Left elbow -> Left wrist
    [12, 14], // Right shoulder -> Right elbow
    [14, 16], // Right elbow -> Right wrist
    // Legs
    [23, 25], // Left hip -> Left knee
    [25, 27], // Left knee -> Left ankle
    [24, 26], // Right hip -> Right knee
    [26, 28], // Right knee -> Right ankle
  ];

  /// Applies soft anatomical bone constraints to [landmarks].
  Map<int, Point3D> apply(Map<int, Point3D> landmarks) {
    if (landmarks.isEmpty) return landmarks;

    final result = Map<int, Point3D>.of(landmarks);

    for (final link in _kinematicChains) {
      final parentIdx = link[0];
      final childIdx = link[1];

      final parent = result[parentIdx];
      final child = result[childIdx];
      if (parent == null || child == null) continue;
      if (!parent.isFinite || !child.isFinite) continue;

      final linkKey = parentIdx * 1000 + childIdx;
      final currentDist = VectorMath.distance(parent, child);
      if (currentDist < 1e-4) continue;

      // Update nominal length when both landmarks have solid in-frame confidence
      if (parent.likelihood >= 0.65 && child.likelihood >= 0.65) {
        final existing = _nominalLengths[linkKey];
        if (existing == null) {
          _nominalLengths[linkKey] = currentDist;
        } else if (currentDist >= existing * 0.75 && currentDist <= existing * 1.30) {
          // Slow EMA adaptation accounts for legitimate user positioning changes
          // while rejecting severe anomalous distortions from corrupting baseline.
          _nominalLengths[linkKey] = existing * 0.98 + currentDist * 0.02;
        }
      }

      final nominal = _nominalLengths[linkKey];
      if (nominal != null && nominal > 0.01) {
        final ratio = currentDist / nominal;
        // If length deviates beyond plausible foreshortening (+-14%), apply soft restitution
        if (ratio < 0.86 || ratio > 1.16) {
          final targetDist = nominal * (ratio < 0.86 ? 0.86 : 1.16);
          final correctionFactor = targetDist / currentDist;
          // Spring stiffness 0.35: smooth restorative nudge without rigid snap
          final blendedFactor = 1.0 + (correctionFactor - 1.0) * 0.35;

          final dx = (child.x - parent.x) * blendedFactor;
          final dy = (child.y - parent.y) * blendedFactor;
          final dz = (child.z - parent.z) * blendedFactor;

          result[childIdx] = Point3D(
            parent.x + dx,
            parent.y + dy,
            parent.z + dz,
            child.likelihood,
            child.visible,
          );
        }
      }
    }
    return result;
  }

  void reset() {
    _nominalLengths.clear();
  }
}
