import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import 'add_exercises_screen.dart';
import 'custom_workout_screen.dart';
import 'workout_detail_screen.dart';
import 'workout_player_screen.dart';

class TrainingTab extends StatefulWidget {
  final VoidCallback? onOpenPro;
  final UserConsent? userConsent;
  final ConsentService? consentService;

  const TrainingTab({
    super.key,
    this.onOpenPro,
    this.userConsent,
    this.consentService,
  });

  @override
  State<TrainingTab> createState() => _TrainingTabState();
}

class _TrainingTabState extends State<TrainingTab> {
  int _selectedDay = 20;
  String _selectedBodyFocus = 'Abs';
  String _selectedGoal = 'Build Muscle';
  String _searchQuery = '';
  String? _activeQuickFilter;

  int _completedWorkouts = 0;
  Set<int> _activeCompletedDays = {};
  int _customRoutinesCount = 0;

  final List<String> _bodyFocusTabs = ['Abs', 'Arm', 'Chest', 'Leg', 'Butt', 'Shoulder & Back'];
  final List<String> _goalTabs = ['Keep Fit', 'Build Muscle', 'Burn Fat'];

  @override
  void initState() {
    super.initState();
    _loadFitnessProgress();
  }

  Future<void> _loadFitnessProgress() async {
    final count = await FitnessDataService().getTotalWorkouts();
    final days = await FitnessDataService().getCompletedDayDatesForCurrentWeek();
    final customRoutines = await FitnessDataService().getCustomRoutines();
    if (mounted) {
      setState(() {
        _completedWorkouts = count;
        _activeCompletedDays = days;
        _customRoutinesCount = customRoutines.length;
      });
    }
  }

