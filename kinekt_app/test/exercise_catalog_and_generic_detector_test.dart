import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/models/exercise_data.dart';
import 'package:kinekt_app/core/exercises/generic_rule_detector.dart';
import 'package:kinekt_app/core/math/vector_math.dart';

void main() {
  group('Exercise Catalog Specification Tests (50 Exercises)', () {
    test('ExerciseCatalog contains exactly 50 exercises', () {
      expect(ExerciseCatalog.allExercises.length, equals(50));
    });

    test('Contains exactly 25 aerobics (A01-A25) and 25 yoga (Y01-Y25)', () {
      final aerobics = ExerciseCatalog.allExercises.where((e) => !e.isYoga).toList();
      final yoga = ExerciseCatalog.allExercises.where((e) => e.isYoga).toList();

      expect(aerobics.length, equals(25));
      expect(yoga.length, equals(25));

      for (int i = 1; i <= 25; i++) {
        final aId = 'A${i.toString().padLeft(2, '0')}';
        final yId = 'Y${i.toString().padLeft(2, '0')}';
        expect(aerobics.any((e) => e.id == aId), isTrue);
        expect(yoga.any((e) => e.id == yId), isTrue);
      }
    });

    test('Classification A Difficulty matches spec: Beginner 24, Intermediate 16, Advanced 10', () {
      final beginner = ExerciseCatalog.allExercises.where((e) => e.difficulty == ExerciseDifficulty.beginner).toList();
      final inter = ExerciseCatalog.allExercises.where((e) => e.difficulty == ExerciseDifficulty.intermediate).toList();
      final adv = ExerciseCatalog.allExercises.where((e) => e.difficulty == ExerciseDifficulty.advanced).toList();

      expect(beginner.length, equals(24));
      expect(inter.length, equals(16));
      expect(adv.length, equals(10));
    });

    test('Classification B Body Focus matches spec: Glutes/Legs 16, Abs/Core 7, Upper Body 7, Full Body/Cardio 20', () {
      final glutesLegs = ExerciseCatalog.allExercises.where((e) => e.bodyFocus == BodyFocusCategory.glutesAndLegs).toList();
      final absCore = ExerciseCatalog.allExercises.where((e) => e.bodyFocus == BodyFocusCategory.absAndCore).toList();
      final upperBody = ExerciseCatalog.allExercises.where((e) => e.bodyFocus == BodyFocusCategory.upperBody).toList();
      final fullBody = ExerciseCatalog.allExercises.where((e) => e.bodyFocus == BodyFocusCategory.fullBodyCardio).toList();

      expect(glutesLegs.length, equals(16));
      expect(absCore.length, equals(7));
      expect(upperBody.length, equals(7));
      expect(fullBody.length, equals(20));
    });

    test('Workout Routines cover all 5 Categories with 3 Sub-Tiers each', () {
      final routines = ExerciseCatalog.getRoutines();

      // Exactly 15 routines: 4 fitness categories * 3 tiers + 1 yoga category * 3 tiers = 15
      expect(routines.length, equals(15));

      // Upper body has 3 sub tiers: beginner, intermediate, advanced
      final upper = routines.where((r) => r.category == BodyFocusCategory.upperBody).toList();
      expect(upper.length, equals(3));
      expect(upper.map((r) => r.difficulty).toSet(), equals({
        ExerciseDifficulty.beginner,
        ExerciseDifficulty.intermediate,
        ExerciseDifficulty.advanced,
      }));

      // Yoga is separate with 3 sub tiers
      final yoga = routines.where((r) => r.category == BodyFocusCategory.yogaMobility).toList();
      expect(yoga.length, equals(3));
      expect(yoga.map((r) => r.difficulty).toSet(), equals({
        ExerciseDifficulty.beginner,
        ExerciseDifficulty.intermediate,
        ExerciseDifficulty.advanced,
      }));
    });
  });

  group('GenericRuleDetector Dynamic Joint Tracking Tests', () {
    test('Counts reps for Knee Pushup (A15) when elbow inflects and extends', () {
      final kneePushup = ExerciseCatalog.findById('A15');
      final detector = GenericRuleDetector(kneePushup);

      // Top frame: Elbow extended at ~175°
      final topFrame = {
        11: const Point3D(0.30, 0.40, 0.0), // shoulder
        13: const Point3D(0.30, 0.60, 0.0), // elbow
        15: const Point3D(0.30, 0.80, 0.0), // wrist
        23: const Point3D(0.60, 0.50, 0.0), // hip
        25: const Point3D(0.80, 0.60, 0.0), // knee
      };

      // Bottom frame: Elbow flexed at ~85°
      final bottomFrame = {
        11: const Point3D(0.30, 0.60, 0.0), // shoulder
        13: const Point3D(0.15, 0.60, 0.0), // elbow flared out
        15: const Point3D(0.15, 0.80, 0.0), // wrist
        23: const Point3D(0.60, 0.60, 0.0),
        25: const Point3D(0.80, 0.60, 0.0),
      };

      detector.processFrame(topFrame, 0.0);
      detector.processFrame(bottomFrame, 1.0);
      detector.processFrame(topFrame, 2.0);

      expect(detector.repCount, equals(1));
    });

    test('Accumulates hold time for Cobra Pose (Y07) when in hold range', () {
      final cobra = ExerciseCatalog.findById('Y07');
      final detector = GenericRuleDetector(cobra);

      // Frame with elbow in 115°-155° range (~135°)
      final holdFrame = {
        11: const Point3D(0.40, 0.50, 0.0), // shoulder
        13: const Point3D(0.30, 0.65, 0.0), // elbow
        15: const Point3D(0.20, 0.70, 0.0), // wrist
      };

      final state1 = detector.processFrame(holdFrame, 0.0);
      expect(state1.isHolding, isTrue);

      final state2 = detector.processFrame(holdFrame, 1.0);
      expect(state2.isHolding, isTrue);
      expect(detector.holdSeconds, greaterThan(0.5));
    });
  });
}
