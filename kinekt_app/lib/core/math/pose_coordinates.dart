import 'dart:ui' show Size;

import 'vector_math.dart';

/// Describes the rotated image space used by ML Kit and converts raw landmark
/// pixel coordinates into the isotropic normalized space used by the tracker.
///
/// ML Kit returns landmark x/y in the *rotated* image coordinate system (the
/// coordinate system obtained after applying the sensor/device rotation to the
/// raw camera buffer). This mirrors the official `google_ml_kit_flutter` example
/// coordinate translator. The conversion is therefore:
///
/// * select the rotated width/height from the buffer size + rotation,
/// * mirror x when the front camera requires it (Android rule),
/// * divide x, y and z by a single isotropic scale.
///
/// Keeping a single scale preserves angles; dividing z by the same scale makes
/// depth comparable to x/y (ML Kit reports z in image pixels).
class PoseCoordinateSpace {
  /// Rotated image width in pixels.
  final double width;

  /// Rotated image height in pixels.
  final double height;

  /// True when x must be mirrored for the active camera/rotation combination.
  final bool mirrorX;

  /// Isotropic normalization factor: `max(width, height)`, or 1 for unknown.
  final double scale;

  const PoseCoordinateSpace({
    required this.width,
    required this.height,
    required this.mirrorX,
  }) : scale = (width > 0 && height > 0) ? (width > height ? width : height) : 1.0;

  /// Builds a coordinate space from the raw camera buffer size and the
  /// rotation compensation passed to `InputImageMetadata`.
  ///
  /// [rotationDegrees] must be one of 0, 90, 180 or 270.
  factory PoseCoordinateSpace.fromPixels({
    required double bufferWidth,
    required double bufferHeight,
    required int rotationDegrees,
    required bool isFrontCamera,
  }) {
    final safeBufferWidth = bufferWidth > 0 ? bufferWidth : 1.0;
    final safeBufferHeight = bufferHeight > 0 ? bufferHeight : 1.0;
    final swapped = rotationDegrees == 90 || rotationDegrees == 270;
    final rotatedWidth = swapped ? safeBufferHeight : safeBufferWidth;
    final rotatedHeight = swapped ? safeBufferWidth : safeBufferHeight;

    // Android mirror rule from the official example:
    //   rotation  90 -> no mirror
    //   rotation 270 -> mirror
    //   rotation   0 / 180 -> mirror only for the front camera
    final bool mirror = rotationDegrees == 270 ||
        ((rotationDegrees == 0 || rotationDegrees == 180) && isFrontCamera);

    return PoseCoordinateSpace(
      width: rotatedWidth,
      height: rotatedHeight,
      mirrorX: mirror,
    );
  }

  /// Converts a raw ML Kit landmark (rotated pixel space) to the isotropic
  /// normalized space.
  Point3D normalize({
    required double x,
    required double y,
    required double z,
    required double likelihood,
  }) {
    final nx = mirrorX ? width - x : x;
    return Point3D(nx / scale, y / scale, z / scale, likelihood);
  }

  /// Converts a normalized x coordinate back to a canvas pixel coordinate.
  double mapXToCanvas(double normalizedX, double canvasWidth) =>
      normalizedX * canvasWidth * (scale / width);

  /// Converts a normalized y coordinate back to a canvas pixel coordinate.
  double mapYToCanvas(double normalizedY, double canvasHeight) =>
      normalizedY * canvasHeight * (scale / height);

  /// Canvas size that preserves the rotated image aspect ratio.
  Size canvasSizeForHeight(double canvasHeight) {
    if (height <= 0) return Size(canvasHeight, canvasHeight);
    return Size(canvasHeight * width / height, canvasHeight);
  }
}
