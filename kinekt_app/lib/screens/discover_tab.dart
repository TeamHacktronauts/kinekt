import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import 'workout_detail_screen.dart';
import '../widgets/exercise_anatomy_modal.dart';

/// Product-Engineered Discover Tab
/// Features curated collections mapped to real ExerciseCatalog routines,
/// and live search modal covering all 50 MediaPipe edge-AI exercises.
class DiscoverTab extends StatefulWidget {
  final UserConsent? userConsent;
  final ConsentService? consentService;

  const DiscoverTab({
    super.key,
    this.userConsent,
    this.consentService,
  });

  @override
  State<DiscoverTab> createState() => _DiscoverTabState();
}

class _DiscoverTabState extends State<DiscoverTab> {
  late final List<WorkoutRoutine> _allRoutines;

  @override
  void initState() {
    super.initState();
    _allRoutines = [
      ...ExerciseCatalog.getRoutines(),
      ...ExerciseCatalog.getDiscoverCurations(),
      ...ExerciseCatalog.getRoutinesForGoal('Burn Fat'),
      ...ExerciseCatalog.getRoutinesForGoal('Build Muscle'),
    ];
  }

  void _openRoutine(String routineId) {
    final routine = _allRoutines.firstWhere(
      (r) => r.id == routineId,
      orElse: () => ExerciseCatalog.getDiscoverCurations().firstWhere(
        (r) => r.id == routineId,
        orElse: () => _allRoutines.first,
      ),
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(
          routine: routine,
          userConsent: widget.userConsent ?? const UserConsent(),
          consentService: widget.consentService ?? ConsentService(),
        ),
      ),
    );
  }

  void _showAllExercisesSearch() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          String query = '';
          return Container(
            height: MediaQuery.of(context).size.height * 0.88,
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
            ),
            child: Column(
              children: [
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (val) => setModalState(() => query = val),
                    decoration: InputDecoration(
                      hintText: 'Search 50 exercises, muscles, Sanskrit...',
                      prefixIcon: const Icon(Icons.search, color: KinektTheme.leapBlue),
                      filled: true,
                      fillColor: const Color(0xFFF1F3F6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: ExerciseCatalog.allExercises.length,
                    separatorBuilder: (c, idx) => const Divider(height: 1, color: Color(0xFFF1F3F6)),
                    itemBuilder: (c, i) {
                      final ex = ExerciseCatalog.allExercises[i];
                      if (query.isNotEmpty &&
                          !ex.name.toLowerCase().contains(query.toLowerCase()) &&
                          !(ex.sanskritName?.toLowerCase().contains(query.toLowerCase()) ?? false)) {
                        return const SizedBox.shrink();
                      }
                      return ListTile(
                        onTap: () {
                          Navigator.of(ctx).pop();
                          ExerciseAnatomyModal.show(
                            context,
                            exercise: ex,
                            stepCount: '${i + 1}/${ExerciseCatalog.allExercises.length}',
                          );
                        },
                        title: Text(ex.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                        subtitle: Text('${ex.defaultTarget} • ${ex.bodyFocus.title}', style: const TextStyle(fontSize: 12)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(ex.difficulty.lightning, style: const TextStyle(fontSize: 12)),
                            const SizedBox(width: 6),
                            const Icon(Icons.info_outline_rounded, size: 18, color: Color(0xFF9CA3AF)),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: const Text(
          'DISCOVER',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded,
                color: KinektTheme.textBlack, size: 24),
            tooltip: 'Search all 50 exercises',
            onPressed: _showAllExercisesSearch,
          ),
          IconButton(
            icon: const Icon(Icons.access_time_rounded,
                color: KinektTheme.textBlack, size: 24),
            tooltip: 'Quick Catalog',
            onPressed: _showAllExercisesSearch,
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // 1. Hero Card: "Only 4 Moves for Abs"
          InkWell(
            onTap: () => _openRoutine('moves_4_abs'),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LeapSvgVectors.getSvg(
                        LeapSvgVectors.moves4AbsHeroSvg,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            Colors.black.withValues(alpha: 0.75),
                            Colors.transparent,
                          ],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: const [
                          SizedBox(
                            width: 220,
                            child: Text(
                              'Only 4 Moves for Abs',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                height: 1.15,
                              ),
                            ),
                          ),
                          SizedBox(height: 6),
                          SizedBox(
                            width: 200,
                            child: Text(
                              '4 simple exercises only! Burn belly fat and firm your abs. Get a flat belly fast!',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.white,
                                height: 1.3,
                              ),
                              maxLines: 3,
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
          const SizedBox(height: 24),

          // 2. Picks for you Section
          const Text(
            'Picks for you',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: KinektTheme.textBlack,
            ),
          ),
          const SizedBox(height: 14),

          _buildPickItem(
            title: 'Belly Fat Burner HIIT\nBeginner',
            meta: '20 min • Beginner • 150 Kcal',
            svg: LeapSvgVectors.abdominalCrunchesSvg,
            onTap: () => _openRoutine('belly_fat_burner_hiit_beginner'),
          ),
          const SizedBox(height: 14),

          _buildPickItem(
            title: 'Lose Fat (No Jumping!)',
            meta: '20 min • Intermediate • 160 Kcal',
            svg: LeapSvgVectors.runnerLungeStretchSvg,
            onTap: () => _openRoutine('lose_fat_no_jumping_curation'),
          ),
          const SizedBox(height: 24),

          // 3. Banner: Stay active, stay in shape
          InkWell(
            onTap: () => _openRoutine('stay_active_stay_in_shape'),
            borderRadius: BorderRadius.circular(20),
            child: Container(
              height: 160,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: LeapSvgVectors.getSvg(
                        LeapSvgVectors.stayActiveCoupleSvg,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            'Stay active,\nstay in shape',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '5 workouts • 15 mins • 70 Kcal',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                              color: Colors.white70,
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
          const SizedBox(height: 24),

          // 4. For beginners Section
          const Text(
            'For beginners',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w900,
              color: KinektTheme.textBlack,
            ),
          ),
          const SizedBox(height: 14),

          _buildPickItem(
            title: 'Morning Energy Boost',
            meta: '8 min • Beginner • 65 Kcal',
            svg: LeapSvgVectors.jumpingJacksStandingSvg,
            onTap: () => _openRoutine('upper_body_beginner'),
          ),
          const SizedBox(height: 14),
          _buildPickItem(
            title: 'Easy Daily Mobility',
            meta: '10 min • Beginner • 45 Kcal',
            svg: LeapSvgVectors.childPoseSvg,
            onTap: () => _openRoutine('yoga_beginner'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildPickItem({
    required String title,
    required String meta,
    required String svg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(16),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: LeapSvgVectors.getSvg(svg, fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w900,
                    color: KinektTheme.textBlack,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  meta,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.arrow_forward_ios_rounded,
              size: 14, color: Color(0xFFCBD5E1)),
        ],
      ),
    );
  }
}
