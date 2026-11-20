import 'package:flutter/material.dart';

import '../core/math/vector_math.dart';
import '../core/theme/kinekt_theme.dart';

/// Deterministic BlazePose wireframe renderer.
///
/// Landmarks are in the isotropic normalized space produced by
/// `PoseCoordinateSpace`; [imageSize] + [scale] map them back onto the canvas
/// without aspect-ratio distortion. All 33 landmarks are rendered: the core
/// skeleton is emphasized while face / hand / foot detail is kept subtle.
class SkeletonCustomPainter extends CustomPainter {
  final Map<int, Point3D> landmarks;
  final List<String> activeFaults;
  final bool isNormalized;

  /// Rotated image size (pixels) used during capture.
  final Size imageSize;

  /// Isotropic normalization scale used during capture.
  final double scale;

  SkeletonCustomPainter({
    required this.landmarks,
    this.activeFaults = const [],
    this.isNormalized = true,
    this.imageSize = const Size(1, 1),
    this.scale = 1.0,
  });

  /// Core skeleton bones (high contrast).
  static const List<List<int>> connections = [
    // Torso box
    [11, 12],
    [11, 23],
    [12, 24],
    [23, 24],
    // Left arm
    [11, 13],
    [13, 15],
    // Right arm
    [12, 14],
    [14, 16],
    // Left leg
    [23, 25],
    [25, 27],
    // Right leg
    [24, 26],
    [26, 28],
    // Head / Neck
    [0, 11],
    [0, 12],
  ];

  /// Face bones (subtle).
  static const List<List<int>> faceConnections = [
    [0, 1],
    [1, 2],
    [2, 3],
    [0, 4],
    [4, 5],
    [5, 6],
    [0, 7],
    [0, 8],
    [9, 10],
  ];

  /// Hand bones (subtle).
  static const List<List<int>> handConnections = [
    [15, 17],
    [15, 19],
    [15, 21],
    [16, 18],
    [16, 20],
    [16, 22],
  ];

  /// Foot bones (subtle).
  static const List<List<int>> footConnections = [
    [27, 29],
    [29, 31],
    [28, 30],
    [30, 32],
  ];

  static const Set<int> _mainJoints = {
    0, 11, 12, 13, 14, 15, 16, 23, 24, 25, 26, 27, 28,
  };

