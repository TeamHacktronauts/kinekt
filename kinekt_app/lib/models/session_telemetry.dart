import '../core/math/vector_math.dart';

enum ExerciseType {
  bodyweightSquat('bodyweight_squat', 'Bodyweight Squat', 'Bodyweight Strength', false),
  pushUp('push_up', 'Push-Up', 'Bodyweight Strength', false),
  lunge('lunge', 'Lunge', 'Bodyweight Strength', false),
  plank('plank', 'Plank', 'Bodyweight Strength', true),
  jumpingJacks('jumping_jacks', 'Jumping Jacks', 'Bodyweight Strength', false),
  warriorIi('warrior_ii', 'Warrior II Pose', 'Yoga & Mobility', true),
  treePose('tree_pose', 'Tree Pose (Vrikshasana)', 'Yoga & Mobility', true);

  final String id;
  final String displayName;
  final String category;
  final bool isHoldExercise;

  const ExerciseType(this.id, this.displayName, this.category, this.isHoldExercise);

  static ExerciseType fromId(String id) {
    return ExerciseType.values.firstWhere(
      (e) => e.id == id,
      orElse: () => ExerciseType.bodyweightSquat,
    );
  }
}

class ExerciseState {
  final int repCount;
  final double holdSeconds;
  final double currentAngle;
  final List<String> activeFaults;
  final bool isHolding;
  final String activePhase;
  final double confidence;

  const ExerciseState({
    this.repCount = 0,
    this.holdSeconds = 0.0,
    this.currentAngle = 180.0,
    this.activeFaults = const [],
    this.isHolding = false,
    this.activePhase = 'idle',
    this.confidence = 1.0,
  });

  ExerciseState copyWith({
    int? repCount,
    double? holdSeconds,
    double? currentAngle,
    List<String>? activeFaults,
    bool? isHolding,
    String? activePhase,
    double? confidence,
  }) {
    return ExerciseState(
      repCount: repCount ?? this.repCount,
      holdSeconds: holdSeconds ?? this.holdSeconds,
      currentAngle: currentAngle ?? this.currentAngle,
      activeFaults: activeFaults ?? this.activeFaults,
      isHolding: isHolding ?? this.isHolding,
      activePhase: activePhase ?? this.activePhase,
      confidence: confidence ?? this.confidence,
    );
  }
}

class LandmarkFrame {
  final int timestampMs;
  final int? repNumber;
  final String? phase;
  final Map<String, double> angles;
  final List<String> activeFaults;

  const LandmarkFrame({
    required this.timestampMs,
    this.repNumber,
    this.phase,
    this.angles = const {},
    this.activeFaults = const [],
  });

  Map<String, dynamic> toJson() => {
        'timestamp_ms': timestampMs,
        if (repNumber != null) 'rep_number': repNumber,
        if (phase != null) 'phase': phase,
        'angles': angles,
        'active_faults': activeFaults,
      };
}

class SessionTelemetry {
  final String sessionId;
  final String userId;
  final ExerciseType exercise;
  final int totalReps;
  final double durationSeconds;
  final double? avgTempoSeconds;
  final double? holdDurationSeconds;
  final double? swayStabilityScore;
  final Map<String, int> detectedFaultsSummary;
  final Map<String, double> peakRepAngles;
  final Map<String, dynamic>? peakSkeletonLandmarks;
  final List<LandmarkFrame> keyFrames;
  final String language;
  final String? coachCode;

  const SessionTelemetry({
    required this.sessionId,
    required this.userId,
    required this.exercise,
    this.totalReps = 0,
    required this.durationSeconds,
    this.avgTempoSeconds,
    this.holdDurationSeconds,
    this.swayStabilityScore,
    this.detectedFaultsSummary = const {},
    this.peakRepAngles = const {},
    this.peakSkeletonLandmarks,
    this.keyFrames = const [],
    this.language = 'en',
    this.coachCode,
  });

  static Map<String, dynamic> landmarksToJson(Map<int, Point3D> landmarks) {
    return landmarks.map((k, v) => MapEntry(k.toString(), {
          'x': double.parse(v.x.toStringAsFixed(4)),
          'y': double.parse(v.y.toStringAsFixed(4)),
          'z': double.parse(v.z.toStringAsFixed(4)),
          'likelihood': double.parse(v.likelihood.toStringAsFixed(3)),
          'visible': v.visible,
        }));
  }

  static Map<int, Point3D> landmarksFromJson(Map<String, dynamic> json) {
    return json.map((k, v) {
      final idx = int.tryParse(k) ?? 0;
      final m = v as Map<String, dynamic>;
      return MapEntry(
        idx,
        Point3D(
          (m['x'] as num).toDouble(),
          (m['y'] as num).toDouble(),
          (m['z'] as num? ?? 0.0).toDouble(),
          (m['likelihood'] as num? ?? 1.0).toDouble(),
          m['visible'] as bool? ?? true,
        ),
      );
    });
  }

