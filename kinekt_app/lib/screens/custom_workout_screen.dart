import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import 'add_exercises_screen.dart';
import 'workout_detail_screen.dart';
import 'workout_player_screen.dart';

/// Product-Engineered "CUSTOM WORKOUT" Screen:
/// - Replicates Screenshot 13 when empty (female coach avatar + motivational copy + "+ Create")
/// - Displays, manages, and executes saved custom user workout routines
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
      setState(() {
        _customRoutines = routines;
      });
    }
  }

  void _openAddExercises() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AddExercisesScreen(
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    ).then((_) => _loadCustomRoutines());
  }

  void _startRoutine(WorkoutRoutine routine) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutPlayerScreen(
          routine: routine,
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    ).then((_) => _loadCustomRoutines());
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
    ).then((_) => _loadCustomRoutines());
  }

  Future<void> _deleteRoutine(String id) async {
    await FitnessDataService().deleteCustomRoutine(id);
    await _loadCustomRoutines();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Custom routine deleted'),
          duration: Duration(seconds: 1),
          backgroundColor: KinektTheme.leapBlue,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded,
              color: KinektTheme.textBlack, size: 26),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'CUSTOM WORKOUT',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          if (_customRoutines.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.add_rounded,
                  color: KinektTheme.leapBlue, size: 28),
              tooltip: 'Add Workout',
              onPressed: _openAddExercises,
            ),
        ],
      ),
      body: _customRoutines.isEmpty
          ? _buildEmptyState()
          : _buildCustomRoutinesList(),
    );
  }

  // ---------------------------------------------------------------------------
  // EMPTY STATE: Exact Screenshot 13 Replica
  // ---------------------------------------------------------------------------
  Widget _buildEmptyState() {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Spacer(flex: 3),

            // Female Coach Vector Avatar with Tablet
            Center(
              child: LeapSvgVectors.getSvg(
                LeapSvgVectors.trainerFemaleAvatarSvg,
                width: 140,
                height: 140,
              ),
            ),
            const SizedBox(height: 36),

            // Copy
            const Text(
              'You can design your personalized plans to align with your goals.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: Color(0xFF4B5563),
                height: 1.45,
              ),
            ),
            const SizedBox(height: 36),

            // "+ Create" Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _openAddExercises,
                icon: const Icon(Icons.add_rounded, size: 26, color: Colors.white),
                label: const Text(
                  'Create',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: KinektTheme.leapBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(27),
                  ),
                ),
              ),
            ),

            const Spacer(flex: 4),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // LIST OF SAVED CUSTOM ROUTINES
  // ---------------------------------------------------------------------------
  Widget _buildCustomRoutinesList() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'My Personalized Plans (${_customRoutines.length})',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w900,
                color: KinektTheme.textBlack,
              ),
            ),
            TextButton.icon(
              onPressed: _openAddExercises,
              icon: const Icon(Icons.add, size: 18, color: KinektTheme.leapBlue),
              label: const Text(
                'New Plan',
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: KinektTheme.leapBlue,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._customRoutines.map((routine) => _buildRoutineCard(routine)),
      ],
    );
  }

  Widget _buildRoutineCard(WorkoutRoutine routine) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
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
              Expanded(
                child: Text(
                  routine.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: KinektTheme.textBlack,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline_rounded,
                    color: Color(0xFF9CA3AF), size: 22),
                tooltip: 'Delete',
                onPressed: () => _deleteRoutine(routine.id),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${routine.durationMinutes} mins • ${routine.exerciseCount} exercises • ${routine.estimatedCalories} Kcal',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: routine.exercises.take(4).map((ex) {
              return Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  ex.name,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF334155),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _openRoutineDetail(routine),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: KinektTheme.leapBlue,
                    side: const BorderSide(color: KinektTheme.leapBlue, width: 1.4),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('View Exercises', style: TextStyle(fontWeight: FontWeight.w800)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _startRoutine(routine),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KinektTheme.leapBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  child: const Text('Start Now', style: TextStyle(fontWeight: FontWeight.w900)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
