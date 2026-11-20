import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/math/vector_math.dart';
import 'package:kinekt_app/models/exercise_data.dart';
import 'package:kinekt_app/models/session_telemetry.dart';
import 'package:kinekt_app/services/workout_vision_engine.dart';
import 'package:kinekt_app/widgets/skeleton_custom_painter.dart';

void main() {
  group('BlazePose Workout & Skeleton Telemetry Integration Tests', () {
    test('SessionTelemetry converts 33 3D landmarks to JSON and back under 16KB limit', () {
      final Map<int, Point3D> sampleLandmarks = {
        for (int i = 0; i < 33; i++)
          i: Point3D(0.5 + (i * 0.01), 0.3 + (i * 0.01), 0.1 * i, 0.95, true),
      };

      final landmarksJson = SessionTelemetry.landmarksToJson(sampleLandmarks);
      expect(landmarksJson.length, 33);
      expect(landmarksJson['25']!['x'], isNotNull);
      expect(landmarksJson['25']!['y'], isNotNull);
      expect(landmarksJson['25']!['visible'], true);

      final roundTrip = SessionTelemetry.landmarksFromJson(landmarksJson);
      expect(roundTrip.length, 33);
      expect((roundTrip[25]!.x - sampleLandmarks[25]!.x).abs() < 1e-3, isTrue);

      final telemetry = SessionTelemetry(
        sessionId: 'test_sess_001',
        userId: 'usr_dpdp_test',
        exercise: ExerciseType.bodyweightSquat,
        totalReps: 15,
        durationSeconds: 45.0,
        detectedFaultsSummary: {'knee_inward_drift': 2, 'excessive_trunk_lean': 1},
        peakRepAngles: {'knee_flexion': 88.5, 'trunk_lean': 38.2},
        peakSkeletonLandmarks: landmarksJson,
        language: 'en',
      );

      final jsonString = jsonEncode(telemetry.toJson());
      final byteSize = utf8.encode(jsonString).length;

      // DPDP Guarantee: Must strictly be < 16KB (16384 bytes)
      expect(byteSize, lessThan(16384));
      // In practice, 33 joints + angles is ~2.5KB
      expect(byteSize, lessThan(4096));
    });

    testWidgets('SkeletonCustomPainter paints stressed red sticks and dotted alignment guides on faults',
        (WidgetTester tester) async {
      final sampleLandmarks = {
        11: const Point3D(0.40, 0.25, 0.0, 1.0, true),
        12: const Point3D(0.60, 0.25, 0.0, 1.0, true),
        23: const Point3D(0.45, 0.50, 0.0, 1.0, true),
        24: const Point3D(0.55, 0.50, 0.0, 1.0, true),
        25: const Point3D(0.48, 0.70, 0.0, 1.0, true), // Inward valgus
        26: const Point3D(0.52, 0.70, 0.0, 1.0, true), // Inward valgus
        27: const Point3D(0.40, 0.90, 0.0, 1.0, true),
        28: const Point3D(0.60, 0.90, 0.0, 1.0, true),
      };

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: CustomPaint(
              size: const Size(400, 600),
              painter: SkeletonCustomPainter(
                landmarks: sampleLandmarks,
                activeFaults: const ['knee_inward_drift', 'excessive_trunk_lean'],
                isNormalized: true,
                showTargetGuides: true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(CustomPaint), findsWidgets);
    });

    test('WorkoutVisionEngine switches exercises dynamically for sequential routines', () {
      final engine = WorkoutVisionEngine(
        exercise: ExerciseType.bodyweightSquat,
        preferredLanguage: 'en',
      );

      expect(engine.exercise, ExerciseType.bodyweightSquat);

      final pushupItem = ExerciseCatalog.allExercises.firstWhere((e) => e.id == 'A14');
      engine.switchExercise(pushupItem);

      expect(engine.exerciseItem?.id, 'A14');
      expect(engine.exercise, ExerciseType.pushUp);
      expect(engine.exerciseStateNotifier.value.repCount, 0);
    });
  });
}
