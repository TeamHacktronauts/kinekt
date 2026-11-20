import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/math/vector_math.dart';

void main() {
  group('VectorMath Biomechanical Tests', () {
    test('calculateAngle computes exact 90-degree right angle', () {
      const a = Point3D(0.0, 1.0, 0.0);
      const b = Point3D(0.0, 0.0, 0.0);
      const c = Point3D(1.0, 0.0, 0.0);

      final angle = VectorMath.calculateAngle(a, b, c);
      expect(angle, closeTo(90.0, 0.001));
    });

    test('calculateAngle computes exact 180-degree straight angle', () {
      const a = Point3D(-1.0, 0.0, 0.0);
      const b = Point3D(0.0, 0.0, 0.0);
      const c = Point3D(1.0, 0.0, 0.0);

      final angle = VectorMath.calculateAngle(a, b, c);
      expect(angle, closeTo(180.0, 0.001));
    });

    test('calculateAngle computes 60-degree acute angle in equilateral triangle', () {
      const a = Point3D(1.0, 0.0, 0.0);
      const b = Point3D(0.0, 0.0, 0.0);
      const c = Point3D(0.5, 0.866025, 0.0); // cos(60) = 0.5, sin(60) ≈ 0.866

      final angle = VectorMath.calculateAngle(a, b, c);
      expect(angle, closeTo(60.0, 0.01));
    });

    test('calculateTrunkLean correctly determines vertical vs leaned posture', () {
      // Strictly upright: shoulder directly above hip
      const shoulderUpright = Point3D(0.5, 0.2, 0.0);
      const hip = Point3D(0.5, 0.5, 0.0);
      final uprightLean = VectorMath.calculateTrunkLean(shoulderUpright, hip);
      expect(uprightLean, closeTo(0.0, 0.001));

      // 45-degree forward lean
      const shoulderLeaned = Point3D(0.8, 0.2, 0.0);
      final leanedAngle = VectorMath.calculateTrunkLean(shoulderLeaned, hip);
      expect(leanedAngle, closeTo(45.0, 0.1));
    });

    test('calculateKneeValgus measures inward drift angle', () {
      // Perfectly aligned leg
      const hip = Point3D(0.5, 0.5, 0.0);
      const kneeAligned = Point3D(0.5, 0.7, 0.0);
      const ankle = Point3D(0.5, 0.9, 0.0);

      final valgusNeutral = VectorMath.calculateKneeValgus(hip, kneeAligned, ankle);
      expect(valgusNeutral, closeTo(0.0, 0.01));

      // Knee caved inward medially
      const kneeCollapsed = Point3D(0.45, 0.7, 0.0);
      final valgusCaved = VectorMath.calculateKneeValgus(hip, kneeCollapsed, ankle);
      expect(valgusCaved, greaterThan(10.0));
    });

    test('calculateSignedSpineAngle distinguishes between sag and pike', () {
      const shoulder = Point3D(0.2, 0.5, 0.0);
      const ankle = Point3D(0.8, 0.5, 0.0);

      // Aligned spine at y=0.5
      const hipAligned = Point3D(0.5, 0.5, 0.0);
      expect(
        VectorMath.calculateSignedSpineAngle(shoulder, hipAligned, ankle),
        closeTo(180.0, 0.01),
      );

      // Sagging hip: y=0.6 (physically lower toward floor in +Y down coords)
      const hipSagging = Point3D(0.5, 0.6, 0.0);
      final sagAngle = VectorMath.calculateSignedSpineAngle(shoulder, hipSagging, ankle);
      expect(sagAngle, lessThan(170.0));

      // Piking hip: y=0.4 (physically higher toward ceiling)
      const hipPiking = Point3D(0.5, 0.4, 0.0);
      final pikeAngle = VectorMath.calculateSignedSpineAngle(shoulder, hipPiking, ankle);
      expect(pikeAngle, greaterThan(190.0));
    });

    test('allReliable requires measured, confident landmarks', () {
      expect(
        VectorMath.allReliable([const Point3D(0, 0, 0, 0.9, true)]),
        isTrue,
      );
      expect(
        VectorMath.allReliable([const Point3D(0, 0, 0, 0.2, true)]),
        isFalse,
      );
      expect(
        VectorMath.allReliable([const Point3D(0, 0, 0, 0.9, false)]),
        isFalse,
      );
      expect(VectorMath.allReliable([null]), isFalse);
      expect(
        VectorMath.allReliable([
          const Point3D(0, 0, 0, 0.9, true),
          const Point3D(0, 0, 0, 0.2, true),
        ]),
        isFalse,
      );
    });
  });
}
