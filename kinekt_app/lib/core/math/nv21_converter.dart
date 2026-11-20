import 'dart:typed_data';
import 'package:camera/camera.dart';

/// Converts multi-plane camera frames to contiguous NV21 buffers for Google ML Kit.
/// Invariant: 0 bytes ever written to disk or network (volatile RAM only).
class Nv21Converter {
  /// Converts a multi-plane YUV_420_888 CameraImage into a contiguous NV21 byte buffer
  /// required by Google ML Kit on Android.
  static Uint8List yuv420ToNv21(CameraImage image) {
    if (image.planes.isEmpty) {
      return Uint8List(0);
    }

    if (image.planes.length == 1) {
      return image.planes[0].bytes;
    }

    final int width = image.width;
    final int height = image.height;
    final Plane yPlane = image.planes[0];
    final Plane uPlane = image.planes[1];
    final Plane vPlane = image.planes[2];

    final Uint8List yBuffer = yPlane.bytes;
    final Uint8List uBuffer = uPlane.bytes;
    final Uint8List vBuffer = vPlane.bytes;

    final int numPixels = (width * height * 1.5).toInt();
    final Uint8List nv21 = Uint8List(numPixels);

    final int yRowStride = yPlane.bytesPerRow;
    final int yPixelStride = yPlane.bytesPerPixel ?? 1;

    // Fast copy for contiguous Y plane when stride matches width
    if (yPixelStride == 1 && yRowStride == width && yBuffer.length >= width * height) {
      nv21.setRange(0, width * height, yBuffer);
    } else {
      int idY = 0;
      for (int y = 0; y < height; ++y) {
        final int yOffset = y * yRowStride;
        for (int x = 0; x < width; ++x) {
          final int index = yOffset + x * yPixelStride;
          if (index < yBuffer.length && idY < nv21.length) {
            nv21[idY++] = yBuffer[index];
          }
        }
      }
    }

    // Interleave V and U for NV21 layout (YYYY... VUVUVU...)
    int idUV = width * height;
    final int uvWidth = width ~/ 2;
    final int uvHeight = height ~/ 2;
    final int uRowStride = uPlane.bytesPerRow;
    final int vRowStride = vPlane.bytesPerRow;
    final int uPixelStride = uPlane.bytesPerPixel ?? 1;
    final int vPixelStride = vPlane.bytesPerPixel ?? 1;

    for (int y = 0; y < uvHeight; ++y) {
      final int uRowStart = y * uRowStride;
      final int vRowStart = y * vRowStride;
      for (int x = 0; x < uvWidth; ++x) {
        final int uIndex = uRowStart + x * uPixelStride;
        final int vIndex = vRowStart + x * vPixelStride;
        if (vIndex < vBuffer.length && uIndex < uBuffer.length && idUV + 1 < nv21.length) {
          nv21[idUV++] = vBuffer[vIndex]; // V first in NV21
          nv21[idUV++] = uBuffer[uIndex]; // U second in NV21
        }
      }
    }

    return nv21;
  }
}
