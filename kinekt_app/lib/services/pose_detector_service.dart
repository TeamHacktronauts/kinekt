import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' show Size;

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../core/math/landmark_tracker.dart';
import '../core/math/pose_coordinates.dart';
import '../core/math/skeletal_rigidity.dart';
import '../core/math/subject_lock.dart';
import '../core/math/vector_math.dart';

/// Outcome of a single pose-detection frame.
enum PoseFrameStatus {
  /// Landmarks were measured and the subject lock accepted them.
  ok,

  /// No pose was returned by ML Kit for this frame.
  noSubject,

  /// A pose was returned but the core landmarks are not reliable enough.
  lowConfidence,

  /// A pose was returned but it belongs to a different subject.
  subjectRejected,

  /// The detector was already busy; the caller must drop this frame.
  busy,
}

/// Result of processing one camera frame entirely in volatile RAM.
///
/// Zero bytes of image data are retained; only numeric landmark coordinates
/// and quality scores survive this object.
class PoseFrameResult {
  final Map<int, Point3D> landmarks;

  final PoseFrameStatus status;

  final bool hasSubject;

  /// True when the core joints used for biomechanics are reliable enough.
  final bool isConfidenceAdequate;

  /// Mean in-frame likelihood across all tracked landmarks.
  final double averageConfidence;

  /// Human-readable framing / tracking cue for the HUD.
  final String framingMessage;

  /// Rotated image size (pixels) used for this frame.
  final Size imageSize;

  /// Isotropic normalization scale (`max(imageWidth, imageHeight)`).
  final double scale;

  /// Number of landmarks that were actually measured this frame.
  final int visibleLandmarkCount;

  const PoseFrameResult({
    required this.landmarks,
    this.status = PoseFrameStatus.ok,
    this.hasSubject = false,
    this.isConfidenceAdequate = true,
    this.averageConfidence = 1.0,
    this.framingMessage = '',
    this.imageSize = const Size(1, 1),
    this.scale = 1.0,
    this.visibleLandmarkCount = 0,
  });
}

/// BlazePose 33-landmark detection pipeline.
///
/// Layers, in order:
///  1. ML Kit base model in STREAM_MODE (tracks the most prominent person).
///  2. Coordinate normalization into an isotropic rotated-image space.
///  3. Per-landmark visibility hysteresis + innovation gating + One-Euro
///     smoothing with velocity prediction during occlusion.
///  4. Primary subject lock with velocity prediction and deliberate re-lock.
///  5. Core-joint confidence / framing gate.
class PoseDetectorService {
  PoseDetector? _poseDetector;
  final Map<int, LandmarkTracker> _trackers = {};
  final SubjectLock _subjectLock = SubjectLock();
  final SkeletalRigiditySolver _rigiditySolver = SkeletalRigiditySolver();

  bool _isProcessing = false;

  static const double _defaultFrameDt = 1.0 / 30.0;
  static const int _maxNoPoseFrames = 45; // ~1.5 s at 30 fps
  static const int _minCoreVisible = 4;
  static const double _minCoreLikelihood = 0.55;

  /// Shoulders, hips and knees: the joints required by every exercise.
  static const List<int> _coreIndices = [11, 12, 23, 24, 25, 26];
  static const List<int> _torsoIndices = [11, 12, 23, 24];

  double? _lastTimestamp;
  double? _lastProcessedTimestamp;
  int _noPoseFrames = 0;
  PoseCoordinateSpace _space = const PoseCoordinateSpace(
    width: 1,
    height: 1,
    mirrorX: false,
  );

  /// Creates the ML Kit detector. Must be called before [processImage].
  void initialize() {
    if (_poseDetector != null) return;
    _poseDetector = PoseDetector(
      options: PoseDetectorOptions(
        model: PoseDetectionModel.base,
        mode: PoseDetectionMode.stream,
      ),
    );
    _resetTracking();
  }

