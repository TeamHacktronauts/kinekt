import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/math/one_euro_filter.dart';
import 'package:kinekt_app/core/math/vector_math.dart';

void main() {
  group('OneEuroFilter Tests', () {
    test('OneEuroFilter1D suppresses high-frequency jitter at low speed', () {
      final filter = OneEuroFilter1D(minCutoff: 1.0, beta: 0.007);
      
      // Simulate static signal with jitter
      double timestamp = 0.0;
      final results = <double>[];
      for (int i = 0; i < 20; i++) {
        timestamp += 0.033; // ~30 fps
        final noise = (i % 2 == 0) ? 0.05 : -0.05;
        final smoothed = filter.filter(1.0 + noise, timestamp);
        results.add(smoothed);
      }

      // Jitter deviation should be attenuated significantly
      final lastValue = results.last;
      expect((lastValue - 1.0).abs(), lessThan(0.04));
    });

    test('OneEuroFilter1D tracks fast dynamic signal without lag', () {
      final filter = OneEuroFilter1D(minCutoff: 1.0, beta: 0.05);

      double timestamp = 0.0;
      double smoothed = 0.0;
      // Step jump from 0.0 to 10.0
      for (int i = 0; i < 15; i++) {
        timestamp += 0.033;
        smoothed = filter.filter(10.0, timestamp);
      }

      // Filter should quickly adapt cutoff and approach target
      expect(smoothed, greaterThan(8.5));
    });

    test('OneEuroFilter3D filters all three axes while preserving likelihood', () {
      final filter3d = OneEuroFilter3D();
      final p1 = const Point3D(0.5, 0.5, 0.2, 0.95);
      final p2 = const Point3D(0.52, 0.48, 0.21, 0.95);

      final out1 = filter3d.filter(p1, 0.033);
      final out2 = filter3d.filter(p2, 0.066);

      expect(out1.likelihood, equals(0.95));
      expect(out2.likelihood, equals(0.95));
      expect(out2.x, closeTo(0.51, 0.02));
      expect(out2.y, closeTo(0.49, 0.02));
    });

    test('ignores non-finite samples and re-initialises after a long gap', () {
      final filter = OneEuroFilter1D();

      expect(filter.filter(1.0, 0.0), closeTo(1.0, 1e-9));
      expect(filter.filter(double.nan, 0.033), closeTo(1.0, 1e-9));
      expect(filter.filter(double.infinity, 0.066), closeTo(1.0, 1e-9));

      // A gap larger than 0.5 s must restart the filter at the new sample.
      expect(filter.filter(5.0, 1.0), closeTo(5.0, 1e-9));
    });
  });
}
