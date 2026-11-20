import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepGenderSelection extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepGenderSelection({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 0.11,
    this.buttonText = 'NEXT',
  });

  @override
  State<StepGenderSelection> createState() => _StepGenderSelectionState();
}

class _StepGenderSelectionState extends State<StepGenderSelection> {
  Widget _buildGenderCard({
    required String gender,
    required bool isMale,
  }) {
    final isSelected = widget.data.gender.toLowerCase() == gender.toLowerCase();
    final themeColor = isMale ? const Color(0xFF0066FF) : const Color(0xFFEC4899);
    final selectedBg = isMale ? const Color(0xFFEFF6FF) : const Color(0xFFFDF2F8);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            widget.data.gender = gender;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 320,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: isSelected ? selectedBg : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? themeColor : const Color(0xFFE2E8F0),
              width: isSelected ? 2.2 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: isSelected
                    ? themeColor.withValues(alpha: 0.14)
                    : const Color(0x08000000),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Selection Badge
              if (isSelected)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: themeColor,
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.check_rounded,
                        size: 15,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),

              // Exact Center of the Box: Custom Made Element (Male Blue / Female Pink)
              Center(
                child: CustomPaint(
                  size: const Size(96, 96),
                  painter: GenderSymbolPainter(
                    isMale: isMale,
                    color: themeColor,
                    strokeWidth: 8.0,
                  ),
                ),
              ),

              // Label at the Bottom
              Positioned(
                bottom: 8,
                left: 0,
                right: 0,
                child: Text(
                  gender,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: isSelected ? themeColor : const Color(0xFF1E293B),
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            OnboardingHeader(
              progress: widget.progress,
              onBack: widget.onBack,
              onSkip: widget.onSkip,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      "What's your gender?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF030712),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Let us know you better',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Side-by-side Gender Cards
                    Row(
                      children: [
                        _buildGenderCard(
                          gender: 'Male',
                          isMale: true,
                        ),
                        const SizedBox(width: 14),
                        _buildGenderCard(
                          gender: 'Female',
                          isMale: false,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            OnboardingBottomAction(
              text: widget.buttonText,
              onPressed: widget.onNext,
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom-made vector element drawing exact Male (Mars ♂) & Female (Venus ♀) symbols.
/// Centers precisely in any box without using external image placeholders or emojis.
class GenderSymbolPainter extends CustomPainter {
  final bool isMale;
  final Color color;
  final double strokeWidth;

  const GenderSymbolPainter({
    required this.isMale,
    required this.color,
    this.strokeWidth = 8.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    if (isMale) {
      // Mars Symbol ♂: Circle with arrow pointing up-right (45 degrees)
      // Visual bounds: [w*0.14, h*0.14] to [w*0.86, h*0.86] -> Exact (w*0.5, h*0.5) center
      final center = Offset(w * 0.42, h * 0.58);
      final radius = w * 0.28;
      canvas.drawCircle(center, radius, paint);

      // Arrow stem from circle edge at 45 deg (-pi/4) up to top-right tip
      const angle = -math.pi / 4;
      final start = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      final end = Offset(w * 0.86, h * 0.14);
      canvas.drawLine(start, end, paint);

      // Arrowhead wings at tip
      final arrowWingLen = w * 0.22;
      canvas.drawLine(end, Offset(end.dx - arrowWingLen, end.dy), paint);
      canvas.drawLine(end, Offset(end.dx, end.dy + arrowWingLen), paint);
    } else {
      // Venus Symbol ♀: Circle with cross below pointing straight down
      // Visual bounds: [w*0.22, h*0.10] to [w*0.78, h*0.90] -> Exact (w*0.5, h*0.5) center
      final center = Offset(w * 0.50, h * 0.38);
      final radius = w * 0.28;
      canvas.drawCircle(center, radius, paint);

      // Vertical stem from bottom of circle to bottom edge
      final lineTop = Offset(center.dx, center.dy + radius);
      final lineBottom = Offset(center.dx, h * 0.90);
      canvas.drawLine(lineTop, lineBottom, paint);

      // Horizontal crossbar
      final crossY = lineTop.dy + (lineBottom.dy - lineTop.dy) * 0.44;
      final crossHalfWidth = w * 0.19;
      canvas.drawLine(
        Offset(center.dx - crossHalfWidth, crossY),
        Offset(center.dx + crossHalfWidth, crossY),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant GenderSymbolPainter oldDelegate) =>
      oldDelegate.isMale != isMale ||
      oldDelegate.color != color ||
      oldDelegate.strokeWidth != strokeWidth;
}