  /// Processes a camera image in RAM. ZERO bytes ever written to disk/network.
  Future<PoseFrameResult> processImage(
    InputImage inputImage,
    double timestampSeconds, {
    bool isFrontCamera = true,
  }) async {
    final detector = _poseDetector;
    if (detector == null) {
      return _busyResult(PoseFrameStatus.noSubject);
    }
    if (_isProcessing) {
      // Drop the frame; the caller must not re-run exercise logic on a
      // duplicate timestamp.
      return _busyResult(PoseFrameStatus.busy);
    }

    _isProcessing = true;
    final double ts = _monotonicTimestamp(timestampSeconds);
    final double? dt = _computeDt(ts);
    final PoseCoordinateSpace space = _resolveSpace(inputImage, isFrontCamera);
    _space = space;

    try {
      final List<Pose> poses = await detector.processImage(inputImage);

      if (poses.isEmpty) {
        return _handleNoPose(ts, space);
      }

      final Pose pose = _selectPose(poses, space);
      final Map<int, Point3D> raw = _extractRawLandmarks(pose, space);
      if (raw.isEmpty) {
        return _handleNoPose(ts, space);
      }

      _noPoseFrames = 0;
      final SubjectLockDecision decision = _verifySubject(raw, dt);

      if (decision == SubjectLockDecision.reject) {
        final Map<int, Point3D> coasted = _coastAll(ts);
        return _buildResult(
          coasted,
          PoseFrameStatus.subjectRejected,
          'Subject lock tracking...',
          true,
          space,
        );
      }

      if (decision == SubjectLockDecision.relock) {
        // A genuinely new subject was locked. Drop the old temporal state so
        // the new person's joints are not rejected as implausible jumps.
        _trackers.clear();
        _rigiditySolver.reset();
      }

      final Map<int, Point3D> tracked = _updateTrackers(raw, ts);
      final bool adequate = _coreIsAdequate(tracked);
      final PoseFrameStatus status =
          adequate ? PoseFrameStatus.ok : PoseFrameStatus.lowConfidence;
      final String message = _framingMessage(
        tracked,
        rawContainment: _rawContainment(raw),
        status: status,
      );

      return _buildResult(tracked, status, message, true, space);
    } catch (e) {
      // Never surface an exception to the UI loop; coast instead.
      final Map<int, Point3D> coasted = _coastAll(ts);
      return _buildResult(
        coasted,
        PoseFrameStatus.noSubject,
        'Step back into camera view',
        _subjectLock.isLocked,
        space,
      );
    } finally {
      _isProcessing = false;
    }
  }

  /// Strictly pauses and releases ML Kit resources to protect Android RAM.
  void pause() {
    final detector = _poseDetector;
    _poseDetector = null;
    if (detector != null) {
      unawaited(detector.close().catchError((_) {}));
    }
    _resetTracking();
  }

  void dispose() {
    pause();
  }

  // ---------------------------------------------------------------------------
  // Frame handling helpers
  // ---------------------------------------------------------------------------

  PoseFrameResult _handleNoPose(double ts, PoseCoordinateSpace space) {
    _noPoseFrames++;
    if (_noPoseFrames >= _maxNoPoseFrames) {
      _resetTracking();
      return _buildResult(
        const {},
        PoseFrameStatus.noSubject,
        'Step back into camera view',
        false,
        space,
      );
    }
    final Map<int, Point3D> coasted = _coastAll(ts);
    return _buildResult(
      coasted,
      PoseFrameStatus.noSubject,
      'Step back into camera view',
      _subjectLock.isLocked,
      space,
    );
  }

  Pose _selectPose(List<Pose> poses, PoseCoordinateSpace space) {
    if (poses.length == 1) return poses.first;

    final locked = _subjectLock.centroid;
    Pose best = poses.first;
    double bestScore = double.infinity;

    for (final pose in poses) {
      final centroid = _poseTorsoCentroid(pose, space);
      if (locked == null || centroid == null) {
        final score = -_poseAverageLikelihood(pose);
        if (score < bestScore) {
          bestScore = score;
          best = pose;
        }
      } else {
        final score = VectorMath.distance2D(locked, centroid);
        if (score < bestScore) {
          bestScore = score;
          best = pose;
        }
      }
    }
    return best;
  }

  Point3D? _poseTorsoCentroid(Pose pose, PoseCoordinateSpace space) {
    final points = <Point3D>[];
    for (final idx in _torsoIndices) {
      final landmark = pose.landmarks[PoseLandmarkType.values[idx]];
      if (landmark == null) continue;
      points.add(
        space.normalize(
          x: landmark.x,
          y: landmark.y,
          z: landmark.z,
          likelihood: landmark.likelihood,
        ),
      );
    }
    if (points.isEmpty) return null;
    var x = 0.0, y = 0.0, z = 0.0;
    for (final p in points) {
      x += p.x;
      y += p.y;
      z += p.z;
    }
    return Point3D(x / points.length, y / points.length, z / points.length);
  }

  double _poseAverageLikelihood(Pose pose) {
    if (pose.landmarks.isEmpty) return 0.0;
    var sum = 0.0;
    for (final landmark in pose.landmarks.values) {
      sum += landmark.likelihood;
    }
    return sum / pose.landmarks.length;
  }

