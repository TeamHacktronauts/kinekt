import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import 'exercise_detail_screen.dart';
import 'workout_player_screen.dart';

/// Clean, finished Routine Detail & Breakdown Screen
/// Displays duration, estimated calories, full sequential exercise breakdown with sets/reps,
/// and launches the live workout player experience.
class WorkoutDetailScreen extends StatelessWidget {
  final WorkoutRoutine routine;
  final UserConsent userConsent;
  final ConsentService consentService;

  const WorkoutDetailScreen({
    super.key,
    required this.routine,
    required this.userConsent,
    required this.consentService,
  });

  void _startRoutine(BuildContext context) {
    if (routine.exercises.isEmpty) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutPlayerScreen(
          routine: routine,
          userConsent: userConsent,
          consentService: consentService,
        ),
      ),
    );
  }

  void _showExerciseInfo(BuildContext context, ExerciseItem exercise, int index) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(
          exercise: exercise,
          userConsent: userConsent,
          consentService: consentService,
        ),
      ),
    );
  }

  String _getExerciseVector(ExerciseItem ex) {
    final lower = ex.name.toLowerCase();
    if (lower.contains('jack')) return LeapSvgVectors.jumpingJacksJumpingSvg;
    if (lower.contains('crunch') || lower.contains('sit up')) return LeapSvgVectors.abdominalCrunchesSvg;
    if (lower.contains('squat')) return LeapSvgVectors.bodyweightSquatSvg;
    if (lower.contains('push')) return LeapSvgVectors.wallPushUpsSvg;
    if (lower.contains('punch')) return LeapSvgVectors.punchesSvg;
    if (lower.contains('arm') || lower.contains('raise')) return LeapSvgVectors.sideArmRaiseSvg;
    if (lower.contains('stretch') && lower.contains('shoulder')) return LeapSvgVectors.shoulderStretchSvg;
    if (lower.contains('butterfly')) return LeapSvgVectors.lyingButterflyStretchSvg;
    if (lower.contains('child') || lower.contains('cat')) return LeapSvgVectors.childPoseSvg;
    if (lower.contains('lunge') || lower.contains('warrior')) return LeapSvgVectors.runnerLungeStretchSvg;
    return LeapSvgVectors.jumpingJacksStandingSvg;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: KinektTheme.textBlack, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bookmark_border_rounded,
                color: Color(0xFF6B7280), size: 24),
            tooltip: 'Bookmark',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Routine bookmarked to Quick Workouts!'),
                  duration: Duration(seconds: 1),
                  backgroundColor: KinektTheme.leapBlue,
                ),
              );
            },
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              children: [
                // Difficulty Badge
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: routine.difficulty.color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: routine.difficulty.color
                                .withValues(alpha: 0.4)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(routine.difficulty.lightning,
                              style: const TextStyle(fontSize: 12)),
                          const SizedBox(width: 4),
                          Text(
                            routine.difficulty.label.toUpperCase(),
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                              color: routine.difficulty.color,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      routine.category.title.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF6B7280),
                        letterSpacing: 0.8,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Title & Subtitle
                Text(
                  routine.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                    color: KinektTheme.textBlack,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  routine.subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: Color(0xFF6B7280),
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 20),

                // Stats Bar (Minutes, Exercises, Est Kcal)
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFEEF2F6)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem(Icons.timer_outlined,
                          '${routine.durationMinutes}', 'MINUTES'),
                      Container(
                          width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                      _buildStatItem(Icons.fitness_center_outlined,
                          '${routine.exerciseCount}', 'EXERCISES'),
                      Container(
                          width: 1, height: 32, color: const Color(0xFFE2E8F0)),
                      _buildStatItem(Icons.local_fire_department_outlined,
                          '${routine.estimatedCalories}', 'EST. KCAL'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Exercises Section Title
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'EXERCISES IN THIS ROUTINE',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: KinektTheme.textBlack,
                      ),
                    ),
                    Text(
                      '${routine.exerciseCount} Movements',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: KinektTheme.leapBlue,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Exercises List
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: routine.exercises.length,
                  separatorBuilder: (c, idx) => const SizedBox(height: 14),
                  itemBuilder: (ctx, i) {
                    final ex = routine.exercises[i];
                    return InkWell(
                      onTap: () => _showExerciseInfo(context, ex, i),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFEEF2F6)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x04000000),
                              blurRadius: 6,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Vector thumbnail
                            SizedBox(
                              width: 60,
                              height: 60,
                              child: LeapSvgVectors.getSvg(
                                _getExerciseVector(ex),
                                width: 60,
                                height: 60,
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Name & Target
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    ex.name,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: KinektTheme.textBlack,
                                    ),
                                  ),
                                  if (ex.sanskritName != null &&
                                      ex.sanskritName!.isNotEmpty)
                                    Text(
                                      ex.sanskritName!,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontStyle: FontStyle.italic,
                                        color: KinektTheme.leapBlue,
                                      ),
                                    ),
                                  const SizedBox(height: 4),
                                  Text(
                                    ex.defaultTarget.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF6B7280),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const Icon(Icons.info_outline_rounded,
                                size: 20, color: Color(0xFF9CA3AF)),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Bottom Fixed START WORKOUT Button
          Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1.5)),
            ),
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: () => _startRoutine(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KinektTheme.leapBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(27),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.play_arrow_rounded,
                            color: Colors.white, size: 26),
                        SizedBox(width: 8),
                        Text(
                          'START WORKOUT',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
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

  Widget _buildStatItem(IconData icon, String value, String label) {
    return Column(
      children: [
        Icon(icon, size: 20, color: KinektTheme.leapBlue),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: Color(0xFF6B7280),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}
