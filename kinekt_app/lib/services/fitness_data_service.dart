import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exercise_data.dart';
import 'firestore_data_service.dart';

class CompletedWorkoutRecord {
  final String id;
  final String title;
  final DateTime date;
  final int durationSeconds;
  final int calories;
  final int reps;

  const CompletedWorkoutRecord({
    required this.id,
    required this.title,
    required this.date,
    required this.durationSeconds,
    required this.calories,
    required this.reps,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'date': date.toIso8601String(),
        'durationSeconds': durationSeconds,
        'calories': calories,
        'reps': reps,
      };

  factory CompletedWorkoutRecord.fromJson(Map<String, dynamic> json) =>
      CompletedWorkoutRecord(
        id: json['id'] as String? ?? 'rec_${DateTime.now().millisecondsSinceEpoch}',
        title: json['title'] as String? ?? 'Workout',
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        durationSeconds: json['durationSeconds'] as int? ?? 180,
        calories: json['calories'] as int? ?? 25,
        reps: json['reps'] as int? ?? 10,
      );
}

class WeightRecord {
  final DateTime date;
  final double weightKg;

  const WeightRecord({required this.date, required this.weightKg});

  Map<String, dynamic> toJson() => {
        'date': date.toIso8601String(),
        'weightKg': weightKg,
      };

  factory WeightRecord.fromJson(Map<String, dynamic> json) => WeightRecord(
        date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
        weightKg: (json['weightKg'] as num?)?.toDouble() ?? 70.0,
      );
}

/// Central Singleton for Fitness Tracking, Metrics Persistence, and Custom Routines
class FitnessDataService {
  static final FitnessDataService _instance = FitnessDataService._internal();
  factory FitnessDataService() => _instance;
  FitnessDataService._internal();

  static const String _keyWorkouts = 'kinekt_completed_workouts';
  static const String _keyWeights = 'kinekt_weight_history';
  static const String _keyCustomRoutines = 'kinekt_custom_routines';
  static const String _keyUserHeightCm = 'kinekt_user_height_cm';
  static const String _keyUserHeightUnit = 'kinekt_user_height_unit';
  static const String _keyUserHeightFt = 'kinekt_user_height_ft';
  static const String _keyUserHeightIn = 'kinekt_user_height_in';
  static const String _keyCountdownSec = 'kinekt_pref_countdown';
  static const String _keyRestSec = 'kinekt_pref_rest';
  static const String _keyVoiceCoach = 'kinekt_pref_voice_coach';
  static const String _keySoundFx = 'kinekt_pref_sound_fx';
  static const String _keyKeepScreenAwake = 'kinekt_pref_keep_awake';

  // ---------------------------------------------------------------------------
  // WORKOUT SESSIONS
  // ---------------------------------------------------------------------------
  Future<void> logCompletedWorkout({
    required String title,
    required int durationSeconds,
    required int calories,
    required int reps,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getCompletedWorkouts();

    final record = CompletedWorkoutRecord(
      id: 'session_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      date: DateTime.now(),
      durationSeconds: durationSeconds,
      calories: calories,
      reps: reps,
    );

    list.insert(0, record);
    final jsonList = list.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_keyWorkouts, jsonList);

    // Asynchronously replicate to Firestore
    unawaited(FirestoreDataService().syncWorkout(record));
  }

