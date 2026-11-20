import 'package:flutter/material.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import 'custom_workout_screen.dart';
import 'exercise_detail_screen.dart';
import 'history_screen.dart';
import 'workout_detail_screen.dart';

/// Product-Engineered Discover & Exercise Library Tab (UI/UX Specification Match)
/// - Discover header with instant search & history shortcuts
/// - Category main tabs: All (50), Aerobics (25), Yoga & Zen (25)
/// - Dual-axis interactive filters: Level (All, Beginner, Intermediate, Pro) & Focus Area
/// - Featured Hero Banner: "Only 4 Moves for Abs" (14 min collection)
/// - "Picks for you" horizontal swipe cards (HIIT, Low Impact, Morning Zen)
/// - Primary 50-exercise library catalog with live filtering, BlazePose badges, and detail inspection
/// - Custom Workout Creation CTA card leading to CustomWorkoutScreen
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
  // Category tab: 'all', 'aerobics', 'yoga'
  String _selectedCategory = 'all';

  // Dual-axis filters
  String _selectedLevel = 'all'; // 'all', 'beginner', 'intermediate', 'pro'
  String _selectedFocus = 'all'; // 'all', 'glutes', 'core', 'upper', 'cardio'

  // Search query
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _selectedCategory = 'all';
      _selectedLevel = 'all';
      _selectedFocus = 'all';
      _searchController.clear();
      _searchQuery = '';
    });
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

  void _openExerciseDetail(ExerciseItem ex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(
          exercise: ex,
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const HistoryScreen(),
      ),
    );
  }

  List<ExerciseItem> _getFilteredExercises() {
    return ExerciseCatalog.allExercises.where((ex) {
      // 1. Category Filter
      if (_selectedCategory == 'aerobics' && ex.isYoga) return false;
      if (_selectedCategory == 'yoga' && !ex.isYoga) return false;

      // 2. Level Filter
      if (_selectedLevel != 'all') {
        if (_selectedLevel == 'beginner' && ex.difficulty != ExerciseDifficulty.beginner) return false;
        if (_selectedLevel == 'intermediate' && ex.difficulty != ExerciseDifficulty.intermediate) return false;
        if (_selectedLevel == 'pro' && ex.difficulty != ExerciseDifficulty.advanced) return false;
      }

      // 3. Focus Area Filter
      if (_selectedFocus != 'all') {
        if (_selectedFocus == 'glutes' && ex.bodyFocus != BodyFocusCategory.glutesAndLegs) {
          return false;
        }
        if (_selectedFocus == 'core' && ex.bodyFocus != BodyFocusCategory.absAndCore) return false;
        if (_selectedFocus == 'upper' && ex.bodyFocus != BodyFocusCategory.upperBody) {
          return false;
        }
        if (_selectedFocus == 'cardio' &&
            ex.bodyFocus != BodyFocusCategory.fullBodyCardio &&
            ex.bodyFocus != BodyFocusCategory.yogaMobility) {
          return false;
        }
      }

      // 4. Search Query Filter
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesName = ex.name.toLowerCase().contains(q);
        final matchesSanskrit = ex.sanskritName?.toLowerCase().contains(q) ?? false;
        final matchesTarget = ex.targetMuscles.any((m) => m.toLowerCase().contains(q));
        final matchesId = ex.id.toLowerCase().contains(q);
        if (!matchesName && !matchesSanskrit && !matchesTarget && !matchesId) return false;
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredExercises = _getFilteredExercises();

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FE),
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Discover Header & Quick Tools
              _buildHeader(),
              const SizedBox(height: 14),

              // 2. Search Input Container
              _buildSearchInput(),
              const SizedBox(height: 14),

              // 3. Category Main Tabs (All 50, Aerobics 25, Yoga 25)
              _buildCategoryTabs(),
              const SizedBox(height: 14),

              // 4. Dual-Axis Interactive Filters (Level & Focus)
              _buildDualAxisFilters(filteredExercises.length),
              const SizedBox(height: 18),

              // 5. Featured Hero Banner ("Only 4 Moves for Abs")
              _buildFeaturedHeroBanner(),
              const SizedBox(height: 24),

              // 6. Picks For You Horizontal Section
              _buildPicksForYouSection(),
              const SizedBox(height: 24),

              // 7. Primary Exercise Library Catalog (Filtered 50 moves)
              _buildExerciseLibraryCatalog(filteredExercises),
              const SizedBox(height: 24),

              // 8. Custom Workout Creation Card
              _buildCustomWorkoutCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. DISCOVER HEADER & TOOLS
  // ---------------------------------------------------------------------------
  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'DISCOVER',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF1A1C20),
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Explore 50 vetted workouts & AI-tracked poses',
                style: TextStyle(fontSize: 12, color: Color(0xFF434656), fontWeight: FontWeight.w500),
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            InkWell(
              onTap: () {
                _searchController.clear();
                setState(() => _searchQuery = '');
              },
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F3F9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.refresh_rounded, size: 20, color: Color(0xFF1A1C20)),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: _openHistory,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: Color(0xFFF3F3F9),
                  shape: BoxShape.circle,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(Icons.history_rounded, size: 20, color: Color(0xFF1A1C20)),
                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        width: 7,
                        height: 7,
                        decoration: const BoxDecoration(
                          color: Color(0xFF0056F6),
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 2. SEARCH INPUT CONTAINER
  // ---------------------------------------------------------------------------
  Widget _buildSearchInput() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 16, offset: Offset(0, 4)),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (val) => setState(() => _searchQuery = val),
        style: const TextStyle(fontSize: 14, color: Color(0xFF1A1C20)),
        decoration: InputDecoration(
          hintText: 'Search 50 exercises or Sanskrit poses...',
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF737687)),
          prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF0056F6), size: 22),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCE1FF),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  '50 Moves',
                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF003BAF)),
                ),
              ),
              if (_searchQuery.isNotEmpty)
                IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18, color: Color(0xFF737687)),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              else
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 10),
                  child: Icon(Icons.mic_none_rounded, size: 20, color: Color(0xFF737687)),
                ),
            ],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. CATEGORY MAIN TABS
  // ---------------------------------------------------------------------------
  Widget _buildCategoryTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEDF3),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          _buildCategoryTabButton('all', 'All (50)'),
          _buildCategoryTabButton('aerobics', 'Aerobics (25)'),
          _buildCategoryTabButton('yoga', 'Yoga & Zen (25)'),
        ],
      ),
    );
  }

  Widget _buildCategoryTabButton(String categoryKey, String label) {
    final isSelected = _selectedCategory == categoryKey;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedCategory = categoryKey),
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0056F6) : Colors.transparent,
            borderRadius: BorderRadius.circular(20),
            boxShadow: isSelected
                ? const [BoxShadow(color: Color(0x220056F6), blurRadius: 8, offset: Offset(0, 2))]
                : null,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF434656),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. DUAL-AXIS INTERACTIVE FILTERS
  // ---------------------------------------------------------------------------
  Widget _buildDualAxisFilters(int resultCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Row A: Level
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              const Text('Level:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF737687))),
              const SizedBox(width: 8),
              _buildFilterPill(
                label: 'All Levels',
                isSelected: _selectedLevel == 'all',
                onTap: () => setState(() => _selectedLevel = 'all'),
              ),
              const SizedBox(width: 6),
              _buildFilterPill(
                label: 'Beginner (24)',
                icon: Icons.bolt_rounded,
                isSelected: _selectedLevel == 'beginner',
                onTap: () => setState(() => _selectedLevel = 'beginner'),
              ),
              const SizedBox(width: 6),
              _buildFilterPill(
                label: 'Intermediate (16)',
                icon: Icons.bolt_rounded,
                isSelected: _selectedLevel == 'intermediate',
                onTap: () => setState(() => _selectedLevel = 'intermediate'),
              ),
              const SizedBox(width: 6),
              _buildFilterPill(
                label: 'Pro (10)',
                icon: Icons.bolt_rounded,
                isSelected: _selectedLevel == 'pro',
                onTap: () => setState(() => _selectedLevel = 'pro'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Row B: Focus Area
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              const Text('Focus:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF737687))),
              const SizedBox(width: 8),
              _buildFilterPill(
                label: 'All Areas',
                isSelected: _selectedFocus == 'all',
                onTap: () => setState(() => _selectedFocus = 'all'),
              ),
              const SizedBox(width: 6),
              _buildFilterPill(
                label: 'Glutes & Legs (16)',
                isSelected: _selectedFocus == 'glutes',
                onTap: () => setState(() => _selectedFocus = 'glutes'),
              ),
              const SizedBox(width: 6),
              _buildFilterPill(
                label: 'Abs & Core (7)',
                isSelected: _selectedFocus == 'core',
                onTap: () => setState(() => _selectedFocus = 'core'),
              ),
              const SizedBox(width: 6),
              _buildFilterPill(
                label: 'Upper Body (7)',
                isSelected: _selectedFocus == 'upper',
                onTap: () => setState(() => _selectedFocus = 'upper'),
              ),
              const SizedBox(width: 6),
              _buildFilterPill(
                label: 'Full Body & Cardio (20)',
                isSelected: _selectedFocus == 'cardio',
                onTap: () => setState(() => _selectedFocus = 'cardio'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),

        // Filter Meta Count & Reset
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0056F6),
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'Showing $resultCount exercises',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF434656)),
                ),
              ],
            ),
            InkWell(
              onTap: _resetFilters,
              child: const Text(
                'Reset Filters',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0056F6)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterPill({
    required String label,
    IconData? icon,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF0056F6) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? const Color(0xFF0056F6) : const Color(0xFFE2E2E7),
          ),
          boxShadow: isSelected
              ? const [BoxShadow(color: Color(0x180056F6), blurRadius: 6, offset: Offset(0, 2))]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: isSelected ? Colors.white : const Color(0xFF0056F6)),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                color: isSelected ? Colors.white : const Color(0xFF434656),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. FEATURED HERO BANNER
  // ---------------------------------------------------------------------------
  Widget _buildFeaturedHeroBanner() {
    return InkWell(
      onTap: () => _openRoutine('moves_4_abs'),
      borderRadius: BorderRadius.circular(22),
      child: Container(
        height: 195,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(color: Color(0x1F0056F6), blurRadius: 24, offset: Offset(0, 8)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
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
                      const Color(0xFF1A1C20).withValues(alpha: 0.92),
                      const Color(0xFF1A1C20).withValues(alpha: 0.50),
                      Colors.transparent,
                    ],
                    begin: Alignment.bottomLeft,
                    end: Alignment.topRight,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0056F6),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Text('COLLECTION', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.schedule_rounded, size: 12, color: Colors.white),
                              SizedBox(width: 4),
                              Text('14 mins', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Only 4 Moves for Abs',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    const SizedBox(
                      width: 250,
                      child: Text(
                        '4 simple exercises only! Burn belly fat, activate stabilizers, and firm your core.',
                        style: TextStyle(fontSize: 12, color: Colors.white70, height: 1.3),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('4 curated moves', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white70)),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0056F6),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Start', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Colors.white)),
                              SizedBox(width: 4),
                              Icon(Icons.play_arrow_rounded, size: 16, color: Colors.white),
                            ],
                          ),
                        ),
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
  }

  // ---------------------------------------------------------------------------
  // 6. PICKS FOR YOU SECTION
  // ---------------------------------------------------------------------------
  Widget _buildPicksForYouSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Row(
              children: [
                Icon(Icons.recommend_rounded, size: 20, color: Color(0xFFB9082C)),
                SizedBox(width: 6),
                Text(
                  'Picks for you',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
                ),
              ],
            ),
            Text('See All', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF0056F6))),
          ],
        ),
        const SizedBox(height: 12),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: Row(
            children: [
              _buildPickCard(
                title: 'Belly Fat Burner',
                tag: 'HIIT',
                duration: '20 min • Beginner',
                bolts: 1,
                svg: LeapSvgVectors.abdominalCrunchesSvg,
                onTap: () => _openRoutine('belly_fat_burner_hiit_beginner'),
              ),
              const SizedBox(width: 12),
              _buildPickCard(
                title: 'Lose Fat (Quiet)',
                tag: 'No Jumping',
                duration: '20 min • Intermediate',
                bolts: 2,
                svg: LeapSvgVectors.runnerLungeStretchSvg,
                onTap: () => _openRoutine('lose_fat_no_jumping_curation'),
              ),
              const SizedBox(width: 12),
              _buildPickCard(
                title: 'Morning Zen',
                tag: 'Yoga Flow',
                duration: '15 min • All Levels',
                bolts: 1,
                svg: LeapSvgVectors.childPoseSvg,
                onTap: () => _openRoutine('sunrise_flow_yoga'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPickCard({
    required String title,
    required String tag,
    required String duration,
    required int bolts,
    required String svg,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        width: 240,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(color: Color(0x0A182646), blurRadius: 16, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 58,
                    height: 58,
                    color: const Color(0xFFF3F3F9),
                    child: Center(
                      child: LeapSvgVectors.getSvg(svg, width: 50, height: 50),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F3F9),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(tag, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF0056F6))),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        title,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(duration, style: const TextStyle(fontSize: 11, color: Color(0xFF737687))),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(
                    bolts,
                    (i) => const Icon(Icons.bolt_rounded, size: 15, color: Color(0xFF0056F6)),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDEDF3),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.videocam_rounded, size: 12, color: Color(0xFF0056F6)),
                      SizedBox(width: 3),
                      Text('AI Track', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: Color(0xFF434656))),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. PRIMARY EXERCISE LIBRARY CATALOG (50 MOVES)
  // ---------------------------------------------------------------------------
  Widget _buildExerciseLibraryCatalog(List<ExerciseItem> exercises) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Exercise Library',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
                ),
                Text(
                  '${exercises.length} Curated Aerobics & Yoga Poses',
                  style: const TextStyle(fontSize: 11, color: Color(0xFF737687)),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: const Color(0xFFF3F3F9),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.tune_rounded, size: 14, color: Color(0xFF434656)),
                  SizedBox(width: 4),
                  Text('A - Z', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFF434656))),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),

        if (exercises.isEmpty)
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(
              child: Column(
                children: [
                  const Icon(Icons.search_off_rounded, size: 40, color: Color(0xFF737687)),
                  const SizedBox(height: 8),
                  const Text('No exercises match your filter criteria', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: _resetFilters,
                    child: const Text('Reset All Filters'),
                  ),
                ],
              ),
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: exercises.length,
            separatorBuilder: (c, idx) => const SizedBox(height: 10),
            itemBuilder: (ctx, i) {
              final ex = exercises[i];
              return InkWell(
                onTap: () => _openExerciseDetail(ex),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [
                      BoxShadow(color: Color(0x06182646), blurRadius: 10, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Vector Icon Thumbnail + ID Badge
                      Stack(
                        children: [
                          Container(
                            width: 58,
                            height: 58,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF3F3F9),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Center(
                              child: LeapSvgVectors.getSvg(_getExerciseVector(ex), width: 44, height: 44),
                            ),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                              decoration: BoxDecoration(
                                color: const Color(0xFF1A1C20).withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                ex.id,
                                style: const TextStyle(fontSize: 8, fontFamily: 'monospace', fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 12),

                      // Exercise Details
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    ex.name,
                                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF1A1C20)),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: ex.isYoga ? const Color(0xFFFFDDB7) : const Color(0xFFDCE1FF),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    ex.isYoga ? 'Yoga' : 'Aerobics',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: ex.isYoga ? const Color(0xFF6F4500) : const Color(0xFF003BAF),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (ex.sanskritName != null && ex.sanskritName!.isNotEmpty)
                              Text(
                                ex.sanskritName!,
                                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF0056F6)),
                              ),
                            const SizedBox(height: 2),
                            Text(
                              '${ex.defaultTarget} • ${ex.bodyFocus.name}',
                              style: const TextStyle(fontSize: 11.5, color: Color(0xFF737687)),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Row(
                                  children: List.generate(
                                    ex.difficulty == ExerciseDifficulty.beginner ? 1 : (ex.difficulty == ExerciseDifficulty.intermediate ? 2 : 3),
                                    (i) => const Icon(Icons.bolt_rounded, size: 13, color: Color(0xFF0056F6)),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF3F3F9),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.graphic_eq_rounded, size: 10, color: Color(0xFF0056F6)),
                                      const SizedBox(width: 3),
                                      Text(
                                        'BlazePose ${ex.maxTriggerAngle.toInt()}°',
                                        style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w700, color: Color(0xFF0056F6)),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      // Chevron to open ExerciseDetailScreen
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3F3F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.chevron_right_rounded, size: 20, color: Color(0xFF434656)),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 8. CUSTOM WORKOUT CREATION CARD
  // ---------------------------------------------------------------------------
  Widget _buildCustomWorkoutCard() {
    return InkWell(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const CustomWorkoutScreen()),
        );
      },
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFDCE1FF), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Color(0x0C0056F6), blurRadius: 16, offset: Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: const BoxDecoration(
                color: Color(0xFFDCE1FF),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.fitness_center_rounded, color: Color(0xFF0056F6), size: 26),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'Customize your routine',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
                  ),
                  SizedBox(height: 3),
                  Text(
                    'Choose from 50 exercises to create your personalized training flow.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF434656)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFF0056F6),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text('Build Plan', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.white)),
            ),
          ],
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
    if (lower.contains('child')) return LeapSvgVectors.childPoseSvg;
    if (lower.contains('lunge')) return LeapSvgVectors.runnerLungeStretchSvg;
    return LeapSvgVectors.jumpingJacksStandingSvg;
  }
}
