import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import '../widgets/kinetic_ui.dart';
import 'workout_player_screen.dart';

/// Kinetic Pulse — Custom Workout Builder ("Morning Core & Burn").
///
/// Plan metadata, auto-timed routine flow with per-exercise targets, rest
/// recovery, add-exercise catalog drawer, muscle-group activation and launch
/// controls. All selections persist through [FitnessDataService].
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
  static const List<String> _defaultIds = ['A01', 'A14', 'A04', 'A22', 'A18', 'Y09'];

  final List<String> _selectedIds = [];
  final Map<String, int> _targets = {};
  String _planTitle = 'Morning Core & Burn';
  int _restSeconds = 20;

  @override
  void initState() {
    super.initState();
    _resetDefaults();
  }

  void _resetDefaults() {
    _selectedIds
      ..clear()
      ..addAll(_defaultIds);
    _targets.clear();
    for (final id in _defaultIds) {
      final ex = _findExercise(id);
      if (ex != null) _targets[id] = _defaultTargetValue(ex);
    }
  }

  ExerciseItem? _findExercise(String id) {
    for (final ex in ExerciseCatalog.allExercises) {
      if (ex.id == id) return ex;
    }
    return null;
  }

  List<ExerciseItem> get _selectedExercises =>
      _selectedIds.map(_findExercise).whereType<ExerciseItem>().toList();

  int _defaultTargetValue(ExerciseItem ex) {
    final match = RegExp(r'(\d+)').firstMatch(ex.defaultTarget);
    return int.tryParse(match?.group(1) ?? '') ?? 12;
  }

  bool _isTimed(ExerciseItem ex) {
    final name = ex.name.toLowerCase();
    final target = ex.defaultTarget.toLowerCase();
    return ex.isHoldExercise ||
        ex.id == 'A01' ||
        name.contains('jacks') ||
        name.contains('stretch') ||
        name.contains('pose') ||
        target.contains('sec') ||
        target.contains('s ');
  }

  int _estimatedMinutes() {
    if (_selectedIds.isEmpty) return 0;
    return (_selectedIds.length * 2.6).ceil();
  }

  int _estimatedCalories() => _selectedIds.isEmpty ? 0 : _selectedIds.length * 22 + 3;

  String _targetLabel(ExerciseItem ex) {
    final value = _targets[ex.id] ?? _defaultTargetValue(ex);
    return _isTimed(ex) ? '00:${value.toString().padLeft(2, '0')}' : 'x$value Reps';
  }

  String _stepperLabel(ExerciseItem ex) {
    final value = _targets[ex.id] ?? _defaultTargetValue(ex);
    return _isTimed(ex) ? '${value}s' : '$value';
  }

  String _focusLine(ExerciseItem ex) {
    final areas = kineticClean(ex.targetAreas);
    if (areas.startsWith('Primary:')) {
      return areas.substring(8).split('.').first.trim();
    }
    if (ex.targetMuscles.isNotEmpty) {
      return ex.targetMuscles.take(2).map(kineticTitleCase).join(' & ');
    }
    return ex.bodyFocus.title;
  }

  void _adjustTarget(ExerciseItem ex, int delta) {
    final current = _targets[ex.id] ?? _defaultTargetValue(ex);
    final step = _isTimed(ex) ? 5 : 1;
    final next = (current + delta * step).clamp(5, 300);
    setState(() => _targets[ex.id] = next);
  }

  void _removeExercise(String id) {
    setState(() {
      _selectedIds.remove(id);
      _targets.remove(id);
    });
  }

  void _addExercise(ExerciseItem ex) {
    if (_selectedIds.contains(ex.id)) return;
    setState(() {
      _selectedIds.add(ex.id);
      _targets[ex.id] = _defaultTargetValue(ex);
    });
  }

  Future<void> _savePlan() async {
    if (_selectedIds.isEmpty) {
      _toast('Add at least one exercise to save your plan.');
      return;
    }
    await FitnessDataService().saveCustomRoutine(
      title: _planTitle,
      exerciseIds: List<String>.from(_selectedIds),
    );
    if (!mounted) return;
    _toast('$_planTitle saved to your custom routines.');
  }

  void _startWorkout() {
    if (_selectedIds.isEmpty) {
      _toast('Add exercises before starting your workout.');
      return;
    }
    final exercises = _selectedExercises;
    final routine = WorkoutRoutine(
      id: 'custom_${DateTime.now().millisecondsSinceEpoch}',
      title: _planTitle,
      subtitle: '${exercises.length} personalized home exercises',
      category: BodyFocusCategory.fullBodyCardio,
      difficulty: ExerciseDifficulty.intermediate,
      durationMinutes: _estimatedMinutes(),
      estimatedCalories: _estimatedCalories(),
      exercises: exercises,
      gradientColors: const [Color(0xFF0056F6), Color(0xFF0041C0)],
    );

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutPlayerScreen(
          routine: routine,
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    );
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  Future<void> _editTitle() async {
    final controller = TextEditingController(text: _planTitle);
    final next = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KinektTheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('Plan name', style: KinektTheme.headlineSm.copyWith(fontSize: 18)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: KinektTheme.bodyMd,
          decoration: InputDecoration(
            filled: true,
            fillColor: KinektTheme.surfaceContainerLow,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text('Cancel',
                style: KinektTheme.labelMd.copyWith(
                    color: KinektTheme.onSurfaceVariant)),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            style: FilledButton.styleFrom(
              backgroundColor: KinektTheme.primaryContainer,
              shape: const StadiumBorder(),
            ),
            child: Text('Save',
                style: KinektTheme.labelMd.copyWith(color: Colors.white)),
          ),
        ],
      ),
    );
    if (next != null && next.isNotEmpty) {
      setState(() => _planTitle = next);
    }
  }

  void _openCatalog() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _ExercisePickerSheet(
        selectedIds: _selectedIds.toSet(),
        onAdd: _addExercise,
      ),
    );
  }

  void _openReorder() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final exercises = _selectedExercises;
          return Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            decoration: const BoxDecoration(
              color: KinektTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4.5,
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text('Reorder Routine',
                    style: KinektTheme.headlineSm.copyWith(fontSize: 18)),
                const SizedBox(height: 8),
                for (int i = 0; i < exercises.length; i++)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: const BoxDecoration(
                            color: KinektTheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '${i + 1}',
                            style: KinektTheme.labelSm.copyWith(
                              color: Colors.white,
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            exercises[i].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KinektTheme.labelMd.copyWith(fontSize: 11.5),
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.keyboard_arrow_up_rounded,
                              size: 20),
                          onPressed: i == 0
                              ? null
                              : () {
                                  final id = _selectedIds.removeAt(i);
                                  _selectedIds.insert(i - 1, id);
                                  setState(() {});
                                  setSheetState(() {});
                                },
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.keyboard_arrow_down_rounded,
                              size: 20),
                          onPressed: i == exercises.length - 1
                              ? null
                              : () {
                                  final id = _selectedIds.removeAt(i);
                                  _selectedIds.insert(i + 1, id);
                                  setState(() {});
                                  setSheetState(() {});
                                },
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _previewFlow() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: KinektTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Routine Preview',
                style: KinektTheme.headlineSm.copyWith(fontSize: 18)),
            const SizedBox(height: 8),
            for (int i = 0; i < _selectedExercises.length; i++)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    SizedBox(
                      width: 22,
                      child: Text(
                        '${i + 1}.',
                        style: KinektTheme.labelMd.copyWith(
                          color: KinektTheme.primaryContainer,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _selectedExercises[i].name,
                        style: KinektTheme.labelMd.copyWith(fontSize: 12),
                      ),
                    ),
                    Text(
                      _targetLabel(_selectedExercises[i]),
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: FilledButton.styleFrom(
                  backgroundColor: KinektTheme.primaryContainer,
                  shape: const StadiumBorder(),
                ),
                child: Text('CLOSE PREVIEW',
                    style: KinektTheme.labelMd.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _resetDefaultsWithToast() {
    setState(_resetDefaults);
    _toast('Routine reset to the Morning Core & Burn defaults.');
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _selectedExercises;
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(showStreak: false),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
              16, 10, 16, 28 + MediaQuery.of(context).padding.bottom),
          children: [
          _buildContextBar(),
          const SizedBox(height: 14),
          _buildSummaryCard(),
          const SizedBox(height: 16),
          _buildSequenceHeader(),
          const SizedBox(height: 8),
          for (int i = 0; i < exercises.length; i++) ...[
            _buildExerciseCard(exercises[i], i),
            if (i == 1) ...[
              const SizedBox(height: 8),
              _buildRestInterlude(),
              const SizedBox(height: 8),
            ] else
              const SizedBox(height: 8),
          ],
          const SizedBox(height: 6),
          _buildAddExercisesBanner(),
          const SizedBox(height: 12),
          _buildMuscleActivation(),
          const SizedBox(height: 18),
          _buildLaunchControls(),
        ],
      ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CONTEXT BAR
  // ---------------------------------------------------------------------------
  Widget _buildContextBar() {
    return Row(
      children: [
        KineticIconCircle(
          icon: Icons.arrow_back_rounded,
          size: 40,
          iconSize: 21,
          onTap: () => Navigator.of(context).pop(),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: GestureDetector(
            onTap: _editTitle,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        _planTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KinektTheme.headlineSm.copyWith(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.edit_rounded,
                        size: 15, color: KinektTheme.primaryContainer),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: KinektTheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      'Custom Builder Mode',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          height: 36,
          child: FilledButton.icon(
            onPressed: _savePlan,
            style: FilledButton.styleFrom(
              backgroundColor: KinektTheme.primaryContainer,
              shape: const StadiumBorder(),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            icon: const Icon(Icons.bookmark_rounded, size: 16, color: Colors.white),
            label: Text(
              'Save Plan',
              style: KinektTheme.labelSm.copyWith(
                color: Colors.white,
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // SUMMARY CARD
  // ---------------------------------------------------------------------------
  Widget _buildSummaryCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x0D182646), blurRadius: 20, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _summaryStat(
                  value: '${_selectedIds.length}',
                  label: 'Exercises',
                  color: KinektTheme.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryStat(
                  value: '${_estimatedMinutes()}m',
                  label: 'Est. Time',
                  color: KinektTheme.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _summaryStat(
                  value: '${_estimatedCalories()}',
                  label: 'Kcal Burn',
                  color: KinektTheme.secondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              InkWell(
                onTap: _chooseRestInterval,
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: KinektTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.timer_outlined,
                          size: 15, color: KinektTheme.primaryContainer),
                      const SizedBox(width: 5),
                      Text(
                        'Rest interval: ',
                        style: KinektTheme.labelSm.copyWith(
                          color: KinektTheme.onSurface,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        '${_restSeconds}s',
                        style: KinektTheme.labelSm.copyWith(
                          color: KinektTheme.onSurface,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 3),
                      const Icon(Icons.tune_rounded,
                          size: 13, color: KinektTheme.outline),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: KinektTheme.primaryFixed.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.videocam_rounded,
                        size: 14, color: KinektTheme.primary),
                    const SizedBox(width: 4),
                    Text(
                      'BlazePose AI On',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.primary,
                        fontSize: 9,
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
    );
  }

  Widget _summaryStat({
    required String value,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: KinektTheme.statCounter.copyWith(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.onSurfaceVariant,
              fontSize: 8,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseRestInterval() async {
    final next = await showModalBottomSheet<int>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        decoration: const BoxDecoration(
          color: KinektTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4.5,
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text('Rest Interval',
                style: KinektTheme.headlineSm.copyWith(fontSize: 18)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [15, 20, 30, 45, 60].map((seconds) {
                final selected = _restSeconds == seconds;
                return GestureDetector(
                  onTap: () => Navigator.of(ctx).pop(seconds),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 9),
                    decoration: BoxDecoration(
                      color: selected
                          ? KinektTheme.primaryContainer
                          : KinektTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '${seconds}s',
                      style: KinektTheme.labelMd.copyWith(
                        color: selected ? Colors.white : KinektTheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
    if (next != null) setState(() => _restSeconds = next);
  }

  // ---------------------------------------------------------------------------
  // ROUTINE FLOW
  // ---------------------------------------------------------------------------
  Widget _buildSequenceHeader() {
    return Row(
      children: [
        Text(
          'Routine Flow',
          style: KinektTheme.headlineSm.copyWith(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(width: 6),
        const KineticPill(
          label: 'Auto-Timed',
          background: KinektTheme.primaryFixed,
          foreground: KinektTheme.onPrimaryFixedVariant,
          fontSize: 9,
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: _openReorder,
          style: TextButton.styleFrom(
            foregroundColor: KinektTheme.onSurfaceVariant,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            minimumSize: const Size(0, 32),
          ),
          icon: const Icon(Icons.shuffle_rounded, size: 16),
          label: Text(
            'Reorder',
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.onSurfaceVariant,
              fontSize: 10,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseCard(ExerciseItem ex, int index) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x08182646), blurRadius: 12, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.drag_indicator_rounded,
              size: 20, color: KinektTheme.outline),
          const SizedBox(width: 4),
          SizedBox(
            width: 54,
            height: 54,
            child: Stack(
              children: [
                Positioned.fill(
                  child: KineticNetworkImage(
                    url: KineticImages.forExercise(ex),
                    borderRadius: BorderRadius.circular(12),
                    fallbackIcon: ex.isYoga
                        ? Icons.self_improvement_rounded
                        : Icons.fitness_center_rounded,
                  ),
                ),
                Positioned(
                  right: 2,
                  bottom: 2,
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                    decoration: BoxDecoration(
                      color: KinektTheme.primaryContainer,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      '${index + 1}',
                      style: KinektTheme.labelSm.copyWith(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        ex.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KinektTheme.labelLg.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (index == 1) ...[
                      const SizedBox(width: 3),
                      const Icon(Icons.auto_awesome_rounded,
                          size: 13, color: KinektTheme.tertiary),
                    ],
                  ],
                ),
                Text(
                  _focusLine(ex),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 9,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    Icon(
                      _isTimed(ex) ? Icons.schedule_rounded : Icons.repeat_rounded,
                      size: 13,
                      color: KinektTheme.primaryContainer,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      _targetLabel(ex),
                      style: KinektTheme.labelSm.copyWith(
                        color: _isTimed(ex)
                            ? KinektTheme.primaryContainer
                            : KinektTheme.onSurface,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              children: [
                _stepperButton(
                  icon: Icons.remove_rounded,
                  onTap: () => _adjustTarget(ex, -1),
                ),
                SizedBox(
                  width: 32,
                  child: Text(
                    _stepperLabel(ex),
                    textAlign: TextAlign.center,
                    style: KinektTheme.labelSm.copyWith(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                _stepperButton(
                  icon: Icons.add_rounded,
                  onTap: () => _adjustTarget(ex, 1),
                ),
              ],
            ),
          ),
          const SizedBox(width: 2),
          InkWell(
            onTap: () => _removeExercise(ex.id),
            customBorder: const CircleBorder(),
            child: Container(
              width: 30,
              height: 30,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              child: const Icon(Icons.close_rounded,
                  size: 17, color: KinektTheme.outline),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stepperButton({required IconData icon, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 26,
        height: 26,
        decoration: const BoxDecoration(shape: BoxShape.circle),
        child: Icon(icon, size: 15, color: KinektTheme.onSurface),
      ),
    );
  }

  Widget _buildRestInterlude() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Icon(Icons.hourglass_empty_rounded,
              size: 15, color: KinektTheme.outline),
          const SizedBox(width: 6),
          Text(
            'Rest Recovery',
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.onSurfaceVariant,
              fontSize: 9.5,
              fontWeight: FontWeight.w600,
            ),
          ),
          const Spacer(),
          Text(
            '${_restSeconds}s auto-break',
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.primaryContainer,
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddExercisesBanner() {
    return InkWell(
      onTap: _openCatalog,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: KinektTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(
                color: KinektTheme.primaryContainer,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                      color: Color(0x330056F6),
                      blurRadius: 12,
                      offset: Offset(0, 4)),
                ],
              ),
              child: const Icon(Icons.add_rounded, size: 24, color: Colors.white),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Add Exercises',
                    style: KinektTheme.headlineSm.copyWith(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'Browse AI-tracked moves across Chest, Abs, Legs',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KinektTheme.bodySm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                size: 20, color: KinektTheme.outline),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MUSCLE ACTIVATION
  // ---------------------------------------------------------------------------
  Widget _buildMuscleActivation() {
    final exercises = _selectedExercises;
    int core = 0, chest = 0, legs = 0;
    for (final ex in exercises) {
      switch (ex.bodyFocus) {
        case BodyFocusCategory.absAndCore:
        case BodyFocusCategory.yogaMobility:
          core++;
          break;
        case BodyFocusCategory.upperBody:
        case BodyFocusCategory.fullBodyCardio:
          chest++;
          break;
        case BodyFocusCategory.glutesAndLegs:
          legs++;
          break;
      }
    }
    final total = core + chest + legs;
    final corePct = total == 0 ? 0 : (core * 100 / total).round();
    final chestPct = total == 0 ? 0 : (chest * 100 / total).round();
    final legsPct = total == 0 ? 0 : 100 - corePct - chestPct;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 18, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Muscle Group Activation',
                  style: KinektTheme.labelLg.copyWith(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                'Balanced Routine',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.primary,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _activationBar('Core & Abs', corePct, KinektTheme.primaryContainer),
          const SizedBox(height: 8),
          _activationBar('Chest & Arms', chestPct,
              KinektTheme.primaryContainer.withValues(alpha: 0.8)),
          const SizedBox(height: 8),
          _activationBar('Legs & Recovery', legsPct,
              KinektTheme.primaryContainer.withValues(alpha: 0.6)),
        ],
      ),
    );
  }

  Widget _activationBar(String label, int percent, Color color) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: KinektTheme.labelSm.copyWith(
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              '$percent%',
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.primaryContainer,
                fontSize: 9.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: percent / 100,
            minHeight: 7,
            backgroundColor: KinektTheme.surfaceContainerHigh,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // LAUNCH CONTROLS
  // ---------------------------------------------------------------------------
  Widget _buildLaunchControls() {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 56,
          child: FilledButton(
            onPressed: _startWorkout,
            style: FilledButton.styleFrom(
              backgroundColor: KinektTheme.primaryContainer,
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.play_arrow_rounded,
                    size: 23, color: Colors.white),
                const SizedBox(width: 6),
                Text(
                  'START WORKOUT',
                  style: KinektTheme.labelLg.copyWith(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _previewFlow,
              style: TextButton.styleFrom(
                foregroundColor: KinektTheme.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
              icon: const Icon(Icons.visibility_outlined, size: 16),
              label: Text(
                'Preview Flow',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              width: 3,
              height: 3,
              decoration: const BoxDecoration(
                color: KinektTheme.outlineVariant,
                shape: BoxShape.circle,
              ),
            ),
            TextButton.icon(
              onPressed: _resetDefaultsWithToast,
              style: TextButton.styleFrom(
                foregroundColor: KinektTheme.onSurfaceVariant,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                minimumSize: const Size(0, 32),
              ),
              icon: const Icon(Icons.restart_alt_rounded, size: 16),
              label: Text(
                'Reset Defaults',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// EXERCISE CATALOG DRAWER
// -----------------------------------------------------------------------------
class _ExercisePickerSheet extends StatefulWidget {
  final Set<String> selectedIds;
  final ValueChanged<ExerciseItem> onAdd;

  const _ExercisePickerSheet({
    required this.selectedIds,
    required this.onAdd,
  });

  @override
  State<_ExercisePickerSheet> createState() => _ExercisePickerSheetState();
}

class _ExercisePickerSheetState extends State<_ExercisePickerSheet> {
  String _category = 'All Areas';
  String _query = '';

  static const List<String> _categories = [
    'All Areas',
    'Chest',
    'Abs & Core',
    'Arms',
    'Legs',
    'Yoga',
  ];

  List<ExerciseItem> get _filtered {
    final q = _query.trim().toLowerCase();
    return ExerciseCatalog.allExercises.where((ex) {
      final matchesCategory = switch (_category) {
        'Chest' => ex.bodyFocus == BodyFocusCategory.upperBody,
        'Abs & Core' => ex.bodyFocus == BodyFocusCategory.absAndCore,
        'Arms' => ex.bodyFocus == BodyFocusCategory.upperBody,
        'Legs' => ex.bodyFocus == BodyFocusCategory.glutesAndLegs,
        'Yoga' => ex.isYoga,
        _ => true,
      };
      if (!matchesCategory) return false;
      if (q.isEmpty) return true;
      return ex.name.toLowerCase().contains(q) ||
          (ex.sanskritName?.toLowerCase().contains(q) ?? false) ||
          ex.targetMuscles.any((m) => m.toLowerCase().contains(q));
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final exercises = _filtered;
    return FractionallySizedBox(
      heightFactor: 0.84,
      child: Container(
        decoration: const BoxDecoration(
          color: KinektTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Column(
                children: [
                  Container(
                    width: 46,
                    height: 5,
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Add Exercises',
                              style: KinektTheme.headlineMd.copyWith(
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              'Tap + to append to your workout',
                              style: KinektTheme.labelSm.copyWith(
                                color: KinektTheme.onSurfaceVariant,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      ),
                      KineticIconCircle(
                        icon: Icons.close_rounded,
                        background: KinektTheme.surfaceContainerHigh,
                        foreground: KinektTheme.onSurfaceVariant,
                        size: 32,
                        iconSize: 18,
                        onTap: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 32,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, i) {
                        final cat = _categories[i];
                        final selected = cat == _category;
                        final count = cat == 'All Areas'
                            ? ExerciseCatalog.allExercises.length
                            : ExerciseCatalog.allExercises.where((ex) {
                                return switch (cat) {
                                  'Chest' => ex.bodyFocus == BodyFocusCategory.upperBody,
                                  'Abs & Core' =>
                                    ex.bodyFocus == BodyFocusCategory.absAndCore,
                                  'Arms' => ex.bodyFocus == BodyFocusCategory.upperBody,
                                  'Legs' =>
                                    ex.bodyFocus == BodyFocusCategory.glutesAndLegs,
                                  'Yoga' => ex.isYoga,
                                  _ => true,
                                };
                              }).length;
                        return GestureDetector(
                          onTap: () => setState(() => _category = cat),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: selected
                                  ? KinektTheme.primaryContainer
                                  : KinektTheme.surfaceContainerLow,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              cat == 'All Areas' ? '$cat ($count)' : cat,
                              style: KinektTheme.labelSm.copyWith(
                                color: selected
                                    ? Colors.white
                                    : KinektTheme.onSurface,
                                fontSize: 9.5,
                                fontWeight:
                                    selected ? FontWeight.w700 : FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.search_rounded,
                            size: 18, color: KinektTheme.outline),
                        const SizedBox(width: 6),
                        Expanded(
                          child: TextField(
                            onChanged: (v) => setState(() => _query = v),
                            style: KinektTheme.bodyMd.copyWith(fontSize: 12),
                            decoration: InputDecoration(
                              hintText: 'Search exercises, stretches, reps...',
                              hintStyle: KinektTheme.bodySm.copyWith(
                                color: KinektTheme.outline,
                                fontSize: 11,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding:
                                  const EdgeInsets.symmetric(vertical: 10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                itemCount: exercises.length,
                separatorBuilder: (_, _) => const SizedBox(height: 4),
                itemBuilder: (context, i) {
                  final ex = exercises[i];
                  final already = widget.selectedIds.contains(ex.id);
                  return Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: KinektTheme.surface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 46,
                          height: 46,
                          child: KineticNetworkImage(
                            url: KineticImages.forExercise(ex),
                            borderRadius: BorderRadius.circular(10),
                            fallbackIcon: ex.isYoga
                                ? Icons.self_improvement_rounded
                                : Icons.fitness_center_rounded,
                          ),
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ex.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: KinektTheme.labelMd.copyWith(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              Text(
                                '${ex.defaultTarget} • ${ex.bodyFocus.title}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: KinektTheme.labelSm.copyWith(
                                  color: KinektTheme.onSurfaceVariant,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: already
                              ? null
                              : () {
                                  widget.onAdd(ex);
                                  setState(() {});
                                },
                          customBorder: const CircleBorder(),
                          child: Container(
                            width: 30,
                            height: 30,
                            decoration: BoxDecoration(
                              color: already
                                  ? KinektTheme.surfaceContainerHigh
                                  : KinektTheme.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              already ? Icons.check_rounded : Icons.add_rounded,
                              size: 17,
                              color: already
                                  ? KinektTheme.onSurfaceVariant
                                  : Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).pop(),
                    style: FilledButton.styleFrom(
                      backgroundColor: KinektTheme.primaryContainer,
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      'Done Adding',
                      style: KinektTheme.labelLg.copyWith(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
