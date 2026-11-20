import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../screens/exercise_detail_screen.dart';

/// Exact replica of Screenshot 5: Exercise Instructions, Focus Area,
/// Anatomical Front & Back Muscle Highlight Map, and Common Mistakes.
/// Can be powered by any ExerciseItem from ExerciseCatalog.
class ExerciseAnatomyModal extends StatelessWidget {
  final ExerciseItem? exercise;
  final String exerciseName;
  final String description;
  final List<String> focusAreas;
  final String commonMistake;
  final String stepCount;
  final VoidCallback? onReplace;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const ExerciseAnatomyModal({
    super.key,
    this.exercise,
    this.exerciseName = 'JUMPING JACKS',
    this.description =
        'This exercise provides a full-body workout and works all your large muscle groups.',
    this.focusAreas = const [
      'Shoulders',
      'Quadriceps',
      'Adductors',
      'Chest',
      'Glutes',
      'Calves',
    ],
    this.commonMistake = 'Landing too hard',
    this.stepCount = '1/16',
    this.onReplace,
    this.onPrevious,
    this.onNext,
  });

  static void show(
    BuildContext context, {
    ExerciseItem? exercise,
    String? exerciseName,
    String? description,
    List<String>? focusAreas,
    String? commonMistake,
    String stepCount = '1/16',
    VoidCallback? onReplace,
    VoidCallback? onPrevious,
    VoidCallback? onNext,
  }) {
    final title = exercise?.name.toUpperCase() ?? exerciseName ?? 'JUMPING JACKS';
    final desc = exercise != null && exercise.description.isNotEmpty
        ? exercise.description.join(' ')
        : (description ??
            'This exercise provides a full-body workout and works all your large muscle groups.');
    final muscles = exercise != null && exercise.targetMuscles.isNotEmpty
        ? exercise.targetMuscles
        : (focusAreas ??
            const [
              'Shoulders',
              'Quadriceps',
              'Adductors',
              'Chest',
              'Glutes',
              'Calves',
            ]);
    final mistake = exercise != null && exercise.mistakes.isNotEmpty
        ? exercise.mistakes.first
        : (commonMistake ?? 'Landing too hard');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => ExerciseAnatomyModal(
        exercise: exercise,
        exerciseName: title,
        description: desc,
        focusAreas: muscles,
        commonMistake: mistake,
        stepCount: stepCount,
        onReplace: onReplace,
        onPrevious: onPrevious,
        onNext: onNext,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 12, bottom: 6),
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),

          // Scrollable Content
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              children: [
                // Header with Replace Action
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        exerciseName,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w900,
                          color: KinektTheme.textBlack,
                          letterSpacing: 0.3,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: onReplace ?? () => Navigator.of(context).pop(),
                      child: const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.swap_vert_rounded,
                              color: KinektTheme.leapBlue, size: 22),
                          SizedBox(height: 1),
                          Text(
                            'Replace',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: KinektTheme.leapBlue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Description
                Text(
                  description,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: Color(0xFF4B5563),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),

                // FOCUS AREA Title
                const Text(
                  'FOCUS AREA',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: KinektTheme.leapBlue,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),

                // Focus Area Pills with Blue Indicator Dots
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: focusAreas.map((area) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: KinektTheme.leapBlue,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            area,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: KinektTheme.textBlack,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),

                // Anatomical Muscle Diagram (Front & Back Views with Blue highlights)
                Center(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: exercise != null && (exercise!.id == 'A04' || exercise!.name.toLowerCase().contains('squat'))
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Column(
                                children: [
                                  const Text('ANTERIOR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF6B7280))),
                                  const SizedBox(height: 4),
                                  LeapSvgVectors.getSvg(LeapSvgVectors.squatAnteriorHeatmapSvg, width: 135, height: 260),
                                ],
                              ),
                              const SizedBox(width: 14),
                              Column(
                                children: [
                                  const Text('POSTERIOR', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF6B7280))),
                                  const SizedBox(height: 4),
                                  LeapSvgVectors.getSvg(LeapSvgVectors.squatPosteriorHeatmapSvg, width: 135, height: 260),
                                ],
                              ),
                            ],
                          )
                        : LeapSvgVectors.getSvg(
                            LeapSvgVectors.anatomicalMuscleMapSvg,
                            width: 290,
                            height: 300,
                          ),
                  ),
                ),
                const SizedBox(height: 12),

                // Button to open full ExerciseDetailScreen
                if (exercise != null)
                  InkWell(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ExerciseDetailScreen(exercise: exercise!),
                        ),
                      );
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFDCE1FF)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.view_in_ar_rounded, size: 18, color: KinektTheme.leapBlue),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Open Full BlazePose AI & Technique Guide',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w800,
                                color: KinektTheme.leapBlue,
                              ),
                            ),
                          ),
                          Icon(Icons.arrow_forward_ios_rounded, size: 12, color: KinektTheme.leapBlue),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 20),

                // COMMON MISTAKES
                const Text(
                  'COMMON MISTAKES',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: KinektTheme.leapBlue,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 2),
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F1FF),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Center(
                        child: Text(
                          '1',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.leapBlue,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        commonMistake,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: KinektTheme.textBlack,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),

          // Bottom Bar (|<, 1/16, >|, and Blue CLOSE button)
          Container(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9), width: 1.5)),
            ),
            child: Row(
              children: [
                // Step controls
                InkWell(
                  onTap: onPrevious,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.skip_previous_rounded,
                        color: Color(0xFF64748B), size: 20),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  stepCount,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    color: KinektTheme.textBlack,
                  ),
                ),
                const SizedBox(width: 10),
                InkWell(
                  onTap: onNext,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.skip_next_rounded,
                        color: Color(0xFF64748B), size: 20),
                  ),
                ),
                const SizedBox(width: 18),

                // Blue CLOSE button
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: KinektTheme.leapBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: const Text(
                        'CLOSE',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
