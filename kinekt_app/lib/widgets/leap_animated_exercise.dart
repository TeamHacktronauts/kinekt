import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';

/// Iconic Leap Fitness Group 2D Vector Mannequin Animation
/// Renders fluid, 60 FPS biomechanical loop demonstrations for any exercise
/// with glowing targeted muscle activation maps and directional motion cues.
class LeapAnimatedExerciseView extends StatefulWidget {
  final ExerciseItem exercise;
  final double height;
  final bool showMuscleHighlights;
  final bool isThumbnail;
  final bool autoPlay;

  const LeapAnimatedExerciseView({
    super.key,
    required this.exercise,
    this.height = 200,
    this.showMuscleHighlights = true,
    this.isThumbnail = false,
    this.autoPlay = true,
  });

  @override
  State<LeapAnimatedExerciseView> createState() => _LeapAnimatedExerciseViewState();
}

class _LeapAnimatedExerciseViewState extends State<LeapAnimatedExerciseView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;

  @override
  void initState() {
    super.initState();
    final duration = _getCycleDuration(widget.exercise);
    _animController = AnimationController(
      vsync: this,
      duration: duration,
    );
    if (widget.autoPlay) {
      _animController.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant LeapAnimatedExerciseView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.exercise.id != widget.exercise.id) {
      _animController.duration = _getCycleDuration(widget.exercise);
      if (widget.autoPlay && !_animController.isAnimating) {
        _animController.repeat();
      }
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Duration _getCycleDuration(ExerciseItem exercise) {
    if (exercise.isHoldExercise) {
      return const Duration(milliseconds: 3200); // Gentle breathing oscillation
    }
    if (exercise.id == 'A01' || exercise.id == 'A06') {
      return const Duration(milliseconds: 1400); // Jumping jacks / High knees fast
    }
    return const Duration(milliseconds: 2400); // Standard rep cycle
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animController,
      builder: (context, _) {
        final progress = _animController.value;
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            color: widget.isThumbnail
                ? const Color(0xFF141924)
                : const Color(0xFF0F131C),
            borderRadius: BorderRadius.circular(widget.isThumbnail ? 12 : 20),
            border: Border.all(
              color: widget.isThumbnail
                  ? KinektTheme.darkBorder
                  : KinektTheme.darkBorderActive.withValues(alpha: 0.5),
              width: 1.2,
            ),
            boxShadow: widget.isThumbnail
                ? null
                : [
                    BoxShadow(
                      color: KinektTheme.leapFlame.withValues(alpha: 0.08),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ],
          ),
          child: Stack(
            children: [
              // Radial background glow for Leap sports aesthetic
              Positioned.fill(
                child: CustomPaint(
                  painter: _StudioFloorPainter(isHold: widget.exercise.isHoldExercise),
                ),
              ),

              // Animated Vector Mannequin
              Positioned.fill(
                child: CustomPaint(
                  painter: _LeapMannequinPainter(
                    exercise: widget.exercise,
                    cycleProgress: progress,
                    showMuscleGlow: widget.showMuscleHighlights,
                    isThumbnail: widget.isThumbnail,
                  ),
                ),
              ),

              // Leap Fitness HUD Badge: Phase or Rep Direction (Only if not thumbnail)
              if (!widget.isThumbnail)
                Positioned(
                  top: 12,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _getPhaseColor(progress),
                            boxShadow: [
                              BoxShadow(
                                color: _getPhaseColor(progress),
                                blurRadius: 6,
                              )
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          _getPhaseText(progress),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

              // Muscle Highlight Target Pill
              if (!widget.isThumbnail && widget.showMuscleHighlights)
                Positioned(
                  bottom: 12,
                  right: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: KinektTheme.leapFlame.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: KinektTheme.leapFlame.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.flash_on, size: 12, color: KinektTheme.leapOrange),
                        const SizedBox(width: 4),
                        Text(
                          widget.exercise.targetMuscles.take(2).join(', ').toUpperCase(),
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: KinektTheme.leapOrange,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Color _getPhaseColor(double progress) {
    if (widget.exercise.isHoldExercise) return KinektTheme.leapCyan;
    if (progress < 0.45) return KinektTheme.leapFlame;
    if (progress < 0.55) return KinektTheme.leapYellow;
    return KinektTheme.leapGreen;
  }

  String _getPhaseText(double progress) {
    if (widget.exercise.isHoldExercise) return 'HOLD & BREATHE';
    if (progress < 0.45) return 'ECCENTRIC • LOWER';
    if (progress < 0.55) return 'PEAK CONTRACTION';
    return 'CONCENTRIC • DRIVE';
  }
}

/// Paints gym floor / mat and soft ambient spotlight
class _StudioFloorPainter extends CustomPainter {
  final bool isHold;

  _StudioFloorPainter({required this.isHold});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.55);
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          (isHold ? KinektTheme.leapCyan : KinektTheme.leapFlame).withValues(alpha: 0.12),
          Colors.transparent,
        ],
        radius: 0.7,
      ).createShader(Rect.fromCenter(center: center, width: size.width, height: size.height));

    canvas.drawCircle(center, size.width * 0.4, glowPaint);

    // Floor horizon line & subtle workout mat
    final floorY = size.height * 0.88;
    final floorPaint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1.0;
    canvas.drawLine(Offset(size.width * 0.1, floorY), Offset(size.width * 0.9, floorY), floorPaint);

    // Subtle mat rectangle
    final matPaint = Paint()
      ..color = const Color(0xFF1B2332)
      ..style = PaintingStyle.fill;
    final matRect = RRect.fromRectAndRadius(
      Rect.fromCenter(
        center: Offset(size.width / 2, floorY + 2),
        width: size.width * 0.75,
        height: 6,
      ),
      const Radius.circular(3),
    );
    canvas.drawRRect(matRect, matPaint);
  }

  @override
  bool shouldRepaint(covariant _StudioFloorPainter oldDelegate) => false;
}

/// Custom painter rendering Leap Fitness anatomical mannequin with dynamic kinematic phases
class _LeapMannequinPainter extends CustomPainter {
  final ExerciseItem exercise;
  final double cycleProgress;
  final bool showMuscleGlow;
  final bool isThumbnail;

  _LeapMannequinPainter({
    required this.exercise,
    required this.cycleProgress,
    required this.showMuscleGlow,
    required this.isThumbnail,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final floorY = size.height * 0.88;

    // Phase: smooth triangular sine oscillation [0.0 -> 1.0 -> 0.0]
    final double phase = (math.sin(cycleProgress * 2 * math.pi - math.pi / 2) + 1.0) / 2.0;

    // Styling paints
    final bodyPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = isThumbnail ? 4.5 : 6.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final jointPaint = Paint()
      ..color = KinektTheme.leapCyan
      ..style = PaintingStyle.fill;

    final muscleGlowPaint = Paint()
      ..color = KinektTheme.leapFlame.withValues(alpha: 0.7)
      ..strokeWidth = isThumbnail ? 6.5 : 9.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);

    // Route based on exercise category / movement profile
    switch (exercise.id) {
      case 'A04': // Bodyweight Squat
      case 'A09': // Sumo Squat
      case 'A22': // Jump Squat
        _drawSquat(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      case 'A02': // Push-up
      case 'A15': // Knee Push-up
      case 'A18': // Diamond Push-up
      case 'A23': // Decline Push-up
        _drawPushup(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      case 'A01': // Jumping Jacks
      case 'A06': // High Knees
        _drawJumpingJacks(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      case 'A05': // Plank
      case 'A12': // Side Plank
        _drawPlank(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      case 'A03': // Forward Lunge
      case 'A10': // Reverse Lunge
      case 'A19': // Walking Lunge
        _drawLunge(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      case 'A08': // Crunches
      case 'A14': // Bicycle Crunches
      case 'A17': // Leg Raises
        _drawAbCrunches(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      case 'Y01': // Mountain Pose / Standing
      case 'Y04': // Tree Pose (Vrikshasana)
        _drawTreePose(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      case 'Y02': // Warrior II (Virabhadrasana II)
      case 'Y05': // Warrior I
        _drawWarriorII(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      case 'Y07': // Cobra Pose (Bhujangasana)
      case 'Y03': // Downward Facing Dog
        _drawCobraPose(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        break;

      default:
        // Generic dynamic posture based on whether it is hold or aerobic
        if (exercise.isHoldExercise) {
          _drawTreePose(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        } else {
          _drawSquat(canvas, centerX, floorY, phase, bodyPaint, jointPaint, muscleGlowPaint);
        }
    }
  }

  // --- 1. SQUAT KINEMATICS ---
  void _drawSquat(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    // p = 0.0 (standing upright) -> 1.0 (deep 90 deg squat)
    final double hipY = fy - 80 + (p * 35);
    final double hipX = cx - (p * 20); // Hips push back
    final double kneeY = fy - 40;
    final double kneeX = cx + 8 + (p * 5); // Knees stay over ankles
    final double footX = cx + 8;
    final double footY = fy - 4;

    // Torso leans slightly forward to balance
    final double torsoAngle = math.pi / 2 - (p * 0.45);
    final double shoulderX = hipX + math.cos(torsoAngle) * 52;
    final double shoulderY = hipY - math.sin(torsoAngle) * 52;
    final double headX = shoulderX + math.cos(torsoAngle) * 16;
    final double headY = shoulderY - math.sin(torsoAngle) * 16;

    // Arms reach forward for counter-balance
    final double elbowX = shoulderX + 22 + (p * 10);
    final double elbowY = shoulderY + 8 - (p * 14);
    final double handX = elbowX + 20;
    final double handY = elbowY - (p * 12);

    // Glowing target muscles: Quadriceps & Glutes
    if (showMuscleGlow) {
      canvas.drawLine(Offset(hipX, hipY), Offset(kneeX, kneeY), glow); // Quads
      canvas.drawCircle(Offset(hipX - 3, hipY + 4), 9, glow..style = PaintingStyle.fill); // Glutes
      glow.style = PaintingStyle.stroke;
    }

    // Draw Legs
    canvas.drawLine(Offset(hipX, hipY), Offset(kneeX, kneeY), body);
    canvas.drawLine(Offset(kneeX, kneeY), Offset(footX, footY), body);
    canvas.drawLine(Offset(footX, footY), Offset(footX + 12, footY), body); // Foot

    // Draw Torso & Head
    canvas.drawLine(Offset(hipX, hipY), Offset(shoulderX, shoulderY), body);
    canvas.drawCircle(Offset(headX, headY), 10, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;

    // Draw Arms
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(elbowX, elbowY), body);
    canvas.drawLine(Offset(elbowX, elbowY), Offset(handX, handY), body);

    // Joints
    canvas.drawCircle(Offset(hipX, hipY), 4, joints);
    canvas.drawCircle(Offset(kneeX, kneeY), 4, joints);
    canvas.drawCircle(Offset(shoulderX, shoulderY), 4, joints);
  }

  // --- 2. PUSH-UP KINEMATICS ---
  void _drawPushup(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    // p = 0.0 (high plank) -> 1.0 (chest to floor)
    final double handX = cx + 45;
    final double handY = fy - 4;
    final double footX = cx - 60;
    final double footY = fy - 4;

    final double chestDrop = p * 22;
    final double shoulderX = handX - 5;
    final double shoulderY = fy - 36 + chestDrop;
    final double elbowX = shoulderX - 12 - (p * 14);
    final double elbowY = shoulderY - 8 + (p * 6);

    final double hipX = shoulderX - 45;
    final double hipY = shoulderY + 8;
    final double headX = shoulderX + 16;
    final double headY = shoulderY - 6;

    // Glowing target muscles: Chest (Pectorals) & Triceps
    if (showMuscleGlow) {
      canvas.drawLine(Offset(shoulderX, shoulderY), Offset(elbowX, elbowY), glow); // Triceps
      canvas.drawCircle(Offset(shoulderX - 4, shoulderY + 4), 10, glow..style = PaintingStyle.fill); // Pectorals
      glow.style = PaintingStyle.stroke;
    }

    // Head, Spine, Legs
    canvas.drawCircle(Offset(headX, headY), 9, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(hipX, hipY), body);
    canvas.drawLine(Offset(hipX, hipY), Offset(footX, footY), body);

    // Arms
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(elbowX, elbowY), body);
    canvas.drawLine(Offset(elbowX, elbowY), Offset(handX, handY), body);

    // Joints
    canvas.drawCircle(Offset(shoulderX, shoulderY), 4, joints);
    canvas.drawCircle(Offset(elbowX, elbowY), 4, joints);
    canvas.drawCircle(Offset(hipX, hipY), 4, joints);
  }

  // --- 3. JUMPING JACKS KINEMATICS ---
  void _drawJumpingJacks(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    // p = 0.0 (together) -> 1.0 (wide spread & hands overhead)
    final double hop = math.sin(p * math.pi) * 8; // Slight jump off floor
    final double spread = p * 34;

    final double hipY = fy - 75 - hop;
    final double shoulderY = hipY - 45;
    final double headY = shoulderY - 16;

    final double leftFootX = cx - 10 - spread;
    final double rightFootX = cx + 10 + spread;
    final double footY = fy - 4 - hop;

    // Arms swing in arc from sides (p=0) to overhead (p=1)
    final double armAngle = -math.pi / 2 + (p * math.pi * 0.85);
    final double leftArmX = cx - 8 - math.sin(armAngle) * 36;
    final double leftArmY = shoulderY - math.cos(armAngle) * 36;
    final double rightArmX = cx + 8 + math.sin(armAngle) * 36;
    final double rightArmY = shoulderY - math.cos(armAngle) * 36;

    // Glowing target: Calves & Shoulders
    if (showMuscleGlow) {
      canvas.drawCircle(Offset(cx - 12, shoulderY), 8, glow..style = PaintingStyle.fill);
      canvas.drawCircle(Offset(cx + 12, shoulderY), 8, glow);
      glow.style = PaintingStyle.stroke;
      canvas.drawLine(Offset(cx - 5, hipY + 25), Offset(leftFootX, footY), glow);
      canvas.drawLine(Offset(cx + 5, hipY + 25), Offset(rightFootX, footY), glow);
    }

    // Head & Torso
    canvas.drawCircle(Offset(cx, headY), 10, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(cx, shoulderY), Offset(cx, hipY), body);

    // Legs
    canvas.drawLine(Offset(cx - 6, hipY), Offset(leftFootX, footY), body);
    canvas.drawLine(Offset(cx + 6, hipY), Offset(rightFootX, footY), body);

    // Arms
    canvas.drawLine(Offset(cx - 12, shoulderY), Offset(leftArmX, leftArmY), body);
    canvas.drawLine(Offset(cx + 12, shoulderY), Offset(rightArmX, rightArmY), body);

    // Joints
    canvas.drawCircle(Offset(cx - 12, shoulderY), 3.5, joints);
    canvas.drawCircle(Offset(cx + 12, shoulderY), 3.5, joints);
    canvas.drawCircle(Offset(cx, hipY), 4, joints);
  }

  // --- 4. PLANK HOLD KINEMATICS ---
  void _drawPlank(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    // Gentle breathing pulse
    final double breath = math.sin(p * 2 * math.pi) * 2.5;

    final double elbowX = cx + 35;
    final double elbowY = fy - 4;
    final double shoulderX = elbowX;
    final double shoulderY = fy - 28 + breath;
    final double hipX = cx - 15;
    final double hipY = shoulderY + 4 - breath;
    final double footX = cx - 65;
    final double footY = fy - 4;
    final double headX = shoulderX + 16;
    final double headY = shoulderY - 6;

    // Glowing Core / Abdominals (Leap Signature)
    if (showMuscleGlow) {
      canvas.drawLine(
        Offset(shoulderX - 10, shoulderY + 4),
        Offset(hipX + 10, hipY),
        glow..strokeWidth = 10,
      );
      glow.strokeWidth = isThumbnail ? 6.5 : 9.0;
    }

    // Head & Spine
    canvas.drawCircle(Offset(headX, headY), 9, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(hipX, hipY), body);
    canvas.drawLine(Offset(hipX, hipY), Offset(footX, footY), body);

    // Forearms supporting weight
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(elbowX, elbowY), body);
    canvas.drawLine(Offset(elbowX, elbowY), Offset(elbowX + 14, elbowY), body);

    // Joints
    canvas.drawCircle(Offset(shoulderX, shoulderY), 4, joints);
    canvas.drawCircle(Offset(elbowX, elbowY), 4, joints);
    canvas.drawCircle(Offset(hipX, hipY), 4, joints);
  }

  // --- 5. LUNGE KINEMATICS ---
  void _drawLunge(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    // p = 0.0 (standing) -> 1.0 (90 deg front knee drop)
    final double drop = p * 28;
    final double hipY = fy - 72 + drop;
    final double hipX = cx - 6;

    final double frontFootX = cx + 38;
    final double frontKneeX = frontFootX - 2;
    final double frontKneeY = fy - 36 + (p * 4);

    final double backFootX = cx - 42;
    final double backKneeX = cx - 22;
    final double backKneeY = fy - 38 + drop * 1.1;

    final double shoulderX = hipX;
    final double shoulderY = hipY - 48;
    final double headX = shoulderX;
    final double headY = shoulderY - 14;

    // Glowing Target: Quads & Glutes
    if (showMuscleGlow) {
      canvas.drawLine(Offset(hipX, hipY), Offset(frontKneeX, frontKneeY), glow);
      canvas.drawLine(Offset(hipX, hipY), Offset(backKneeX, backKneeY), glow);
    }

    // Head & Torso
    canvas.drawCircle(Offset(headX, headY), 9, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(hipX, hipY), body);

    // Front Leg
    canvas.drawLine(Offset(hipX, hipY), Offset(frontKneeX, frontKneeY), body);
    canvas.drawLine(Offset(frontKneeX, frontKneeY), Offset(frontFootX, fy - 4), body);

    // Back Leg
    canvas.drawLine(Offset(hipX, hipY), Offset(backKneeX, backKneeY), body);
    canvas.drawLine(Offset(backKneeX, backKneeY), Offset(backFootX, fy - 4), body);

    // Hands on hips
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(shoulderX + 10, hipY - 10), body);

    // Joints
    canvas.drawCircle(Offset(frontKneeX, frontKneeY), 4, joints);
    canvas.drawCircle(Offset(backKneeX, backKneeY), 4, joints);
    canvas.drawCircle(Offset(hipX, hipY), 4, joints);
  }

  // --- 6. CRUNCHES / ABDOMINAL KINEMATICS ---
  void _drawAbCrunches(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    // Lie on back, bend knees, lift shoulder blades
    final double hipX = cx + 10;
    final double hipY = fy - 8;
    final double kneeX = cx + 38;
    final double kneeY = fy - 38;
    final double footX = cx + 46;
    final double footY = fy - 4;

    final double crunchLift = p * 22;
    final double shoulderX = cx - 28 + (p * 8);
    final double shoulderY = fy - 8 - crunchLift;
    final double headX = shoulderX - 10;
    final double headY = shoulderY - 6;

    // Glowing Abs
    if (showMuscleGlow) {
      canvas.drawLine(Offset(shoulderX + 8, shoulderY), Offset(hipX - 4, hipY), glow..strokeWidth = 10);
      glow.strokeWidth = isThumbnail ? 6.5 : 9.0;
    }

    // Legs bent
    canvas.drawLine(Offset(hipX, hipY), Offset(kneeX, kneeY), body);
    canvas.drawLine(Offset(kneeX, kneeY), Offset(footX, footY), body);

    // Torso & Head
    canvas.drawLine(Offset(hipX, hipY), Offset(shoulderX, shoulderY), body);
    canvas.drawCircle(Offset(headX, headY), 9, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;

    // Hands touching temples
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(headX, headY), body);

    // Joints
    canvas.drawCircle(Offset(kneeX, kneeY), 4, joints);
    canvas.drawCircle(Offset(hipX, hipY), 4, joints);
  }

  // --- 7. TREE POSE (YOGA BALANCE) ---
  void _drawTreePose(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    // Subtle balance sway
    final double sway = math.sin(p * 2 * math.pi) * 3;

    final double footY = fy - 4;
    final double standingFootX = cx + sway;
    final double kneeY = fy - 42;
    final double hipY = fy - 82;
    final double shoulderY = hipY - 48;
    final double headY = shoulderY - 14;

    // Bent leg placed on inner thigh
    final double bentKneeX = cx + 24 + sway;
    final double bentKneeY = fy - 52;
    final double bentFootX = cx + 4 + sway;
    final double bentFootY = kneeY;

    // Glowing Core & Balance Line
    if (showMuscleGlow) {
      canvas.drawLine(Offset(cx + sway, shoulderY), Offset(cx + sway, hipY), glow);
    }

    // Standing Leg
    canvas.drawLine(Offset(cx + sway, hipY), Offset(cx + sway, kneeY), body);
    canvas.drawLine(Offset(cx + sway, kneeY), Offset(standingFootX, footY), body);

    // Bent Leg
    canvas.drawLine(Offset(cx + sway, hipY), Offset(bentKneeX, bentKneeY), body);
    canvas.drawLine(Offset(bentKneeX, bentKneeY), Offset(bentFootX, bentFootY), body);

    // Torso & Head
    canvas.drawLine(Offset(cx + sway, hipY), Offset(cx + sway, shoulderY), body);
    canvas.drawCircle(Offset(cx + sway, headY), 9, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;

    // Hands in Anjali Mudra (Prayer over chest or overhead)
    final double handX = cx + sway;
    final double handY = shoulderY + 12;
    canvas.drawLine(Offset(cx - 12 + sway, shoulderY), Offset(handX, handY), body);
    canvas.drawLine(Offset(cx + 12 + sway, shoulderY), Offset(handX, handY), body);

    // Joints
    canvas.drawCircle(Offset(cx + sway, kneeY), 4, joints);
    canvas.drawCircle(Offset(bentKneeX, bentKneeY), 4, joints);
    canvas.drawCircle(Offset(cx + sway, hipY), 4, joints);
  }

  // --- 8. WARRIOR II (YOGA) ---
  void _drawWarriorII(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    final double sway = math.sin(p * 2 * math.pi) * 1.5;
    final double hipX = cx + sway;
    final double hipY = fy - 68;

    final double frontFootX = cx + 42;
    final double frontKneeX = frontFootX - 4;
    final double frontKneeY = fy - 36;

    final double backFootX = cx - 48;
    final double backFootY = fy - 4;

    final double shoulderX = hipX;
    final double shoulderY = hipY - 45;
    final double headX = shoulderX + 4;
    final double headY = shoulderY - 14;

    // Arms parallel to floor
    final double frontHandX = shoulderX + 45;
    final double backHandX = shoulderX - 45;
    final double armY = shoulderY + 2;

    // Glowing Alignment Aura
    if (showMuscleGlow) {
      canvas.drawLine(Offset(backHandX, armY), Offset(frontHandX, armY), glow);
      canvas.drawLine(Offset(hipX, hipY), Offset(frontKneeX, frontKneeY), glow);
    }

    // Legs
    canvas.drawLine(Offset(hipX, hipY), Offset(frontKneeX, frontKneeY), body);
    canvas.drawLine(Offset(frontKneeX, frontKneeY), Offset(frontFootX, fy - 4), body);
    canvas.drawLine(Offset(hipX, hipY), Offset(backFootX, backFootY), body);

    // Torso & Head
    canvas.drawLine(Offset(hipX, hipY), Offset(shoulderX, shoulderY), body);
    canvas.drawCircle(Offset(headX, headY), 9, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;

    // Extended Arms
    canvas.drawLine(Offset(backHandX, armY), Offset(frontHandX, armY), body);

    // Joints
    canvas.drawCircle(Offset(frontKneeX, frontKneeY), 4, joints);
    canvas.drawCircle(Offset(hipX, hipY), 4, joints);
    canvas.drawCircle(Offset(shoulderX, shoulderY), 4, joints);
  }

  // --- 9. COBRA POSE (YOGA) ---
  void _drawCobraPose(
    Canvas canvas,
    double cx,
    double fy,
    double p,
    Paint body,
    Paint joints,
    Paint glow,
  ) {
    final double breath = math.sin(p * 2 * math.pi) * 3;

    final double hipX = cx - 10;
    final double hipY = fy - 6;
    final double feetX = cx - 62;
    final double feetY = fy - 4;

    final double handX = cx + 22;
    final double handY = fy - 4;
    final double shoulderX = cx + 18;
    final double shoulderY = fy - 36 - breath;
    final double headX = shoulderX + 6;
    final double headY = shoulderY - 14;

    // Glowing lower back & chest arch
    if (showMuscleGlow) {
      canvas.drawLine(Offset(hipX, hipY), Offset(shoulderX, shoulderY), glow);
    }

    // Legs on floor
    canvas.drawLine(Offset(hipX, hipY), Offset(feetX, feetY), body);

    // Arched Spine & Head
    canvas.drawLine(Offset(hipX, hipY), Offset(shoulderX, shoulderY), body);
    canvas.drawCircle(Offset(headX, headY), 9, body..style = PaintingStyle.fill);
    body.style = PaintingStyle.stroke;

    // Arms pushing up
    canvas.drawLine(Offset(shoulderX, shoulderY), Offset(handX, handY), body);

    // Joints
    canvas.drawCircle(Offset(shoulderX, shoulderY), 4, joints);
    canvas.drawCircle(Offset(hipX, hipY), 4, joints);
  }

  @override
  bool shouldRepaint(covariant _LeapMannequinPainter oldDelegate) {
    return oldDelegate.cycleProgress != cycleProgress ||
        oldDelegate.exercise.id != exercise.id ||
        oldDelegate.showMuscleGlow != showMuscleGlow;
  }
}