  Map<int, Point3D> _extractRawLandmarks(
    Pose pose,
    PoseCoordinateSpace space,
  ) {
    final raw = <int, Point3D>{};
    pose.landmarks.forEach((type, landmark) {
      if (!landmark.x.isFinite || !landmark.y.isFinite || !landmark.z.isFinite) {
        return;
      }
      final likelihood = landmark.likelihood.isFinite
          ? landmark.likelihood.clamp(0.0, 1.0)
          : 0.0;
      raw[type.index] = space.normalize(
        x: landmark.x,
        y: landmark.y,
        z: landmark.z,
        likelihood: likelihood,
      );
    });
    return raw;
  }

  SubjectLockDecision _verifySubject(Map<int, Point3D> raw, double? dt) {
    final torso = <Point3D>[];
    for (final idx in _torsoIndices) {
      final p = raw[idx];
      if (p != null) torso.add(p);
    }
    if (torso.length < 2) {
      // Not enough torso signal to judge identity; do not block tracking.
      return SubjectLockDecision.accept;
    }

    var x = 0.0, y = 0.0, z = 0.0, confidence = 0.0;
    for (final p in torso) {
      x += p.x;
      y += p.y;
      z += p.z;
      confidence += p.likelihood;
    }
    final centroid = Point3D(
      x / torso.length,
      y / torso.length,
      z / torso.length,
    );
    final box = _computeBox(raw, minLikelihood: 0.3);
    return _subjectLock.verify(
      centroid,
      box,
      confidence / torso.length,
      dt,
    );
  }

  BoundingBox _computeBox(Map<int, Point3D> points, {double minLikelihood = 0.3}) {
    var minX = double.infinity;
    var minY = double.infinity;
    var maxX = double.negativeInfinity;
    var maxY = double.negativeInfinity;
    var any = false;

    for (final p in points.values) {
      if (p.likelihood < minLikelihood) continue;
      any = true;
      if (p.x < minX) minX = p.x;
      if (p.y < minY) minY = p.y;
      if (p.x > maxX) maxX = p.x;
      if (p.y > maxY) maxY = p.y;
    }

    if (!any) return const BoundingBox(minX: 0, minY: 0, maxX: 0, maxY: 0);
    return BoundingBox(minX: minX, minY: minY, maxX: maxX, maxY: maxY);
  }

  double _rawContainment(Map<int, Point3D> raw) =>
      _computeBox(raw, minLikelihood: 0.0).containmentInUnitFrame();

  /// Computes object scale (torso length) to drive distance-invariant filtering.
  double _computeTorsoScale(Map<int, Point3D> raw) {
    final ls = raw[11]; // Left shoulder
    final rs = raw[12]; // Right shoulder
    final lh = raw[23]; // Left hip
    final rh = raw[24]; // Right hip

    if (ls != null && rs != null && lh != null && rh != null) {
      final midShoulderX = (ls.x + rs.x) * 0.5;
      final midShoulderY = (ls.y + rs.y) * 0.5;
      final midHipX = (lh.x + rh.x) * 0.5;
      final midHipY = (lh.y + rh.y) * 0.5;

      final dx = midShoulderX - midHipX;
      final dy = midShoulderY - midHipY;
      final dist = math.sqrt(dx * dx + dy * dy);
      if (dist > 0.05 && dist < 1.5) return dist;
    }
    return 0.35; // Standard normalized torso fallback
  }

  Map<int, Point3D> _updateTrackers(Map<int, Point3D> raw, double ts) {
    final double objectScale = _computeTorsoScale(raw);
    final tracked = <int, Point3D>{};
    for (final entry in raw.entries) {
      final tracker = _trackers.putIfAbsent(
        entry.key,
        () => LandmarkTracker.forJoint(entry.key),
      );
      tracked[entry.key] = tracker.update(
        entry.value,
        ts,
        objectScale: objectScale,
      );
    }

    // Landmarks missing from this pose (occluded / not returned) are coasted.
    for (final entry in _trackers.entries) {
      if (!raw.containsKey(entry.key) && entry.value.isInitialized) {
        tracked[entry.key] = entry.value.coast(ts);
      }
    }
    // Apply soft anatomical bone length constraints to eliminate rubber-band limb stretching
    return _rigiditySolver.apply(tracked);
  }

  Map<int, Point3D> _coastAll(double ts) {
    final coasted = <int, Point3D>{};
    for (final entry in _trackers.entries) {
      if (entry.value.isInitialized) {
        coasted[entry.key] = entry.value.coast(ts);
      }
    }
    return coasted;
  }

