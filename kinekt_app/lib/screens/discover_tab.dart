import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../widgets/kinetic_ui.dart';
import 'custom_workout_screen.dart';
import 'exercise_detail_screen.dart';
import 'workout_detail_screen.dart';

/// Kinetic Pulse — Explore & Exercise Library.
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
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  int _category = 0; // 0 All, 1 Aerobics, 2 Yoga
  String _level = 'All Levels';
  String _focus = 'All Areas';
  bool _sortAZ = true;

  static const List<String> _levels = [
    'All Levels',
    'Beginner',
    'Intermediate',
    'Pro',
  ];
  static const List<String> _focusAreas = [
    'All Areas',
    'Glutes & Legs',
    'Abs & Core',
    'Upper Body',
    'Full Body & Cardio',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ExerciseItem> get _filtered {
    Iterable<ExerciseItem> list = ExerciseCatalog.allExercises;

    if (_category == 1) {
      list = list.where((e) => !e.isYoga);
    } else if (_category == 2) {
      list = list.where((e) => e.isYoga);
    }

    if (_level == 'Beginner') {
      list = list.where((e) => e.difficulty == ExerciseDifficulty.beginner);
    } else if (_level == 'Intermediate') {
      list = list.where((e) => e.difficulty == ExerciseDifficulty.intermediate);
    } else if (_level == 'Pro') {
      list = list.where((e) => e.difficulty == ExerciseDifficulty.advanced);
    }

    if (_focus == 'Glutes & Legs') {
      list = list.where((e) => e.bodyFocus == BodyFocusCategory.glutesAndLegs);
    } else if (_focus == 'Abs & Core') {
      list = list.where((e) => e.bodyFocus == BodyFocusCategory.absAndCore);
    } else if (_focus == 'Upper Body') {
      list = list.where((e) => e.bodyFocus == BodyFocusCategory.upperBody);
    } else if (_focus == 'Full Body & Cardio') {
      list = list.where((e) => e.bodyFocus == BodyFocusCategory.fullBodyCardio);
    }

    if (_query.trim().isNotEmpty) {
      final q = _query.toLowerCase();
      list = list.where((e) {
        return e.name.toLowerCase().contains(q) ||
            (e.sanskritName?.toLowerCase().contains(q) ?? false) ||
            e.targetMuscles.any((m) => m.toLowerCase().contains(q)) ||
            e.bodyFocus.title.toLowerCase().contains(q);
      });
    }

    final result = list.toList();
    result.sort((a, b) => _sortAZ
        ? a.name.compareTo(b.name)
        : b.name.compareTo(a.name));
    return result;
  }

  int _countForCategory(int category) {
    if (category == 0) return ExerciseCatalog.allExercises.length;
    if (category == 1) {
      return ExerciseCatalog.allExercises.where((e) => !e.isYoga).length;
    }
    return ExerciseCatalog.allExercises.where((e) => e.isYoga).length;
  }

  int _countForLevel(String level) {
    if (level == 'All Levels') return ExerciseCatalog.allExercises.length;
    final diff = level == 'Pro'
        ? ExerciseDifficulty.advanced
        : (level == 'Beginner'
            ? ExerciseDifficulty.beginner
            : ExerciseDifficulty.intermediate);
    return ExerciseCatalog.allExercises
        .where((e) => e.difficulty == diff)
        .length;
  }

  int _countForFocus(String focus) {
    if (focus == 'All Areas') return ExerciseCatalog.allExercises.length;
    final category = switch (focus) {
      'Glutes & Legs' => BodyFocusCategory.glutesAndLegs,
      'Abs & Core' => BodyFocusCategory.absAndCore,
      'Upper Body' => BodyFocusCategory.upperBody,
      _ => BodyFocusCategory.fullBodyCardio,
    };
    return ExerciseCatalog.allExercises
        .where((e) => e.bodyFocus == category)
        .length;
  }

  int _minutesFor(ExerciseItem e) {
    const known = {
      'A01': 15,
      'A04': 12,
      'A12': 12,
      'A19': 8,
      'A22': 14,
      'A23': 10,
      'Y01': 10,
      'Y04': 15,
      'Y06': 12,
      'Y08': 10,
      'Y18': 12,
      'Y25': 8,
    };
    return known[e.id] ?? (8 + e.difficulty.level * 4);
  }

  String _tagFor(ExerciseItem e) {
    if (e.id == 'A22') return 'HIIT Pro';
    if (e.id == 'Y25') return 'Restorative';
    if (e.id == 'A14') return 'Pro';
    return e.isYoga ? 'Yoga' : 'Aerobics';
  }

  (Color, Color) _tagColors(ExerciseItem e) {
    if (e.id == 'A22') {
      return (KinektTheme.secondaryFixed, KinektTheme.secondary);
    }
    if (e.id == 'Y25') {
      return (KinektTheme.tertiaryFixed, KinektTheme.tertiary);
    }
    if (e.isYoga) {
      return (const Color(0xFFE9E6FF), const Color(0xFF5B4BC4));
    }
    return (KinektTheme.primaryFixed, KinektTheme.onPrimaryFixedVariant);
  }

  void _openExercise(ExerciseItem exercise) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ExerciseDetailScreen(
          exercise: exercise,
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    );
  }

  void _openRoutine(WorkoutRoutine routine) {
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

  void _openCustomWorkout() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CustomWorkoutScreen(
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _category = 0;
      _level = 'All Levels';
      _focus = 'All Areas';
      _query = '';
      _searchController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _filtered;
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(streak: 5, subtitle: 'Training'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 28),
        children: [
          _buildDiscoverHeader(),
          const SizedBox(height: 12),
          _buildSearchBar(),
          const SizedBox(height: 12),
          _buildCategoryTabs(),
          const SizedBox(height: 12),
          _buildLevelRow(),
          const SizedBox(height: 8),
          _buildFocusRow(),
          const SizedBox(height: 10),
          _buildFilterMeta(exercises.length),
          const SizedBox(height: 12),
          _buildFeaturedHero(),
          const SizedBox(height: 18),
          const KineticSectionHeader(title: 'Picks for you'),
          const SizedBox(height: 10),
          _buildPicks(),
          const SizedBox(height: 20),
          _buildLibraryHeader(),
          const SizedBox(height: 10),
          if (exercises.isEmpty)
            _buildEmptyState()
          else
            ...List.generate(
              exercises.length,
              (i) => Padding(
                padding: EdgeInsets.only(bottom: i == exercises.length - 1 ? 0 : 9),
                child: _buildExerciseRow(exercises[i]),
              ),
            ),
          const SizedBox(height: 18),
          _buildCustomWorkoutBanner(),
        ],
      ),
    );
  }

  Widget _buildDiscoverHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'DISCOVER',
                style: KinektTheme.headlineLg.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                'Explore 50 vetted workouts & AI-tracked poses',
                style: KinektTheme.bodySm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        KineticActionButton(
          icon: Icons.search_rounded,
          onTap: () => FocusScope.of(context).requestFocus(FocusNode()),
        ),
        const SizedBox(width: 8),
        KineticActionButton(
          icon: Icons.tune_rounded,
          onTap: _resetFilters,
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          const SizedBox(width: 14),
          const Icon(Icons.search_rounded,
              size: 20, color: KinektTheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              style: KinektTheme.bodyMd,
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                hintText: 'Search 50 exercises or Sanskrit poses...',
                hintStyle: KinektTheme.bodyMd.copyWith(
                  color: KinektTheme.onSurfaceVariant.withValues(alpha: 0.72),
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(vertical: 13),
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              '${ExerciseCatalog.allExercises.length} Moves',
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.primaryContainer,
                fontWeight: FontWeight.w700,
                fontSize: 9.5,
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.mic_none_rounded,
              size: 20, color: KinektTheme.onSurfaceVariant),
          const SizedBox(width: 14),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: List.generate(3, (i) {
          final selected = _category == i;
          final label = i == 0
              ? 'All (${_countForCategory(0)})'
              : i == 1
                  ? 'Aerobics (${_countForCategory(1)})'
                  : 'Yoga & Zen (${_countForCategory(2)})';
          return Expanded(
            child: GestureDetector(
              onTap: () => setState(() => _category = i),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(vertical: 9),
                decoration: BoxDecoration(
                  color: selected
                      ? KinektTheme.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(999),
                ),
                alignment: Alignment.center,
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.labelSm.copyWith(
                    fontSize: 11,
                    color: selected ? Colors.white : KinektTheme.onSurfaceVariant,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildLevelRow() {
    return _filterRow(
      prefix: 'LEVEL:',
      values: _levels,
      selected: _level,
      countFor: _countForLevel,
      onSelected: (value) => setState(() => _level = value),
      showLightning: true,
    );
  }

  Widget _buildFocusRow() {
    return _filterRow(
      prefix: 'FOCUS:',
      values: _focusAreas,
      selected: _focus,
      countFor: _countForFocus,
      onSelected: (value) => setState(() => _focus = value),
      showLightning: false,
    );
  }

  Widget _filterRow({
    required String prefix,
    required List<String> values,
    required String selected,
    required int Function(String) countFor,
    required ValueChanged<String> onSelected,
    required bool showLightning,
  }) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Text(
            prefix,
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.onSurfaceVariant,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 6),
          ...values.map((value) {
            final isSelected = selected == value;
            final label = value == 'All Levels' || value == 'All Areas'
                ? value
                : '$value (${countFor(value)})';
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: GestureDetector(
                onTap: () => onSelected(value),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? KinektTheme.primaryContainer
                        : KinektTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (showLightning && value != 'All Levels') ...[
                        Icon(
                          Icons.bolt_rounded,
                          size: 12,
                          color: isSelected
                              ? Colors.white
                              : (value == 'Pro'
                                  ? KinektTheme.secondary
                                  : KinektTheme.primaryContainer),
                        ),
                        const SizedBox(width: 2),
                      ],
                      Text(
                        label,
                        style: KinektTheme.labelSm.copyWith(
                          fontSize: 9.5,
                          color: isSelected
                              ? Colors.white
                              : KinektTheme.onSurfaceVariant,
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildFilterMeta(int count) {
    return Row(
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: const BoxDecoration(
            color: KinektTheme.primaryContainer,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          'Showing $count exercises',
          style: KinektTheme.labelSm.copyWith(
            color: KinektTheme.onSurfaceVariant,
            fontSize: 10,
          ),
        ),
        const Spacer(),
        GestureDetector(
          onTap: _resetFilters,
          child: Text(
            'Reset Filters',
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.primaryContainer,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedHero() {
    final absRoutine = ExerciseCatalog.getRoutinesForFocus('Abs').first;
    return GestureDetector(
      onTap: () => _openRoutine(absRoutine),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: SizedBox(
          height: 150,
          child: Stack(
            fit: StackFit.expand,
            children: [
              KineticNetworkImage(
                url: KineticImages.discoverHero,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.zero,
              ),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xE6000000), Color(0x66000000), Colors.transparent],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: KinektTheme.primaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            'COLLECTION',
                            style: KinektTheme.labelSm.copyWith(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        const SizedBox(width: 7),
                        const Icon(Icons.schedule_rounded,
                            size: 12, color: Colors.white70),
                        const SizedBox(width: 3),
                        Text(
                          '14 mins',
                          style: KinektTheme.labelSm.copyWith(
                            color: Colors.white70,
                            fontSize: 9.5,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Text(
                      'Only 4 Moves for Abs',
                      style: KinektTheme.headlineMd.copyWith(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '4 simple exercises only! Burn belly fat, activate stabilizers, and firm your core.',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KinektTheme.bodySm.copyWith(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _levelCircle('A'),
                        _levelCircle('B'),
                        _levelCircle('C'),
                        const SizedBox(width: 5),
                        Text(
                          '4 curated moves',
                          style: KinektTheme.labelSm.copyWith(
                            color: Colors.white70,
                            fontSize: 9.5,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 13, vertical: 6),
                          decoration: BoxDecoration(
                            color: KinektTheme.primaryContainer,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Start',
                                style: KinektTheme.labelSm.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 10,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.play_arrow_rounded,
                                  size: 14, color: Colors.white),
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

  Widget _levelCircle(String label) {
    return Container(
      width: 18,
      height: 18,
      margin: const EdgeInsets.only(right: 2),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        label,
        style: KinektTheme.labelSm.copyWith(
          color: KinektTheme.onSurface,
          fontSize: 8,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildPicks() {
    final routines = ExerciseCatalog.getRoutinesForGoal('Burn Fat');
    final picks = routines.take(3).toList();
    final images = [
      KineticImages.bellyFat,
      KineticImages.forearmPlank,
      KineticImages.morningZen,
    ];
    return SizedBox(
      height: 136,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: picks.length,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, i) {
          final routine = picks[i];
          return GestureDetector(
            onTap: () => _openRoutine(routine),
            child: Container(
              width: 154,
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
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  KineticNetworkImage(
                    url: images[i],
                    width: 154,
                    height: 62,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(18),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(9, 7, 9, 6),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          routine.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KinektTheme.labelMd.copyWith(
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '${routine.durationMinutes} min • ${routine.difficulty.label}',
                          style: KinektTheme.labelSm.copyWith(
                            color: KinektTheme.onSurfaceVariant,
                            fontSize: 9,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(Icons.bolt_rounded,
                                size: 11, color: KinektTheme.primaryContainer),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 2),
                              decoration: BoxDecoration(
                                color: KinektTheme.primaryFixed,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.center_focus_strong_rounded,
                                      size: 9,
                                      color: KinektTheme.onPrimaryFixedVariant),
                                  const SizedBox(width: 2),
                                  Text(
                                    'AI Track',
                                    style: KinektTheme.labelSm.copyWith(
                                      fontSize: 8,
                                      color: KinektTheme.onPrimaryFixedVariant,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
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
          );
        },
      ),
    );
  }

  Widget _buildLibraryHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Exercise Library',
                style: KinektTheme.headlineSm.copyWith(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                '50 Curated Aerobics & Yoga Poses',
                style: KinektTheme.bodySm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 10.5,
                ),
              ),
            ],
          ),
        ),
        GestureDetector(
          onTap: () => setState(() => _sortAZ = !_sortAZ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                const Icon(Icons.sort_rounded,
                    size: 14, color: KinektTheme.onSurfaceVariant),
                const SizedBox(width: 4),
                Text(
                  _sortAZ ? 'A - Z' : 'Z - A',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseRow(ExerciseItem exercise) {
    final tag = _tagFor(exercise);
    final colors = _tagColors(exercise);
    final minutes = _minutesFor(exercise);
    return KineticSurfaceCard(
      onTap: () => _openExercise(exercise),
      padding: const EdgeInsets.all(9),
      radius: 20,
      child: Row(
        children: [
          KineticNetworkImage(
            url: KineticImages.forExercise(exercise),
            width: 58,
            height: 58,
            borderRadius: BorderRadius.circular(16),
            fallbackIcon: exercise.isYoga
                ? Icons.self_improvement_rounded
                : Icons.fitness_center_rounded,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        exercise.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KinektTheme.labelLg.copyWith(
                          fontWeight: FontWeight.w700,
                          fontSize: 13.5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: colors.$1,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        tag,
                        style: KinektTheme.labelSm.copyWith(
                          color: colors.$2,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  exercise.sanskritName != null
                      ? '${kineticClean(exercise.sanskritName!)} • $minutes mins • ${exercise.defaultTarget}'
                      : '$minutes mins • ${exercise.bodyFocus.title} • ${exercise.defaultTarget}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    ...List.generate(
                      exercise.difficulty.level,
                      (_) => const Padding(
                        padding: EdgeInsets.only(right: 1),
                        child: Icon(Icons.bolt_rounded,
                            size: 12, color: KinektTheme.primaryContainer),
                      ),
                    ),
                    const SizedBox(width: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1.5),
                      decoration: BoxDecoration(
                        color: KinektTheme.primaryFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.center_focus_strong_rounded,
                              size: 9, color: KinektTheme.onPrimaryFixedVariant),
                          const SizedBox(width: 2),
                          Text(
                            'BlazePose',
                            style: KinektTheme.labelSm.copyWith(
                              color: KinektTheme.onPrimaryFixedVariant,
                              fontSize: 8,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded,
              size: 20, color: KinektTheme.outline),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return KineticSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 30, horizontal: 20),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded,
              size: 36, color: KinektTheme.outline),
          const SizedBox(height: 8),
          Text(
            'No exercises found',
            style: KinektTheme.labelLg.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            'Adjust your filters or search for another movement.',
            textAlign: TextAlign.center,
            style: KinektTheme.bodySm.copyWith(
              color: KinektTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: _resetFilters, child: const Text('Reset filters')),
        ],
      ),
    );
  }

  Widget _buildCustomWorkoutBanner() {
    return GestureDetector(
      onTap: _openCustomWorkout,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
        decoration: BoxDecoration(
          gradient: KinektTheme.blueCardGradient,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PERSONAL ROUTINE',
                    style: KinektTheme.labelSm.copyWith(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 8.5,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Build Custom Workout',
                    style: KinektTheme.headlineSm.copyWith(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Pick any combination from the 50 library moves',
                    style: KinektTheme.bodySm.copyWith(
                      color: Colors.white.withValues(alpha: 0.82),
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 42,
              height: 42,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.add_rounded,
                  color: KinektTheme.primaryContainer, size: 24),
            ),
          ],
        ),
      ),
    );
  }
}
