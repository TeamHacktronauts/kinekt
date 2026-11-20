import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../widgets/bento_card.dart';
import '../widgets/exercise_preview_sheet.dart';
import '../widgets/leap_animated_exercise.dart';
import 'workout_detail_screen.dart';
import 'live_hud_screen.dart';
import 'history_screen.dart';
import 'onboarding_screen.dart';

/// Leap Fitness Group - Inspired Home Dashboard
/// Features the signature 7x4 Full Body 28-Day Challenge, daily streak flame counter,
/// live looping exercise mannequins, and high-energy motivational copy.
class BentoHomeScreen extends StatefulWidget {
  final ConsentService consentService;

  const BentoHomeScreen({super.key, required this.consentService});

  @override
  State<BentoHomeScreen> createState() => _BentoHomeScreenState();
}

class _BentoHomeScreenState extends State<BentoHomeScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  UserConsent _consent = const UserConsent();
  bool _isLoading = true;
  String _searchQuery = '';
  final int _currentChallengeDay = 4; // Day 4 of 28-day 7x4 challenge

  static const List<String> _motivationalQuotes = [
    'NO PAIN, NO GAIN • SWEAT TODAY, SMILE TOMORROW',
    'ZERO EQUIPMENT • 100% TRANSFORMATION',
    'THE ONLY BAD WORKOUT IS THE ONE YOU DIDN’T DO',
    'CRUSH YOUR LIMITS • EVERY SINGLE REP COUNTS',
    'FEEL THE BURN • BUILD HABITS THAT LAST',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUserConfig();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadUserConfig() async {
    final consent = await widget.consentService.loadConsent();
    if (mounted) {
      setState(() {
        _consent = consent;
        _isLoading = false;
      });
    }
  }

  void _openRoutine(WorkoutRoutine routine) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutDetailScreen(
          routine: routine,
          userConsent: _consent,
          consentService: widget.consentService,
        ),
      ),
    );
  }

  void _startRoutineDirectly(WorkoutRoutine routine) {
    if (routine.exercises.isEmpty) return;
    final first = routine.exercises.first;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LiveHudScreen(
          exercise: first.mappedExerciseType,
          exerciseItem: first,
          userConsent: _consent,
          consentService: widget.consentService,
        ),
      ),
    );
  }

  void _previewExercise(ExerciseItem exercise) {
    ExercisePreviewSheet.show(
      context,
      exercise: exercise,
      userConsent: _consent,
      consentService: widget.consentService,
    );
  }

  void _showAllExercisesModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setModalState) {
          final filtered = ExerciseCatalog.allExercises.where((e) {
            final query = _searchQuery.toLowerCase();
            return e.name.toLowerCase().contains(query) ||
                (e.sanskritName?.toLowerCase().contains(query) ?? false) ||
                e.targetMuscles.any((m) => m.toLowerCase().contains(query));
          }).toList();

          return Container(
            height: MediaQuery.of(context).size.height * 0.90,
            decoration: const BoxDecoration(
              color: KinektTheme.darkBg,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
              border: Border(top: BorderSide(color: KinektTheme.darkBorder, width: 1.5)),
            ),
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12, bottom: 8),
                  width: 44,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    children: [
                      const Icon(Icons.fitness_center, color: KinektTheme.leapFlame, size: 20),
                      const SizedBox(width: 8),
                      const Text(
                        'ALL 50 HOME EXERCISES',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.5,
                          color: Colors.white,
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: KinektTheme.leapGreen.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: KinektTheme.leapGreen.withValues(alpha: 0.4)),
                        ),
                        child: Text(
                          '${filtered.length} AVAILABLE',
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: KinektTheme.leapGreen,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: TextField(
                    onChanged: (val) {
                      setModalState(() => _searchQuery = val);
                    },
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search by exercise, Sanskrit name, muscle...',
                      hintStyle: const TextStyle(fontSize: 12, color: Colors.white38),
                      prefixIcon: const Icon(Icons.search, color: KinektTheme.leapCyan, size: 20),
                      filled: true,
                      fillColor: KinektTheme.darkSurface,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: KinektTheme.darkBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: KinektTheme.leapFlame),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    itemCount: filtered.length,
                    itemBuilder: (ctx, i) {
                      final item = filtered[i];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10.0),
                        child: BentoCard(
                          padding: const EdgeInsets.all(12),
                          onTap: () {
                            Navigator.of(ctx).pop();
                            _previewExercise(item);
                          },
                          child: Row(
                            children: [
                              // Mini animated thumbnail
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: SizedBox(
                                  width: 60,
                                  height: 60,
                                  child: LeapAnimatedExerciseView(
                                    exercise: item,
                                    height: 60,
                                    isThumbnail: true,
                                    showMuscleHighlights: false,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    if (item.sanskritName != null && item.sanskritName!.isNotEmpty)
                                      Text(
                                        item.sanskritName!,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontStyle: FontStyle.italic,
                                          color: KinektTheme.leapCyan,
                                        ),
                                      ),
                                    const SizedBox(height: 3),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                          decoration: BoxDecoration(
                                            color: item.difficulty.color.withValues(alpha: 0.2),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            '${item.difficulty.lightning} ${item.difficulty.label.toUpperCase()}',
                                            style: TextStyle(
                                              fontSize: 9,
                                              fontWeight: FontWeight.w800,
                                              color: item.difficulty.color,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          item.defaultTarget,
                                          style: const TextStyle(fontSize: 10, color: Colors.white60),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.white38),
                            ],
                          ),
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
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: KinektTheme.darkBg,
        body: Center(child: CircularProgressIndicator(color: KinektTheme.leapFlame)),
      );
    }

    final routines = ExerciseCatalog.getRoutines();
    final upperRoutines = routines.where((r) => r.category == BodyFocusCategory.upperBody).toList();
    final absRoutines = routines.where((r) => r.category == BodyFocusCategory.absAndCore).toList();
    final legsRoutines = routines.where((r) => r.category == BodyFocusCategory.glutesAndLegs).toList();
    final fullRoutines = routines.where((r) => r.category == BodyFocusCategory.fullBodyCardio).toList();
    final yogaRoutines = routines.where((r) => r.category == BodyFocusCategory.yogaMobility).toList();

    return Scaffold(
      backgroundColor: KinektTheme.darkBg,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                gradient: KinektTheme.flameGradient,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: KinektTheme.leapFlame.withValues(alpha: 0.4),
                    blurRadius: 10,
                  )
                ],
              ),
              child: const Center(
                child: Icon(Icons.flash_on, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'KINEKT FITNESS',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.8,
                    color: Colors.white,
                  ),
                ),
                Text(
                  'NO EQUIPMENT • 100% HOME RESULTS',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    color: KinektTheme.leapFlame,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white),
            tooltip: 'Browse All 50 Exercises',
            onPressed: _showAllExercisesModal,
          ),
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined, color: Colors.white),
            tooltip: 'Workout Habit Calendar',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            tooltip: 'Settings & Consent',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => OnboardingScreen(consentService: widget.consentService),
                ),
              );
            },
          ),
        ],
      ),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Column(
                  children: [
                    // --- LEAP FITNESS 7X4 CHALLENGE HERO CARD ---
                    _build7x4ChallengeHeroCard(fullRoutines.isNotEmpty ? fullRoutines.first : routines.first),
                    const SizedBox(height: 12),

                    // --- LEAP FITNESS 7-DAY STREAK & HABIT TRACKER ---
                    _buildWeeklyStreakBar(),
                    const SizedBox(height: 12),

                    // --- STATS ROW (WORKOUTS, KCAL, MINUTES) ---
                    _buildStatsRow(),
                    const SizedBox(height: 12),

                    // --- MOTIVATIONAL VISUAL COPY PILL ---
                    _buildMotivationalQuotePill(),
                    const SizedBox(height: 14),

                    // --- LEAP FITNESS TAB SWITCHER: WORKOUTS VS YOGA ---
                    Container(
                      height: 46,
                      decoration: BoxDecoration(
                        color: KinektTheme.darkSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: KinektTheme.darkBorder),
                      ),
                      child: TabBar(
                        controller: _tabController,
                        indicator: BoxDecoration(
                          gradient: KinektTheme.flameGradient,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: KinektTheme.leapFlame.withValues(alpha: 0.35),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        labelColor: Colors.white,
                        unselectedLabelColor: Colors.white70,
                        labelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, letterSpacing: 0.8),
                        unselectedLabelStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                        indicatorSize: TabBarIndicatorSize.tab,
                        tabs: const [
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.fitness_center, size: 16),
                                SizedBox(width: 8),
                                Text('BODYWEIGHT WORKOUTS'),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.self_improvement, size: 18),
                                SizedBox(width: 8),
                                Text('YOGA & MOBILITY'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ];
        },
        body: TabBarView(
          controller: _tabController,
          children: [
            // TAB 1: BODYWEIGHT WORKOUTS
            _buildWorkoutsTab(
              upperRoutines: upperRoutines,
              absRoutines: absRoutines,
              legsRoutines: legsRoutines,
              fullRoutines: fullRoutines,
            ),

            // TAB 2: YOGA & ASANAS
            _buildYogaTab(yogaRoutines: yogaRoutines),
          ],
        ),
      ),
    );
  }

  // --- LEAP FITNESS SIGNATURE 7X4 FULL BODY CHALLENGE HERO CARD ---
  Widget _build7x4ChallengeHeroCard(WorkoutRoutine routine) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF261014), Color(0xFF151924)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: KinektTheme.leapFlame.withValues(alpha: 0.4), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: KinektTheme.leapFlame.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background subtle fire glow
          Positioned(
            right: -20,
            top: -20,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: KinektTheme.leapFlame.withValues(alpha: 0.12),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Tag & Day Counter
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: KinektTheme.flameGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.whatshot, size: 13, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            '7X4 CHALLENGE',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        'DAY $_currentChallengeDay OF 28',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Text(
                      '4 WEEKS TRANSFORMATION',
                      style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: KinektTheme.leapOrange),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Main Challenge Title
                const Text(
                  'FULL BODY FAT BURNING',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.2,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 3),
                const Text(
                  'Torch maximum calories and sculpt lean muscle in 16 mins.',
                  style: TextStyle(fontSize: 12, color: Colors.white70),
                ),
                const SizedBox(height: 14),

                // 7-Day Week 1 Progress Track (Circles)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(7, (index) {
                    final dayNum = index + 1;
                    final isCompleted = dayNum < _currentChallengeDay;
                    final isCurrent = dayNum == _currentChallengeDay;

                    return Column(
                      children: [
                        Text(
                          'D$dayNum',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: isCurrent ? KinektTheme.leapFlame : Colors.white54,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isCurrent
                                ? KinektTheme.leapFlame
                                : (isCompleted
                                    ? KinektTheme.leapGreen
                                    : const Color(0xFF1E2532)),
                            border: Border.all(
                              color: isCurrent
                                  ? Colors.white
                                  : (isCompleted ? KinektTheme.leapGreen : KinektTheme.darkBorder),
                              width: isCurrent ? 2.0 : 1.0,
                            ),
                            boxShadow: isCurrent
                                ? [
                                    BoxShadow(
                                      color: KinektTheme.leapFlame.withValues(alpha: 0.6),
                                      blurRadius: 8,
                                    )
                                  ]
                                : null,
                          ),
                          child: Center(
                            child: isCompleted
                                ? const Icon(Icons.check, size: 15, color: Colors.black)
                                : (isCurrent
                                    ? const Icon(Icons.play_arrow, size: 16, color: Colors.white)
                                    : Text(
                                        '$dayNum',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white38,
                                        ),
                                      )),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
                const SizedBox(height: 16),

                // CTA Button
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _openRoutine(routine),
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
                      ),
                      child: Container(
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.play_arrow, color: Colors.white, size: 22),
                            const SizedBox(width: 6),
                            Text(
                              'CONTINUE DAY $_currentChallengeDay (16 MINS)',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.8,
                                color: Colors.white,
                              ),
                            ),
                          ],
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

  // --- LEAP FITNESS 7-DAY STREAK & HABIT BAR ---
  Widget _buildWeeklyStreakBar() {
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final todayIndex = (DateTime.now().weekday - 1) % 7;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KinektTheme.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.local_fire_department, color: KinektTheme.leapYellow, size: 20),
              const SizedBox(width: 6),
              const Text(
                '7 DAY STREAK',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: KinektTheme.leapYellow,
                ),
              ),
              const Spacer(),
              Text(
                _consent.linkedCoachCode?.isNotEmpty == true ? 'Coach: ${_consent.linkedCoachCode}' : 'Self-Paced Edge AI',
                style: const TextStyle(fontSize: 10, color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (index) {
              final isPastOrToday = index <= todayIndex;
              final isToday = index == todayIndex;

              return Column(
                children: [
                  Text(
                    days[index],
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      color: isToday ? KinektTheme.leapFlame : Colors.white54,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isToday
                          ? KinektTheme.leapFlame
                          : (isPastOrToday
                              ? KinektTheme.leapGreen.withValues(alpha: 0.2)
                              : KinektTheme.darkSurfaceElevated),
                      border: Border.all(
                        color: isToday
                            ? Colors.white
                            : (isPastOrToday ? KinektTheme.leapGreen : KinektTheme.darkBorder),
                        width: isToday ? 2.0 : 1.0,
                      ),
                    ),
                    child: Center(
                      child: isToday
                          ? const Icon(Icons.whatshot, size: 18, color: Colors.white)
                          : (isPastOrToday
                              ? const Icon(Icons.check, size: 16, color: KinektTheme.leapGreen)
                              : Text(
                                  '${index + 1}',
                                  style: const TextStyle(fontSize: 10, color: Colors.white24),
                                )),
                    ),
                  ),
                ],
              );
            }),
          ),
        ],
      ),
    );
  }

  // --- STATS ROW ---
  Widget _buildStatsRow() {
    return Row(
      children: [
        Expanded(
          child: _buildMetricTile(Icons.fitness_center_outlined, '14', 'WORKOUTS', KinektTheme.leapFlame),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(Icons.local_fire_department_outlined, '1,840', 'KCAL BURNED', KinektTheme.leapOrange),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _buildMetricTile(Icons.timer_outlined, '112', 'ACTIVE MINS', KinektTheme.leapCyan),
        ),
      ],
    );
  }

  Widget _buildMetricTile(IconData icon, String value, String label, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      decoration: BoxDecoration(
        color: KinektTheme.darkSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: KinektTheme.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: accent),
              const SizedBox(width: 5),
              Text(
                label,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.5,
                  color: Colors.white60,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }

  // --- MOTIVATIONAL VISUAL COPY PILL ---
  Widget _buildMotivationalQuotePill() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: KinektTheme.leapFlame.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: KinektTheme.leapFlame.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          const Icon(Icons.bolt, color: KinektTheme.leapYellow, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _motivationalQuotes[DateTime.now().minute % _motivationalQuotes.length],
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // --- WORKOUTS TAB ---
  Widget _buildWorkoutsTab({
    required List<WorkoutRoutine> upperRoutines,
    required List<WorkoutRoutine> absRoutines,
    required List<WorkoutRoutine> legsRoutines,
    required List<WorkoutRoutine> fullRoutines,
  }) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      children: [
        // 1. ABS & CORE (Most famous Leap Fitness category)
        _buildCategorySection(
          categoryTitle: 'ABS & CORE FOCUS',
          categorySubtitle: 'SIX PACK IN 30 DAYS • FLAT BELLY • CORE STRENGTH',
          categoryIcon: Icons.shield_outlined,
          accentColor: KinektTheme.leapFlame,
          routines: absRoutines,
        ),
        const SizedBox(height: 20),

        // 2. CHEST & ARMS CATEGORY
        _buildCategorySection(
          categoryTitle: 'CHEST & ARMS FOCUS',
          categorySubtitle: 'PUSH-UPS • BICEPS • TRICEPS • DELTOIDS',
          categoryIcon: Icons.fitness_center,
          accentColor: KinektTheme.leapBlue,
          routines: upperRoutines,
        ),
        const SizedBox(height: 20),

        // 3. GLUTES & LEGS CATEGORY
        _buildCategorySection(
          categoryTitle: 'LEGS & GLUTES FOCUS',
          categorySubtitle: 'STRONG QUADS • HAMSTRINGS • CALF TONING',
          categoryIcon: Icons.directions_run,
          accentColor: const Color(0xFFE91E63),
          routines: legsRoutines,
        ),
        const SizedBox(height: 20),

        // 4. FULL BODY & CARDIO
        _buildCategorySection(
          categoryTitle: 'FAT BURNING HIIT',
          categorySubtitle: 'METABOLIC TORCH • ENDURANCE • AGILITY',
          categoryIcon: Icons.local_fire_department,
          accentColor: KinektTheme.leapOrange,
          routines: fullRoutines,
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  // --- YOGA TAB ---
  Widget _buildYogaTab({required List<WorkoutRoutine> yogaRoutines}) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      children: [
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: KinektTheme.purpleZenGradient,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: KinektTheme.leapPurple.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.self_improvement, color: Colors.white, size: 24),
                  SizedBox(width: 8),
                  Text(
                    'YOGA ASANAS & MOBILITY',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6),
              Text(
                '25 Classical Sanskrit Asanas with MediaPipe joint ROM alignment, breath hold timers, and zero-impact posture integration.',
                style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.35),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        _buildCategorySection(
          categoryTitle: 'YOGA ASANA PROGRESSION',
          categorySubtitle: 'SURYA NAMASKAR • VINYASA FLOW • BALANCE MASTERY',
          categoryIcon: Icons.spa,
          accentColor: KinektTheme.leapPurple,
          routines: yogaRoutines,
          isYogaSection: true,
        ),
        const SizedBox(height: 32),
      ],
    );
  }

  // --- CATEGORY SECTION HEADER ---
  Widget _buildCategorySection({
    required String categoryTitle,
    required String categorySubtitle,
    required IconData categoryIcon,
    required Color accentColor,
    required List<WorkoutRoutine> routines,
    bool isYogaSection = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: KinektTheme.darkSurface,
            borderRadius: BorderRadius.circular(14),
            border: Border(left: BorderSide(color: accentColor, width: 4)),
          ),
          child: Row(
            children: [
              Icon(categoryIcon, color: accentColor, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categoryTitle,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.6,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      categorySubtitle,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        color: Colors.white54,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white12,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  '3 LEVELS',
                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white70),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...routines.map((routine) => _buildSubLevelCard(routine, isYoga: isYogaSection)),
      ],
    );
  }

  // --- LEAP FITNESS SUB-LEVEL CARD (WITH MINI ANIMATED MANNEQUIN) ---
  Widget _buildSubLevelCard(WorkoutRoutine routine, {bool isYoga = false}) {
    final firstExercise = routine.exercises.isNotEmpty ? routine.exercises.first : null;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: BentoCard(
        padding: const EdgeInsets.all(14.0),
        borderColor: routine.difficulty.color.withValues(alpha: 0.3),
        onTap: () => _openRoutine(routine),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Looping animated mannequin thumbnail (Hallmark of Leap Fitness!)
            if (firstExercise != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 76,
                  height: 80,
                  child: LeapAnimatedExerciseView(
                    exercise: firstExercise,
                    height: 80,
                    isThumbnail: true,
                    showMuscleHighlights: false,
                  ),
                ),
              ),
            const SizedBox(width: 14),

            // Workout Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Lightning Bolt Badge & Metas
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2.5),
                        decoration: BoxDecoration(
                          color: routine.difficulty.color.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(routine.difficulty.lightning, style: const TextStyle(fontSize: 10)),
                            const SizedBox(width: 3),
                            Text(
                              routine.difficulty.label.toUpperCase(),
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 0.5,
                                color: routine.difficulty.color,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${routine.durationMinutes} Mins • ${routine.estimatedCalories} Kcal',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Colors.white70),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  Text(
                    routine.title,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    routine.subtitle,
                    style: const TextStyle(fontSize: 11, color: Colors.white54),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),

                  // Exercise Chips
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: routine.exercises.take(3).map((ex) {
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: KinektTheme.darkSurfaceElevated,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          ex.name,
                          style: const TextStyle(fontSize: 9, color: Colors.white70),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Start Button
            InkWell(
              onTap: () => _startRoutineDirectly(routine),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: KinektTheme.flameGradient,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: KinektTheme.leapFlame.withValues(alpha: 0.4),
                      blurRadius: 8,
                    ),
                  ],
                ),
                child: const Icon(Icons.play_arrow, size: 20, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
