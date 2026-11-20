import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import '../widgets/kinetic_ui.dart';
import 'add_exercises_screen.dart';
import 'workout_detail_screen.dart';
import 'workout_player_screen.dart';

/// Kinetic Pulse — Custom Workouts.
///
/// Shows saved user-built routines in the Kinetic card language and routes
/// into the builder ([AddExercisesScreen]), routine detail or player.
class CustomWorkoutScreen extends StatefulWidget {
  final UserConsent? userConsent;
  final ConsentService? consentService;

  const CustomWorkoutScreen({
    super.key,
    this.userConsent,
    this.consentService,
  });

  @override
  State<CustomWorkoutScreen> createState() => _CustomWorkoutScreenState();
}

class _CustomWorkoutScreenState extends State<CustomWorkoutScreen> {
  List<WorkoutRoutine> _customRoutines = [];

  @override
  void initState() {
    super.initState();
    _loadCustomRoutines();
  }

  Future<void> _loadCustomRoutines() async {
    final routines = await FitnessDataService().getCustomRoutines();
    if (mounted) {
      setState(() => _customRoutines = routines);
    }
  }

  void _openAddExercises() {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => AddExercisesScreen(
              userConsent: widget.userConsent,
              consentService: widget.consentService,
            ),
          ),
        )
        .then((_) => _loadCustomRoutines());
  }

  void _startRoutine(WorkoutRoutine routine) {
    Navigator.of(context)
        .push(
          MaterialPageRoute(
            builder: (_) => WorkoutPlayerScreen(
              routine: routine,
              userConsent: widget.userConsent,
              consentService: widget.consentService,
            ),
          ),
        )
        .then((_) => _loadCustomRoutines());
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
        .then((_) => _loadCustomRoutines());
  }

  Future<void> _deleteRoutine(String id) async {
    await FitnessDataService().deleteCustomRoutine(id);
    await _loadCustomRoutines();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Custom routine deleted'),
          duration: Duration(seconds: 1),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: KineticAppBar(
        showStreak: false,
        leading: KineticIconCircle(
          icon: Icons.arrow_back_rounded,
          background: KinektTheme.surfaceContainerLow,
          size: 38,
          iconSize: 20,
          onTap: () => Navigator.of(context).pop(),
        ),
        trailing: [
          if (_customRoutines.isNotEmpty)
            KineticIconCircle(
              icon: Icons.add_rounded,
              background: KinektTheme.primaryContainer,
              foreground: Colors.white,
              size: 36,
              iconSize: 21,
              onTap: _openAddExercises,
            ),
        ],
      ),
      body: _customRoutines.isEmpty
          ? _buildEmptyState()
          : _buildCustomRoutinesList(),
    );
  }

  // ---------------------------------------------------------------------------
  // EMPTY STATE
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const Spacer(flex: 2),
            Container(
              width: 132,
              height: 132,
              decoration: BoxDecoration(
                color: KinektTheme.primaryFixed.withValues(alpha: 0.4),
                shape: BoxShape.circle,
              ),
              clipBehavior: Clip.antiAlias,
              child: KineticNetworkImage(
                url: KineticImages.coachAvatar,
                fit: BoxFit.cover,
                borderRadius: BorderRadius.zero,
                fallbackIcon: Icons.self_improvement_rounded,
              ),
            ),
            const SizedBox(height: 26),
            Text(
              'CUSTOM WORKOUT',
              style: KinektTheme.labelLg.copyWith(
                color: KinektTheme.primaryContainer,
                fontSize: 11,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Build your own flow',
              textAlign: TextAlign.center,
              style: KinektTheme.headlineMd.copyWith(
                fontSize: 25,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'You can design your personalized plans to align with your goals.',
              textAlign: TextAlign.center,
              style: KinektTheme.bodyMd.copyWith(
                color: KinektTheme.onSurfaceVariant,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton.icon(
                onPressed: _openAddExercises,
                style: FilledButton.styleFrom(
                  backgroundColor: KinektTheme.primaryContainer,
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.add_rounded, size: 24, color: Colors.white),
                label: Text(
                  'Create',
                  style: KinektTheme.labelLg.copyWith(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const Spacer(flex: 3),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // SAVED ROUTINES
  // ---------------------------------------------------------------------------
  Widget _buildCustomRoutinesList() {
    return ListView(
      padding: EdgeInsets.fromLTRB(
          16, 14, 16, 28 + MediaQuery.of(context).padding.bottom),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your Custom Plans',
                    style: KinektTheme.headlineMd.copyWith(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${_customRoutines.length} saved routine${_customRoutines.length == 1 ? '' : 's'}',
                    style: KinektTheme.bodySm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            TextButton.icon(
              onPressed: _openAddExercises,
              style: TextButton.styleFrom(
                backgroundColor: KinektTheme.primaryFixed.withValues(alpha: 0.6),
                foregroundColor: KinektTheme.primary,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: Text(
                'New Plan',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final routine in _customRoutines) _buildRoutineCard(routine),
      ],
    );
  }

  Widget _buildRoutineCard(WorkoutRoutine routine) {
    final lead = routine.exercises.isNotEmpty ? routine.exercises.first : null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x0D182646), blurRadius: 18, offset: Offset(0, 4)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 132,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (lead != null)
                  KineticNetworkImage(
                    url: KineticImages.forExercise(lead),
                    fit: BoxFit.cover,
                    borderRadius: BorderRadius.zero,
                    fallbackIcon: Icons.fitness_center_rounded,
                  )
                else
                  Container(color: KinektTheme.surfaceContainerLow),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xB31A1C20)],
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  left: 10,
                  child: KineticPill(
                    label: '${routine.exerciseCount} EXERCISES',
                    background: KinektTheme.surfaceContainerLowest
                        .withValues(alpha: 0.92),
                    foreground: KinektTheme.primaryContainer,
                    fontSize: 9,
                  ),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: Text(
                    routine.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KinektTheme.headlineSm.copyWith(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    _metaChip(Icons.timer_outlined,
                        '${routine.durationMinutes} min'),
                    const SizedBox(width: 6),
                    _metaChip(Icons.local_fire_department_rounded,
                        '${routine.estimatedCalories} kcal'),
                    const Spacer(),
                    InkWell(
                      onTap: () => _deleteRoutine(routine.id),
                      customBorder: const CircleBorder(),
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(Icons.delete_outline_rounded,
                            size: 19, color: KinektTheme.outline),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => _openRoutineDetail(routine),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: KinektTheme.primary,
                          side: BorderSide(
                            color: KinektTheme.primaryContainer
                                .withValues(alpha: 0.35),
                          ),
                          shape: const StadiumBorder(),
                          minimumSize: const Size(0, 42),
                        ),
                        child: Text(
                          'View Exercises',
                          style: KinektTheme.labelSm.copyWith(
                            color: KinektTheme.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton(
                        onPressed: () => _startRoutine(routine),
                        style: FilledButton.styleFrom(
                          backgroundColor: KinektTheme.primaryContainer,
                          shape: const StadiumBorder(),
                          minimumSize: const Size(0, 42),
                        ),
                        child: Text(
                          'Start Now',
                          style: KinektTheme.labelSm.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: KinektTheme.primary),
          const SizedBox(width: 3),
          Text(
            label,
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.onSurfaceVariant,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
