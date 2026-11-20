import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import '../widgets/kinetic_ui.dart';
import 'custom_workout_screen.dart';
import 'workout_detail_screen.dart';

/// Kinetic Pulse — Home Dashboard.
/// Search, weekly goal, 28-day challenge, category switcher, body-focus
/// routines, custom workout promo, posture banner and "Just For You".
class TrainingTab extends StatefulWidget {
  final VoidCallback? onOpenPro;
  final VoidCallback? onExplore;
  final UserConsent? userConsent;
  final ConsentService? consentService;

  const TrainingTab({
    super.key,
    this.onOpenPro,
    this.onExplore,
    this.userConsent,
    this.consentService,
  });

  @override
  State<TrainingTab> createState() => _TrainingTabState();
}

class _TrainingTabState extends State<TrainingTab> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedBodyFocus = 'Abs';
  String _searchQuery = '';
  String? _activeQuickFilter;

  Set<int> _completedDays = {};
  int _dayStreak = 5;

  static const List<String> _focusTabs = [
    'Abs',
    'Arm',
    'Chest',
    'Leg',
    'Butt',
    'Full Body',
  ];

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final service = FitnessDataService();
    final days = await service.getCompletedDayDatesForCurrentWeek();
    final streak = await service.getDayStreak();
    if (!mounted) return;
    setState(() {
      _completedDays = days;
      _dayStreak = streak > 0 ? streak : 5;
    });
  }

  void _openRoutineDetail(WorkoutRoutine routine) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => WorkoutDetailScreen(
              routine: routine,
              userConsent: widget.userConsent ?? const UserConsent(),
              consentService: widget.consentService ?? ConsentService(),
            ),
          ),
        )
        .then((_) => _loadProgress());
  }

  void _openCustomWorkout() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => CustomWorkoutScreen(
              userConsent: widget.userConsent,
              consentService: widget.consentService,
            ),
          ),
        )
        .then((_) => _loadProgress());
  }

  List<WorkoutRoutine> _routinesForFocus() {
    List<WorkoutRoutine> list;
    if (_selectedBodyFocus == 'Full Body') {
      list = ExerciseCatalog.getRoutinesForGoal('Keep Fit');
    } else {
      list = ExerciseCatalog.getRoutinesForFocus(_selectedBodyFocus);
    }

    if (_activeQuickFilter == 'Beginner') {
      list = list
          .where((r) => r.difficulty == ExerciseDifficulty.beginner)
          .toList();
    } else if (_activeQuickFilter == 'Advanced') {
      list = list
          .where((r) => r.difficulty == ExerciseDifficulty.advanced)
          .toList();
    } else if (_activeQuickFilter == '7-15 mins') {
      list = list
          .where((r) => r.durationMinutes >= 7 && r.durationMinutes <= 15)
          .toList();
    } else if (_activeQuickFilter == '>15 mins') {
      list = list.where((r) => r.durationMinutes > 15).toList();
    }

    if (_searchQuery.trim().isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      list = list.where((r) {
        return r.title.toLowerCase().contains(q) ||
            r.subtitle.toLowerCase().contains(q) ||
            r.exercises.any((e) => e.name.toLowerCase().contains(q));
      }).toList();
    }
    return list;
  }

  String _routineImage(WorkoutRoutine routine, int index) {
    switch (routine.category) {
      case BodyFocusCategory.absAndCore:
        return [
          KineticImages.absBeginner,
          KineticImages.absIntermediate,
          KineticImages.absAdvanced,
        ][index % 3];
      case BodyFocusCategory.upperBody:
        return KineticImages.pushUp;
      case BodyFocusCategory.glutesAndLegs:
        return KineticImages.squat;
      case BodyFocusCategory.fullBodyCardio:
        return KineticImages.jumpingJacks;
      case BodyFocusCategory.yogaMobility:
        return KineticImages.morningZen;
    }
  }

  @override
  Widget build(BuildContext context) {
    final routines = _routinesForFocus();
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: KineticAppBar(
        streak: _dayStreak,
        subtitle: 'Training',
        trailing: [
          GestureDetector(
            onTap: widget.onOpenPro,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: KinektTheme.tertiaryFixed,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'PRO',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.tertiary,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          const KineticAvatar(size: 34),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          _buildSearchBar(),
          const SizedBox(height: 14),
          _buildWeeklyGoal(),
          const SizedBox(height: 16),
          _buildChallengeCard(),
          const SizedBox(height: 18),
          _buildCategorySwitcher(),
          const SizedBox(height: 20),
          KineticSectionHeader(
            title: 'Body Focus',
            actionLabel: 'More',
            onAction: () {
              setState(() {
                _selectedBodyFocus = 'Full Body';
                _searchQuery = '';
                _searchController.clear();
              });
            },
          ),
          const SizedBox(height: 10),
          _buildFocusChips(),
          const SizedBox(height: 14),
          if (routines.isEmpty)
            _buildEmptyRoutines()
          else
            ...List.generate(
              routines.length,
              (i) => Padding(
                padding: EdgeInsets.only(bottom: i == routines.length - 1 ? 0 : 14),
                child: _buildRoutineCard(routines[i], i),
              ),
            ),
          const SizedBox(height: 14),
          _buildQuickFilters(),
          const SizedBox(height: 20),
          _buildCustomWorkoutPromo(),
          const SizedBox(height: 20),
          KineticSectionHeader(
            title: 'Recommended',
            actionLabel: 'More',
            onAction: () {},
          ),
          const SizedBox(height: 10),
          _buildRecommendedBanner(),
          const SizedBox(height: 20),
          KineticSectionHeader(
            title: 'Just For You',
            actionLabel: 'More',
            onAction: () {},
          ),
          const SizedBox(height: 10),
          _buildJustForYou(),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => setState(() => _searchQuery = value),
        style: KinektTheme.bodyMd,
        decoration: InputDecoration(
          isDense: true,
          filled: false,
          hintText: 'Search 50 workouts, plans, poses...',
          hintStyle: KinektTheme.bodyMd.copyWith(
            color: KinektTheme.onSurfaceVariant.withValues(alpha: 0.7),
          ),
          prefixIcon: const Icon(Icons.search_rounded,
              size: 20, color: KinektTheme.onSurfaceVariant),
          suffixIcon: const Icon(Icons.mic_none_rounded,
              size: 20, color: KinektTheme.onSurfaceVariant),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 13),
        ),
      ),
    );
  }

  Widget _buildWeeklyGoal() {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return KineticSurfaceCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      radius: 20,
      child: Column(
        children: [
          Row(
            children: [
              Text('Weekly Goal', style: KinektTheme.headlineSm.copyWith(fontSize: 16)),
              const SizedBox(width: 4),
              const Icon(Icons.help_outline_rounded,
                  size: 16, color: KinektTheme.outline),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: KinektTheme.primaryFixed,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${_completedDays.length.clamp(0, 4)} / 4',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onPrimaryFixed,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.edit_outlined,
                  size: 16, color: KinektTheme.onSurfaceVariant),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final date = monday.add(Duration(days: i));
              final isToday = date.year == now.year &&
                  date.month == now.month &&
                  date.day == now.day;
              final isDone = _completedDays.contains(date.day);
              return Column(
                children: [
                  Text(
                    labels[i],
                    style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isToday
                          ? KinektTheme.primaryContainer
                          : (isDone
                              ? KinektTheme.primaryFixed
                              : Colors.transparent),
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${date.day}',
                      style: KinektTheme.labelMd.copyWith(
                        color: isToday
                            ? Colors.white
                            : (isDone
                                ? KinektTheme.onPrimaryFixed
                                : KinektTheme.onSurfaceVariant),
                        fontWeight:
                            isToday ? FontWeight.w800 : FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const KineticAvatar(size: 28, url: KineticImages.coachAvatar),
                const SizedBox(width: 9),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text:
                          'The best time to start building your new self is always ',
                      children: [
                        TextSpan(
                          text: 'NOW!',
                          style: KinektTheme.labelMd.copyWith(
                            color: KinektTheme.primaryContainer,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    style: KinektTheme.bodySm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      height: 1.35,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.notifications_active_rounded,
                    size: 18, color: KinektTheme.secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChallengeCard() {
    final challenge = ExerciseCatalog.getChallengeRoutines().first;
    return ClipRRect(
      borderRadius: BorderRadius.circular(24),
      child: Container(
        height: 200,
        decoration: const BoxDecoration(gradient: KinektTheme.blueCardGradient),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -50,
              child: Container(
                width: 170,
                height: 170,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_month_rounded,
                                  size: 12, color: Colors.white),
                              const SizedBox(width: 4),
                              Text(
                                '28 DAYS',
                                style: KinektTheme.labelSm.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'FULL BODY\nCHALLENGE',
                          style: KinektTheme.headlineMd.copyWith(
                            color: Colors.white,
                            fontSize: 21,
                            height: 1.05,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Start your body-toning journey with 50 Aerobics & Yoga exercises backed by MediaPipe AI posture guidance!',
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: KinektTheme.bodySm.copyWith(
                            color: Colors.white.withValues(alpha: 0.86),
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 10),
                        GestureDetector(
                          onTap: () => _openRoutineDetail(challenge),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 7),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'START DAY 1',
                                  style: KinektTheme.labelSm.copyWith(
                                    color: KinektTheme.primaryContainer,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.4,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(Icons.arrow_forward_rounded,
                                    size: 14,
                                    color: KinektTheme.primaryContainer),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  flex: 4,
                  child: KineticNetworkImage(
                    url: KineticImages.challengeAthlete,
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.zero,
                    height: double.infinity,
                    fallbackIcon: Icons.self_improvement_rounded,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySwitcher() {
    return Row(
      children: [
        Expanded(
          child: _categoryCard(
            icon: Icons.directions_run_rounded,
            title: 'Aerobics',
            subtitle: 'Jacks, Squats, Lunges',
            badge: '25 Active',
            tint: KinektTheme.secondary,
            badgeColor: KinektTheme.secondaryFixed,
            onTap: () {
              setState(() => _selectedBodyFocus = 'Abs');
              widget.onExplore?.call();
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _categoryCard(
            icon: Icons.self_improvement_rounded,
            title: 'Yoga & Zen',
            subtitle: 'Tadasana, Warrior II',
            badge: '25 Poses',
            tint: KinektTheme.primaryContainer,
            badgeColor: KinektTheme.primaryFixed,
            onTap: () {
              setState(() => _selectedBodyFocus = 'Full Body');
              widget.onExplore?.call();
            },
          ),
        ),
      ],
    );
  }

  Widget _categoryCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required String badge,
    required Color tint,
    required Color badgeColor,
    required VoidCallback onTap,
  }) {
    return KineticSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.all(13),
      radius: 20,
      child: Stack(
        children: [
          Positioned(
            right: -18,
            bottom: -22,
            child: Container(
              width: 66,
              height: 66,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 30,
                    height: 30,
                    decoration: BoxDecoration(
                      color: tint.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, size: 17, color: tint),
                  ),
                  const Spacer(),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: badgeColor,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      badge,
                      style: KinektTheme.labelSm.copyWith(
                        color: tint,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                title,
                style: KinektTheme.headlineSm.copyWith(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFocusChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: _focusTabs.map((focus) {
          final selected = _selectedBodyFocus == focus;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => setState(() => _selectedBodyFocus = focus),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
                decoration: BoxDecoration(
                  color: selected
                      ? KinektTheme.primaryContainer
                      : KinektTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  focus,
                  style: KinektTheme.labelMd.copyWith(
                    color: selected ? Colors.white : KinektTheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRoutineCard(WorkoutRoutine routine, int index) {
    return KineticSurfaceCard(
      onTap: () => _openRoutineDetail(routine),
      padding: EdgeInsets.zero,
      radius: 24,
      child: SizedBox(
        height: 138,
        child: Row(
          children: [
            SizedBox(
              width: 136,
              height: double.infinity,
              child: KineticNetworkImage(
                url: _routineImage(routine, index),
                fit: BoxFit.cover,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(24),
                ),
                fallbackIcon: routine.category == BodyFocusCategory.yogaMobility
                    ? Icons.self_improvement_rounded
                    : Icons.fitness_center_rounded,
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 10, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            kineticTitleCase(routine.title),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: KinektTheme.headlineSm.copyWith(
                              fontSize: 16,
                              height: 1.12,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right_rounded,
                            size: 20, color: KinektTheme.outline),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${routine.durationMinutes} mins • ${routine.exerciseCount} Exercises',
                      style: KinektTheme.bodySm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: List.generate(
                        routine.difficulty.level,
                        (_) => const Padding(
                          padding: EdgeInsets.only(right: 1),
                          child: Icon(Icons.bolt_rounded,
                              size: 15, color: KinektTheme.primaryContainer),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyRoutines() {
    return KineticSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded,
              size: 34, color: KinektTheme.outline),
          const SizedBox(height: 8),
          Text(
            'No routines match this filter',
            style: KinektTheme.labelLg.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Try another body focus or clear the search.',
            textAlign: TextAlign.center,
            style: KinektTheme.bodySm.copyWith(color: KinektTheme.onSurfaceVariant),
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              setState(() {
                _searchQuery = '';
                _searchController.clear();
                _activeQuickFilter = null;
              });
            },
            child: const Text('Clear filters'),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickFilters() {
    const filters = [
      ('Beginner', Icons.verified_outlined),
      ('7-15 mins', Icons.timer_outlined),
      ('Warm-Up', Icons.accessibility_new_rounded),
      ('With Equipment', Icons.fitness_center_rounded),
      ('>15 mins', Icons.schedule_rounded),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final selected = _activeQuickFilter == f.$1;
          return Padding(
            padding: const EdgeInsets.only(right: 7),
            child: GestureDetector(
              onTap: () => setState(
                () => _activeQuickFilter = selected ? null : f.$1,
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: selected
                      ? KinektTheme.primaryFixed
                      : KinektTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(f.$2,
                        size: 13,
                        color: selected
                            ? KinektTheme.primaryContainer
                            : KinektTheme.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Text(
                      f.$1,
                      style: KinektTheme.labelSm.copyWith(
                        fontSize: 10,
                        color: selected
                            ? KinektTheme.onPrimaryFixed
                            : KinektTheme.onSurfaceVariant,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCustomWorkoutPromo() {
    return GestureDetector(
      onTap: _openCustomWorkout,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 16, 14, 16),
        decoration: BoxDecoration(
          gradient: KinektTheme.blueCardGradient,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [
            BoxShadow(
              color: Color(0x330056F6),
              blurRadius: 18,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'CREATE\nYOUR OWN',
                    style: KinektTheme.headlineMd.copyWith(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.02,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'GO',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.primaryContainer,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 62,
              height: 62,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
              ),
              child: const Icon(Icons.edit_rounded, color: Colors.white, size: 27),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendedBanner() {
    return GestureDetector(
      onTap: () {
        final routines = ExerciseCatalog.getStretchRoutines();
        if (routines.isNotEmpty) _openRoutineDetail(routines.first);
      },
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFFDCE9FF), Color(0xFFEAF2FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'HEIGHT\nINCREASE',
                      style: KinektTheme.headlineSm.copyWith(
                        color: KinektTheme.onPrimaryFixed,
                        fontSize: 17,
                        height: 1.02,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'Unlock optimal spinal alignment with BlazePose AI',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: KinektTheme.bodySm.copyWith(
                        color: KinektTheme.onPrimaryFixedVariant,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '7 Workouts',
                        style: KinektTheme.labelSm.copyWith(
                          color: KinektTheme.primaryContainer,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(
              width: 132,
              height: 112,
              child: KineticNetworkImage(
                url: KineticImages.heightIncrease,
                fit: BoxFit.cover,
                borderRadius: const BorderRadius.horizontal(
                  right: Radius.circular(22),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJustForYou() {
    final routines = ExerciseCatalog.getRoutinesForGoal('Build Muscle');
    final picks = routines.take(2).toList();
    return SizedBox(
      height: 74,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: picks.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, i) {
          final routine = picks[i];
          final image = i == 0
              ? KineticImages.rounderBooty
              : KineticImages.dumbbellCore;
          return GestureDetector(
            onTap: () => _openRoutineDetail(routine),
            child: Container(
              width: 196,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: KinektTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0A182646),
                    blurRadius: 12,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  KineticNetworkImage(
                    url: image,
                    width: 54,
                    height: 54,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          kineticTitleCase(routine.title),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KinektTheme.labelMd.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 11.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${routine.durationMinutes} min • ${routine.difficulty.label}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KinektTheme.labelSm.copyWith(
                            color: KinektTheme.onSurfaceVariant,
                            fontSize: 9.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
