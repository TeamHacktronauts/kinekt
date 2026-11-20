import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../widgets/exercise_preview_sheet.dart';
import '../widgets/leap_animated_exercise.dart';
import 'live_hud_screen.dart';

/// Leap Fitness Routine Overview Screen
/// Displays routine kinematics, estimated calories, animated exercise preview sequence,
/// and a high-voltage "START WORKOUT" action.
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
    final firstExercise = routine.exercises.first;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LiveHudScreen(
          exercise: firstExercise.mappedExerciseType,
          exerciseItem: firstExercise,
          userConsent: userConsent,
          consentService: consentService,
        ),
      ),
    );
  }

  void _previewExercise(BuildContext context, ExerciseItem exercise) {
    ExercisePreviewSheet.show(
      context,
      exercise: exercise,
      userConsent: userConsent,
      consentService: consentService,
    );
  }

  @override
  Widget build(BuildContext context) {
    final firstExercise = routine.exercises.isNotEmpty ? routine.exercises.first : null;

    return Scaffold(
      backgroundColor: KinektTheme.darkBg,
      body: CustomScrollView(
        slivers: [
          // Leap Fitness style Hero App Bar with Animated Mannequin & Gradient
          SliverAppBar(
            expandedHeight: 260.0,
            pinned: true,
            backgroundColor: KinektTheme.darkBg,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.bookmark_border, color: Colors.white70),
                tooltip: 'Bookmark',
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Routine saved to quick workouts'),
                      duration: Duration(seconds: 1),
                      backgroundColor: KinektTheme.leapFlame,
                    ),
                  );
                },
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      routine.difficulty.color.withValues(alpha: 0.35),
                      const Color(0xFF0C0E14),
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: SafeArea(
                  child: Stack(
                    children: [
                      // Animated Mannequin Demonstration in Header
                      if (firstExercise != null)
                        Positioned(
                          right: 16,
                          bottom: 16,
                          child: Opacity(
                            opacity: 0.75,
                            child: SizedBox(
                              width: 140,
                              height: 140,
                              child: LeapAnimatedExerciseView(
                                exercise: firstExercise,
                                height: 140,
                                isThumbnail: true,
                                showMuscleHighlights: true,
                              ),
                            ),
                          ),
                        ),

                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 48, 20, 20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            // Difficulty badge with Lightning Bolts
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.5),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(color: routine.difficulty.color.withValues(alpha: 0.5)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    routine.difficulty.lightning,
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    '${routine.difficulty.label.toUpperCase()} • LEVEL ${routine.difficulty.level}',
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
                            const SizedBox(height: 10),
                            Text(
                              routine.title,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.2,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.65,
                              child: Text(
                                routine.subtitle,
                                style: const TextStyle(fontSize: 12, color: Colors.white70),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Routine Stats Bar (Duration, Exercises, Kcal)
          SliverToBoxAdapter(
            child: Container(
              margin: const EdgeInsets.all(16),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: KinektTheme.darkSurface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: KinektTheme.darkBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(Icons.timer_outlined, '${routine.durationMinutes}', 'MINUTES', KinektTheme.leapCyan),
                  _buildStatDivider(),
                  _buildStatItem(Icons.fitness_center_outlined, '${routine.exerciseCount}', 'EXERCISES', KinektTheme.leapFlame),
                  _buildStatDivider(),
                  _buildStatItem(Icons.local_fire_department_outlined, '${routine.estimatedCalories}', 'EST. KCAL', KinektTheme.leapOrange),
                ],
              ),
            ),
          ),

          // Zero-Equipment & Privacy Safe Harbor Banner
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: KinektTheme.darkSurfaceElevated,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: KinektTheme.darkBorder),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: KinektTheme.leapGreen, size: 16),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Zero-Equipment Bodyweight • MediaPipe Edge AI • 0 Bytes Video Upload',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white70),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          // Section Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'EXERCISES IN THIS ROUTINE',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: Colors.white60,
                    ),
                  ),
                  Text(
                    '${routine.exerciseCount} Movements',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: KinektTheme.leapFlame),
                  ),
                ],
              ),
            ),
          ),

          // Exercise List with Live Animated Mannequin Thumbnails
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final exercise = routine.exercises[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 6.0),
                  child: InkWell(
                    onTap: () => _previewExercise(context, exercise),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: KinektTheme.darkSurface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: KinektTheme.darkBorder),
                      ),
                      child: Row(
                        children: [
                          // Animated Mannequin Thumbnail (Hallmark Leap feature)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: SizedBox(
                              width: 58,
                              height: 58,
                              child: LeapAnimatedExerciseView(
                                exercise: exercise,
                                height: 58,
                                isThumbnail: true,
                                showMuscleHighlights: false,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Exercise Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        exercise.name,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: KinektTheme.leapFlame.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        exercise.defaultTarget,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w900,
                                          color: KinektTheme.leapFlame,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                if (exercise.sanskritName != null && exercise.sanskritName!.isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 2.0),
                                    child: Text(
                                      exercise.sanskritName!,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontStyle: FontStyle.italic,
                                        color: KinektTheme.leapCyan,
                                      ),
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Row(
                                  children: [
                                    Text(
                                      '${exercise.cameraOrientation} View • ${exercise.targetMuscles.first}',
                                      style: const TextStyle(fontSize: 10, color: Colors.white54),
                                    ),
                                    const Spacer(),
                                    const Icon(Icons.info_outline, size: 14, color: Colors.white38),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
              childCount: routine.exercises.length,
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),

      // Leap Fitness Sticky Bottom "START WORKOUT" Bar
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: KinektTheme.darkSurface,
          border: Border(top: BorderSide(color: KinektTheme.darkBorder, width: 1.2)),
        ),
        child: SafeArea(
          child: SizedBox(
            height: 52,
            child: ElevatedButton(
              onPressed: () => _startRoutine(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                shadowColor: Colors.transparent,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: KinektTheme.flameGradient,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: KinektTheme.leapFlame.withValues(alpha: 0.45),
                      blurRadius: 18,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Container(
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.play_arrow, color: Colors.white, size: 26),
                      const SizedBox(width: 8),
                      Text(
                        'START WORKOUT • ${routine.durationMinutes} MINS',
                        style: const TextStyle(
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
    );
  }

  Widget _buildStatItem(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, size: 18, color: color),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white54, letterSpacing: 0.6),
        ),
      ],
    );
  }

  Widget _buildStatDivider() {
    return Container(
      width: 1,
      height: 32,
      color: KinektTheme.darkBorder,
    );
  }
}
