import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:camera/camera.dart';
import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:kinekt_app/core/math/nv21_converter.dart';

void main() {
  group('Nv21Converter Tests', () {
    test('Correctly converts 4x4 YUV420 image to NV21 format', () {
      const width = 4;
      const height = 4;

      // 16 Y bytes
      final yBytes = Uint8List.fromList(List.generate(16, (i) => 10 + i));
      // 4 U bytes
      final uBytes = Uint8List.fromList([100, 101, 102, 103]);
      // 4 V bytes
      final vBytes = Uint8List.fromList([200, 201, 202, 203]);

      final mockImage = CameraImage.fromPlatformInterface(
        CameraImageData(
          format: const CameraImageFormat(
            ImageFormatGroup.yuv420,
            raw: 35,
          ),
          height: height,
          width: width,
          planes: [
            CameraImagePlane(
              bytes: yBytes,
              bytesPerRow: width,
              bytesPerPixel: 1,
            ),
            CameraImagePlane(
              bytes: uBytes,
              bytesPerRow: width ~/ 2,
              bytesPerPixel: 1,
            ),
            CameraImagePlane(
              bytes: vBytes,
              bytesPerRow: width ~/ 2,
              bytesPerPixel: 1,
            ),
          ],
        ),
      );

      final nv21 = Nv21Converter.yuv420ToNv21(mockImage);

      // Expected size: 16 (Y) + 8 (interleaved V/U) = 24 bytes
      expect(nv21.length, equals(24));

      // Check Y bytes
      for (int i = 0; i < 16; i++) {
        expect(nv21[i], equals(10 + i));
      }

      // Check interleaved V, U bytes (NV21 format: V comes first, then U)
      expect(nv21[16], equals(200)); // V0
      expect(nv21[17], equals(100)); // U0
      expect(nv21[18], equals(201)); // V1
      expect(nv21[19], equals(101)); // U1
      expect(nv21[20], equals(202)); // V2
      expect(nv21[21], equals(102)); // U2
      expect(nv21[22], equals(203)); // V3
      expect(nv21[23], equals(103)); // U3
    });
  });
}
