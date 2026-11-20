import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';

/// Leap Fitness Active Workout HUD Console
/// Features segmented exercise progress bar, massive high-contrast rep counter,
/// real-time joint angle arc, and instant fault alerts.
class AngleArcHud extends StatelessWidget {
  final double currentAngle;
  final int repCount;
  final double holdSeconds;
  final bool isHoldExercise;
  final List<String> activeFaults;
  final double imuPitch;
  final bool isImuCalibrated;
  final String framingStatus;
  final String activePhase;
  final String? exerciseName;
  final int currentExerciseIndex;
  final int totalExercises;
  final VoidCallback? onRestTap;

  const AngleArcHud({
    super.key,
    required this.currentAngle,
    required this.repCount,
    required this.holdSeconds,
    required this.isHoldExercise,
    required this.activeFaults,
    required this.imuPitch,
    required this.isImuCalibrated,
    required this.framingStatus,
    required this.activePhase,
    this.exerciseName,
    this.currentExerciseIndex = 1,
    this.totalExercises = 12,
    this.onRestTap,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasFaults = activeFaults.isNotEmpty;
    final Color hudAccentColor = hasFaults ? KinektTheme.leapRed : KinektTheme.leapGreen;
    final bool framingWarning = _isFramingWarning(framingStatus);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // --- LEAP FITNESS TOP SEGMENTED PROGRESS BAR ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    exerciseName != null ? exerciseName!.toUpperCase() : 'ACTIVE EXERCISE',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'EXERCISE $currentExerciseIndex / $totalExercises',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                      color: KinektTheme.leapOrange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              // Multi-segment progress bar (Hallmark Leap feature)
              Row(
                children: List.generate(totalExercises, (index) {
                  final isDone = index < currentExerciseIndex - 1;
                  final isCurrent = index == currentExerciseIndex - 1;

                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 1.5),
                      decoration: BoxDecoration(
                        color: isDone
                            ? KinektTheme.leapGreen
                            : (isCurrent ? KinektTheme.leapFlame : Colors.white24),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color: KinektTheme.leapFlame.withValues(alpha: 0.8),
                                  blurRadius: 4,
                                )
                              ]
                            : null,
                      ),
                    ),
                  );
                }),
              ),
            ],
          ),
        ),

        // --- TOP PILL BAR: IMU STATUS & FRAMING GATE & REST BUTTON ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // IMU Auto-Calibration Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: KinektTheme.hudOverlayBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isImuCalibrated ? KinektTheme.leapGreen : KinektTheme.leapYellow,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.screen_rotation,
                      size: 13,
                      color: isImuCalibrated ? KinektTheme.leapGreen : KinektTheme.leapYellow,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'IMU: ${imuPitch.toStringAsFixed(0)}° ${isImuCalibrated ? "Upright" : "Tilt"}',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),

              // Framing Gate Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: KinektTheme.hudOverlayBg,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: framingWarning ? KinektTheme.leapYellow : KinektTheme.leapCyan,
                    width: 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      framingWarning ? Icons.warning_amber_rounded : Icons.lock_outline,
                      size: 13,
                      color: framingWarning ? KinektTheme.leapYellow : KinektTheme.leapCyan,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      framingStatus.isNotEmpty ? framingStatus : 'Lock Active',
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ],
                ),
              ),

              // Quick Rest Button (Leap Fitness feature)
              if (onRestTap != null)
                InkWell(
                  onTap: onRestTap,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: KinektTheme.leapFlame.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: KinektTheme.leapFlame, width: 1),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.pause, size: 13, color: KinektTheme.leapFlame),
                        SizedBox(width: 4),
                        Text(
                          'REST',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.leapFlame,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),

        const Spacer(),

        // --- CENTER FAULT ALERT HUD BANNER ---
        if (hasFaults)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: KinektTheme.leapRed.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [
                BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.warning_amber_rounded, color: Colors.white, size: 20),
                const SizedBox(width: 8),
                Text(
                  _formatFaultMessage(activeFaults.first),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),

        // --- BOTTOM HUD CONSOLE: REPS / HOLD, ANGLE, PHASE ---
        Container(
          margin: const EdgeInsets.all(16.0),
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16.0),
          decoration: BoxDecoration(
            color: KinektTheme.hudOverlayBg,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: hudAccentColor.withValues(alpha: 0.6), width: 1.5),
            boxShadow: const [
              BoxShadow(color: Colors.black54, blurRadius: 16, offset: Offset(0, 6)),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Reps or Hold Timer Counter (Leap Massive numbers)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isHoldExercise ? 'HOLD TIME' : 'REPETITIONS',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white70,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    isHoldExercise ? '${holdSeconds.toStringAsFixed(1)}s' : '$repCount',
                    style: TextStyle(
                      fontSize: 38,
                      fontWeight: FontWeight.w900,
                      color: hudAccentColor,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),

              // Real-Time Joint Angle Display
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'JOINT ANGLE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white70,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: KinektTheme.hudPillBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: KinektTheme.leapCyan.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      '${currentAngle.toStringAsFixed(0)}°',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ),
                ],
              ),

              // Phase & Tempo Badge
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'PHASE',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: Colors.white70,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white12,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      activePhase.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  bool _isFramingWarning(String status) {
    final lower = status.toLowerCase();
    if (lower.isEmpty) return false;
    if (lower.contains('locked') || lower.contains('sim demo') || lower == 'lock active') {
      return false;
    }
    return lower.contains('lighting') ||
        lower.contains('frame') ||
        lower.contains('view') ||
        lower.contains('tracking') ||
        lower.contains('step');
  }

  String _formatFaultMessage(String faultKey) {
    switch (faultKey) {
      case 'trunk_excessive_lean':
        return 'Keep Chest Proud & Upright';
      case 'knee_inward_drift':
        return 'Drive Knees Outward';
      case 'hip_sag':
        return 'Brace Core (Prevent Sag)';
      case 'hip_pike':
        return 'Lower Hips in Line with Spine';
      case 'torso_forward_lean':
        return 'Keep Torso Vertical';
      case 'lumbar_sag_too_low':
        return 'Lift Hips to Straight Plank Line';
      case 'hips_piked_too_high':
        return 'Keep Hips Level with Shoulders';
      case 'arm_elevation_asymmetry':
        return 'Raise Arms Symmetrically Overhead';
      case 'torso_lateral_tilt':
        return 'Align Torso Over Center Pelvis';
      case 'arms_not_horizontal':
        return 'Hold Arms Horizontal (180°)';
      case 'pelvis_lateral_tilt':
        return 'Level Both Hips Symmetrically';
      default:
        return 'Maintain Biomechanical Alignment';
    }
  }
}
