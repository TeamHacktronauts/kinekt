import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import 'exercise_detail_screen.dart';
import 'workout_player_screen.dart';

/// Fully-Engineered Exercise Selection & Custom Routine Builder
/// Grounded in all 50 real exercises from ExerciseCatalog:
/// - Category filtering: All Areas, Abs, Upper Body, Glutes/Legs, Cardio, Yoga
/// - Full-text search by Name, Sanskrit Name, and Muscle Groups
/// - Multi-select tracking and instant Custom Routine creation & launch
class AddExercisesScreen extends StatefulWidget {
  final UserConsent? userConsent;
  final ConsentService? consentService;

  const AddExercisesScreen({
    super.key,
    this.userConsent,
    this.consentService,
  });

  @override
  State<AddExercisesScreen> createState() => _AddExercisesScreenState();
}

class _AddExercisesScreenState extends State<AddExercisesScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';

  final Set<String> _selectedExerciseIds = {};

  final List<String> _categories = [
    'All',
    'Abs & Core',
    'Upper Body',
    'Glutes & Legs',
    'Full Body',
    'Yoga',
  ];

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedExerciseIds.contains(id)) {
        _selectedExerciseIds.remove(id);
      } else {
        _selectedExerciseIds.add(id);
      }
    });
  }

  Future<void> _startCustomWorkout() async {
    if (_selectedExerciseIds.isEmpty) {
      Navigator.of(context).pop();
      return;
    }

    final selectedExercises = ExerciseCatalog.allExercises
        .where((e) => _selectedExerciseIds.contains(e.id))
        .toList();

    const planTitle = 'My Custom Plan';

    // Persist custom routine for long-term tracking
    await FitnessDataService().saveCustomRoutine(
      title: planTitle,
      exerciseIds: _selectedExerciseIds.toList(),
    );

    final customRoutine = WorkoutRoutine(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: planTitle,
      subtitle: '${selectedExercises.length} personalized home exercises',
      category: BodyFocusCategory.fullBodyCardio,
      difficulty: ExerciseDifficulty.intermediate,
      durationMinutes: (selectedExercises.length * 2.5).ceil(),
      estimatedCalories: selectedExercises.length * 22,
      exercises: selectedExercises,
      gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
    );

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => WorkoutPlayerScreen(
          routine: customRoutine,
          userConsent: widget.userConsent,
          consentService: widget.consentService,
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
    final all = ExerciseCatalog.allExercises;

    // Filter by Category
    List<ExerciseItem> filtered = all.where((e) {
      if (_selectedCategory == 'Abs & Core') return e.bodyFocus == BodyFocusCategory.absAndCore;
      if (_selectedCategory == 'Upper Body') return e.bodyFocus == BodyFocusCategory.upperBody;
      if (_selectedCategory == 'Glutes & Legs') return e.bodyFocus == BodyFocusCategory.glutesAndLegs;
      if (_selectedCategory == 'Full Body') return e.bodyFocus == BodyFocusCategory.fullBodyCardio;
      if (_selectedCategory == 'Yoga') return e.isYoga;
      return true;
    }).toList();

    // Filter by Search Query
    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      filtered = filtered.where((e) {
        return e.name.toLowerCase().contains(q) ||
            (e.sanskritName?.toLowerCase().contains(q) ?? false) ||
            e.targetMuscles.any((m) => m.toLowerCase().contains(q));
      }).toList();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header: "Add Exercises", Close 'X' Button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Add Exercises',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w900,
                      color: KinektTheme.textBlack,
                    ),
                  ),
                  InkWell(
                    onTap: () => Navigator.of(context).pop(),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFE5E7EB),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.close_rounded,
                          size: 20, color: Color(0xFF6B7280)),
                    ),
                  ),
                ],
              ),
            ),

            // Horizontal Filter Chips: All Areas (50), Abs, Arms, Legs, etc.
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
              child: Row(
                children: _categories.map((cat) {
                  final isSelected = cat == _selectedCategory;
                  final count = cat == 'All'
                      ? all.length
                      : (cat == 'Abs & Core'
                          ? all.where((e) => e.bodyFocus == BodyFocusCategory.absAndCore).length
                          : (cat == 'Upper Body'
                              ? all.where((e) => e.bodyFocus == BodyFocusCategory.upperBody).length
                              : (cat == 'Glutes & Legs'
                                  ? all.where((e) => e.bodyFocus == BodyFocusCategory.glutesAndLegs).length
                                  : (cat == 'Full Body'
                                      ? all.where((e) => e.bodyFocus == BodyFocusCategory.fullBodyCardio).length
                                      : all.where((e) => e.isYoga).length))));

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: InkWell(
                      onTap: () => setState(() => _selectedCategory = cat),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                        decoration: BoxDecoration(
                          color: isSelected ? KinektTheme.leapBlue : const Color(0xFFF1F3F6),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (cat == 'All') ...[
                              Icon(Icons.tune_rounded,
                                  size: 15,
                                  color: isSelected ? Colors.white : const Color(0xFF6B7280)),
                              const SizedBox(width: 5),
                            ],
                            Text(
                              '$cat ($count)',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : KinektTheme.textBlack,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),

            // Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F3F6),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded,
                        color: Color(0xFF9CA3AF), size: 22),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        onChanged: (val) => setState(() => _searchQuery = val),
                        style: const TextStyle(
                          fontSize: 14.5,
                          color: KinektTheme.textBlack,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: const InputDecoration(
                          hintText: 'Search 50 exercises, Sanskrit name, muscles...',
                          hintStyle: TextStyle(
                            fontSize: 13.5,
                            color: Color(0xFF9CA3AF),
                            fontWeight: FontWeight.w500,
                          ),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),

            // Section Label
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _selectedCategory == 'All' ? 'RECOMMENDED (50)' : _selectedCategory.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w900,
                      color: KinektTheme.leapBlue,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Text(
                    '${filtered.length} AVAILABLE',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Exercises List
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                itemCount: filtered.length,
                separatorBuilder: (c, idx) => const SizedBox(height: 12),
                itemBuilder: (ctx, i) {
                  final ex = filtered[i];
                  final isSelected = _selectedExerciseIds.contains(ex.id);

                  return InkWell(
                    onTap: () => _toggleSelection(ex.id),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: isSelected
                              ? KinektTheme.leapBlue
                              : const Color(0xFFF1F3F6),
                          width: isSelected ? 1.8 : 1.0,
                        ),
                      ),
                      child: Row(
                        children: [
                          // Vector illustration thumbnail
                          SizedBox(
                            width: 58,
                            height: 58,
                            child: LeapSvgVectors.getSvg(
                              _getExerciseVector(ex),
                              width: 58,
                              height: 58,
                            ),
                          ),
                          const SizedBox(width: 14),

                          // Title and target reps/time
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ex.name.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w900,
                                    color: KinektTheme.textBlack,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                                if (ex.sanskritName != null && ex.sanskritName!.isNotEmpty)
                                  Text(
                                    ex.sanskritName!,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontStyle: FontStyle.italic,
                                      color: KinektTheme.leapBlue,
                                    ),
                                  ),
                                const SizedBox(height: 3),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                      decoration: BoxDecoration(
                                        color: ex.difficulty.color.withValues(alpha: 0.15),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        '${ex.difficulty.lightning} ${ex.difficulty.label.toUpperCase()}',
                                        style: TextStyle(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w900,
                                          color: ex.difficulty.color,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      ex.defaultTarget.toUpperCase(),
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Info button
                          IconButton(
                            icon: const Icon(Icons.info_outline_rounded, size: 20, color: Color(0xFF9CA3AF)),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ExerciseDetailScreen(exercise: ex),
                                ),
                              );
                            },
                          ),
                          const SizedBox(width: 4),

                          // Selection Radio / Check Circle
                          Container(
                            width: 26,
                            height: 26,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSelected
                                  ? KinektTheme.leapBlue
                                  : const Color(0xFFE5E7EB),
                            ),
                            child: isSelected
                                ? const Icon(Icons.check, size: 16, color: Colors.white)
                                : null,
                          ),
                          const SizedBox(width: 6),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),

            // Floating Bottom Bar: Counter on left, Action button on right
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x0A000000),
                    blurRadius: 10,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${_selectedExerciseIds.length} Selected',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: KinektTheme.leapBlue,
                        ),
                      ),
                      if (_selectedExerciseIds.isNotEmpty)
                        InkWell(
                          onTap: () => setState(() => _selectedExerciseIds.clear()),
                          child: const Text(
                            'Clear',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _selectedExerciseIds.isEmpty
                          ? () => Navigator.of(context).pop()
                          : _startCustomWorkout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: KinektTheme.leapBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(26),
                        ),
                      ),
                      child: Text(
                        _selectedExerciseIds.isEmpty
                            ? 'Close'
                            : 'Start Custom Routine (${_selectedExerciseIds.length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