  static const Set<int> _faceJoints = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10};
  static const Set<int> _handJoints = {17, 18, 19, 20, 21, 22};
  static const Set<int> _footJoints = {29, 30, 31, 32};

  static final Paint _alignedPaint = Paint()
    ..color = KinektTheme.emeraldAligned
    ..strokeWidth = 3.5
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static final Paint _stressedPaint = Paint()
    ..color = KinektTheme.coralFault
    ..strokeWidth = 4.5
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static final Paint _estimatedPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.28)
    ..strokeWidth = 2.0
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static final Paint _detailPaint = Paint()
    ..color = KinektTheme.emeraldAligned.withValues(alpha: 0.35)
    ..strokeWidth = 1.8
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static final Paint _jointPaint = Paint()
    ..color = Colors.white
    ..style = PaintingStyle.fill;

  static final Paint _stressedJointPaint = Paint()
    ..color = KinektTheme.coralFault
    ..style = PaintingStyle.fill;

  static final Paint _estimatedJointPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.30)
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.4;

  static final Paint _detailJointPaint = Paint()
    ..color = Colors.white.withValues(alpha: 0.55)
    ..style = PaintingStyle.fill;

  static final Paint _jointHaloAligned = Paint()
    ..color = KinektTheme.emeraldAligned.withValues(alpha: 0.35)
    ..style = PaintingStyle.fill;

  static final Paint _jointHaloStressed = Paint()
    ..color = KinektTheme.coralFault.withValues(alpha: 0.35)
    ..style = PaintingStyle.fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.isEmpty) return;

    final bool hasKneeFault =
        activeFaults.any((f) => f.contains('knee') || f.contains('valgus'));
    final bool hasTrunkFault = activeFaults.any((f) =>
        f.contains('trunk') ||
        f.contains('torso') ||
        f.contains('sag') ||
        f.contains('pike'));
    final bool hasArmFault =
        activeFaults.any((f) => f.contains('arm') || f.contains('elbow'));

    void drawBone(List<int> connection, Paint paint) {
      final p1 = landmarks[connection[0]];
      final p2 = landmarks[connection[1]];
      if (p1 == null || p2 == null) return;
      final measured = p1.visible && p2.visible;
      canvas.drawLine(
        _toOffset(p1, size),
        _toOffset(p2, size),
        measured ? paint : _estimatedPaint,
      );
    }

    // Detail bones first so the core skeleton stays on top.
    for (final connection in faceConnections) {
      drawBone(connection, _detailPaint);
    }
    for (final connection in handConnections) {
      drawBone(connection, _detailPaint);
    }
    for (final connection in footConnections) {
      drawBone(connection, _detailPaint);
    }

    for (final connection in connections) {
      final p1 = landmarks[connection[0]];
      final p2 = landmarks[connection[1]];
      if (p1 == null || p2 == null) continue;

      bool isSegmentStressed = false;
      if (hasKneeFault && (connection.contains(25) || connection.contains(26))) {
        isSegmentStressed = true;
      } else if (hasTrunkFault &&
          ((connection.contains(11) && connection.contains(23)) ||
              (connection.contains(12) && connection.contains(24)))) {
        isSegmentStressed = true;
      } else if (hasArmFault &&
          (connection.contains(13) || connection.contains(14))) {
        isSegmentStressed = true;
      }

      drawBone(
        connection,
        isSegmentStressed ? _stressedPaint : _alignedPaint,
      );
    }

    // Joint nodes.
    landmarks.forEach((idx, p) {
      final bool isMain = _mainJoints.contains(idx);
      final bool isDetail = _faceJoints.contains(idx) ||
          _handJoints.contains(idx) ||
          _footJoints.contains(idx);
      if (!isMain && !isDetail) return;

      final offset = _toOffset(p, size);
      final bool isStressed = (hasKneeFault && (idx == 25 || idx == 26)) ||
          (hasTrunkFault && (idx == 23 || idx == 24)) ||
          (hasArmFault && (idx == 13 || idx == 14));

      if (!p.visible) {
        canvas.drawCircle(offset, isMain ? 4.0 : 2.5, _estimatedJointPaint);
        return;
      }

      if (isMain) {
        canvas.drawCircle(
          offset,
          isStressed ? 6.5 : 4.5,
          isStressed ? _jointHaloStressed : _jointHaloAligned,
        );
        canvas.drawCircle(
          offset,
          isStressed ? 4.0 : 3.0,
          isStressed ? _stressedJointPaint : _jointPaint,
        );
      } else {
        canvas.drawCircle(offset, isDetail ? 2.0 : 1.5, _detailJointPaint);
      }
    });
  }

  /// Maps a normalized landmark onto the full-screen preview.
  ///
  /// The live `CameraPreview` is stretched to the whole `Stack` (it receives
  /// tight constraints), so the overlay uses the same stretch: the normalized
  /// fraction of the rotated image is spread across the full canvas. Angles are
  /// unaffected because they are computed from the isotropic capture space.
  Offset _toOffset(Point3D p, Size size) {
    if (!isNormalized) {
      return Offset(p.x, p.y);
    }

    final double fx = imageSize.width > 0 ? (p.x * scale) / imageSize.width : p.x;
    final double fy =
        imageSize.height > 0 ? (p.y * scale) / imageSize.height : p.y;

    return Offset(
      (fx * size.width).clamp(0.0, size.width),
      (fy * size.height).clamp(0.0, size.height),
    );
  }

  @override
  bool shouldRepaint(covariant SkeletonCustomPainter oldDelegate) {
    return oldDelegate.landmarks != landmarks ||
        oldDelegate.imageSize != imageSize ||
        oldDelegate.scale != scale ||
        oldDelegate.activeFaults != activeFaults;
  }
}