  Future<List<CompletedWorkoutRecord>> getCompletedWorkouts() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_keyWorkouts) ?? [];
    return rawList
        .map((s) => CompletedWorkoutRecord.fromJson(
            jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<int> getTotalWorkouts() async {
    final list = await getCompletedWorkouts();
    return list.length;
  }

  Future<int> getTotalCalories() async {
    final list = await getCompletedWorkouts();
    if (list.isEmpty) return 0;
    return list.fold<int>(0, (sum, item) => sum + item.calories);
  }

  Future<int> getTotalMinutes() async {
    final list = await getCompletedWorkouts();
    if (list.isEmpty) return 0;
    final totalSec = list.fold<int>(0, (sum, item) => sum + item.durationSeconds);
    return (totalSec / 60).ceil();
  }

  Future<int> getDayStreak() async {
    final list = await getCompletedWorkouts();
    if (list.isEmpty) return 0;

    final dates = list.map((e) {
      final d = e.date;
      return DateTime(d.year, d.month, d.day);
    }).toSet().toList();

    dates.sort((a, b) => b.compareTo(a));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    if (!dates.contains(today) && !dates.contains(yesterday)) {
      return 0;
    }

    int streak = 0;
    DateTime checkDate = dates.contains(today) ? today : yesterday;

    while (dates.contains(checkDate)) {
      streak++;
      checkDate = checkDate.subtract(const Duration(days: 1));
    }

    return streak;
  }

  Future<Set<int>> getCompletedDayDatesForCurrentWeek() async {
    final list = await getCompletedWorkouts();
    final set = <int>{};
    final now = DateTime.now();

    for (final record in list) {
      if (record.date.month == now.month && record.date.year == now.year) {
        set.add(record.date.day);
      }
    }
    return set;
  }

  // ---------------------------------------------------------------------------
  // WEIGHT TRACKING
  // ---------------------------------------------------------------------------
  Future<void> logWeight(double weightKg) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getWeightHistory();

    final record = WeightRecord(date: DateTime.now(), weightKg: weightKg);
    list.add(record);

    final jsonList = list.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList(_keyWeights, jsonList);

    // Asynchronously replicate to Firestore
    unawaited(FirestoreDataService().syncWeight(record));
  }

  Future<List<WeightRecord>> getWeightHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_keyWeights) ?? [];
    return rawList
        .map((s) => WeightRecord.fromJson(
            jsonDecode(s) as Map<String, dynamic>))
        .toList();
  }

  Future<Map<String, String>> getWeightMetrics() async {
    final history = await getWeightHistory();
    if (history.isEmpty) {
      return {
        'current': '--',
        'heaviest': '--',
        'lightest': '--',
      };
    }

    final current = history.last.weightKg;
    double heaviest = history.first.weightKg;
    double lightest = history.first.weightKg;

    for (final rec in history) {
      if (rec.weightKg > heaviest) heaviest = rec.weightKg;
      if (rec.weightKg < lightest) lightest = rec.weightKg;
    }

    return {
      'current': '${current.toStringAsFixed(1)} kg',
      'heaviest': '${heaviest.toStringAsFixed(1)} kg',
      'lightest': '${lightest.toStringAsFixed(1)} kg',
    };
  }

  // ---------------------------------------------------------------------------
  // USER HEIGHT & PHYSICAL PROFILE
  // ---------------------------------------------------------------------------
  Future<void> saveUserHeight({
    required double heightCm,
    int? heightFt,
    int? heightIn,
    String heightUnit = 'ft',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_keyUserHeightCm, heightCm);
    await prefs.setString(_keyUserHeightUnit, heightUnit);
    final calculatedFt = heightFt ?? ((heightCm / 2.54).round() ~/ 12);
    final calculatedIn = heightIn ?? ((heightCm / 2.54).round() % 12);
    await prefs.setInt(_keyUserHeightFt, calculatedFt);
    await prefs.setInt(_keyUserHeightIn, calculatedIn);

    // Replicate to Firestore profile
    unawaited(FirestoreDataService().syncUserProfile(
      heightCm: heightCm,
      heightUnit: heightUnit,
      heightFt: calculatedFt,
      heightIn: calculatedIn,
    ));
  }

  Future<double> getUserHeightCm() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_keyUserHeightCm) ?? 177.8; // default 5'10" (177.8 cm)
  }

  Future<Map<String, dynamic>> getUserHeightData() async {
    final prefs = await SharedPreferences.getInstance();
    final cm = prefs.getDouble(_keyUserHeightCm) ?? 177.8;
    final unit = prefs.getString(_keyUserHeightUnit) ?? 'ft';
    final ft = prefs.getInt(_keyUserHeightFt) ?? ((cm / 2.54).round() ~/ 12);
    final inch = prefs.getInt(_keyUserHeightIn) ?? ((cm / 2.54).round() % 12);
    return {
      'heightCm': cm,
      'heightUnit': unit,
      'heightFt': ft,
      'heightIn': inch,
    };
  }

  // ---------------------------------------------------------------------------
  // CUSTOM ROUTINES
  // ---------------------------------------------------------------------------
  Future<void> saveCustomRoutine({
    required String title,
    required List<String> exerciseIds,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_keyCustomRoutines) ?? [];

    final routineMap = {
      'id': 'custom_${DateTime.now().millisecondsSinceEpoch}',
      'title': title,
      'exerciseIds': exerciseIds,
      'createdAt': DateTime.now().toIso8601String(),
    };

    rawList.insert(0, jsonEncode(routineMap));
    await prefs.setStringList(_keyCustomRoutines, rawList);

    // Asynchronously replicate to Firestore
    unawaited(FirestoreDataService().syncCustomRoutine(
      routineMap['id'] as String,
      title,
      exerciseIds,
    ));
  }

  Future<List<WorkoutRoutine>> getCustomRoutines() async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_keyCustomRoutines) ?? [];

    final routines = <WorkoutRoutine>[];

    for (final raw in rawList) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        final id = map['id'] as String;
        final title = map['title'] as String;
        final exIds = List<String>.from(map['exerciseIds'] as List);

        final exercises = exIds
            .map((id) => ExerciseCatalog.findById(id))
            .whereType<ExerciseItem>()
            .toList();

        if (exercises.isNotEmpty) {
          routines.add(
            WorkoutRoutine(
              id: id,
              title: title,
              subtitle: '${exercises.length} personalized exercises',
              category: BodyFocusCategory.fullBodyCardio,
              difficulty: ExerciseDifficulty.intermediate,
              durationMinutes: (exercises.length * 2.2).ceil(),
              estimatedCalories: exercises.length * 20,
              exercises: exercises,
              gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
            ),
          );
        }
      } catch (_) {}
    }

    return routines;
  }

  Future<void> deleteCustomRoutine(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final rawList = prefs.getStringList(_keyCustomRoutines) ?? [];

    final updated = rawList.where((raw) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        return map['id'] != id;
      } catch (_) {
        return true;
      }
    }).toList();

    await prefs.setStringList(_keyCustomRoutines, updated);

    // Asynchronously remove from Firestore
    unawaited(FirestoreDataService().deleteCustomRoutine(id));
  }

  // ---------------------------------------------------------------------------
  // WORKOUT PREFERENCES
  // ---------------------------------------------------------------------------
  Future<int> getCountdownDuration() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyCountdownSec) ?? 10;
  }

  Future<void> setCountdownDuration(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyCountdownSec, seconds);
  }

  Future<int> getRestDuration() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyRestSec) ?? 20;
  }

  Future<void> setRestDuration(int seconds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_keyRestSec, seconds);
  }

  Future<bool> isVoiceCoachEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyVoiceCoach) ?? true;
  }

  Future<void> setVoiceCoachEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyVoiceCoach, enabled);
  }

  Future<bool> isSoundFxEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keySoundFx) ?? true;
  }

  Future<void> setSoundFxEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keySoundFx, enabled);
  }

  Future<bool> isKeepScreenAwakeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyKeepScreenAwake) ?? true;
  }

  Future<void> setKeepScreenAwakeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyKeepScreenAwake, enabled);
  }
}
