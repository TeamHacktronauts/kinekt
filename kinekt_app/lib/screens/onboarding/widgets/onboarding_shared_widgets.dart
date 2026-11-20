import 'package:flutter/material.dart';

/// Common Navigation Bar for all Onboarding Screens
class OnboardingHeader extends StatelessWidget {
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress; // 0.0 to 1.0
  final bool showBack;
  final bool showSkip;
  final Color activeColor;

  const OnboardingHeader({
    super.key,
    this.onBack,
    this.onSkip,
    required this.progress,
    this.showBack = true,
    this.showSkip = true,
    this.activeColor = const Color(0xFF0066FF),
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Back Navigation Button
          if (showBack)
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Color(0xFF0F172A), size: 24),
              onPressed: onBack,
              tooltip: 'Go back',
              splashRadius: 24,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
            )
          else
            const SizedBox(width: 40, height: 40),

          // Step Progress Bar
          Expanded(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 16.0),
              constraints: const BoxConstraints(maxWidth: 170),
              height: 6,
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final clampedProgress = progress.clamp(0.0, 1.0);
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeOutCubic,
                      width: constraints.maxWidth * clampedProgress,
                      height: 6,
                      decoration: BoxDecoration(
                        color: activeColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),

          // Skip Action Button
          if (showSkip)
            TextButton(
              onPressed: onSkip,
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF334155),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: const Size(40, 36),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: const Text(
                'Skip',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF334155),
                ),
              ),
            )
          else
            const SizedBox(width: 40, height: 40),
        ],
      ),
    );
  }
}