  void _openRoutineDetail(WorkoutRoutine routine) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(
          routine: routine,
          userConsent: widget.userConsent ?? const UserConsent(),
          consentService: widget.consentService ?? ConsentService(),
        ),
      ),
    ).then((_) => _loadFitnessProgress());
  }

  void _startRoutineDirect(WorkoutRoutine routine) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutPlayerScreen(
          routine: routine,
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    ).then((_) => _loadFitnessProgress());
  }

  void _openCustomWorkout() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const CustomWorkoutScreen(),
      ),
    ).then((_) => _loadFitnessProgress());
  }

  List<WorkoutRoutine> _getCurrentBodyFocusRoutines() {
    var list = ExerciseCatalog.getRoutinesForFocus(_selectedBodyFocus);

    // Quick filter modifier
    if (_activeQuickFilter == 'Beginner') {
      list = list.where((r) => r.difficulty == ExerciseDifficulty.beginner).toList();
    } else if (_activeQuickFilter == 'Advanced') {
      list = list.where((r) => r.difficulty == ExerciseDifficulty.advanced).toList();
    } else if (_activeQuickFilter == '7-15 mins') {
      list = list.where((r) => r.durationMinutes >= 7 && r.durationMinutes <= 15).toList();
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

  List<WorkoutRoutine> _getGoalRoutines() {
    var list = ExerciseCatalog.getRoutinesForGoal(_selectedGoal);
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

  String _getRoutineVector(WorkoutRoutine r) {
    if (r.category == BodyFocusCategory.absAndCore) {
      return LeapSvgVectors.abdominalCrunchesSvg;
    } else if (r.category == BodyFocusCategory.upperBody) {
      return LeapSvgVectors.wallPushUpsSvg;
    } else if (r.category == BodyFocusCategory.glutesAndLegs) {
      return LeapSvgVectors.challengeWomanSvg;
    } else if (r.category == BodyFocusCategory.yogaMobility) {
      return LeapSvgVectors.childPoseSvg;
    }
    return LeapSvgVectors.jumpingJacksJumpingSvg;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: _buildHomeAppBar(),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // 1. Search Bar
          _buildSearchBar(),
          const SizedBox(height: 16),

          // 2. Weekly Goal Card
          _buildWeeklyGoalCard(),
          const SizedBox(height: 24),

          // 3. Challenge Section
          _buildChallengeSection(),
          const SizedBox(height: 24),

          // 4. Body Focus Section
          _buildBodyFocusSection(),
          const SizedBox(height: 18),

          // 5. Quick Filter Chips
          _buildQuickFilterChips(),
          const SizedBox(height: 24),

          // 6. Custom Workout Section (CREATE YOUR OWN)
          _buildCustomWorkoutCard(),
          const SizedBox(height: 24),

          // 7. Recommended Section (HEIGHT INCREASE)
          _buildRecommendedSection(),
          const SizedBox(height: 24),

          // 8. Just For You Section
          _buildJustForYouSection(),
          const SizedBox(height: 24),

          // 9. Stretch & Warm Up Section
          _buildStretchSection(),
          const SizedBox(height: 24),

          // 10. Popular Goals Section
          _buildPopularGoalsSection(),
          const SizedBox(height: 24),

          // 11. Explore More Workouts Banner
          _buildExploreMoreBanner(),
          const SizedBox(height: 24),

          // 12. Feedback Button: "Can't find what you want? Tell us what you need"
          _buildFeedbackPrompt(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // APP BAR
  // ---------------------------------------------------------------------------
  PreferredSizeWidget _buildHomeAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      titleSpacing: 16,
      title: const Text(
        'HOME WORKOUT',
        style: TextStyle(
          fontSize: 21,
          fontWeight: FontWeight.w900,
          color: KinektTheme.textBlack,
          letterSpacing: 0.5,
        ),
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 12),
          child: LeapSvgVectors.getSvg(
            LeapSvgVectors.flameSvg,
            width: 26,
            height: 26,
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: InkWell(
            onTap: widget.onOpenPro,
            borderRadius: BorderRadius.circular(16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: KinektTheme.proBadgeBg,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  LeapSvgVectors.getSvg(
                    LeapSvgVectors.crownSvg,
                    width: 14,
                    height: 14,
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'PRO\u2191',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: KinektTheme.proBadgeText,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 1. SEARCH BAR
  // ---------------------------------------------------------------------------
  Widget _buildSearchBar() {
    return Container(
      height: 48,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F3F6),
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          const Icon(Icons.search_rounded, color: Color(0xFF9CA3AF), size: 22),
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
                hintText: 'Search workouts, plans...',
                hintStyle: TextStyle(
                  fontSize: 14.5,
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
    );
  }

  // ---------------------------------------------------------------------------
  // 2. WEEKLY GOAL CARD
  // ---------------------------------------------------------------------------
  Widget _buildWeeklyGoalCard() {
    final days = [15, 16, 17, 18, 19, 20, 21];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFEEF2F6), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Weekly Goal',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: KinektTheme.textBlack,
                ),
              ),
              Row(
                children: [
                  RichText(
                    text: TextSpan(
                      text: '$_completedWorkouts',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: KinektTheme.leapBlue,
                      ),
                      children: const [
                        TextSpan(
                          text: '/4',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.edit_rounded,
                      size: 16, color: Color(0xFF9CA3AF)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: days.map((day) {
            final isCurrent = day == _selectedDay;
            final isCompleted = _activeCompletedDays.contains(day);
            return InkWell(
              onTap: () => setState(() => _selectedDay = day),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isCompleted ? KinektTheme.leapBlue : Colors.transparent,
                  border: isCurrent
                      ? Border.all(color: KinektTheme.leapBlue, width: 2)
                      : null,
                ),
                child: Center(
                  child: Text(
                    '$day',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isCurrent || isCompleted
                          ? FontWeight.w900
                          : FontWeight.w700,
                      color: isCompleted
                          ? Colors.white
                          : isCurrent
                              ? KinektTheme.leapBlue
                              : const Color(0xFF6B7280),
                    ),
                  ),
                ),
              ),
            );
            }).toList(),
          ),
          const SizedBox(height: 16),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                LeapSvgVectors.getSvg(
                  LeapSvgVectors.trainerMaleAvatarSvg,
                  width: 44,
                  height: 44,
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'The best time to start building your new self is always NOW!',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: KinektTheme.textBlack,
                      height: 1.35,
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

  // ---------------------------------------------------------------------------
  // 3. CHALLENGE SECTION
  // ---------------------------------------------------------------------------
  Widget _buildChallengeSection() {
    final challenges = ExerciseCatalog.getChallengeRoutines();
    final fullBodyDay1 = challenges.first;
    final sculptDay1 = challenges.last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Challenge',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: KinektTheme.textBlack,
              ),
            ),
            InkWell(
              onTap: () => _openRoutineDetail(fullBodyDay1),
              child: const Row(
                children: [
                  Text(
                    'More',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: KinektTheme.leapBlue,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded,
                      color: KinektTheme.leapBlue, size: 20),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        SizedBox(
          height: 230,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              // Main Blue Card: 28 DAYS FULL BODY CHALLENGE
              Container(
                width: 320,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: KinektTheme.blueCardGradient,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: KinektTheme.leapBlue.withValues(alpha: 0.35),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: -10,
                      bottom: -15,
                      child: LeapSvgVectors.getSvg(
                        LeapSvgVectors.challengeWomanSvg,
                        width: 140,
                        height: 195,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '28 DAYS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.8,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const SizedBox(
                          width: 170,
                          child: Text(
                            'FULL BODY\nCHALLENGE >',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                              height: 1.15,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        const SizedBox(
                          width: 165,
                          child: Text(
                            'Start your body-toning journey to target all muscle groups and build your dream body in 4 weeks!',
                            style: TextStyle(
                              fontSize: 10.5,
                              color: Colors.white,
                              height: 1.3,
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Spacer(),

                        InkWell(
                          onTap: () => _startRoutineDirect(fullBodyDay1),
                          borderRadius: BorderRadius.circular(24),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  'START DAY 1',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w900,
                                    color: KinektTheme.leapBlue,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                SizedBox(width: 8),
                                Icon(Icons.arrow_forward_rounded,
                                    color: KinektTheme.leapBlue, size: 16),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),

              // Peeking Card 2: 28 DAYS SCULPT BODY
              Container(
                width: 280,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '28 DAYS',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'SCULPT BODY\nCHALLENGE >',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Sculpt and firm target zones with progressive daily routines.',
                      style: TextStyle(fontSize: 11, color: Colors.white),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: () => _startRoutineDirect(sculptDay1),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: const Text(
                          'START DAY 1',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.leapBlue,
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
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 4. BODY FOCUS SECTION (Dynamically Populated from Real Routines)
  // ---------------------------------------------------------------------------
  Widget _buildBodyFocusSection() {
    final routines = _getCurrentBodyFocusRoutines();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Body Focus',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
          ),
        ),
        const SizedBox(height: 12),

        // Tabs: Abs, Arm, Chest, Leg, Butt
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _bodyFocusTabs.map((tab) {
              final isSelected = tab == _selectedBodyFocus;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  onTap: () => setState(() => _selectedBodyFocus = tab),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : const Color(0xFFF1F3F6),
                      borderRadius: BorderRadius.circular(20),
                      border: isSelected
                          ? Border.all(color: KinektTheme.leapBlue, width: 1.8)
                          : null,
                    ),
                    child: Text(
                      tab,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? KinektTheme.leapBlue
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        // Real Routines List
        if (routines.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No workouts found matching current filter',
                style: TextStyle(color: Color(0xFF9CA3AF), fontSize: 13),
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: routines.length,
            separatorBuilder: (c, idx) => const SizedBox(height: 14),
            itemBuilder: (ctx, i) {
              final r = routines[i];
              return _buildRoutineItem(r);
            },
          ),
      ],
    );
  }

  Widget _buildRoutineItem(WorkoutRoutine r) {
    return InkWell(
      onTap: () => _openRoutineDetail(r),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              width: 74,
              height: 74,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFFEEF2F6)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: LeapSvgVectors.getSvg(
                  _getRoutineVector(r),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    r.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: KinektTheme.textBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${r.durationMinutes} mins • ${r.exerciseCount} Exercises • ${r.estimatedCalories} Kcal',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: List.generate(3, (index) {
                      final isActive = index < r.difficulty.level;
                      return Padding(
                        padding: const EdgeInsets.only(right: 3),
                        child: Icon(
                          Icons.flash_on_rounded,
                          size: 15,
                          color: isActive
                              ? KinektTheme.leapBlue
                              : const Color(0xFFD1D5DB),
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.arrow_forward_ios_rounded,
                  size: 15, color: Color(0xFFCBD5E1)),
              onPressed: () => _openRoutineDetail(r),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. QUICK FILTER CHIPS
  // ---------------------------------------------------------------------------
  Widget _buildQuickFilterChips() {
    final chips = [
      {'icon': Icons.diamond_outlined, 'label': 'Beginner'},
      {'icon': Icons.access_time_rounded, 'label': '7-15 mins'},
      {'icon': Icons.accessibility_new_rounded, 'label': 'Warm-Up'},
      {'icon': Icons.fitness_center_rounded, 'label': 'With Equipment'},
      {'icon': Icons.access_time_rounded, 'label': '>15 mins'},
      {'icon': Icons.layers_outlined, 'label': 'Advanced'},
    ];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: chips.map((c) {
        final label = c['label'] as String;
        final isSelected = _activeQuickFilter == label;

        return InkWell(
          onTap: () {
            setState(() {
              _activeQuickFilter = isSelected ? null : label;
            });
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? const Color(0xFFE8F1FF) : const Color(0xFFF1F3F6),
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: KinektTheme.leapBlue, width: 1.5)
                  : null,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(c['icon'] as IconData,
                    size: 16,
                    color: isSelected ? KinektTheme.leapBlue : const Color(0xFF6B7280)),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: isSelected ? KinektTheme.leapBlue : KinektTheme.textBlack,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. CUSTOM WORKOUT SECTION (CREATE YOUR OWN)
  // ---------------------------------------------------------------------------
  Widget _buildCustomWorkoutCard() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Custom Workout',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: KinektTheme.textBlack,
              ),
            ),
            if (_customRoutinesCount > 0)
              Text(
                '$_customRoutinesCount Saved Plan${_customRoutinesCount > 1 ? 's' : ''}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: KinektTheme.leapBlue,
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),

        InkWell(
          onTap: _openCustomWorkout,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 140,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 18),
            decoration: BoxDecoration(
              gradient: KinektTheme.blueCardGradient,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: KinektTheme.leapBlue.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'CREATE\nYOUR OWN',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 26, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          'GO',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.leapBlue,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                LeapSvgVectors.getSvg(
                  LeapSvgVectors.glassPencilSvg,
                  width: 85,
                  height: 85,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 7. RECOMMENDED SECTION (HEIGHT INCREASE)
  // ---------------------------------------------------------------------------
  Widget _buildRecommendedSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recommended',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
          ),
        ),
        const SizedBox(height: 12),

        InkWell(
          onTap: () {
            final yogaRoutine = ExerciseCatalog.getRoutines().firstWhere(
              (r) => r.id == 'yoga_intermediate',
              orElse: () => ExerciseCatalog.getRoutines().first,
            );
            _openRoutineDetail(yogaRoutine);
          },
          borderRadius: BorderRadius.circular(22),
          child: Container(
            height: 135,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              gradient: KinektTheme.skyCardGradient,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'HEIGHT\nINCREASE',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: Color(0xFF1E3A8A),
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Unlock your maximum height potential',
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF3B82F6),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '7 Workouts',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF1E3A8A),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                LeapSvgVectors.getSvg(
                  LeapSvgVectors.heightIncreaseSvg,
                  width: 100,
                  height: 100,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 8. JUST FOR YOU SECTION
  // ---------------------------------------------------------------------------
  Widget _buildJustForYouSection() {
    final bootyRoutine = ExerciseCatalog.getRoutinesForGoal('Build Muscle').last;
    final absRoutine = ExerciseCatalog.getRoutinesForFocus('Abs')[1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Just For You',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: KinektTheme.textBlack,
              ),
            ),
            InkWell(
              onTap: () => _openRoutineDetail(bootyRoutine),
              child: const Row(
                children: [
                  Text(
                    'More',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: KinektTheme.leapBlue,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded,
                      color: KinektTheme.leapBlue, size: 20),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        _buildJustForItem(
          routine: bootyRoutine,
          title: 'Rounder Booty Shaping',
          meta: '${bootyRoutine.durationMinutes} min • Intermediate',
          svg: LeapSvgVectors.challengeWomanSvg,
        ),
        const SizedBox(height: 12),
        _buildJustForItem(
          routine: absRoutine,
          title: 'Dumbbell Abs Shaper',
          meta: '${absRoutine.durationMinutes} min • Intermediate',
          svg: LeapSvgVectors.moves4AbsHeroSvg,
        ),
      ],
    );
  }

  Widget _buildJustForItem({
    required WorkoutRoutine routine,
    required String title,
    required String meta,
    required String svg,
  }) {
    return InkWell(
      onTap: () => _openRoutineDetail(routine),
      borderRadius: BorderRadius.circular(16),
      child: Row(
        children: [
          Container(
            width: 72,
            height: 72,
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
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 9. STRETCH & WARM UP SECTION
  // ---------------------------------------------------------------------------
  Widget _buildStretchSection() {
    final stretchRoutines = ExerciseCatalog.getStretchRoutines();
    final backStretchRoutine = stretchRoutines.first;
    final fullStretchRoutine = stretchRoutines.last;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Stretch & Warm Up',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: KinektTheme.textBlack,
              ),
            ),
            InkWell(
              onTap: () => _openRoutineDetail(backStretchRoutine),
              child: const Row(
                children: [
                  Text(
                    'More',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: KinektTheme.leapBlue,
                    ),
                  ),
                  SizedBox(width: 2),
                  Icon(Icons.chevron_right_rounded,
                      color: KinektTheme.leapBlue, size: 20),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _buildStretchCard(
                routine: backStretchRoutine,
                title: 'Back Stretching',
                svg: LeapSvgVectors.childPoseSvg,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStretchCard(
                routine: fullStretchRoutine,
                title: 'Full Body Stretching',
                svg: LeapSvgVectors.runnerLungeStretchSvg,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStretchCard({
    required WorkoutRoutine routine,
    required String title,
    required String svg,
  }) {
    return InkWell(
      onTap: () => _openRoutineDetail(routine),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: const Color(0xFFF1F5F9),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Stack(
          children: [
            Center(
              child: LeapSvgVectors.getSvg(svg, width: 110, height: 75),
            ),
            Positioned(
              left: 12,
              bottom: 10,
              right: 12,
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  color: KinektTheme.textBlack,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 10. POPULAR GOALS SECTION
  // ---------------------------------------------------------------------------
  Widget _buildPopularGoalsSection() {
    final goalRoutines = _getGoalRoutines();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Popular Goals',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
          ),
        ),
        const SizedBox(height: 12),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _goalTabs.map((tab) {
              final isSelected = tab == _selectedGoal;
              return Padding(
                padding: const EdgeInsets.only(right: 10),
                child: InkWell(
                  onTap: () => setState(() => _selectedGoal = tab),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.white : const Color(0xFFF1F3F6),
                      borderRadius: BorderRadius.circular(20),
                      border: isSelected
                          ? Border.all(color: KinektTheme.leapBlue, width: 1.8)
                          : null,
                    ),
                    child: Text(
                      tab,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: isSelected
                            ? KinektTheme.leapBlue
                            : const Color(0xFF6B7280),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 16),

        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: goalRoutines.length,
          separatorBuilder: (c, idx) => const SizedBox(height: 12),
          itemBuilder: (ctx, i) {
            final r = goalRoutines[i];
            return InkWell(
              onTap: () => _openRoutineDetail(r),
              borderRadius: BorderRadius.circular(16),
              child: Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: LeapSvgVectors.getSvg(
                        _getRoutineVector(r),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r.title,
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.textBlack,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${r.durationMinutes} min • ${r.difficulty.label}',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => _startRoutineDirect(r),
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: const BoxDecoration(
                        color: Color(0xFF1E293B),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_forward_rounded,
                          size: 18, color: Colors.white),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 11. FULL EXERCISE LIBRARY (CLEAN PRODUCT ARCHITECTURE)
  // ---------------------------------------------------------------------------
  Widget _buildExploreMoreBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: KinektTheme.leapBlueLight.withValues(alpha: 0.25),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.fitness_center_rounded,
                color: KinektTheme.leapBlue, size: 24),
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Full Exercise Library',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: KinektTheme.textBlack,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Browse all 50 AI-calibrated exercises',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const AddExercisesScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: KinektTheme.leapBlue,
              foregroundColor: Colors.white,
              elevation: 0,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            child: const Text(
              'Explore',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 12. FEEDBACK PROMPT
  // ---------------------------------------------------------------------------
  Widget _buildFeedbackPrompt() {
    return Column(
      children: [
        const Text(
          "Can't find what you want?",
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFF9CA3AF),
          ),
        ),
        const SizedBox(height: 10),
        InkWell(
          onTap: _openCustomWorkout,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F3F6),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.edit_note_rounded,
                    color: KinektTheme.leapBlue, size: 20),
                SizedBox(width: 8),
                Text(
                  'Tell us what you need',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: KinektTheme.leapBlue,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
