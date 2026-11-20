import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../screens/live_hud_screen.dart';
import 'leap_animated_exercise.dart';

/// Leap Fitness Exercise Inspection & Form Breakdown Modal
/// Features looping vector mannequin biomechanics, targeted muscle activation maps,
/// and AI smartphone positioning guides.
class ExercisePreviewSheet extends StatefulWidget {
  final ExerciseItem exercise;
  final UserConsent userConsent;
  final ConsentService consentService;

  const ExercisePreviewSheet({
    super.key,
    required this.exercise,
    required this.userConsent,
    required this.consentService,
  });

  static void show(
    BuildContext context, {
    required ExerciseItem exercise,
    required UserConsent userConsent,
    required ConsentService consentService,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => ExercisePreviewSheet(
        exercise: exercise,
        userConsent: userConsent,
        consentService: consentService,
      ),
    );
  }

  @override
  State<ExercisePreviewSheet> createState() => _ExercisePreviewSheetState();
}

class _ExercisePreviewSheetState extends State<ExercisePreviewSheet> {
  bool _showMuscles = true;

  void _startExercise(BuildContext context) {
    Navigator.of(context).pop(); // dismiss modal
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LiveHudScreen(
          exercise: widget.exercise.mappedExerciseType,
          exerciseItem: widget.exercise,
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;

    return Container(
      height: MediaQuery.of(context).size.height * 0.90,
      decoration: const BoxDecoration(
        color: KinektTheme.darkBg,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
        border: Border(top: BorderSide(color: KinektTheme.darkBorder, width: 1.5)),
      ),
      child: Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 44,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(3),
            ),
          ),

          // Leap Fitness Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: ex.difficulty.color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: ex.difficulty.color.withValues(alpha: 0.4)),
                  ),
                  child: Icon(
                    ex.isYoga ? Icons.self_improvement : Icons.fitness_center,
                    color: ex.difficulty.color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ex.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                          color: Colors.white,
                        ),
                      ),
                      if (ex.sanskritName != null && ex.sanskritName!.isNotEmpty)
                        Text(
                          ex.sanskritName!,
                          style: const TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: KinektTheme.leapCyan,
                          ),
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: ex.difficulty.color.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${ex.difficulty.lightning} ${ex.difficulty.label.toUpperCase()}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: ex.difficulty.color,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            ex.defaultTarget,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close, color: Colors.white70),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),

          const Divider(color: KinektTheme.darkBorder, height: 1),

          // Content body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- LEAP FITNESS ANIMATED MANNEQUIN DEMONSTRATION ---
                  LeapAnimatedExerciseView(
                    exercise: ex,
                    height: 220,
                    showMuscleHighlights: _showMuscles,
                  ),

                  const SizedBox(height: 12),

                  // Interactive Controls Bar (Muscle Activation Toggle & Rep target)
                  Row(
                    children: [
                      InkWell(
                        onTap: () => setState(() => _showMuscles = !_showMuscles),
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: _showMuscles
                                ? KinektTheme.leapFlame.withValues(alpha: 0.15)
                                : KinektTheme.darkSurface,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: _showMuscles ? KinektTheme.leapFlame : KinektTheme.darkBorder,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.flash_on,
                                size: 14,
                                color: _showMuscles ? KinektTheme.leapFlame : Colors.white54,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _showMuscles ? 'MUSCLES: ON' : 'MUSCLES: OFF',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: _showMuscles ? KinektTheme.leapFlame : Colors.white54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: KinektTheme.darkSurface,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: KinektTheme.darkBorder),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.timer_outlined, size: 14, color: KinektTheme.leapCyan),
                            const SizedBox(width: 6),
                            Text(
                              'TARGET: ${ex.defaultTarget.toUpperCase()}',
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // --- SMARTPHONE AI CAMERA SETUP CARD ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: KinektTheme.darkSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: KinektTheme.leapCyan.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.camera_alt, color: KinektTheme.leapCyan, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'PHONE POSITIONING & AI SKELETON LOCK',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: KinektTheme.leapCyan,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _buildInfoChip(Icons.screen_rotation, '${ex.cameraOrientation} View'),
                            _buildInfoChip(Icons.straighten, ex.cameraDistance),
                            _buildInfoChip(Icons.height, ex.cameraHeight),
                            _buildInfoChip(Icons.remove_red_eye_outlined, ex.cameraAngle),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          ex.cameraTips,
                          style: const TextStyle(fontSize: 12, height: 1.4, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // --- TARGET AREAS & MUSCLES ---
                  const Text(
                    'TARGET MUSCLE ACTIVATION',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: Colors.white60,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: ex.targetMuscles
                        .map(
                          (m) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: KinektTheme.darkSurfaceElevated,
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: KinektTheme.leapOrange.withValues(alpha: 0.3)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.whatshot, size: 12, color: KinektTheme.leapOrange),
                                const SizedBox(width: 4),
                                Text(
                                  m,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                        .toList(),
                  ),

                  const SizedBox(height: 20),

                  // --- HOW TO PERFORM (STEP-BY-STEP) ---
                  const Text(
                    'STEP-BY-STEP FORM INSTRUCTIONS',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: Colors.white60,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...ex.description.asMap().entries.map(
                        (entry) => Padding(
                          padding: const EdgeInsets.only(bottom: 10.0),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  color: KinektTheme.leapFlame.withValues(alpha: 0.15),
                                  shape: BoxShape.circle,
                                  border: Border.all(color: KinektTheme.leapFlame.withValues(alpha: 0.4)),
                                ),
                                child: Center(
                                  child: Text(
                                    '${entry.key + 1}',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: KinektTheme.leapFlame,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  entry.value,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    height: 1.45,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                  const SizedBox(height: 18),

                  // --- COMMON MISTAKES VS PRO TIPS (LEAP SIGNATURE) ---
                  if (ex.mistakes.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: KinektTheme.leapRed.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: KinektTheme.leapRed.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.cancel_outlined, color: KinektTheme.leapRed, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'COMMON FAULTS TO AVOID',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  color: KinektTheme.leapRed,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ...ex.mistakes.map(
                            (m) => Padding(
                              padding: const EdgeInsets.only(bottom: 6.0),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('• ', style: TextStyle(color: KinektTheme.leapRed, fontWeight: FontWeight.bold)),
                                  Expanded(
                                    child: Text(
                                      m,
                                      style: const TextStyle(fontSize: 12, color: Colors.white70),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                  ],

                  if (ex.proTip.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: KinektTheme.leapGreen.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: KinektTheme.leapGreen.withValues(alpha: 0.3)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.check_circle_outline, color: KinektTheme.leapGreen, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'COACH PRO TIP',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.8,
                                  color: KinektTheme.leapGreen,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            ex.proTip,
                            style: const TextStyle(fontSize: 12, color: Colors.white70, height: 1.4),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // --- LEAP FITNESS STICKY BOTTOM ACTION ---
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            decoration: const BoxDecoration(
              color: KinektTheme.darkSurface,
              border: Border(top: BorderSide(color: KinektTheme.darkBorder)),
            ),
            child: SafeArea(
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () => _startExercise(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: KinektTheme.flameGradient,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: KinektTheme.leapFlame.withValues(alpha: 0.4),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.play_arrow, color: Colors.white, size: 24),
                          SizedBox(width: 8),
                          Text(
                            'START EXERCISE NOW',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: KinektTheme.darkSurfaceElevated,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: KinektTheme.darkBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: KinektTheme.leapCyan),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white),
          ),
        ],
      ),
    );
  }
}
