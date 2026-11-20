import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/math/pose_coordinates.dart';
import 'package:kinekt_app/core/math/vector_math.dart';

void main() {
  group('PoseCoordinateSpace', () {
    test('swaps dimensions for 90/270 degree rotations', () {
      final space0 = PoseCoordinateSpace.fromPixels(
        bufferWidth: 640,
        bufferHeight: 480,
        rotationDegrees: 0,
        isFrontCamera: false,
      );
      expect(space0.width, 640);
      expect(space0.height, 480);

      for (final rotation in [90, 270]) {
        final space = PoseCoordinateSpace.fromPixels(
          bufferWidth: 640,
          bufferHeight: 480,
          rotationDegrees: rotation,
          isFrontCamera: false,
        );
        expect(space.width, 480, reason: 'rotation $rotation');
        expect(space.height, 640, reason: 'rotation $rotation');
      }
    });

    test('uses a single isotropic scale of max(width, height)', () {
      final space = PoseCoordinateSpace.fromPixels(
        bufferWidth: 640,
        bufferHeight: 480,
        rotationDegrees: 0,
        isFrontCamera: false,
      );
      expect(space.scale, 640);

      final tiny = PoseCoordinateSpace.fromPixels(
        bufferWidth: 0,
        bufferHeight: 0,
        rotationDegrees: 0,
        isFrontCamera: false,
      );
      expect(tiny.scale, 1.0);
    });

    test('applies the Android front-camera mirror rule', () {
      bool mirror(int rotation, bool front) => PoseCoordinateSpace.fromPixels(
            bufferWidth: 480,
            bufferHeight: 640,
            rotationDegrees: rotation,
            isFrontCamera: front,
          ).mirrorX;

      expect(mirror(0, true), isTrue);
      expect(mirror(0, false), isFalse);
      expect(mirror(180, true), isTrue);
      expect(mirror(180, false), isFalse);
      expect(mirror(90, true), isFalse);
      expect(mirror(90, false), isFalse);
      expect(mirror(270, true), isTrue);
      expect(mirror(270, false), isTrue);
    });

    test('mirrors x before normalizing', () {
      final space = PoseCoordinateSpace.fromPixels(
        bufferWidth: 480,
        bufferHeight: 640,
        rotationDegrees: 270,
        isFrontCamera: true,
      );
      // Rotated width is 640, so mirror is width - x.
      final point = space.normalize(x: 100, y: 200, z: 0, likelihood: 0.9);
      expect(point.x, closeTo((640 - 100) / 640, 1e-9));
      expect(point.y, closeTo(200 / 640, 1e-9));
    });

    test('isotropic scaling preserves joint angles', () {
      final space = PoseCoordinateSpace.fromPixels(
        bufferWidth: 480,
        bufferHeight: 640,
        rotationDegrees: 90,
        isFrontCamera: false,
      );

      // Exact right angle in pixel space.
      final hip = space.normalize(x: 100, y: 100, z: 0, likelihood: 1);
      final knee = space.normalize(x: 100, y: 200, z: 0, likelihood: 1);
      final ankle = space.normalize(x: 200, y: 200, z: 0, likelihood: 1);

      expect(
        VectorMath.calculateAngle(hip, knee, ankle),
        closeTo(90.0, 1e-6),
      );
    });

    test('maps normalized coordinates back to the capture pixels', () {
      final space = PoseCoordinateSpace.fromPixels(
        bufferWidth: 480,
        bufferHeight: 640,
        rotationDegrees: 90,
        isFrontCamera: false,
      );

      final point = space.normalize(x: 320, y: 240, z: 0, likelihood: 1);
      expect(
        space.mapXToCanvas(point.x, space.width),
        closeTo(320, 1e-6),
      );
      expect(
        space.mapYToCanvas(point.y, space.height),
        closeTo(240, 1e-6),
      );
    });

    test('canvasSizeForHeight preserves the rotated aspect ratio', () {
      final space = PoseCoordinateSpace.fromPixels(
        bufferWidth: 640,
        bufferHeight: 480,
        rotationDegrees: 90,
        isFrontCamera: false,
      );
      final size = space.canvasSizeForHeight(800);
      expect(size.height, 800);
      expect(size.width, closeTo(800 * space.width / space.height, 1e-9));
    });
  });
}
