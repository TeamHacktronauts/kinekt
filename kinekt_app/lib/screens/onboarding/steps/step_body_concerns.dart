import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepBodyConcerns extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepBodyConcerns({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 0.66,
    this.buttonText = 'NEXT',
  });

  @override
  State<StepBodyConcerns> createState() => _StepBodyConcernsState();
}

class _StepBodyConcernsState extends State<StepBodyConcerns> {
  void _toggleOption(String option) {
    setState(() {
      if (option == 'None') {
        widget.data.bodyConcerns = ['None'];
      } else {
        widget.data.bodyConcerns.remove('None');
        if (widget.data.bodyConcerns.contains(option)) {
          widget.data.bodyConcerns.remove(option);
          if (widget.data.bodyConcerns.isEmpty) {
            widget.data.bodyConcerns = ['None'];
          }
        } else {
          widget.data.bodyConcerns.add(option);
        }
      }
    });
  }

  Widget _buildJointIcon(String option, Color color) {
    if (option == 'None') {
      return Icon(Icons.block_rounded, size: 24, color: color);
    }
    return CustomPaint(
      size: const Size(26, 26),
      painter: _BodyDiscomfortIconPainter(type: option, strokeColor: color),
    );
  }

  @override
  Widget build(BuildContext context) {
    final options = ['None', 'Knee', 'Lower back', 'Shoulder', 'Ankle', 'Wrist'];

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            OnboardingHeader(
              progress: widget.progress,
              onBack: widget.onBack,
              onSkip: widget.onSkip,
              activeColor: const Color(0xFF005CE6),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Column(
                  children: [
                    const SizedBox(height: 6),
                    // Title
                    const Text(
                      'Any discomfort or concerns with your body?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.6,
                        height: 1.22,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Informational Callout Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F3FE),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(color: const Color(0x99E0E5FB)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x1AE0E5FB),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          // 3D Isometric Medical Kit Icon
                          SizedBox(
                            width: 48,
                            height: 48,
                            child: CustomPaint(
                              painter: MedicalKitPainter(),
                            ),
                          ),
                          const SizedBox(width: 14),
                          const Expanded(
                            child: Text(
                              'This helps us focus on areas needing extra care and customize your fitness journey.',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF475569),
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Options List
                    Column(
                      children: options.map((option) {
                        final isSelected = widget.data.bodyConcerns.contains(option);
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: GestureDetector(
                            onTap: () => _toggleOption(option),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 180),
                              height: 62,
                              padding: const EdgeInsets.symmetric(horizontal: 20.0),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFF8FAFF) : Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF005CE6) : const Color(0xFFE2E8F0),
                                  width: isSelected ? 1.8 : 1.0,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        const BoxShadow(
                                          color: Color(0x24005CE6),
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        ),
                                      ]
                                    : [
                                        const BoxShadow(
                                          color: Color(0x05000000),
                                          blurRadius: 4,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                              ),
                              child: Row(
                                children: [
                                  SizedBox(
                                    width: 32,
                                    child: _buildJointIcon(
                                      option,
                                      isSelected ? const Color(0xFF005CE6) : const Color(0xFF334155),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    option,
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? const Color(0xFF005CE6) : const Color(0xFF0F172A),
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                  const Spacer(),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: Color(0xFF005CE6),
                                      size: 22,
                                    ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            OnboardingBottomAction(
              text: widget.buttonText,
              onPressed: widget.onNext,
              backgroundColor: const Color(0xFF005CE6),
            ),
          ],
        ),
      ),
    );
  }
}

class _BodyDiscomfortIconPainter extends CustomPainter {
  final String type;
  final Color strokeColor;

  _BodyDiscomfortIconPainter({required this.type, required this.strokeColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final w = size.width;
    final h = size.height;

    if (type == 'Knee') {
      // Knee joint outline
      final path1 = Path();
      path1.moveTo(w * 0.38, h * 0.12);
      path1.lineTo(w * 0.38, h * 0.30);
      path1.cubicTo(w * 0.38, h * 0.45, w * 0.52, h * 0.50, w * 0.52, h * 0.62);
      path1.lineTo(w * 0.52, h * 0.88);
      canvas.drawPath(path1, paint);

      final path2 = Path();
      path2.moveTo(w * 0.65, h * 0.15);
      path2.cubicTo(w * 0.65, h * 0.25, w * 0.60, h * 0.35, w * 0.52, h * 0.42);
      canvas.drawPath(path2, paint);

      final path3 = Path();
      path3.moveTo(w * 0.60, h * 0.72);
      path3.cubicTo(w * 0.56, h * 0.76, w * 0.54, h * 0.80, w * 0.54, h * 0.88);
      canvas.drawPath(path3, paint);
    } else if (type == 'Lower back') {
      // Waist contours & spine dots
      final leftWaist = Path();
      leftWaist.moveTo(w * 0.28, h * 0.25);
      leftWaist.cubicTo(w * 0.38, h * 0.35, w * 0.40, h * 0.50, w * 0.32, h * 0.75);
      canvas.drawPath(leftWaist, paint);

      final rightWaist = Path();
      rightWaist.moveTo(w * 0.72, h * 0.25);
      rightWaist.cubicTo(w * 0.62, h * 0.35, w * 0.60, h * 0.50, w * 0.68, h * 0.75);
      canvas.drawPath(rightWaist, paint);

      // Spine line
      canvas.drawLine(Offset(w * 0.5, h * 0.20), Offset(w * 0.5, h * 0.80), paint);

      // Spine vertebra dots
      final dotPaint = Paint()
        ..color = strokeColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(w * 0.5, h * 0.40), 2.2, dotPaint);
      canvas.drawCircle(Offset(w * 0.5, h * 0.58), 2.2, dotPaint);
    } else if (type == 'Shoulder') {
      // Torso & broad shoulder contours
      final leftPath = Path();
      leftPath.moveTo(w * 0.42, h * 0.18);
      leftPath.lineTo(w * 0.42, h * 0.30);
      leftPath.cubicTo(w * 0.28, h * 0.34, w * 0.20, h * 0.42, w * 0.16, h * 0.65);
      canvas.drawPath(leftPath, paint);

      final rightPath = Path();
      rightPath.moveTo(w * 0.58, h * 0.18);
      rightPath.lineTo(w * 0.58, h * 0.30);
      rightPath.cubicTo(w * 0.72, h * 0.34, w * 0.80, h * 0.42, w * 0.84, h * 0.65);
      canvas.drawPath(rightPath, paint);

      // Collarbone contour
      final collarPath = Path();
      collarPath.moveTo(w * 0.32, h * 0.50);
      collarPath.quadraticBezierTo(w * 0.40, h * 0.54, w * 0.50, h * 0.54);
      collarPath.quadraticBezierTo(w * 0.60, h * 0.54, w * 0.68, h * 0.50);
      canvas.drawPath(collarPath, paint);
    } else if (type == 'Ankle') {
      // Lower leg into ankle joint & foot arch
      final legPath = Path();
      legPath.moveTo(w * 0.38, h * 0.15);
      legPath.lineTo(w * 0.38, h * 0.55);
      legPath.cubicTo(w * 0.38, h * 0.70, w * 0.28, h * 0.82, w * 0.18, h * 0.84);
      legPath.lineTo(w * 0.76, h * 0.84);
      legPath.cubicTo(w * 0.84, h * 0.84, w * 0.84, h * 0.76, w * 0.76, h * 0.76);
      legPath.lineTo(w * 0.58, h * 0.76);
      legPath.cubicTo(w * 0.55, h * 0.65, w * 0.55, h * 0.45, w * 0.55, h * 0.15);
      canvas.drawPath(legPath, paint);

      // Ankle joint focal indicator (malleolus highlight)
      final dotPaint = Paint()
        ..color = strokeColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(w * 0.46, h * 0.64), 2.8, dotPaint);
    } else if (type == 'Wrist') {
      // Forearm lines transitioning to hand/wrist contour
      final leftArm = Path();
      leftArm.moveTo(w * 0.32, h * 0.82);
      leftArm.lineTo(w * 0.34, h * 0.52);
      leftArm.cubicTo(w * 0.34, h * 0.42, w * 0.28, h * 0.32, w * 0.28, h * 0.18);
      canvas.drawPath(leftArm, paint);

      final rightArm = Path();
      rightArm.moveTo(w * 0.68, h * 0.82);
      rightArm.lineTo(w * 0.66, h * 0.52);
      rightArm.cubicTo(w * 0.66, h * 0.42, w * 0.72, h * 0.32, w * 0.72, h * 0.18);
      canvas.drawPath(rightArm, paint);

      // Wrist flexion crease line
      final creasePath = Path();
      creasePath.moveTo(w * 0.33, h * 0.52);
      creasePath.quadraticBezierTo(w * 0.50, h * 0.55, w * 0.67, h * 0.52);
      canvas.drawPath(creasePath, paint);

      // Wrist joint focal dot
      final dotPaint = Paint()
        ..color = strokeColor
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(w * 0.50, h * 0.44), 2.5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
