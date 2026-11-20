import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/math/skeletal_rigidity.dart';
import 'package:kinekt_app/core/math/vector_math.dart';

void main() {
  group('SkeletalRigiditySolver Tests', () {
    test('preserves valid, proportional bone lengths', () {
      final solver = SkeletalRigiditySolver();

      // Left shoulder and left elbow forming a valid upper arm
      final p11 = const Point3D(0.4, 0.3, 0.0, 0.9, true);
      final p13 = const Point3D(0.4, 0.5, 0.0, 0.9, true);

      final input = {11: p11, 13: p13};
      final out1 = solver.apply(input);

      expect(out1[11]!.y, equals(0.3));
      expect(out1[13]!.y, equals(0.5));
    });

    test('softly restrains sudden anomalous bone elongation', () {
      final solver = SkeletalRigiditySolver();

      final p11 = const Point3D(0.4, 0.3, 0.0, 0.95, true);
      final p13 = const Point3D(0.4, 0.5, 0.0, 0.95, true); // length = 0.20

      // Train solver on stable initial length
      for (int i = 0; i < 5; i++) {
        solver.apply({11: p11, 13: p13});
      }

      // Sudden optical glitch jumps elbow down to 0.70 (length = 0.40 -> 200% stretch)
      final p13Stretched = const Point3D(0.4, 0.7, 0.0, 0.95, true);
      final out = solver.apply({11: p11, 13: p13Stretched});

      // Child joint should be softly pulled back toward nominal length
      expect(out[13]!.y, lessThan(0.65));
      expect(out[13]!.x, equals(0.4));
    });

    test('reset clears internal nominal bone length cache', () {
      final solver = SkeletalRigiditySolver();
      final p11 = const Point3D(0.4, 0.3, 0.0, 0.95, true);
      final p13 = const Point3D(0.4, 0.5, 0.0, 0.95, true);

      solver.apply({11: p11, 13: p13});
      solver.reset();

      // After reset, a new body size should be accepted as baseline without restraint
      final p11New = const Point3D(0.3, 0.2, 0.0, 0.95, true);
      final p13New = const Point3D(0.3, 0.6, 0.0, 0.95, true); // length = 0.40

      final out = solver.apply({11: p11New, 13: p13New});
      expect(out[13]!.y, closeTo(0.6, 1e-6));
    });
  });
}