  bool _coreIsAdequate(Map<int, Point3D> landmarks) {
    for (int i = 0; i < _torsoIndices.length; i++) {
      if (!(landmarks[_torsoIndices[i]]?.visible ?? false)) {
        return false;
      }
    }

    var visibleCoreCount = 0;
    var likelihoodSum = 0.0;

    for (int i = 0; i < _coreIndices.length; i++) {
      final p = landmarks[_coreIndices[i]];
      if (p != null) {
        visibleCoreCount++;
        likelihoodSum += p.likelihood;
      }
    }

    if (visibleCoreCount < _minCoreVisible) return false;
    return (likelihoodSum / visibleCoreCount) >= _minCoreLikelihood;
  }

  String _framingMessage(
    Map<int, Point3D> landmarks, {
    required double rawContainment,
    required PoseFrameStatus status,
  }) {
    if (status == PoseFrameStatus.noSubject) {
      return 'Step back into camera view';
    }
    if (status == PoseFrameStatus.subjectRejected) {
      return 'Subject lock tracking...';
    }

    for (int i = 0; i < _torsoIndices.length; i++) {
      if (!(landmarks[_torsoIndices[i]]?.visible ?? false)) {
        return 'Step back into camera view';
      }
    }

    var visibleCoreCount = 0;
    var likelihoodSum = 0.0;

    for (int i = 0; i < _coreIndices.length; i++) {
      final p = landmarks[_coreIndices[i]];
      if (p != null) {
        visibleCoreCount++;
        likelihoodSum += p.likelihood;
      }
    }

    final coreAverage = visibleCoreCount == 0 ? 0.0 : likelihoodSum / visibleCoreCount;
    if (coreAverage < _minCoreLikelihood) {
      return 'Step into clearer lighting';
    }
    if (rawContainment < 0.75) {
      return 'Step back into frame';
    }
    if (status == PoseFrameStatus.lowConfidence) {
      // Torso and lighting are fine but some required joints left the frame.
      return 'Step back into frame';
    }
    return 'Subject Locked';
  }

  PoseFrameResult _buildResult(
    Map<int, Point3D> landmarks,
    PoseFrameStatus status,
    String message,
    bool hasSubject,
    PoseCoordinateSpace space,
  ) {
    var visibleCount = 0;
    var likelihoodSum = 0.0;
    for (final p in landmarks.values) {
      if (p.visible) visibleCount++;
      likelihoodSum += p.likelihood;
    }
    final average = landmarks.isEmpty ? 0.0 : likelihoodSum / landmarks.length;

    return PoseFrameResult(
      landmarks: landmarks,
      status: status,
      hasSubject: hasSubject,
      isConfidenceAdequate: _coreIsAdequate(landmarks),
      averageConfidence: average,
      framingMessage: message,
      imageSize: Size(space.width, space.height),
      scale: space.scale,
      visibleLandmarkCount: visibleCount,
    );
  }

  PoseFrameResult _busyResult(PoseFrameStatus status) {
    return PoseFrameResult(
      landmarks: const {},
      status: status,
      hasSubject: _subjectLock.isLocked,
      isConfidenceAdequate: false,
      averageConfidence: 0.0,
      framingMessage: status == PoseFrameStatus.busy ? '' : 'Step back into camera view',
      imageSize: Size(_space.width, _space.height),
      scale: _space.scale,
    );
  }

  PoseCoordinateSpace _resolveSpace(InputImage inputImage, bool isFrontCamera) {
    final metadata = inputImage.metadata;
    final size = metadata?.size ?? const Size(480, 640);
    final rotation = metadata?.rotation.rawValue ?? 0;
    return PoseCoordinateSpace.fromPixels(
      bufferWidth: size.width,
      bufferHeight: size.height,
      rotationDegrees: rotation,
      isFrontCamera: isFrontCamera,
    );
  }

  double _monotonicTimestamp(double incoming) {
    final last = _lastTimestamp;
    if (last == null) {
      _lastTimestamp = incoming;
      return incoming;
    }
    if (incoming <= last) {
      final adjusted = last + _defaultFrameDt;
      _lastTimestamp = adjusted;
      return adjusted;
    }
    _lastTimestamp = incoming;
    return incoming;
  }

  double? _computeDt(double ts) {
    final last = _lastProcessedTimestamp;
    _lastProcessedTimestamp = ts;
    if (last == null) return null;
    final dt = ts - last;
    if (dt <= 0) return _defaultFrameDt;
    return dt.clamp(1.0 / 240.0, 0.25);
  }

  void _resetTracking() {
    _trackers.clear();
    _subjectLock.reset();
    _rigiditySolver.reset();
    _lastTimestamp = null;
    _lastProcessedTimestamp = null;
    _noPoseFrames = 0;
    _isProcessing = false;
  }
}
