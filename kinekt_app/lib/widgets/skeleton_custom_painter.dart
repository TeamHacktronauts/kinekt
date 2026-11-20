import 'dart:math' as math;
import 'package:flutter/material.dart';

import '../core/math/vector_math.dart';
import '../core/theme/kinekt_theme.dart';

/// Deterministic BlazePose wireframe renderer.
///
/// Highlights stressed joints in Coral/Red and renders dynamic Dotted Alignment
/// Target Guides (Cyan) when biomechanical faults are detected, allowing the
/// user to visually calibrate their posture in real time.
class SkeletonCustomPainter extends CustomPainter {
  final Map<int, Point3D> landmarks;
  final List<String> activeFaults;
  final bool isNormalized;
  final bool showTargetGuides;

  /// Rotated image size (pixels) used during capture.
  final Size imageSize;

  /// Isotropic normalization scale used during capture.
  final double scale;

  SkeletonCustomPainter({
    required this.landmarks,
    this.activeFaults = const [],
    this.isNormalized = true,
    this.showTargetGuides = true,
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

  static final Paint _targetDottedPaint = Paint()
    ..color = const Color(0xFF38BDF8) // Bright Cyan alignment guide
    ..strokeWidth = 2.8
    ..strokeCap = StrokeCap.round
    ..style = PaintingStyle.stroke;

  static final Paint _targetDotPaint = Paint()
    ..color = const Color(0xFF38BDF8)
    ..style = PaintingStyle.fill;

  static final Paint _targetDotHalo = Paint()
    ..color = const Color(0xFF38BDF8).withValues(alpha: 0.35)
    ..style = PaintingStyle.fill;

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

  void _drawDottedLine(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Paint paint, {
    double dashLength = 7.0,
    double spaceLength = 5.0,
  }) {
    final dx = p2.dx - p1.dx;
    final dy = p2.dy - p1.dy;
    final totalDistance = math.sqrt(dx * dx + dy * dy);
    if (totalDistance < 1e-4) return;

    final unitX = dx / totalDistance;
    final unitY = dy / totalDistance;

    double currentDistance = 0.0;
    while (currentDistance < totalDistance) {
      final double endDistance =
          math.min(currentDistance + dashLength, totalDistance);
      canvas.drawLine(
        Offset(p1.dx + unitX * currentDistance, p1.dy + unitY * currentDistance),
        Offset(p1.dx + unitX * endDistance, p1.dy + unitY * endDistance),
        paint,
      );
      currentDistance += dashLength + spaceLength;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (landmarks.isEmpty) return;

    final bool hasKneeFault = activeFaults.any((f) =>
        f.contains('knee') || f.contains('valgus') || f.contains('inward'));
    final bool hasTrunkFault = activeFaults.any((f) =>
        f.contains('trunk') ||
        f.contains('torso') ||
        f.contains('lean'));
    final bool hasSpineSagPike = activeFaults.any((f) =>
        f.contains('sag') ||
        f.contains('pike') ||
        f.contains('spine'));
    final bool hasArmFault = activeFaults.any((f) =>
        f.contains('arm') ||
        f.contains('elbow') ||
        f.contains('wrist') ||
        f.contains('asymmetr') ||
        f.contains('droop'));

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

    // Draw main bones with red coloring for active faults
    for (final connection in connections) {
      final p1 = landmarks[connection[0]];
      final p2 = landmarks[connection[1]];
      if (p1 == null || p2 == null) continue;

      bool isSegmentStressed = false;
      if (hasKneeFault &&
          (connection.contains(25) ||
              connection.contains(26) ||
              (connection.contains(23) && connection.contains(25)) ||
              (connection.contains(24) && connection.contains(26)))) {
        isSegmentStressed = true;
      } else if ((hasTrunkFault || hasSpineSagPike) &&
          ((connection.contains(11) && connection.contains(23)) ||
              (connection.contains(12) && connection.contains(24)) ||
              (connection.contains(23) && connection.contains(24)))) {
        isSegmentStressed = true;
      } else if (hasArmFault &&
          (connection.contains(13) ||
              connection.contains(14) ||
              connection.contains(15) ||
              connection.contains(16))) {
        isSegmentStressed = true;
      }

      drawBone(
        connection,
        isSegmentStressed ? _stressedPaint : _alignedPaint,
      );
    }

    // Joint nodes with stressed indicators
    landmarks.forEach((idx, p) {
      final bool isMain = _mainJoints.contains(idx);
      final bool isDetail = _faceJoints.contains(idx) ||
          _handJoints.contains(idx) ||
          _footJoints.contains(idx);
      if (!isMain && !isDetail) return;

      final offset = _toOffset(p, size);
      final bool isStressed = (hasKneeFault && (idx == 25 || idx == 26)) ||
          ((hasTrunkFault || hasSpineSagPike) && (idx == 23 || idx == 24)) ||
          (hasArmFault && (idx == 13 || idx == 14 || idx == 15 || idx == 16));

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

    // DOTTED TARGET ALIGNMENT GUIDES
    if (showTargetGuides && activeFaults.isNotEmpty) {
      _paintAlignmentGuides(
        canvas,
        size,
        hasKneeFault: hasKneeFault,
        hasTrunkFault: hasTrunkFault,
        hasSpineSagPike: hasSpineSagPike,
        hasArmFault: hasArmFault,
      );
    }
  }

  void _paintAlignmentGuides(
    Canvas canvas,
    Size size, {
    required bool hasKneeFault,
    required bool hasTrunkFault,
    required bool hasSpineSagPike,
    required bool hasArmFault,
  }) {
    // 1. Knee Valgus Target Guide: Dotted vertical track from Hip through Ankle
    if (hasKneeFault) {
      final hipLeft = landmarks[23];
      final ankleLeft = landmarks[27];
      if (hipLeft != null && ankleLeft != null && hipLeft.visible && ankleLeft.visible) {
        final h = _toOffset(hipLeft, size);
        final a = _toOffset(ankleLeft, size);
        final idealKnee = Offset((h.dx + a.dx) / 2.0, (h.dy + a.dy) / 2.0);
        _drawDottedLine(canvas, h, idealKnee, _targetDottedPaint);
        _drawDottedLine(canvas, idealKnee, a, _targetDottedPaint);
        canvas.drawCircle(idealKnee, 6.0, _targetDotHalo);
        canvas.drawCircle(idealKnee, 3.5, _targetDotPaint);
      }

      final hipRight = landmarks[24];
      final ankleRight = landmarks[28];
      if (hipRight != null && ankleRight != null && hipRight.visible && ankleRight.visible) {
        final h = _toOffset(hipRight, size);
        final a = _toOffset(ankleRight, size);
        final idealKnee = Offset((h.dx + a.dx) / 2.0, (h.dy + a.dy) / 2.0);
        _drawDottedLine(canvas, h, idealKnee, _targetDottedPaint);
        _drawDottedLine(canvas, idealKnee, a, _targetDottedPaint);
        canvas.drawCircle(idealKnee, 6.0, _targetDotHalo);
        canvas.drawCircle(idealKnee, 3.5, _targetDotPaint);
      }
    }

    // 2. Excessive Trunk Lean Target Guide: Dotted upright vertical spine
    if (hasTrunkFault) {
      final hipLeft = landmarks[23];
      final shoulderLeft = landmarks[11];
      if (hipLeft != null && shoulderLeft != null && hipLeft.visible) {
        final h = _toOffset(hipLeft, size);
        final s = _toOffset(shoulderLeft, size);
        final torsoLength = (h - s).distance;
        final idealShoulder = Offset(h.dx, h.dy - torsoLength);
        _drawDottedLine(canvas, h, idealShoulder, _targetDottedPaint);
        canvas.drawCircle(idealShoulder, 6.0, _targetDotHalo);
        canvas.drawCircle(idealShoulder, 3.5, _targetDotPaint);
      }
    }

    // 3. Sagging Spine or Piked Hips (Plank / Pushup): Straight shoulder-to-ankle plane
    if (hasSpineSagPike) {
      final s = landmarks[11] ?? landmarks[12];
      final a = landmarks[27] ?? landmarks[28];
      if (s != null && a != null && s.visible && a.visible) {
        final sOff = _toOffset(s, size);
        final aOff = _toOffset(a, size);
        final idealHip = Offset((sOff.dx + aOff.dx) / 2.0, (sOff.dy + aOff.dy) / 2.0);
        _drawDottedLine(canvas, sOff, aOff, _targetDottedPaint);
        canvas.drawCircle(idealHip, 7.0, _targetDotHalo);
        canvas.drawCircle(idealHip, 4.0, _targetDotPaint);
      }
    }

    // 4. Arm Droop / Asymmetrical Arms: Horizontal dotted plane across shoulders
    if (hasArmFault) {
      final sL = landmarks[11];
      final sR = landmarks[12];
      if (sL != null && sR != null && sL.visible && sR.visible) {
        final sLOff = _toOffset(sL, size);
        final sROff = _toOffset(sR, size);
        final armSpan = (sLOff - sROff).distance * 0.9;
        final idealLeftWrist = Offset(sLOff.dx - armSpan, sLOff.dy);
        final idealRightWrist = Offset(sROff.dx + armSpan, sROff.dy);
        _drawDottedLine(canvas, sLOff, idealLeftWrist, _targetDottedPaint);
        _drawDottedLine(canvas, sROff, idealRightWrist, _targetDottedPaint);
        canvas.drawCircle(idealLeftWrist, 5.0, _targetDotHalo);
        canvas.drawCircle(idealLeftWrist, 3.0, _targetDotPaint);
        canvas.drawCircle(idealRightWrist, 5.0, _targetDotHalo);
        canvas.drawCircle(idealRightWrist, 3.0, _targetDotPaint);
      }
    }
  }

  /// Maps a normalized landmark onto the full-screen preview.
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
        oldDelegate.activeFaults != activeFaults ||
        oldDelegate.showTargetGuides != showTargetGuides;
  }
}
