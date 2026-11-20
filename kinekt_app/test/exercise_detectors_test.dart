import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/math/vector_math.dart';
import 'package:kinekt_app/core/exercises/squat_detector.dart';
import 'package:kinekt_app/core/exercises/pushup_detector.dart';
import 'package:kinekt_app/core/exercises/lunge_detector.dart';
import 'package:kinekt_app/core/exercises/plank_detector.dart';
import 'package:kinekt_app/core/exercises/jumping_jacks_detector.dart';
import 'package:kinekt_app/core/exercises/warrior_ii_detector.dart';
import 'package:kinekt_app/core/exercises/tree_pose_detector.dart';

void main() {
  group('7 Launch Exercise Detectors Verification', () {
    // 1. Squat Detector
    test('SquatDetector counts rep when knee reaches <100° and extends >160°', () {
      final detector = SquatDetector();

      // Top: Standing straight (knee angle 180°)
      final topFrame = {
        11: const Point3D(0.50, 0.20, 0.0),
        12: const Point3D(0.60, 0.20, 0.0),
        23: const Point3D(0.50, 0.50, 0.0),
        24: const Point3D(0.60, 0.50, 0.0),
        25: const Point3D(0.50, 0.70, 0.0), // Knee between (0.5, 0.5) and (0.5, 0.9) -> 180°
        26: const Point3D(0.60, 0.70, 0.0),
        27: const Point3D(0.50, 0.90, 0.0),
        28: const Point3D(0.60, 0.90, 0.0),
      };

      // Bottom: Deep squat (thigh horizontal, shin vertical -> exact 90°)
      final bottomFrame = {
        11: const Point3D(0.60, 0.40, 0.0),
        12: const Point3D(0.70, 0.40, 0.0),
        23: const Point3D(0.60, 0.65, 0.0), // Hip dropped level with knee
        24: const Point3D(0.70, 0.65, 0.0),
        25: const Point3D(0.40, 0.65, 0.0), // Knee vertex: v1=(0.2,0), v2=(0,0.25) -> 90°
        26: const Point3D(0.50, 0.65, 0.0),
        27: const Point3D(0.40, 0.90, 0.0),
        28: const Point3D(0.50, 0.90, 0.0),
      };

      detector.processFrame(topFrame, 0.0);
      detector.processFrame(bottomFrame, 1.0);
      detector.processFrame(topFrame, 2.0);

      expect(detector.repCount, equals(1));
    });

    test('SquatDetector flags excessive trunk lean (>45°)', () {
      final detector = SquatDetector();
      // Shoulder leaned far forward: x=0.85, hip x=0.5 -> dx=0.35, dy=0.3 -> lean > 45°
      final frame = {
        11: const Point3D(0.85, 0.2, 0.0),
        12: const Point3D(0.95, 0.2, 0.0),
        23: const Point3D(0.50, 0.5, 0.0),
        24: const Point3D(0.60, 0.5, 0.0),
        25: const Point3D(0.50, 0.7, 0.0),
        26: const Point3D(0.60, 0.7, 0.0),
        27: const Point3D(0.50, 0.9, 0.0),
        28: const Point3D(0.60, 0.9, 0.0),
      };

      final state = detector.processFrame(frame, 0.0);
      expect(state.activeFaults, contains('trunk_excessive_lean'));
    });

    test('SquatDetector ignores predicted (invisible) landmarks', () {
      final detector = SquatDetector();
      Point3D hidden(double x, double y) => Point3D(x, y, 0.0, 1.0, false);

      final topFrame = {
        11: hidden(0.50, 0.20),
        12: hidden(0.60, 0.20),
        23: hidden(0.50, 0.50),
        24: hidden(0.60, 0.50),
        25: hidden(0.50, 0.70),
        26: hidden(0.60, 0.70),
        27: hidden(0.50, 0.90),
        28: hidden(0.60, 0.90),
      };
      final bottomFrame = {
        11: hidden(0.60, 0.40),
        12: hidden(0.70, 0.40),
        23: hidden(0.60, 0.65),
        24: hidden(0.70, 0.65),
        25: hidden(0.40, 0.65),
        26: hidden(0.50, 0.65),
        27: hidden(0.40, 0.90),
        28: hidden(0.50, 0.90),
      };

      detector.processFrame(topFrame, 0.0);
      detector.processFrame(bottomFrame, 1.0);
      detector.processFrame(topFrame, 2.0);

      expect(detector.repCount, 0);
    });

    test('SquatDetector counts with only the right leg measured', () {
      final detector = SquatDetector();

      final topFrame = {
        12: const Point3D(0.60, 0.20, 0.0),
        24: const Point3D(0.60, 0.50, 0.0),
        26: const Point3D(0.60, 0.70, 0.0),
        28: const Point3D(0.60, 0.90, 0.0),
      };
      final bottomFrame = {
        12: const Point3D(0.70, 0.40, 0.0),
        24: const Point3D(0.70, 0.65, 0.0),
        26: const Point3D(0.50, 0.65, 0.0),
        28: const Point3D(0.50, 0.90, 0.0),
      };

      detector.processFrame(topFrame, 0.0);
      detector.processFrame(bottomFrame, 1.0);
      detector.processFrame(topFrame, 2.0);

      expect(detector.repCount, 1);
    });

    // 2. Push-up Detector
    test('PushUpDetector counts rep on elbow <90° down and >155° up', () {
      final detector = PushUpDetector();

      // Top: Straight arms (elbow 180°)
      final topFrame = {
        11: const Point3D(0.3, 0.3, 0.0),
        13: const Point3D(0.3, 0.5, 0.0), // Elbow between (0.3, 0.3) and (0.3, 0.7) -> 180°
        15: const Point3D(0.3, 0.7, 0.0),
        23: const Point3D(0.6, 0.5, 0.0),
        27: const Point3D(0.9, 0.5, 0.0),
      };

      // Bottom: Chest to ground (elbow bent at ~76° < 90°)
      final bottomFrame = {
        11: const Point3D(0.5, 0.55, 0.0), // Shoulder: v1=(0.2, 0.05)
        13: const Point3D(0.3, 0.50, 0.0), // Elbow vertex -> angle < 90°
        15: const Point3D(0.3, 0.70, 0.0), // Forearm vertical: v2=(0, 0.20)
        23: const Point3D(0.6, 0.50, 0.0),
        27: const Point3D(0.9, 0.50, 0.0),
      };

      detector.processFrame(topFrame, 0.0);
      detector.processFrame(bottomFrame, 1.0);
      detector.processFrame(topFrame, 2.0);

      expect(detector.repCount, equals(1));
    });

    // 3. Lunge Detector
    test('LungeDetector detects 80°–105° depth rep', () {
      final detector = LungeDetector();

      // Top: Standing straight (knee 180°)
      final topFrame = {
        11: const Point3D(0.5, 0.2, 0.0),
        12: const Point3D(0.5, 0.2, 0.0),
        23: const Point3D(0.45, 0.5, 0.0),
        24: const Point3D(0.55, 0.5, 0.0),
        25: const Point3D(0.45, 0.7, 0.0), // 180° straight leg
        26: const Point3D(0.55, 0.7, 0.0),
        27: const Point3D(0.45, 0.9, 0.0),
        28: const Point3D(0.55, 0.9, 0.0),
      };

      // Bottom: Front knee bent at exact 90° (thigh horizontal, shin vertical)
      final bottomFrame = {
        11: const Point3D(0.5, 0.3, 0.0),
        12: const Point3D(0.5, 0.3, 0.0),
        23: const Point3D(0.50, 0.70, 0.0), // Hip dropped level with knee
        24: const Point3D(0.65, 0.70, 0.0),
        25: const Point3D(0.30, 0.70, 0.0), // Knee vertex: v1=(0.2, 0), v2=(0, 0.2) -> 90°
        26: const Point3D(0.65, 0.80, 0.0),
        27: const Point3D(0.30, 0.90, 0.0),
        28: const Point3D(0.85, 0.90, 0.0),
      };

      detector.processFrame(topFrame, 0.0);
      detector.processFrame(bottomFrame, 1.0);
      detector.processFrame(topFrame, 2.0);

      expect(detector.repCount, equals(1));
    });

    // 4. Plank Detector
    test('PlankDetector accumulates hold seconds during 165°–185° alignment', () {
      final detector = PlankDetector();

      // Perfectly aligned plank (straight line 180°)
      final alignedFrame = {
        11: const Point3D(0.2, 0.5, 0.0),
        23: const Point3D(0.5, 0.5, 0.0),
        27: const Point3D(0.8, 0.5, 0.0),
      };

      detector.processFrame(alignedFrame, 0.0);
      final state1 = detector.processFrame(alignedFrame, 1.0);
      expect(state1.isHolding, isTrue);
      expect(detector.holdSeconds, greaterThan(0.5));
    });

    // 5. Jumping Jacks Detector
    test('JumpingJacksDetector counts rep when arms >145° & ankle spread >1.4x', () {
      final detector = JumpingJacksDetector();

      // Neutral standing frame (arms at sides, feet together)
      final neutralFrame = {
        11: const Point3D(0.4, 0.3, 0.0),
        12: const Point3D(0.6, 0.3, 0.0),
        15: const Point3D(0.4, 0.6, 0.0), // Arm angle ~18°
        16: const Point3D(0.6, 0.6, 0.0),
        23: const Point3D(0.45, 0.5, 0.0),
        24: const Point3D(0.55, 0.5, 0.0),
        27: const Point3D(0.45, 0.9, 0.0),
        28: const Point3D(0.55, 0.9, 0.0),
      };

      // Open jumping jacks frame (arms overhead >145°, ankles spread wide)
      final openFrame = {
        11: const Point3D(0.4, 0.3, 0.0),
        12: const Point3D(0.6, 0.3, 0.0),
        15: const Point3D(0.4, 0.05, 0.0), // Arms up high >155°
        16: const Point3D(0.6, 0.05, 0.0),
        23: const Point3D(0.45, 0.5, 0.0),
        24: const Point3D(0.55, 0.5, 0.0),
        27: const Point3D(0.25, 0.9, 0.0), // Wide spread
        28: const Point3D(0.75, 0.9, 0.0),
      };

      detector.processFrame(neutralFrame, 0.0);
      detector.processFrame(openFrame, 0.5);
      detector.processFrame(neutralFrame, 1.0);

      expect(detector.repCount, equals(1));
    });

    // 6. Warrior II Detector
    test('WarriorIiDetector validates front knee 85°–105° and horizontal arms', () {
      final detector = WarriorIiDetector();

      final warriorFrame = {
        11: const Point3D(0.4, 0.3, 0.0),
        12: const Point3D(0.6, 0.3, 0.0),
        15: const Point3D(0.1, 0.3, 0.0), // Horizontal arm left
        16: const Point3D(0.9, 0.3, 0.0), // Horizontal arm right
        23: const Point3D(0.45, 0.5, 0.0),
        24: const Point3D(0.55, 0.5, 0.0),
        25: const Point3D(0.30, 0.50, 0.0), // Front knee exact 90° (thigh horizontal)
        26: const Point3D(0.70, 0.70, 0.0), // Back leg straight 180°
        27: const Point3D(0.30, 0.80, 0.0), // Shin vertical down
        28: const Point3D(0.85, 0.90, 0.0), // Back foot collinear
      };

      detector.processFrame(warriorFrame, 0.0);
      final state = detector.processFrame(warriorFrame, 1.0);
      expect(state.isHolding, isTrue);
      expect(detector.holdSeconds, greaterThan(0.5));
    });

    // 7. Tree Pose Detector
    test('TreePoseDetector tracks straight standing leg and sway stability', () {
      final detector = TreePoseDetector();

      final treeFrame = {
        23: const Point3D(0.46, 0.5, 0.0),
        24: const Point3D(0.54, 0.5, 0.0),
        25: const Point3D(0.46, 0.7, 0.0), // Straight standing leg (~180°)
        26: const Point3D(0.62, 0.6, 0.0), // Lifted leg bent on inner thigh
        27: const Point3D(0.46, 0.9, 0.0),
        28: const Point3D(0.48, 0.62, 0.0),
      };

      detector.processFrame(treeFrame, 0.0);
      final state = detector.processFrame(treeFrame, 1.0);
      expect(state.isHolding, isTrue);
      expect(detector.swayStabilityScore, greaterThan(75.0));
    });
  });
}