/// Standardized Full-Width Bottom CTA Button with iOS/Android Home Indicator
class OnboardingBottomAction extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final Color backgroundColor;

  const OnboardingBottomAction({
    super.key,
    this.text = 'NEXT',
    required this.onPressed,
    this.isEnabled = true,
    this.backgroundColor = const Color(0xFF0066FF),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: isEnabled ? onPressed : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: isEnabled ? backgroundColor : const Color(0xFFD1D5DB),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFD1D5DB),
                disabledForegroundColor: Colors.white,
                elevation: isEnabled ? 6 : 0,
                shadowColor: backgroundColor.withValues(alpha: 0.35),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(28),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                text,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.0,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// VECTOR ILLUSTRATION PAINTERS FOR GOALS & CONCERNS
// ---------------------------------------------------------------------------

/// Painter for the Digital Bathroom Scale & Measuring Tape ("Lose Weight")
class WeightScalePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Scale Outer Dark Body
    final scaleRect = Rect.fromCenter(
      center: Offset(center.dx, center.dy + 2),
      width: size.width * 0.72,
      height: size.height * 0.76,
    );
    final scaleRRect = RRect.fromRectAndRadius(scaleRect, const Radius.circular(14));
    final bodyPaint = Paint()..color = const Color(0xFF1E293B);
    canvas.drawRRect(scaleRRect, bodyPaint);

    // Inner Scale Plate
    final innerRRect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: scaleRect.center, width: scaleRect.width - 8, height: scaleRect.height - 8),
      const Radius.circular(10),
    );
    final innerPaint = Paint()..color = const Color(0xFF334155);
    canvas.drawRRect(innerRRect, innerPaint);

    // Scale Display Dial (Circular Gauge)
    final dialCenter = Offset(center.dx, scaleRect.top + scaleRect.height * 0.32);
    final dialPaint = Paint()..color = const Color(0xFFF8FAFC);
    canvas.drawCircle(dialCenter, 15, dialPaint);

    final dialBorder = Paint()
      ..color = const Color(0xFFE2E8F0)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(dialCenter, 13, dialBorder);

    // Gauge Needle
    final needlePaint = Paint()
      ..color = const Color(0xFF0066FF)
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(dialCenter, Offset(dialCenter.dx + 5, dialCenter.dy - 6), needlePaint);
    canvas.drawCircle(dialCenter, 2.5, Paint()..color = const Color(0xFF0066FF));

    // Foot pads
    final padPaint = Paint()..color = const Color(0x99475569);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(scaleRect.left + 8, scaleRect.bottom - 18, 12, 10),
        const Radius.circular(3),
      ),
      padPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(scaleRect.right - 20, scaleRect.bottom - 18, 12, 10),
        const Radius.circular(3),
      ),
      padPaint,
    );

    // Measuring tape curve
    final tapePath = Path();
    tapePath.moveTo(size.width * 0.08, size.height * 0.72);
    tapePath.cubicTo(
      size.width * 0.22,
      size.height * 0.94,
      size.width * 0.78,
      size.height * 0.94,
      size.width * 0.92,
      size.height * 0.70,
    );

    final tapePaint = Paint()
      ..color = const Color(0xFF38BDF8)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(tapePath, tapePaint);

    // Dotted markings
    final tapeStripePaint = Paint()
      ..color = const Color(0xFF0284C7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(tapePath, tapeStripePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Painter for Athletic Dumbbell & Energy Arc ("Build Muscle")
class DumbbellPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Center Bar
    final barPaint = Paint()..color = const Color(0xFF0066FF);
    final barRect = Rect.fromCenter(center: Offset(center.dx, center.dy + 4), width: size.width * 0.70, height: 10);
    canvas.drawRRect(RRect.fromRectAndRadius(barRect, const Radius.circular(5)), barPaint);

    // Texture lines on center grip
    final linePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    for (double i = -6; i <= 6; i += 6) {
      canvas.drawLine(
        Offset(center.dx + i, barRect.top + 2),
        Offset(center.dx + i, barRect.bottom - 2),
        linePaint,
      );
    }

    // Left Hex Plates
    void drawPlates(double xPos, bool isLeft) {
      final p1 = Paint()..color = const Color(0xFF0F172A);
      final p2 = Paint()..color = const Color(0xFF3B82F6);
      final p3 = Paint()..color = const Color(0xFF1E293B);

      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(xPos + (isLeft ? -10 : 10), center.dy + 4), width: 6, height: 32), const Radius.circular(2)),
        p1,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(xPos + (isLeft ? -4 : 4), center.dy + 4), width: 7, height: 40), const Radius.circular(3)),
        p2,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(xPos + (isLeft ? 4 : -4), center.dy + 4), width: 9, height: 46), const Radius.circular(4)),
        p3,
      );
    }

    drawPlates(size.width * 0.28, true);
    drawPlates(size.width * 0.72, false);

    // Dynamic Energy Arc on top
    final arcPath = Path();
    arcPath.moveTo(size.width * 0.32, size.height * 0.28);
    arcPath.quadraticBezierTo(center.dx, size.height * 0.16, size.width * 0.68, size.height * 0.28);

    final arcPaint = Paint()
      ..color = const Color(0xFF60A5FA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(arcPath, arcPaint);

    // Energy Arrow / Peak
    final arrowPath = Path();
    arrowPath.moveTo(center.dx, size.height * 0.12);
    arrowPath.lineTo(center.dx + 4, size.height * 0.20);
    arrowPath.lineTo(center.dx - 4, size.height * 0.20);
    arrowPath.close();
    canvas.drawPath(arrowPath, Paint()..color = const Color(0xFF0066FF));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Painter for Heart Rate Pulse Crest ("Keep Fit")
class KeepFitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Outer Sky Tint Circle
    canvas.drawCircle(center, size.width * 0.40, Paint()..color = const Color(0x1F0EA5E9));

    // Inner White Circle
    canvas.drawCircle(center, size.width * 0.33, Paint()..color = Colors.white);

    // Dashed Outer Ring
    final ringPaint = Paint()
      ..color = const Color(0xFF0284C7)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    canvas.drawCircle(center, size.width * 0.32, ringPaint);

    // ECG Heart Rate Wave
    final pulsePath = Path();
    pulsePath.moveTo(center.dx - 22, center.dy);
    pulsePath.lineTo(center.dx - 13, center.dy);
    pulsePath.lineTo(center.dx - 7, center.dy - 16);
    pulsePath.lineTo(center.dx + 2, center.dy + 16);
    pulsePath.lineTo(center.dx + 8, center.dy - 6);
    pulsePath.lineTo(center.dx + 13, center.dy);
    pulsePath.lineTo(center.dx + 22, center.dy);

    final pulsePaint = Paint()
      ..color = const Color(0xFF0066FF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(pulsePath, pulsePaint);

    // Spark Badge at Top Right
    final sparkCenter = Offset(center.dx + 18, center.dy - 18);
    canvas.drawCircle(sparkCenter, 6, Paint()..color = const Color(0xFF10B981));
    // Mini check in spark
    final checkPath = Path();
    checkPath.moveTo(sparkCenter.dx - 2.5, sparkCenter.dy);
    checkPath.lineTo(sparkCenter.dx - 0.5, sparkCenter.dy + 2);
    checkPath.lineTo(sparkCenter.dx + 2.5, sparkCenter.dy - 1.5);
    canvas.drawPath(
      checkPath,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Stylized First Aid Medical Kit Card Graphic
class MedicalKitPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Kit Body
    final bodyRect = Rect.fromCenter(center: Offset(center.dx, center.dy + 4), width: size.width * 0.82, height: size.height * 0.62);
    final rrect = RRect.fromRectAndRadius(bodyRect, const Radius.circular(10));
    canvas.drawRRect(rrect, Paint()..color = const Color(0xFFFBFBFE));
    canvas.drawRRect(
      rrect,
      Paint()
        ..color = const Color(0xFFCBD2E1)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );

    // Red Front Lower Band
    final bandRect = Rect.fromLTWH(bodyRect.left, bodyRect.top + bodyRect.height * 0.38, bodyRect.width, bodyRect.height * 0.62);
    canvas.save();
    canvas.clipRRect(rrect);
    canvas.drawRect(bandRect, Paint()..color = const Color(0xFFFF5370));

    // White Cross Badge
    final crossPaint = Paint()..color = Colors.white;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bandRect.center.dx, bandRect.center.dy - 2), width: 6, height: 16), const Radius.circular(2)),
      crossPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(bandRect.center.dx, bandRect.center.dy - 2), width: 16, height: 6), const Radius.circular(2)),
      crossPaint,
    );
    canvas.restore();

    // Top Metallic Handle
    final handlePath = Path();
    handlePath.moveTo(center.dx - 12, bodyRect.top);
    handlePath.lineTo(center.dx - 12, bodyRect.top - 8);
    handlePath.arcToPoint(Offset(center.dx - 6, bodyRect.top - 12), radius: const Radius.circular(4));
    handlePath.lineTo(center.dx + 6, bodyRect.top - 12);
    handlePath.arcToPoint(Offset(center.dx + 12, bodyRect.top - 8), radius: const Radius.circular(4));
    handlePath.lineTo(center.dx + 12, bodyRect.top);

    final handlePaint = Paint()
      ..color = const Color(0xFF4B5563)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(handlePath, handlePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Fallback Athletic Silhouette Painter for Gender Screen (Male / Female)
class AthleticCharacterPainter extends CustomPainter {
  final bool isMale;
  final Color tint;

  AthleticCharacterPainter({required this.isMale, this.tint = const Color(0xFF0066FF)});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.45);
    final paint = Paint()
      ..color = tint.withValues(alpha: 0.85)
      ..style = PaintingStyle.fill;

    // Head
    canvas.drawCircle(Offset(center.dx, size.height * 0.16), size.width * 0.12, paint);

    // Torso & Body
    final path = Path();
    if (isMale) {
      // Broad shoulders, V-taper
      path.moveTo(center.dx - size.width * 0.32, size.height * 0.30);
      path.lineTo(center.dx + size.width * 0.32, size.height * 0.30);
      path.lineTo(center.dx + size.width * 0.18, size.height * 0.58);
      // Legs
      path.lineTo(center.dx + size.width * 0.22, size.height * 0.92);
      path.lineTo(center.dx + size.width * 0.06, size.height * 0.92);
      path.lineTo(center.dx, size.height * 0.65);
      path.lineTo(center.dx - size.width * 0.06, size.height * 0.92);
      path.lineTo(center.dx - size.width * 0.22, size.height * 0.92);
      path.lineTo(center.dx - size.width * 0.18, size.height * 0.58);
      path.close();
    } else {
      // Athletic female silhouette
      path.moveTo(center.dx - size.width * 0.24, size.height * 0.30);
      path.lineTo(center.dx + size.width * 0.24, size.height * 0.30);
      path.lineTo(center.dx + size.width * 0.14, size.height * 0.45);
      path.lineTo(center.dx + size.width * 0.22, size.height * 0.60);
      // Legs
      path.lineTo(center.dx + size.width * 0.18, size.height * 0.92);
      path.lineTo(center.dx + size.width * 0.04, size.height * 0.92);
      path.lineTo(center.dx, size.height * 0.65);
      path.lineTo(center.dx - size.width * 0.04, size.height * 0.92);
      path.lineTo(center.dx - size.width * 0.18, size.height * 0.92);
      path.lineTo(center.dx - size.width * 0.22, size.height * 0.60);
      path.lineTo(center.dx - size.width * 0.14, size.height * 0.45);
      path.close();
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
