import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/math/landmark_tracker.dart';
import 'package:kinekt_app/core/math/vector_math.dart';

Point3D _point(double x, double y, {double likelihood = 0.95}) =>
    Point3D(x, y, 0.0, likelihood);

void main() {
  group('LandmarkTracker', () {
    test('first measured sample is visible', () {
      final tracker = LandmarkTracker(index: 23);
      final out = tracker.update(_point(0.5, 0.5), 0.0);

      expect(out.visible, isTrue);
      expect(out.likelihood, greaterThan(0.5));
      expect(tracker.isInitialized, isTrue);
      expect(out.x, closeTo(0.5, 1e-9));
    });

    test('low in-frame likelihood never becomes visible', () {
      final tracker = LandmarkTracker(index: 23);
      final out = tracker.update(_point(0.5, 0.5, likelihood: 0.1), 0.0);

      expect(out.visible, isFalse);
    });

    test('suppresses high-frequency jitter while tracking', () {
      final tracker = LandmarkTracker(index: 25);
      final outputs = <double>[];
      var t = 0.0;

      for (var i = 0; i < 50; i++) {
        final jitter = (i.isEven ? 0.02 : -0.02);
        final out = tracker.update(_point(0.5 + jitter, 0.5), t);
        outputs.add(out.x);
        t += 0.033;
      }

      final tail = outputs.sublist(outputs.length - 10);
      final spread = tail.reduce((a, b) => a > b ? a : b) -
          tail.reduce((a, b) => a < b ? a : b);
      expect(spread, lessThan(0.04));
      expect(outputs.every((v) => v.isFinite), isTrue);
    });

    test('rejects an implausible single-frame jump', () {
      final tracker = LandmarkTracker(index: 23);
      tracker.update(_point(0.5, 0.5), 0.0);

      final out = tracker.update(_point(0.95, 0.5), 0.033);

      expect(out.visible, isFalse);
      expect(out.x, lessThan(0.6), reason: 'must not snap to the outlier');
    });

    test('re-acquires a new position after several stable frames', () {
      final tracker = LandmarkTracker(index: 23);
      tracker.update(_point(0.5, 0.5), 0.0);

      Point3D out = tracker.update(_point(0.95, 0.5), 0.033);
      expect(out.visible, isFalse);

      out = tracker.update(_point(0.95, 0.5), 0.066);
      expect(out.visible, isFalse);

      out = tracker.update(_point(0.95, 0.5), 0.099);
      expect(out.visible, isTrue);
      expect(out.x, closeTo(0.95, 1e-6));
    });

    test('coasting marks the sample invisible and decays likelihood', () {
      final tracker = LandmarkTracker(index: 23);
      final first = tracker.update(_point(0.4, 0.4), 0.0);
      tracker.update(_point(0.41, 0.4), 0.033);

      final coasted = tracker.coast(0.066);

      expect(coasted.visible, isFalse);
      expect(coasted.likelihood, lessThan(first.likelihood));
    });

    test('low-likelihood (out-of-frame) samples coast instead of jumping', () {
      final tracker = LandmarkTracker(index: 27);
      tracker.update(_point(0.5, 0.8), 0.0);

      final out = tracker.update(_point(0.9, 1.4, likelihood: 0.05), 0.033);

      expect(out.visible, isFalse);
      expect(out.y, lessThan(1.0));
    });

    test('a long gap re-initialises instead of dragging stale state', () {
      final tracker = LandmarkTracker(index: 23);
      tracker.update(_point(0.5, 0.5), 0.0);

      final out = tracker.update(_point(0.7, 0.6), 1.0);

      expect(out.visible, isTrue);
      expect(out.x, closeTo(0.7, 1e-9));
      expect(out.y, closeTo(0.6, 1e-9));
    });

    test('non-finite samples never corrupt the estimate', () {
      final tracker = LandmarkTracker(index: 23);
      tracker.update(_point(0.5, 0.5), 0.0);

      final out = tracker.update(
        const Point3D(double.nan, 0.5, 0.0, 0.9),
        0.033,
      );

      expect(out.isFinite, isTrue);
      expect(out.visible, isFalse);
    });
  });
}
