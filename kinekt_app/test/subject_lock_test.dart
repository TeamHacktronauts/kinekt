import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/math/subject_lock.dart';
import 'package:kinekt_app/core/math/vector_math.dart';

BoundingBox _box(double cx, double cy, {double r = 0.1}) => BoundingBox(
      minX: cx - r,
      minY: cy - r,
      maxX: cx + r,
      maxY: cy + r,
    );

Point3D _centroid(double x, double y) => Point3D(x, y, 0.0);

void main() {
  group('SubjectLock', () {
    test('locks onto the first candidate', () {
      final lock = SubjectLock();
      final decision = lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5), 0.9, null);

      expect(decision, SubjectLockDecision.accept);
      expect(lock.isLocked, isTrue);
      expect(lock.centroid, isNotNull);
    });

    test('accepts small, plausible motion', () {
      final lock = SubjectLock();
      lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5), 0.9, null);

      final decision = lock.verify(_centroid(0.54, 0.52), _box(0.54, 0.52), 0.9, 0.033);

      expect(decision, SubjectLockDecision.accept);
    });

    test('rejects a distant subject with no box overlap', () {
      final lock = SubjectLock();
      lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5), 0.9, null);

      final decision = lock.verify(_centroid(0.9, 0.5), _box(0.9, 0.5), 0.9, 0.033);

      expect(decision, SubjectLockDecision.reject);
    });

    test('deliberately re-locks after maxLostFrames', () {
      final lock = SubjectLock(maxLostFrames: 12);
      lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5), 0.9, null);

      var decision = SubjectLockDecision.reject;
      for (var i = 0; i < 12; i++) {
        decision = lock.verify(_centroid(0.9, 0.5), _box(0.9, 0.5), 0.9, 0.033);
      }

      expect(decision, SubjectLockDecision.relock);
      expect(lock.centroid!.x, closeTo(0.9, 1e-6));
    });

    test('rejects a low-confidence candidate', () {
      final lock = SubjectLock();
      lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5), 0.9, null);

      final decision = lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5), 0.1, 0.033);

      expect(decision, SubjectLockDecision.reject);
    });

    test('velocity prediction keeps fast but continuous motion locked', () {
      final lock = SubjectLock();
      lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5), 0.9, null);
      lock.verify(_centroid(0.6, 0.5), _box(0.6, 0.5), 0.9, 0.033);

      final decision = lock.verify(_centroid(0.75, 0.5), _box(0.75, 0.5), 0.9, 0.033);

      expect(decision, SubjectLockDecision.accept);
    });

    test('rejects a background passerby with significantly smaller bounding box', () {
      final lock = SubjectLock();
      // Primary subject locked with radius 0.20 (area = 0.16)
      lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5, r: 0.20), 0.9, null);

      // Passerby passing in background near same centroid with radius 0.06 (area = 0.0144 -> 9% area)
      final passerbyDecision = lock.verify(
        _centroid(0.52, 0.51),
        _box(0.52, 0.51, r: 0.06),
        0.9,
        0.033,
      );

      expect(passerbyDecision, SubjectLockDecision.reject);
    });

    test('reset clears the lock', () {
      final lock = SubjectLock();
      lock.verify(_centroid(0.5, 0.5), _box(0.5, 0.5), 0.9, null);
      lock.reset();

      expect(lock.isLocked, isFalse);
      expect(lock.centroid, isNull);
    });
  });

  group('BoundingBox', () {
    test('computes IoU and unit-frame containment', () {
      final inside = BoundingBox(minX: 0.25, minY: 0.25, maxX: 0.75, maxY: 0.75);
      final same = BoundingBox(minX: 0.25, minY: 0.25, maxX: 0.75, maxY: 0.75);
      final shifted = BoundingBox(minX: 0.75, minY: 0.25, maxX: 1.25, maxY: 0.75);

      expect(inside.calculateIoU(same), closeTo(1.0, 1e-9));
      expect(inside.calculateIoU(shifted), closeTo(0.0, 1e-9));
      // Half of the shifted box is outside the frame.
      expect(shifted.containmentInUnitFrame(), closeTo(0.5, 1e-9));
    });
  });
}