  Map<String, dynamic> toJson() => {
        'session_id': sessionId,
        'user_id': userId,
        'exercise': exercise.id,
        'total_reps': totalReps,
        'duration_seconds': durationSeconds,
        if (avgTempoSeconds != null) 'avg_tempo_seconds': avgTempoSeconds,
        if (holdDurationSeconds != null) 'hold_duration_seconds': holdDurationSeconds,
        if (swayStabilityScore != null) 'sway_stability_score': swayStabilityScore,
        'detected_faults_summary': detectedFaultsSummary,
        'peak_rep_angles': peakRepAngles,
        if (peakSkeletonLandmarks != null) 'peak_skeleton_landmarks': peakSkeletonLandmarks,
        'key_frames': keyFrames.map((f) => f.toJson()).toList(),
        'language': language,
        if (coachCode != null) 'coach_code': coachCode,
      };
}

class CreditAudit {
  final int payloadBytes;
  final int inputTokens;
  final int outputTokens;
  final double estimatedCostInr;
  final int videoBytesUploaded;
  final String aiProvider;

  const CreditAudit({
    required this.payloadBytes,
    required this.inputTokens,
    required this.outputTokens,
    required this.estimatedCostInr,
    this.videoBytesUploaded = 0,
    required this.aiProvider,
  });

  factory CreditAudit.fromJson(Map<String, dynamic> json) => CreditAudit(
        payloadBytes: json['payload_bytes'] as int? ?? 1840,
        inputTokens: json['input_tokens'] as int? ?? 260,
        outputTokens: json['output_tokens'] as int? ?? 85,
        estimatedCostInr: (json['estimated_cost_inr'] as num?)?.toDouble() ?? 0.04,
        videoBytesUploaded: json['video_bytes_uploaded'] as int? ?? 0,
        aiProvider: json['ai_provider'] as String? ?? 'ai_studio',
      );
}

class SessionAnalysisResult {
  final String sessionId;
  final String exercise;
  final int formScore;
  final String movementQualityTier;
  final String vernacularSummary;
  final String topCorrection;
  final String nextSetProgression;
  final String cdscoNotice;
  final CreditAudit creditAudit;

  const SessionAnalysisResult({
    required this.sessionId,
    required this.exercise,
    required this.formScore,
    required this.movementQualityTier,
    required this.vernacularSummary,
    required this.topCorrection,
    required this.nextSetProgression,
    required this.cdscoNotice,
    required this.creditAudit,
  });

  factory SessionAnalysisResult.fromJson(Map<String, dynamic> json) => SessionAnalysisResult(
        sessionId: json['session_id'] as String? ?? '',
        exercise: json['exercise'] as String? ?? '',
        formScore: json['form_score'] as int? ?? 85,
        movementQualityTier: json['movement_quality_tier'] as String? ?? 'Optimal Alignment',
        vernacularSummary: json['vernacular_summary'] as String? ?? '',
        topCorrection: json['top_correction'] as String? ?? '',
        nextSetProgression: json['next_set_progression'] as String? ?? '',
        cdscoNotice: json['cdsco_general_wellness_note'] as String? ??
            'General movement wellness coaching. Not a medical device.',
        creditAudit: CreditAudit.fromJson(json['credit_audit'] as Map<String, dynamic>? ?? {}),
      );
}

class UserConsent {
  final bool is18PlusConfirmed;
  final bool kinematicJsonSyncGranted;
  final bool vernacularVoiceGranted;
  final String preferredLanguage;
  final String? linkedCoachCode;

  const UserConsent({
    this.is18PlusConfirmed = false,
    this.kinematicJsonSyncGranted = true,
    this.vernacularVoiceGranted = true,
    this.preferredLanguage = 'en',
    this.linkedCoachCode,
  });

  UserConsent copyWith({
    bool? is18PlusConfirmed,
    bool? kinematicJsonSyncGranted,
    bool? vernacularVoiceGranted,
    String? preferredLanguage,
    String? linkedCoachCode,
  }) {
    return UserConsent(
      is18PlusConfirmed: is18PlusConfirmed ?? this.is18PlusConfirmed,
      kinematicJsonSyncGranted: kinematicJsonSyncGranted ?? this.kinematicJsonSyncGranted,
      vernacularVoiceGranted: vernacularVoiceGranted ?? this.vernacularVoiceGranted,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      linkedCoachCode: linkedCoachCode ?? this.linkedCoachCode,
    );
  }
}
