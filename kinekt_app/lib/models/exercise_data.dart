// Generated exercise catalog matching all 50 MediaPipe BlazePose exercises
import 'package:flutter/material.dart';
import 'session_telemetry.dart';

enum ExerciseDifficulty {
  beginner('Beginner', 1, '⚡', Color(0xFF00E676)),
  intermediate('Intermediate', 2, '⚡⚡', Color(0xFFFFB300)),
  advanced('Advanced', 3, '⚡⚡⚡', Color(0xFFFF3D00));

  final String label;
  final int level;
  final String lightning;
  final Color color;

  const ExerciseDifficulty(this.label, this.level, this.lightning, this.color);
}

enum BodyFocusCategory {
  upperBody('Upper Body', 'Chest, Arms & Shoulders', Icons.fitness_center),
  absAndCore('Abs & Core', 'Core, Obliques & Lower Back', Icons.shield_outlined),
  glutesAndLegs('Glutes & Legs', 'Quads, Hamstrings & Calves', Icons.directions_run),
  fullBodyCardio('Full Body & Cardio', 'Metabolic Endurance & Agility', Icons.local_fire_department),
  yogaMobility('Yoga & Mobility', 'Sanskrit Asanas & Flexibility', Icons.self_improvement);

  final String title;
  final String subtitle;
  final IconData icon;

  const BodyFocusCategory(this.title, this.subtitle, this.icon);
}

class ExerciseItem {
  final String id;
  final String name;
  final String? sanskritName;
  final ExerciseDifficulty difficulty;
  final BodyFocusCategory bodyFocus;
  final bool isYoga;
  final bool isHoldExercise;
  final String defaultTarget;
  final List<String> targetMuscles;
  final List<String> description;
  final String bodyPositioning;
  final String targetAreas;
  final String holdMove;
  final String romTolerance;
  final List<String> landmarks;
  final List<String> angleRules;
  final String cameraOrientation;
  final String cameraAngle;
  final String cameraHeight;
  final String cameraDistance;
  final String cameraTips;
  final List<String> mistakes;
  final String proTip;
  final String avoidIf;
  final ExerciseType mappedExerciseType;
  final String triggerJoint;
  final double minTriggerAngle;
  final double maxTriggerAngle;
  final double restAngle;

  const ExerciseItem({
    required this.id,
    required this.name,
    this.sanskritName,
    required this.difficulty,
    required this.bodyFocus,
    required this.isYoga,
    required this.isHoldExercise,
    required this.defaultTarget,
    required this.targetMuscles,
    required this.description,
    required this.bodyPositioning,
    required this.targetAreas,
    required this.holdMove,
    required this.romTolerance,
    required this.landmarks,
    required this.angleRules,
    required this.cameraOrientation,
    required this.cameraAngle,
    required this.cameraHeight,
    required this.cameraDistance,
    required this.cameraTips,
    required this.mistakes,
    required this.proTip,
    required this.avoidIf,
    required this.mappedExerciseType,
    required this.triggerJoint,
    required this.minTriggerAngle,
    required this.maxTriggerAngle,
    required this.restAngle,
  });

  String get displayNameWithSanskrit =>
      sanskritName != null && sanskritName!.isNotEmpty
          ? '$name ($sanskritName)'
          : name;
}

class WorkoutRoutine {
  final String id;
  final String title;
  final String subtitle;
  final BodyFocusCategory category;
  final ExerciseDifficulty difficulty;
  final int durationMinutes;
  final int estimatedCalories;
  final List<ExerciseItem> exercises;
  final List<Color> gradientColors;

  const WorkoutRoutine({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    required this.estimatedCalories,
    required this.exercises,
    required this.gradientColors,
  });

  int get exerciseCount => exercises.length;
}

class ExerciseCatalog {
  static const List<ExerciseItem> allExercises = [
    ExerciseItem(
      id: 'A01',
      name: 'Jumping Jacks',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '30 Reps',
      targetMuscles: ['Deltoids', 'Calves', 'Hip Abductors', 'Cardio'],
      description: ['Stand with feet together and arms at sides.', 'Jump feet wider than shoulder-width while sweeping arms overhead.', 'Jump back to center, lowering arms.'],
      bodyPositioning: 'Hands open; arms sweep overhead in frontal plane; legs abduct symmetrically; feet land softly on balls; hips neutral; spine upright; head facing forward.',
      targetAreas: 'Primary: Deltoids, calves, hip abductors, cardiovascular system. Secondary: Core, quads.',
      holdMove: 'Tempo: 50–60 reps/min (1 s/rep); Duration: 30–60 s or 20–30 reps; Impact: Moderate.',
      romTolerance: 'Shoulder abduction 165° ± 15°; hip abduction (leg spread) 40° ± 10°; knee flexion on landing 165° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_elbow (#13)', 'right_elbow (#14)', 'left_wrist (#15)', 'right_wrist (#16)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Left shoulder abduction: [\'left_hip\', \'left_shoulder\', \'left_wrist\'] -> 150–180° (mistake: < 130 (half-raised arms))', 'Right shoulder abduction: [\'right_hip\', \'right_shoulder\', \'right_wrist\'] -> 150–180° (mistake: < 130 (half-raised arms))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Front',
      cameraHeight: 'Chest height (1.2 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Bright even front lighting, plain contrasting wall, fitted athletic wear. Occluded: Heels/foot_index slightly foreshortened.',
      mistakes: ['Incomplete arm arc', 'Stiff-knee landing'],
      proTip: 'Land softly on balls of feet.',
      avoidIf: 'Acute ankle/knee sprain or severe stress incontinence.',
      mappedExerciseType: ExerciseType.jumpingJacks,
      triggerJoint: 'shoulder',
      minTriggerAngle: 150.0,
      maxTriggerAngle: 180.0,
      restAngle: 30.0,
    ),
    ExerciseItem(
      id: 'A02',
      name: 'High Knees',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '40 Reps',
      targetMuscles: ['Hip Flexors', 'Quads', 'Calves', 'Cardio'],
      description: ['Stand hip-width apart with arms bent at 90°.', 'Drive right knee toward chest height while pumping left arm.', 'Alternate legs rapidly in a rhythmic cadence.'],
      bodyPositioning: 'Hands loosely cupped; elbows bent 90° pumping sagittally; alternating knee drive; toes dorsiflexed; hips level; spine tall; head forward.',
      targetAreas: 'Primary: Hip flexors, quads, calves, cardio. Secondary: Core, shoulders.',
      holdMove: 'Tempo: 100–140 steps/min; Duration: 30–45 s; Impact: Moderate-High.',
      romTolerance: 'Active hip flexion 85° ± 15°; active knee flexion 85° ± 15°; stance knee 170° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_elbow (#13)', 'right_elbow (#14)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Active hip flexion: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 70–100° (mistake: > 115 (low knee lift))', 'Trunk lean: [\'left_ear\', \'left_shoulder\', \'left_hip\'] -> 165–180° (mistake: < 150 (leaning back))'],
      cameraOrientation: 'Portrait',
      cameraAngle: '45-degree front-side or Front',
      cameraHeight: 'Hip height (0.9 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Bright even front lighting, plain contrasting wall, fitted athletic wear.',
      mistakes: ['Leaning torso backward', 'Low knee height'],
      proTip: 'Stay tall on balls of feet.',
      avoidIf: 'Hip flexor strain or acute shin splints.',
      mappedExerciseType: ExerciseType.jumpingJacks,
      triggerJoint: 'hip',
      minTriggerAngle: 70.0,
      maxTriggerAngle: 100.0,
      restAngle: 170.0,
    ),
    ExerciseItem(
      id: 'A03',
      name: 'Butt Kicks',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '40 Reps',
      targetMuscles: ['Hamstrings', 'Calves', 'Quads'],
      description: ['Stand with feet together and arms at sides.', 'Jog in place, snapping right heel toward right glute.', 'Alternate heels briskly keeping thighs pointing down.'],
      bodyPositioning: 'Hands relaxed; elbows bent ~90°; knees point downward while heels kick back; hips neutral; spine upright; head forward.',
      targetAreas: 'Primary: Hamstrings, calves, cardio. Secondary: Quads, glutes.',
      holdMove: 'Tempo: 100–140 steps/min; Duration: 30–45 s; Impact: Moderate.',
      romTolerance: 'Active knee flexion 45° ± 15°; hip extension 175° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)', 'left_heel (#29)', 'right_heel (#30)'],
      angleRules: ['Active knee flexion: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 30–60° (mistake: > 90 (heel not reaching glute))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.9 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Bright even front lighting, plain contrasting wall, fitted athletic wear.',
      mistakes: ['Swinging knees forward instead of heels back'],
      proTip: 'Keep thighs vertical pointing towards floor.',
      avoidIf: 'Acute hamstring tear.',
      mappedExerciseType: ExerciseType.bodyweightSquat,
      triggerJoint: 'knee',
      minTriggerAngle: 30.0,
      maxTriggerAngle: 60.0,
      restAngle: 170.0,
    ),
    ExerciseItem(
      id: 'A04',
      name: 'Bodyweight Squat',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '15 Reps',
      targetMuscles: ['Quads', 'Glutes', 'Hamstrings', 'Core'],
      description: ['Stand with feet shoulder-width apart, toes slightly out.', 'Hinge hips back and bend knees until thighs are parallel to floor.', 'Drive through heels to stand upright.'],
      bodyPositioning: 'Hands clasped or extended forward; arms parallel to floor at bottom; knees track over toes; feet flat; hips hinge back; spine neutral; head neutral.',
      targetAreas: 'Primary: Quads, glutes, hip/knee joints. Secondary: Hamstrings, erector spinae, core.',
      holdMove: 'Tempo: 2-1-2 s; Reps: 12–20 reps; Impact: Low.',
      romTolerance: 'Knee flexion 90° ± 10°; hip flexion 85° ± 15°; torso-to-shin parallel.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)', 'left_foot_index (#31)', 'right_foot_index (#32)'],
      angleRules: ['Knee flexion: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 80–105° (mistake: > 120 (shallow squat))', 'Hip flexion: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 70–100° (mistake: < 55 (excessive forward fold))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side or 45-degree front-side',
      cameraHeight: 'Hip height (0.9 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Bright even front lighting, plain contrasting wall, fitted athletic wear.',
      mistakes: ['Heels lifting', 'Knees caving inward (valgus)', 'Rounding back'],
      proTip: 'Push knees outward over toes.',
      avoidIf: 'Acute meniscus/patellar pain.',
      mappedExerciseType: ExerciseType.bodyweightSquat,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 105.0,
      restAngle: 160.0,
    ),
    ExerciseItem(
      id: 'A05',
      name: 'Chair Squat',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '12 Reps',
      targetMuscles: ['Quads', 'Glutes', 'Core'],
      description: ['Stand in front of a sturdy chair, feet shoulder-width.', 'Hinge hips back and lower until glutes lightly tap the chair.', 'Stand back up without sitting fully.'],
      bodyPositioning: 'Hands extended forward; arms horizontal at bottom; knees behind/over toes; feet flat; hips back; spine neutral; head forward.',
      targetAreas: 'Primary: Quads, glutes. Secondary: Core, hamstrings.',
      holdMove: 'Tempo: 2-1-2 s; Reps: 10–15 reps; Impact: Low.',
      romTolerance: 'Knee flexion 95° ± 10°; hip flexion 90° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'left_heel (#29)'],
      angleRules: ['Knee flexion: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 85–105° (mistake: < 75 (collapsing onto chair))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.8 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Bright even front lighting, chair clearly visible.',
      mistakes: ['Plopping down onto chair with lost tension'],
      proTip: 'Lightly tap glutes and drive straight up.',
      avoidIf: 'Severe knee arthritis.',
      mappedExerciseType: ExerciseType.bodyweightSquat,
      triggerJoint: 'knee',
      minTriggerAngle: 85.0,
      maxTriggerAngle: 105.0,
      restAngle: 160.0,
    ),
    ExerciseItem(
      id: 'A06',
      name: 'Squat Jumps',
      sanskritName: null,
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '12 Reps',
      targetMuscles: ['Quads', 'Glutes', 'Calves', 'Power'],
      description: ['Stand shoulder-width apart.', 'Lower into a squat while swinging arms back.', 'Explode upward into a jump, swinging arms up.', 'Land softly toe-to-heel into a squat.'],
      bodyPositioning: 'Hands swing back then up; arms assist momentum; knees bend on takeoff and landing; feet leave floor; hips drive explosively; spine neutral; head forward.',
      targetAreas: 'Primary: Quads, glutes, calves, power. Secondary: Core, hamstrings.',
      holdMove: 'Tempo: 1 explosive rep / 2 s; Reps: 10–15 reps; Impact: High.',
      romTolerance: 'Bottom squat knee 95° ± 10°; midair knee 175° ± 5°; landing knee 100° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'left_foot_index (#31)'],
      angleRules: ['Squat/landing knee: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 85–115° (mistake: > 145 (stiff-leg landing))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.9 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Leave sufficient headroom above head for vertical jump.',
      mistakes: ['Hard flat-foot landing', 'Knee collapse on absorption'],
      proTip: 'Land toe-ball-heel into soft knees.',
      avoidIf: 'Knee/ankle/disc injuries.',
      mappedExerciseType: ExerciseType.bodyweightSquat,
      triggerJoint: 'knee',
      minTriggerAngle: 85.0,
      maxTriggerAngle: 115.0,
      restAngle: 160.0,
    ),
    ExerciseItem(
      id: 'A07',
      name: 'Stationary Lunge',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '12 Reps/side',
      targetMuscles: ['Quads', 'Glutes', 'Hamstrings', 'Calves'],
      description: ['Step one foot back into a split stance.', 'Lower hips straight down until both knees reach 90°.', 'Press through front heel to rise back to split stance.'],
      bodyPositioning: 'Hands on hips or by sides; torso vertical; front knee stacked over ankle; back heel lifted; hips square; spine upright; head forward.',
      targetAreas: 'Primary: Quads, glutes, hamstrings. Secondary: Calves, core.',
      holdMove: 'Tempo: 2-1-2 s; Reps: 10–15/side; Impact: Low.',
      romTolerance: 'Front knee 90° ± 10°; back knee 90° ± 10°; trunk vertical 175° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Front knee: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 80–100° (mistake: < 70 (knee far past toes))', 'Back knee: [\'right_hip\', \'right_knee\', \'right_ankle\'] -> 80–100° (mistake: > 120 (shallow lunge))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.8 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Position front leg closer to camera for clear joint visibility.',
      mistakes: ['Front knee caving inward or drifting past toes'],
      proTip: 'Drop hips straight down like an elevator.',
      avoidIf: 'Acute patellofemoral pain.',
      mappedExerciseType: ExerciseType.lunge,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 105.0,
      restAngle: 160.0,
    ),
    ExerciseItem(
      id: 'A08',
      name: 'Forward & Backward Lunge',
      sanskritName: null,
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '10 Reps/side',
      targetMuscles: ['Quads', 'Glutes', 'Hamstrings', 'Balance'],
      description: ['Stand with feet together.', 'Step right foot forward into a 90° lunge.', 'Push back through center directly into a reverse lunge.', 'Return to center and switch or repeat.'],
      bodyPositioning: 'Hands on hips or counter-swinging; legs alternate sagittal steps; front knee over ankle; hips level; spine upright; head forward.',
      targetAreas: 'Primary: Quads, glutes, hamstrings, balance. Secondary: Core, calves.',
      holdMove: 'Tempo: 3–4 s/full cycle; Reps: 10–12/leg; Impact: Low-Moderate.',
      romTolerance: 'Both knees 90° ± 10° at front and rear lunges; trunk 170° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Lead knee at bottom: [\'right_hip\', \'right_knee\', \'right_ankle\'] -> 80–100° (mistake: < 70 (overstriding/knee dive))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.9 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Ensure plenty of floor room for forward and backward travel.',
      mistakes: ['Stepping on a tightrope line losing balance'],
      proTip: 'Keep feet hip-width apart like train tracks.',
      avoidIf: 'Severe balance impairment or knee pain.',
      mappedExerciseType: ExerciseType.lunge,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 105.0,
      restAngle: 160.0,
    ),
    ExerciseItem(
      id: 'A09',
      name: 'Lunge Jumps',
      sanskritName: null,
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '10 Reps',
      targetMuscles: ['Quads', 'Glutes', 'Calves', 'Explosive Power'],
      description: ['Start in a 90° split lunge.', 'Swing arms up and jump explosively, switching legs midair.', 'Land softly in opposite 90° lunge and repeat.'],
      bodyPositioning: 'Hands swing rhythmically; arms drive upward; legs scissor midair; feet land shoulder-width apart; hips square; spine upright; head forward.',
      targetAreas: 'Primary: Quads, glutes, calves, explosive power. Secondary: Hamstrings, core.',
      holdMove: 'Tempo: 1–1.5 s/switch; Reps: 8–12 total; Impact: High.',
      romTolerance: 'Bottom lunge knees 90° ± 10°; midair leg extension 165° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Landing front knee: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 80–105° (mistake: > 130 (stiff landing))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.9 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Keep camera far enough to capture high jump apex.',
      mistakes: ['Knee valgus (inward caving) on landing'],
      proTip: 'Absorb impact decelerating through hips and quads.',
      avoidIf: 'Knee/ACL history or acute joint pain.',
      mappedExerciseType: ExerciseType.lunge,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 105.0,
      restAngle: 160.0,
    ),
    ExerciseItem(
      id: 'A10',
      name: 'Speed Skaters',
      sanskritName: null,
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '30 Reps',
      targetMuscles: ['Gluteus Medius', 'Quads', 'Calves', 'Core'],
      description: ['Start in curtsy stance.', 'Push off standing leg laterally to the opposite side, sweeping trailing leg behind.', 'Swing opposite arm across body and absorb softly.'],
      bodyPositioning: 'Hands swing across torso; arms counterbalance; stance knee bends softly; trailing foot hovers behind; hips hinge slightly; spine flat; head forward.',
      targetAreas: 'Primary: Gluteus medius, quads, calves. Secondary: Core, adductors.',
      holdMove: 'Tempo: 1 s/bound; Duration: 30–45 s; Impact: Moderate-High.',
      romTolerance: 'Landing stance knee 125° ± 15°; hip hinge 145° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_wrist (#15)', 'right_wrist (#16)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Stance knee flexion: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 110–145° (mistake: > 165 (locked knee landing))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Front',
      cameraHeight: 'Chest height (1.1 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Ensure lateral clearance of at least 2 meters.',
      mistakes: ['Rounding lower back', 'Knee collapsing inward'],
      proTip: 'Stick each landing briefly before bounding again.',
      avoidIf: 'Lateral ankle instability.',
      mappedExerciseType: ExerciseType.jumpingJacks,
      triggerJoint: 'knee',
      minTriggerAngle: 110.0,
      maxTriggerAngle: 145.0,
      restAngle: 170.0,
    ),
    ExerciseItem(
      id: 'A11',
      name: 'Lateral Shuffles',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '30 Seconds',
      targetMuscles: ['Quads', 'Glutes', 'Adductors', 'Calves'],
      description: ['Stand in athletic quarter-squat, feet hip-width.', 'Push off left foot to shuffle right 3–4 steps without crossing feet.', 'Reverse direction and shuffle back.'],
      bodyPositioning: 'Hands in guard at chest; arms bent ~90°; knees bent in athletic stance; feet stay parallel; hips low; spine flat; head up.',
      targetAreas: 'Primary: Quads, glutes, adductors/abductors, calves. Secondary: Core, cardio.',
      holdMove: 'Tempo: Quick steps; Duration: 30–45 s; Impact: Low-Moderate.',
      romTolerance: 'Knee flexion 135° ± 15°; hip flexion 140° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Athletic knee bend: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 120–150° (mistake: > 165 (standing upright))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Front',
      cameraHeight: 'Chest height (1.1 m)',
      cameraDistance: '2.5–3.0 m away',
      cameraTips: 'Wide lateral field of view to capture side-to-side travel.',
      mistakes: ['Crossing feet', 'Bobbing up and down between steps'],
      proTip: 'Stay low at one level height throughout.',
      avoidIf: 'Groin strain.',
      mappedExerciseType: ExerciseType.jumpingJacks,
      triggerJoint: 'knee',
      minTriggerAngle: 120.0,
      maxTriggerAngle: 150.0,
      restAngle: 170.0,
    ),
    ExerciseItem(
      id: 'A12',
      name: 'Mountain Climbers',
      sanskritName: null,
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '30 Reps',
      targetMuscles: ['Core', 'Hip Flexors', 'Shoulders', 'Cardio'],
      description: ['Assume high plank with hands under shoulders.', 'Drive right knee toward chest while bracing core.', 'Quickly switch, driving left knee in while extending right leg.'],
      bodyPositioning: 'Hands flat shoulder-width; arms straight; alternating knee drive; toes push off floor; hips level; spine flat; head neutral looking down.',
      targetAreas: 'Primary: Core, hip flexors, shoulders, cardio. Secondary: Quads, chest, triceps.',
      holdMove: 'Tempo: 60–100 drives/min; Duration: 30–45 s; Impact: Moderate.',
      romTolerance: 'Plank hip angle 175° ± 10°; driven knee hip flexion 65° ± 15°; elbows 175° ± 5°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Plank hip alignment: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 165–185° (mistake: < 145 (piked hips) or > 195 (sagging hips))', 'Active knee drive: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 50–80° (mistake: > 105 (partial knee drive))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2–0.3 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Rest phone against a water bottle or low stand.',
      mistakes: ['Bouncing hips high in air', 'Shoulders drifting behind wrists'],
      proTip: 'Brace abs tight like a moving plank.',
      avoidIf: 'Carpal tunnel or acute wrist/shoulder injury.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 50.0,
      maxTriggerAngle: 80.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'A13',
      name: 'Burpees',
      sanskritName: null,
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '10 Reps',
      targetMuscles: ['Full Body', 'Quads', 'Chest', 'Core', 'Endurance'],
      description: ['Stand feet shoulder-width.', 'Squat and place hands on floor.', 'Jump feet back to high plank and perform pushup.', 'Jump feet to hands and leap overhead with arms up.'],
      bodyPositioning: 'Hands plant flat then reach overhead; arms lock in plank then bend in pushup; legs jump back and forward; hips stay level in plank; spine neutral; head neutral.',
      targetAreas: 'Primary: Full body (quads, chest, core, shoulders), anaerobic cardio. Secondary: Triceps, glutes, calves.',
      holdMove: 'Tempo: 1 rep / 3–4 s; Reps: 8–15 reps; Impact: High.',
      romTolerance: 'Plank hip 175° ± 10°; pushup elbow 85° ± 15°; jump hip/knee 175° ± 5°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'left_foot_index (#31)'],
      angleRules: ['Plank hip line: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 165–185° (mistake: > 195 (lower back sag))', 'Pushup elbow: [\'left_shoulder\', \'left_elbow\', \'left_wrist\'] -> 70–100° (mistake: > 120 (skipped depth))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Low height (0.4–0.5 m)',
      cameraDistance: '2.5–3.0 m away',
      cameraTips: 'Ensure vertical headroom for full standing jump.',
      mistakes: ['Sagging lower back in plank', 'Landing stiffly on joints'],
      proTip: 'Step back instead of jumping to scale down intensity.',
      avoidIf: 'Lower back pain or uncontrolled hypertension.',
      mappedExerciseType: ExerciseType.jumpingJacks,
      triggerJoint: 'knee',
      minTriggerAngle: 85.0,
      maxTriggerAngle: 110.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'A14',
      name: 'Pushup',
      sanskritName: null,
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.upperBody,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '15 Reps',
      targetMuscles: ['Pectorals', 'Triceps', 'Anterior Deltoids', 'Core'],
      description: ['Start in high plank, hands slightly wider than shoulders.', 'Lower chest until elbows reach ~90° (45° flare).', 'Press back up smoothly to straight arms.'],
      bodyPositioning: 'Hands flat fingers forward; elbows flare 45°; legs straight together; toes tucked; hips locked in line; spine neutral; head neutral.',
      targetAreas: 'Primary: Pectorals, triceps, anterior deltoids. Secondary: Core, serratus anterior.',
      holdMove: 'Tempo: 2-0-1 s; Reps: 10–20 reps; Impact: Low.',
      romTolerance: 'Bottom elbow flexion 85° ± 10°; hip alignment 175° ± 10°; top elbow 175° ± 5°.',
      landmarks: ['left_ear (#7)', 'left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Elbow flexion: [\'left_shoulder\', \'left_elbow\', \'left_wrist\'] -> 75–95° (mistake: > 115 (half rep))', 'Body plank line: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 165–185° (mistake: < 150 (pike) or > 195 (hip sag))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Phone placed on floor tilted slightly upward.',
      mistakes: ['Sagging hips', 'Flared 90° chicken-wing elbows', 'Dropping head'],
      proTip: 'Squeeze glutes and quads to keep torso locked as one rigid plank.',
      avoidIf: 'Acute shoulder impingement or wrist pain.',
      mappedExerciseType: ExerciseType.pushUp,
      triggerJoint: 'elbow',
      minTriggerAngle: 75.0,
      maxTriggerAngle: 95.0,
      restAngle: 155.0,
    ),
    ExerciseItem(
      id: 'A15',
      name: 'Knee Pushup',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.upperBody,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '12 Reps',
      targetMuscles: ['Pectorals', 'Triceps', 'Deltoids', 'Core'],
      description: ['Assume high plank from knees with knees grounded.', 'Bend elbows at 45° to lower chest toward floor.', 'Push back up maintaining a straight head-to-knee line.'],
      bodyPositioning: 'Hands flat under/outside shoulders; elbows 45°; knees grounded; shins/feet relaxed; hips straight with torso; spine neutral; head neutral.',
      targetAreas: 'Primary: Pectorals, triceps, anterior deltoids. Secondary: Core.',
      holdMove: 'Tempo: 2-0-1 s; Reps: 10–15 reps; Impact: Low.',
      romTolerance: 'Bottom elbow 85° ± 10°; shoulder-hip-knee line 175° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)'],
      angleRules: ['Elbow flexion: [\'left_shoulder\', \'left_elbow\', \'left_wrist\'] -> 75–95° (mistake: > 115 (shallow press))', 'Torso-thigh line: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 165–185° (mistake: < 145 (hips bent back))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Use a padded yoga mat to cushion knees.',
      mistakes: ['Bending at hips like tabletop instead of straight line'],
      proTip: 'Walk knees back until hips form a continuous diagonal line.',
      avoidIf: 'Knee bursitis or acute wrist pain.',
      mappedExerciseType: ExerciseType.pushUp,
      triggerJoint: 'elbow',
      minTriggerAngle: 75.0,
      maxTriggerAngle: 95.0,
      restAngle: 155.0,
    ),
    ExerciseItem(
      id: 'A16',
      name: 'Pike Pushup',
      sanskritName: null,
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.upperBody,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '8 Reps',
      targetMuscles: ['Anterior Deltoids', 'Upper Chest', 'Triceps', 'Traps'],
      description: ['Start in downward-dog inverted V position.', 'Bend elbows and lower crown of head toward floor ahead of hands.', 'Press back up strongly into inverted V.'],
      bodyPositioning: 'Hands flat shoulder-width; elbows bend backward/outward; legs straight or soft knee; heels lifted; hips high in V; spine long; head tracks forward.',
      targetAreas: 'Primary: Anterior/medial deltoids, upper chest, triceps. Secondary: Upper trapezius, core.',
      holdMove: 'Tempo: 2-1-2 s; Reps: 6–12 reps; Impact: Low.',
      romTolerance: 'Hip pike angle 75° ± 15°; bottom elbow 85° ± 10°; top elbow 175° ± 5°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Hip pike angle: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 60–95° (mistake: > 120 (drifting into flat pushup))', 'Elbow flexion: [\'left_shoulder\', \'left_elbow\', \'left_wrist\'] -> 75–95° (mistake: > 115 (partial descent))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.3 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Ensure hips and crown of head are clearly framed.',
      mistakes: ['Dropping head straight between hands instead of forward triangle'],
      proTip: 'Look toward toes to maintain neutral neck.',
      avoidIf: 'Rotator cuff injury or uncontrolled high BP.',
      mappedExerciseType: ExerciseType.pushUp,
      triggerJoint: 'elbow',
      minTriggerAngle: 75.0,
      maxTriggerAngle: 95.0,
      restAngle: 155.0,
    ),
    ExerciseItem(
      id: 'A17',
      name: 'Chair / Bench Dip',
      sanskritName: null,
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.upperBody,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '12 Reps',
      targetMuscles: ['Triceps', 'Anterior Deltoids', 'Chest'],
      description: ['Place hands on sturdy chair edge, legs extended forward.', 'Lower hips by bending elbows straight back to ~90°.', 'Press through palms to return to straight arms.'],
      bodyPositioning: 'Hands grip front chair edge; elbows point straight back; legs straight (or bent to scale); heels grounded; hips close to chair; spine upright; head forward.',
      targetAreas: 'Primary: Triceps, anterior deltoids. Secondary: Lower chest, core.',
      holdMove: 'Tempo: 2-1-1 s; Reps: 8–15 reps; Impact: Low.',
      romTolerance: 'Bottom elbow 90° ± 10°; top elbow 175° ± 5°; torso vertical.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Elbow flexion: [\'left_shoulder\', \'left_elbow\', \'left_wrist\'] -> 80–100° (mistake: < 70 (excessive shoulder dip))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Hip/chair height (0.5 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Position chair perpendicular to camera view.',
      mistakes: ['Hips drifting far away from chair edge', 'Shoulders shrugging up'],
      proTip: 'Keep back skimming close to chair edge.',
      avoidIf: 'Anterior shoulder instability.',
      mappedExerciseType: ExerciseType.pushUp,
      triggerJoint: 'elbow',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 100.0,
      restAngle: 160.0,
    ),
    ExerciseItem(
      id: 'A18',
      name: 'Forearm Plank',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.absAndCore,
      isYoga: false,
      isHoldExercise: true,
      defaultTarget: '45 Seconds',
      targetMuscles: ['Transverse Abdominis', 'Rectus Abdominis', 'Obliques'],
      description: ['Rest on forearms with elbows under shoulders, legs extended back.', 'Brace core and glutes to hold a rigid line from head to heels.', 'Breathe steadily without letting hips sag or pike.'],
      bodyPositioning: 'Hands clasped or flat; elbows 90° under shoulders; legs straight; toes tucked; hips level; spine neutral; head neutral gazing at floor.',
      targetAreas: 'Primary: Transverse abdominis, rectus abdominis, obliques. Secondary: Shoulders, glutes, quads.',
      holdMove: 'Hold: 20–60 s (isometric); Impact: Low.',
      romTolerance: 'Shoulder-hip-ankle line 175° ± 8°; elbow angle 90° ± 10°.',
      landmarks: ['left_ear (#7)', 'left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Body alignment: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 167–183° (mistake: < 155 (pike) or > 190 (sag))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Ensure straight profile view from crown to ankles.',
      mistakes: ['Hips sagging or piking', 'Holding breath'],
      proTip: 'Squeeze glutes and breathe steadily through the nose.',
      avoidIf: 'Acute shoulder/elbow pain.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 165.0,
      maxTriggerAngle: 185.0,
      restAngle: 120.0,
    ),
    ExerciseItem(
      id: 'A19',
      name: 'Plank Jacks',
      sanskritName: null,
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.absAndCore,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '25 Reps',
      targetMuscles: ['Core', 'Hip Abductors', 'Shoulders', 'Cardio'],
      description: ['Start in high plank with feet together.', 'Hop feet wide beyond shoulder-width.', 'Hop feet back together while keeping hips level.'],
      bodyPositioning: 'Hands planted under shoulders; arms locked; legs hop laterally; toes land softly; hips stable; spine flat; head neutral.',
      targetAreas: 'Primary: Core, hip abductors, shoulders. Secondary: Cardio, calves.',
      holdMove: 'Tempo: 40–60 hops/min; Duration: 20–40 s; Impact: Moderate.',
      romTolerance: 'Plank hip line 175° ± 10°; hip abduction spread 35° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_wrist (#15)', 'right_wrist (#16)', 'left_hip (#23)', 'right_hip (#24)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Plank hip line: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 165–185° (mistake: < 150 (bouncing hips high))'],
      cameraOrientation: 'Landscape',
      cameraAngle: '45-degree rear-side',
      cameraHeight: 'Floor level (0.3 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Angled rear-side view to observe both foot spread and hip line.',
      mistakes: ['Bouncing lower back on each hop'],
      proTip: 'Tighten abs firmly before hopping feet out.',
      avoidIf: 'Lower back pain or wrist injury.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 165.0,
      maxTriggerAngle: 185.0,
      restAngle: 120.0,
    ),
    ExerciseItem(
      id: 'A20',
      name: 'Inchworm Crawl',
      sanskritName: null,
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '8 Reps',
      targetMuscles: ['Hamstrings', 'Core', 'Shoulders', 'Erector Spinae'],
      description: ['Stand feet together.', 'Hinge at hips, place hands on floor.', 'Walk hands forward sequentially to high plank.', 'Walk feet forward to hands and stand.'],
      bodyPositioning: 'Hands walk sequentially; arms straight in plank; legs straight/soft knee; feet planted; hips transition from fold to plank; spine long; head neutral.',
      targetAreas: 'Primary: Hamstrings, core, shoulders. Secondary: Chest, calves, erector spinae.',
      holdMove: 'Tempo: 4–6 s/rep; Reps: 6–10 reps; Impact: Low.',
      romTolerance: 'Start hinge hip 60° ± 15°; plank hip 175° ± 10°; end stand 175°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Plank hip line: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 165–185° (mistake: > 195 (hip sag at walkout))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.3 m)',
      cameraDistance: '2.5–3.0 m away',
      cameraTips: 'Allow sufficient longitudinal floor space (3 meters).',
      mistakes: ['Letting hips drop past plank at the bottom'],
      proTip: 'Bend knees slightly if hamstrings are tight.',
      avoidIf: 'Wrist pain or vertigo.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 165.0,
      maxTriggerAngle: 185.0,
      restAngle: 60.0,
    ),
    ExerciseItem(
      id: 'A21',
      name: 'Glute Bridge',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '15 Reps',
      targetMuscles: ['Gluteus Maximus', 'Hamstrings', 'Core'],
      description: ['Lie supine with knees bent and feet flat hip-width.', 'Press through heels to lift hips until knees, hips, and shoulders align.', 'Lower hips slowly back to floor.'],
      bodyPositioning: 'Hands flat by sides; arms grounded; knees bent ~90° at top; feet flat; hips extend fully; spine neutral; head resting on floor.',
      targetAreas: 'Primary: Gluteus maximus, hamstrings. Secondary: Core, erector spinae.',
      holdMove: 'Tempo: 2-1-2 s; Reps: 12–20 reps; Impact: Low.',
      romTolerance: 'Top hip extension 175° ± 8°; knee angle 85° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Top hip extension: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 167–183° (mistake: < 155 (incomplete lift) or > 190 (back arch))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Floor-level side profile with clear sight of pelvis and knees.',
      mistakes: ['Overarching lumbar spine instead of squeezing glutes'],
      proTip: 'Tuck lower ribs down slightly to keep abs engaged.',
      avoidIf: 'Acute lumbar disc flare-up.',
      mappedExerciseType: ExerciseType.bodyweightSquat,
      triggerJoint: 'hip',
      minTriggerAngle: 167.0,
      maxTriggerAngle: 183.0,
      restAngle: 120.0,
    ),
    ExerciseItem(
      id: 'A22',
      name: 'Bicycle Crunch',
      sanskritName: null,
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.absAndCore,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '20 Reps',
      targetMuscles: ['Rectus Abdominis', 'Obliques', 'Hip Flexors'],
      description: ['Lie supine, legs in tabletop, fingers behind ears.', 'Curl shoulders up and rotate right elbow toward left knee while extending right leg.', 'Alternate sides smoothly without yanking neck.'],
      bodyPositioning: 'Hands lightly behind head; elbows wide; legs alternate 45° extension and 90° tuck; feet off floor; hips grounded; spine flexed/rotated; head supported.',
      targetAreas: 'Primary: Rectus abdominis, obliques. Secondary: Hip flexors, quads.',
      holdMove: 'Tempo: 1–1.5 s/side; Reps: 16–24 total; Impact: Low.',
      romTolerance: 'Extended leg knee 170° ± 10°; tucked knee 75° ± 15°; leg height 35° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_elbow (#13)', 'right_elbow (#14)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Extended leg knee: [\'right_hip\', \'right_knee\', \'right_ankle\'] -> 160–180° (mistake: < 135 (bent extension))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Side floor view to see shoulder curl and leg extension.',
      mistakes: ['Pulling on neck with hands', 'Rushing momentum'],
      proTip: 'Initiate twist from the rib cage rather than elbows.',
      avoidIf: 'Cervical neck strain or diastasis recti.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'knee',
      minTriggerAngle: 160.0,
      maxTriggerAngle: 180.0,
      restAngle: 90.0,
    ),
    ExerciseItem(
      id: 'A23',
      name: 'Standing Oblique Crunch',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.absAndCore,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '20 Reps',
      targetMuscles: ['Obliques', 'Hip Flexors', 'Gluteus Medius'],
      description: ['Stand feet shoulder-width, hands behind head.', 'Lift right knee laterally while crunching right elbow down toward knee.', 'Return and switch sides rhythmically.'],
      bodyPositioning: 'Hands behind head; elbows wide; stance leg straight; active knee lifts laterally; hips level; spine side-bends; head forward.',
      targetAreas: 'Primary: Obliques, hip flexors. Secondary: Gluteus medius, cardio.',
      holdMove: 'Tempo: 1.5 s/rep; Reps: 16–20 total; Impact: Low.',
      romTolerance: 'Active hip flexion 95° ± 15°; lateral trunk flexion ~155° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_elbow (#13)', 'right_elbow (#14)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Active knee-to-elbow hip angle: [\'right_shoulder\', \'right_hip\', \'right_knee\'] -> 75–110° (mistake: > 130 (minimal crunch))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Front',
      cameraHeight: 'Chest height (1.1 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Face camera directly to capture lateral elbow-to-knee contact.',
      mistakes: ['Pulling head forward instead of side-bending torso'],
      proTip: 'Keep elbows flared wide throughout the crunch.',
      avoidIf: 'Acute lateral rib/oblique strain.',
      mappedExerciseType: ExerciseType.jumpingJacks,
      triggerJoint: 'hip',
      minTriggerAngle: 75.0,
      maxTriggerAngle: 110.0,
      restAngle: 170.0,
    ),
    ExerciseItem(
      id: 'A24',
      name: 'Toe Taps (Step)',
      sanskritName: null,
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '40 Reps',
      targetMuscles: ['Calves', 'Hip Flexors', 'Quads', 'Cardio'],
      description: ['Stand facing a low step or floor target.', 'Tap right toes onto step, then quickly switch to tap left toes.', 'Pump arms rhythmically in place.'],
      bodyPositioning: 'Hands loosely cupped; elbows 90°; alternating rapid foot taps; toes light on step; hips level; spine tall; head forward.',
      targetAreas: 'Primary: Calves, hip flexors, quads, cardio. Secondary: Core.',
      holdMove: 'Tempo: 100–130 taps/min; Duration: 30–60 s; Impact: Low-Moderate.',
      romTolerance: 'Active knee flexion 115° ± 15°; hip flexion 125° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)', 'left_foot_index (#31)', 'right_foot_index (#32)'],
      angleRules: ['Active knee lift: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 100–130° (mistake: > 155 (barely lifting foot))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side or 45-degree front-side',
      cameraHeight: 'Hip height (0.8 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Low step or marker clearly framed.',
      mistakes: ['Leaning forward onto step instead of staying upright'],
      proTip: 'Focus on light, springy, rapid taps.',
      avoidIf: 'Acute Achilles tendinitis.',
      mappedExerciseType: ExerciseType.jumpingJacks,
      triggerJoint: 'knee',
      minTriggerAngle: 100.0,
      maxTriggerAngle: 130.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'A25',
      name: 'Crab Walk',
      sanskritName: null,
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '30 Seconds',
      targetMuscles: ['Triceps', 'Shoulders', 'Glutes', 'Core'],
      description: ['Sit with knees bent, feet flat, hands behind hips fingers forward.', 'Lift hips into reverse tabletop.', 'Walk hands and feet backward and forward in coordinated steps.'],
      bodyPositioning: 'Hands flat behind shoulders; arms straight; knees bent ~90°; feet flat; hips lifted; spine straight; head neutral.',
      targetAreas: 'Primary: Triceps, shoulders, glutes, core. Secondary: Hamstrings, cardio.',
      holdMove: 'Tempo: Steady crawl; Duration: 20–30 s; Impact: Low.',
      romTolerance: 'Hip extension 165° ± 15°; knee angle 90° ± 15°; elbows 175° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Tabletop hip lift: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 150–180° (mistake: < 135 (hips dragging low))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.3 m)',
      cameraDistance: '2.5–3.0 m away',
      cameraTips: 'Ensure 2 meters of clear floor travel.',
      mistakes: ['Dropping hips toward floor', 'Hyperextending elbows painfully'],
      proTip: 'Keep chest proud and lifted throughout the crawl.',
      avoidIf: 'Wrist or shoulder capsule pain.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 150.0,
      maxTriggerAngle: 180.0,
      restAngle: 120.0,
    ),
    ExerciseItem(
      id: 'Y01',
      name: 'Mountain Pose',
      sanskritName: 'Tadasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '45 Seconds',
      targetMuscles: ['Postural Muscles', 'Quads', 'Ankles', 'Core'],
      description: ['Stand with big toes touching or feet hip-width.', 'Engage quads, draw belly in, lengthen spine, palms facing forward.', 'Hold steady and breathe deeply through the nose.'],
      bodyPositioning: 'Hands open palms forward; arms relaxed by sides; legs straight active; feet grounded evenly; hips neutral; spine tall; head crown lifted.',
      targetAreas: 'Primary: Postural muscles, quads, ankles. Secondary: Core, deep breathing.',
      holdMove: 'Hold: 30–60 s (5–10 slow breaths); Breathing: Deep nasal inhales/exhales.',
      romTolerance: 'Knees 175° ± 5°; hips 175° ± 5°; shoulders level 180° ± 3°.',
      landmarks: ['left_ear (#7)', 'right_ear (#8)', 'left_shoulder (#11)', 'right_shoulder (#12)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Postural plumb line: [\'left_ear\', \'left_shoulder\', \'left_hip\'] -> 170–185° (mistake: < 160 (forward head/slouch))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Front (or Side for posture)',
      cameraHeight: 'Chest height (1.2 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Full vertical body framing from head to toe.',
      mistakes: ['Locking knees hard into hyperextension', 'Flaring lower ribs forward'],
      proTip: 'Micro-soften knees and lift crown of head toward ceiling.',
      avoidIf: 'Severe dizziness or low BP.',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'spine',
      minTriggerAngle: 170.0,
      maxTriggerAngle: 185.0,
      restAngle: 150.0,
    ),
    ExerciseItem(
      id: 'Y02',
      name: 'Upward Salute',
      sanskritName: 'Urdhva Hastasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.upperBody,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds',
      targetMuscles: ['Deltoids', 'Latissimus Dorsi', 'Thoracic Spine'],
      description: ['From Mountain Pose, inhale and sweep arms wide overhead.', 'Bring palms to face or touch while keeping shoulders relaxed down.', 'Gaze gently toward thumbs without craning neck.'],
      bodyPositioning: 'Hands reaching up; arms straight beside ears; legs straight; feet grounded; hips neutral; spine lengthened; head neutral or slight gaze up.',
      targetAreas: 'Primary: Deltoids, latissimus dorsi, thoracic spine. Secondary: Core, quads.',
      holdMove: 'Hold: 15–30 s (3–5 breaths); Breathing: Inhale on lift, steady breaths.',
      romTolerance: 'Shoulder flexion 170° ± 10°; elbows 175° ± 5°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_elbow (#13)', 'right_elbow (#14)', 'left_wrist (#15)', 'right_wrist (#16)', 'left_hip (#23)', 'right_hip (#24)'],
      angleRules: ['Shoulder overhead flexion: [\'left_hip\', \'left_shoulder\', \'left_wrist\'] -> 160–180° (mistake: < 145 (arms forward of ears))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side or Front',
      cameraHeight: 'Chest height (1.2 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Ensure overhead clearance so wrists remain in frame.',
      mistakes: ['Shrugging shoulders up to ears', 'Overarching lower back'],
      proTip: 'Draw front lower ribs in as you reach fingertips high.',
      avoidIf: 'Acute shoulder impingement.',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'shoulder',
      minTriggerAngle: 160.0,
      maxTriggerAngle: 180.0,
      restAngle: 30.0,
    ),
    ExerciseItem(
      id: 'Y03',
      name: 'Standing Forward Fold',
      sanskritName: 'Uttanasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds',
      targetMuscles: ['Hamstrings', 'Calves', 'Erector Spinae'],
      description: ['Stand hip-width apart.', 'Exhale and hinge at hips, folding torso over legs.', 'Rest hands on shins, floor, or blocks; let head hang freely.'],
      bodyPositioning: 'Hands on shins/floor; arms relaxed; legs straight or softly bent; feet flat; hips stacked over ankles; spine draped; head relaxed.',
      targetAreas: 'Primary: Hamstrings, calves, erector spinae. Secondary: Glutes, hips.',
      holdMove: 'Hold: 20–45 s (5–8 breaths); Breathing: Exhale deeper into fold.',
      romTolerance: 'Hip flexion 45° ± 20°; knee extension 165° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'left_ear (#7)'],
      angleRules: ['Hip hinge angle: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 25–70° (mistake: > 90 (incomplete hinge, rounded upper back))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.8 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Clear side profile showing hip fold angle.',
      mistakes: ['Rounding lower back with stiff, locked knees'],
      proTip: 'Bend knees slightly so belly rests against upper thighs.',
      avoidIf: 'Acute herniated disc or glaucoma.',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'hip',
      minTriggerAngle: 25.0,
      maxTriggerAngle: 70.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y04',
      name: 'Half Forward Fold',
      sanskritName: 'Ardha Uttanasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '20 Seconds',
      targetMuscles: ['Erector Spinae', 'Hamstrings', 'Upper Back'],
      description: ['From Forward Fold, inhale and lift torso halfway.', 'Lengthen spine until back is flat and parallel to floor.', 'Rest fingertips on shins or thighs and gaze down.'],
      bodyPositioning: 'Hands on shins/thighs; arms straight; legs straight; feet flat; hips over ankles; spine flat horizontal; head neutral gazing down.',
      targetAreas: 'Primary: Erector spinae, hamstrings. Secondary: Core, upper back.',
      holdMove: 'Hold: 10–20 s (2–3 breaths); Breathing: Inhale to lengthen spine.',
      romTolerance: 'Hip flexion 90° ± 10°; spine straight 175° ± 10°.',
      landmarks: ['left_ear (#7)', 'left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Half-fold hip angle: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 80–100° (mistake: < 65 (too low) or > 115 (too upright))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.8 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Ensure side view of horizontal spine.',
      mistakes: ['Rounding upper back', 'Craning neck upward'],
      proTip: 'Lengthen crown forward and sit-bones backward like a tabletop.',
      avoidIf: 'Severe hamstring tear.',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'hip',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 100.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y05',
      name: 'Chair Pose',
      sanskritName: 'Utkatasana',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds',
      targetMuscles: ['Quads', 'Glutes', 'Deltoids', 'Core'],
      description: ['Stand feet together or hip-width.', 'Bend knees and sit hips back while sweeping arms overhead.', 'Hold weight grounded in heels and lift chest.'],
      bodyPositioning: 'Hands reaching up; arms beside ears; knees bent together; feet flat; hips back; spine long angled; head neutral.',
      targetAreas: 'Primary: Quads, glutes, deltoids. Secondary: Core, calves, upper back.',
      holdMove: 'Hold: 20–45 s (5–8 breaths); Breathing: Steady rhythmic breaths.',
      romTolerance: 'Knee flexion 105° ± 15°; shoulder flexion 165° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Chair knee bend: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 90–120° (mistake: > 140 (too shallow))', 'Overhead arm line: [\'left_hip\', \'left_shoulder\', \'left_wrist\'] -> 150–180° (mistake: < 135 (arms drooping))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.8 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Side framing captures both knee bend and arm angle.',
      mistakes: ['Knees shooting far past toes', 'Overarching lower back'],
      proTip: 'Shift weight into heels until toes can wiggle.',
      avoidIf: 'Acute knee pain or low BP.',
      mappedExerciseType: ExerciseType.bodyweightSquat,
      triggerJoint: 'knee',
      minTriggerAngle: 90.0,
      maxTriggerAngle: 120.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y06',
      name: 'Downward-Facing Dog',
      sanskritName: 'Adho Mukha Svanasana',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '45 Seconds',
      targetMuscles: ['Shoulders', 'Hamstrings', 'Calves', 'Core'],
      description: ['From all fours, tuck toes and lift hips high into an inverted V.', 'Press palms flat, lengthen spine, and draw heels toward floor.', 'Relax head between upper arms.'],
      bodyPositioning: 'Hands flat shoulder-width; arms straight; legs straight or soft knee; heels reaching down; hips highest point; spine straight; head between arms.',
      targetAreas: 'Primary: Shoulders, hamstrings, calves. Secondary: Lats, core, wrists.',
      holdMove: 'Hold: 30–60 s (5–10 breaths); Breathing: Deep steady nasal breaths.',
      romTolerance: 'Shoulder flexion 175° ± 10°; hip pike 80° ± 15°; knees 170° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'left_heel (#29)'],
      angleRules: ['Shoulder-spine line: [\'left_wrist\', \'left_shoulder\', \'left_hip\'] -> 165–185° (mistake: < 150 (collapsed shoulders))', 'Hip V-angle: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 65–95° (mistake: > 115 (drifting into plank))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.3 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Capture full inverted triangle from hands to hips to heels.',
      mistakes: ['Rounding spine with locked knees', 'Dumping weight into wrists'],
      proTip: 'Bend knees slightly to flatten back completely.',
      avoidIf: 'Carpal tunnel or late-term pregnancy.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 65.0,
      maxTriggerAngle: 95.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y07',
      name: 'Cobra Pose',
      sanskritName: 'Bhujangasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.upperBody,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds',
      targetMuscles: ['Erector Spinae', 'Chest', 'Shoulders'],
      description: ['Lie prone with hands under shoulders, tops of feet flat.', 'Inhale and press lightly to lift chest while keeping elbows tucked.', 'Keep hips grounded and gaze gently forward.'],
      bodyPositioning: 'Hands flat under shoulders; elbows slightly bent close to ribs; legs straight; feet flat; hips grounded; spine gently extended; head neutral.',
      targetAreas: 'Primary: Erector spinae, chest, shoulders. Secondary: Glutes, triceps.',
      holdMove: 'Hold: 15–30 s (3–5 breaths); Breathing: Inhale on lift, steady breaths.',
      romTolerance: 'Elbow flexion 135° ± 20°; lumbar/thoracic extension ~150° ± 15°.',
      landmarks: ['left_ear (#7)', 'left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)'],
      angleRules: ['Elbow soft bend: [\'left_shoulder\', \'left_elbow\', \'left_wrist\'] -> 115–155° (mistake: > 175 (locked arms lifting hips))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Floor-level side view showing soft elbow bend and chest lift.',
      mistakes: ['Shrugging shoulders into ears', 'Locking elbows and lifting hips off floor'],
      proTip: 'Pull shoulders down away from ears and hug elbows into ribs.',
      avoidIf: 'Acute lumbar compression or pregnancy.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'elbow',
      minTriggerAngle: 115.0,
      maxTriggerAngle: 155.0,
      restAngle: 180.0,
    ),
    ExerciseItem(
      id: 'Y08',
      name: 'Cat-Cow',
      sanskritName: 'Marjaryasana-Bitilasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '45 Seconds',
      targetMuscles: ['Spine Extensors', 'Abdominals', 'Neck'],
      description: ['Start on all fours with wrists under shoulders and knees under hips.', 'Inhale, drop belly toward mat, and lift chest (Cow).', 'Exhale, round spine upward toward ceiling and tuck chin (Cat).'],
      bodyPositioning: 'Hands flat; arms straight vertical; thighs vertical 90°; toes tucked or flat; pelvis tilts; spine alternates arch and round; head follows spine.',
      targetAreas: 'Primary: Spine extensors/flexors, abdominals. Secondary: Shoulders, neck.',
      holdMove: 'Hold/Move: 5–10 slow breath cycles (4–6 s/cycle); Breathing: Inhale Cow, Exhale Cat.',
      romTolerance: 'Shoulder-wrist vertical 90° ± 10°; hip-knee vertical 90° ± 10°.',
      landmarks: ['left_ear (#7)', 'left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Arm verticality: [\'left_wrist\', \'left_shoulder\', \'left_hip\'] -> 80–100° (mistake: < 70 or > 115 (shifting weight off wrists))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.25 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Side quadruped profile.',
      mistakes: ['Bending elbows', 'Rushing through breath cycles'],
      proTip: 'Initiate movement from the tailbone and ripple up each vertebra.',
      avoidIf: 'Severe wrist pain (use fists or forearms).',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'arm',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 100.0,
      restAngle: 180.0,
    ),
    ExerciseItem(
      id: 'Y09',
      name: 'Child\'s Pose',
      sanskritName: 'Balasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '60 Seconds',
      targetMuscles: ['Lower Back', 'Hips', 'Shoulders'],
      description: ['Kneel with big toes touching and knees comfortably wide.', 'Sit hips back onto heels and walk arms straight forward.', 'Rest forehead gently on mat and relax completely.'],
      bodyPositioning: 'Hands flat forward; arms extended; knees flexed deeply; tops of feet flat; hips on heels; spine long; forehead on floor.',
      targetAreas: 'Primary: Lower back, hips, shoulders. Secondary: Ankles, thighs.',
      holdMove: 'Hold: 30–90 s (8–15 breaths); Breathing: Deep diaphragmatic back-rib breaths.',
      romTolerance: 'Knee flexion 30° ± 15°; hip flexion 35° ± 15°; shoulder flexion 165° ± 15°.',
      landmarks: ['left_wrist (#15)', 'left_elbow (#13)', 'left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Hip sitback flexion: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 20–55° (mistake: > 75 (hips hovering high))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Floor level view showing full surrender onto heels.',
      mistakes: ['Tensing shoulders up into neck'],
      proTip: 'Place a folded blanket under hips if knees feel tight.',
      avoidIf: 'Acute knee meniscus injury.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 20.0,
      maxTriggerAngle: 55.0,
      restAngle: 180.0,
    ),
    ExerciseItem(
      id: 'Y10',
      name: 'Warrior I',
      sanskritName: 'Virabhadrasana I',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds/side',
      targetMuscles: ['Quads', 'Hip Flexors', 'Shoulders', 'Glutes'],
      description: ['Step back into a wide split stance, back foot angled 45°.', 'Bend front knee to 90° stacked over ankle.', 'Sweep arms overhead, squaring hips and chest forward.'],
      bodyPositioning: 'Hands reaching up; arms straight by ears; front knee 90°, back leg straight; back heel grounded; hips squared forward; spine tall; head forward.',
      targetAreas: 'Primary: Quads, hip flexors, shoulders. Secondary: Glutes, calves, core.',
      holdMove: 'Hold: 20–45 s/side (5–8 breaths); Breathing: Deep steady breaths.',
      romTolerance: 'Front knee 90° ± 10°; back knee 175° ± 5°; shoulder flexion 170° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'right_hip (#24)', 'right_knee (#26)', 'right_ankle (#28)'],
      angleRules: ['Front knee flexion: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 80–100° (mistake: > 120 (shallow lunge) or < 75 (knee past toes))', 'Back knee extension: [\'right_hip\', \'right_knee\', \'right_ankle\'] -> 165–180° (mistake: < 155 (sagging back knee))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Waist height (0.9 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Side profile with front leg closer to camera.',
      mistakes: ['Overarching lower back', 'Lifting back heel off floor'],
      proTip: 'Widen stance width between feet for better balance.',
      avoidIf: 'Acute knee or shoulder injury.',
      mappedExerciseType: ExerciseType.warriorIi,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 100.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y11',
      name: 'Warrior II',
      sanskritName: 'Virabhadrasana II',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds/side',
      targetMuscles: ['Quads', 'Inner Thighs', 'Deltoids', 'Core'],
      description: ['Step feet wide (1–1.2 m), back foot parallel to mat edge.', 'Turn front foot out 90° and bend front knee to 90°.', 'Extend arms horizontally at shoulder height, gazing over front fingertips.'],
      bodyPositioning: 'Hands extended; arms parallel to floor (90° abduction); front knee 90°, back leg straight; feet grounded; hips open sideways; spine vertical; head turned toward front hand.',
      targetAreas: 'Primary: Quads, inner thighs, deltoids. Secondary: Glutes, core, ankles.',
      holdMove: 'Hold: 20–45 s/side (5–8 breaths); Breathing: Steady rhythmic breaths.',
      romTolerance: 'Front knee 90° ± 10°; both shoulder abductions 90° ± 10°; back knee 175° ± 5°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_elbow (#13)', 'right_elbow (#14)', 'left_wrist (#15)', 'right_wrist (#16)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Front knee: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 80–100° (mistake: > 120 (shallow stance))', 'Arm horizontal alignment: [\'left_hip\', \'left_shoulder\', \'left_wrist\'] -> 80–100° (mistake: < 70 (drooping arms))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Front (torso faces camera)',
      cameraHeight: 'Waist height (0.9 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Wide landscape frame with torso directly facing camera.',
      mistakes: ['Leaning torso toward front knee', 'Front knee rolling inward'],
      proTip: 'Stack shoulders directly over hips and reach actively through fingertips.',
      avoidIf: 'Hip or knee pain.',
      mappedExerciseType: ExerciseType.warriorIi,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 100.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y12',
      name: 'Warrior III',
      sanskritName: 'Virabhadrasana III',
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '20 Seconds/side',
      targetMuscles: ['Glutes', 'Hamstrings', 'Core', 'Ankle Stabilizers'],
      description: ['Stand on right leg, hinge torso forward while lifting left leg behind.', 'Reach body into a straight horizontal T shape.', 'Extend arms forward along ears or back alongside hips.'],
      bodyPositioning: 'Hands reaching forward; arms straight by ears; standing leg straight; lifted leg horizontal; hips level; spine flat horizontal; head neutral gazing down.',
      targetAreas: 'Primary: Glutes, hamstrings, core, ankle stabilizers. Secondary: Erector spinae, shoulders.',
      holdMove: 'Hold: 15–30 s/side (3–5 breaths); Breathing: Smooth focused breaths.',
      romTolerance: 'Standing hip hinge 90° ± 10°; body line (shoulder-hip-ankle) 175° ± 10°.',
      landmarks: ['left_wrist (#15)', 'left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'right_hip (#24)', 'right_knee (#26)', 'right_ankle (#28)'],
      angleRules: ['T-shape horizontal line: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 165–185° (mistake: < 150 (dropped back leg))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Hip height (0.9 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Full side view showing horizontal T-shape from hands to lifted heel.',
      mistakes: ['Opening lifted hip upward', 'Rounding spine'],
      proTip: 'Point lifted toes straight down toward floor to square hips.',
      avoidIf: 'Acute ankle sprain or vertigo.',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'hip',
      minTriggerAngle: 165.0,
      maxTriggerAngle: 185.0,
      restAngle: 90.0,
    ),
    ExerciseItem(
      id: 'Y13',
      name: 'Reverse Warrior',
      sanskritName: 'Viparita Virabhadrasana',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '25 Seconds/side',
      targetMuscles: ['Obliques', 'Intercostals', 'Quads', 'Shoulders'],
      description: ['From Warrior II, flip front palm facing up.', 'Inhale and reach front arm overhead and back.', 'Rest back hand lightly on back thigh without pressing knee.'],
      bodyPositioning: 'Front hand reaches overhead; back hand rests on shin/thigh (not knee); front knee stays 90°; back leg straight; hips open; spine side-bends; head gazes up.',
      targetAreas: 'Primary: Obliques, intercostals, quads. Secondary: Shoulders, hip flexors.',
      holdMove: 'Hold: 15–30 s/side (3–5 breaths); Breathing: Expand side ribs on inhale.',
      romTolerance: 'Front knee 90° ± 10°; overhead shoulder flexion 165° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'right_knee (#26)', 'right_ankle (#28)'],
      angleRules: ['Front knee maintenance: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 80–100° (mistake: > 120 (straightening front leg))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Front',
      cameraHeight: 'Waist height (0.9 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Torso facing camera to observe lateral thoracic arch.',
      mistakes: ['Straightening front knee as you lean back'],
      proTip: 'Keep front knee deeply bent stacked directly over front ankle.',
      avoidIf: 'Neck pain (gaze down at back foot instead).',
      mappedExerciseType: ExerciseType.warriorIi,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 100.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y14',
      name: 'Triangle Pose',
      sanskritName: 'Trikonasana',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds/side',
      targetMuscles: ['Hamstrings', 'Obliques', 'Groin', 'Shoulders'],
      description: ['Stand wide, front foot out 90°, both legs straight.', 'Hinge laterally over front hip, resting bottom hand on shin or block.', 'Reach top hand skyward forming a straight vertical arm line.'],
      bodyPositioning: 'Bottom hand on shin, top hand straight up; arms form 180° vertical line; both legs straight; feet grounded; hips open; spine long; head gazes up or forward.',
      targetAreas: 'Primary: Hamstrings, obliques, groin. Secondary: Shoulders, glutes.',
      holdMove: 'Hold: 20–40 s/side (5–8 breaths); Breathing: Deep lateral breaths.',
      romTolerance: 'Both knees 175° ± 5°; arm-to-arm line 175° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_wrist (#15)', 'right_wrist (#16)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Vertical arm alignment: [\'left_wrist\', \'left_shoulder\', \'right_wrist\'] -> 165–185° (mistake: < 145 (collapsing top shoulder forward))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Front',
      cameraHeight: 'Waist height (0.9 m)',
      cameraDistance: '2.5 m away',
      cameraTips: 'Torso facing camera.',
      mistakes: ['Collapsing chest forward to reach lower toward floor'],
      proTip: 'Prioritize flat open torso over how low hand reaches.',
      avoidIf: 'Severe low BP or neck strain.',
      mappedExerciseType: ExerciseType.warriorIi,
      triggerJoint: 'arm',
      minTriggerAngle: 165.0,
      maxTriggerAngle: 185.0,
      restAngle: 90.0,
    ),
    ExerciseItem(
      id: 'Y15',
      name: 'Tree Pose',
      sanskritName: 'Vrksasana',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds/side',
      targetMuscles: ['Ankle Stabilizers', 'Gluteus Medius', 'Quads', 'Core'],
      description: ['Shift weight onto left standing leg.', 'Place right foot against inner calf or inner thigh (never on knee).', 'Bring palms to prayer at heart or reach overhead.'],
      bodyPositioning: 'Hands at prayer or overhead; elbows bent or straight; standing leg straight; bent knee points out; hips level; spine tall; head forward.',
      targetAreas: 'Primary: Ankle stabilizers, gluteus medius, quads. Secondary: Core, calves.',
      holdMove: 'Hold: 20–45 s/side (5–8 breaths); Breathing: Slow steady breaths.',
      romTolerance: 'Standing knee 175° ± 5°; lifted knee flexion 55° ± 15°; hip level 180° ± 5°.',
      landmarks: ['left_shoulder (#11)', 'right_shoulder (#12)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Standing leg stability: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 170–180° (mistake: < 160 (buckling knee))'],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Front',
      cameraHeight: 'Chest height (1.1 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Facing camera directly with entire standing silhouette in frame.',
      mistakes: ['Pressing foot directly against knee joint', 'Hip jutting sideways'],
      proTip: 'Fix gaze on a single stationary point at eye level.',
      avoidIf: 'Acute ankle sprain or vertigo.',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'knee',
      minTriggerAngle: 170.0,
      maxTriggerAngle: 180.0,
      restAngle: 140.0,
    ),
    ExerciseItem(
      id: 'Y16',
      name: 'Low Lunge',
      sanskritName: 'Anjaneyasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds/side',
      targetMuscles: ['Hip Flexors (Psoas)', 'Quads', 'Glutes', 'Shoulders'],
      description: ['Step right foot forward into lunge, lowering back left knee to mat.', 'Sweep arms overhead and sink hips gently down and forward.', 'Lift chest and breathe into hip flexors.'],
      bodyPositioning: 'Hands reaching up; arms by ears; front knee 90°, back knee grounded; back foot flat; hips sink forward; spine lifted; head forward.',
      targetAreas: 'Primary: Hip flexors (psoas), quads. Secondary: Shoulders, glutes, core.',
      holdMove: 'Hold: 20–40 s/side (5–8 breaths); Breathing: Exhale to soften hips.',
      romTolerance: 'Front knee 90° ± 10°; shoulder flexion 165° ± 15°.',
      landmarks: ['left_wrist (#15)', 'left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)', 'right_hip (#24)', 'right_knee (#26)'],
      angleRules: ['Front knee alignment: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 80–100° (mistake: < 70 (knee far over toes))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor/low height (0.4 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Side profile on mat.',
      mistakes: ['Collapsing into lower back'],
      proTip: 'Pad back knee with a folded towel for comfort.',
      avoidIf: 'Acute knee pain.',
      mappedExerciseType: ExerciseType.lunge,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 100.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y17',
      name: 'Plank Pose',
      sanskritName: 'Phalakasana',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.absAndCore,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '45 Seconds',
      targetMuscles: ['Core', 'Shoulders', 'Serratus Anterior', 'Quads'],
      description: ['Place hands flat under shoulders and step feet back.', 'Press floor away firmly, holding a straight line from crown to heels.', 'Engage core and glutes without holding breath.'],
      bodyPositioning: 'Hands flat shoulder-width; arms straight; legs straight; toes tucked; hips level; spine neutral; head neutral.',
      targetAreas: 'Primary: Core, shoulders, serratus anterior. Secondary: Quads, triceps, glutes.',
      holdMove: 'Hold: 20–60 s (5–10 breaths); Breathing: Steady rhythmic breaths.',
      romTolerance: 'Body line 175° ± 8°; elbows 175° ± 5°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Plank body line: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 167–183° (mistake: < 155 (pike) or > 190 (sag))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Clean side profile view of full body plank.',
      mistakes: ['Sinking between shoulder blades', 'Sagging hips'],
      proTip: 'Push the floor away to broaden upper back.',
      avoidIf: 'Carpal tunnel or wrist injury.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 167.0,
      maxTriggerAngle: 183.0,
      restAngle: 120.0,
    ),
    ExerciseItem(
      id: 'Y18',
      name: 'Side Plank',
      sanskritName: 'Vasisthasana',
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.absAndCore,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '25 Seconds/side',
      targetMuscles: ['Obliques', 'Quadratus Lumborum', 'Shoulder Stabilizers'],
      description: ['From Plank, roll onto outer edge of right foot, stacking left foot on top.', 'Lift left arm skyward, lifting hips high off floor.', 'Keep neck neutral and hold steady.'],
      bodyPositioning: 'Bottom hand flat, top hand vertical; arms form 180° vertical line; legs stacked straight; feet flexed; hips lifted; spine straight; head neutral.',
      targetAreas: 'Primary: Obliques, quadratus lumborum, shoulder stabilizers. Secondary: Gluteus medius, triceps.',
      holdMove: 'Hold: 15–30 s/side (3–5 breaths); Breathing: Steady breaths.',
      romTolerance: 'Lateral body line 175° ± 8°; arm-to-arm 175° ± 10°.',
      landmarks: ['left_wrist (#15)', 'left_shoulder (#11)', 'right_shoulder (#12)', 'right_wrist (#16)', 'left_hip (#23)', 'right_hip (#24)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Lateral body line: [\'right_shoulder\', \'right_hip\', \'right_ankle\'] -> 167–183° (mistake: < 155 (hips sagging toward floor))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Front (torso faces camera)',
      cameraHeight: 'Floor level (0.3 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Torso facing camera to track lateral hip height.',
      mistakes: ['Hips dropping toward floor', 'Top shoulder rolling forward'],
      proTip: 'Drop bottom knee to floor to modify if balance is challenged.',
      avoidIf: 'Wrist or rotator cuff injury.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 167.0,
      maxTriggerAngle: 183.0,
      restAngle: 130.0,
    ),
    ExerciseItem(
      id: 'Y19',
      name: 'Boat Pose',
      sanskritName: 'Navasana',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.absAndCore,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '25 Seconds',
      targetMuscles: ['Rectus Abdominis', 'Hip Flexors', 'Erector Spinae'],
      description: ['Sit with knees bent, feet flat.', 'Lean torso back slightly with flat spine, lift shins parallel to floor (or straighten legs into a V).', 'Reach arms forward parallel to ground.'],
      bodyPositioning: 'Hands reaching forward; arms parallel to floor; legs straight (or shins parallel); feet together; sit-bones grounded; spine straight; head neutral.',
      targetAreas: 'Primary: Rectus abdominis, hip flexors. Secondary: Erector spinae, quads.',
      holdMove: 'Hold: 15–30 s (3–5 breaths); Breathing: Smooth chest breaths.',
      romTolerance: 'Torso-to-thigh V-angle 80° ± 15°; knees 170° ± 10° (or 90° bent).',
      landmarks: ['left_wrist (#15)', 'left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['V-sit hip angle: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 65–95° (mistake: > 115 (collapsing backward))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.25 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Side view showing distinct V shape of torso and thighs.',
      mistakes: ['Rounding lower back', 'Dropping chest down'],
      proTip: 'Keep sternum lifted proud; bend knees to 90° if hamstrings pull.',
      avoidIf: 'Acute lower back pain.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 65.0,
      maxTriggerAngle: 95.0,
      restAngle: 140.0,
    ),
    ExerciseItem(
      id: 'Y20',
      name: 'Bridge Pose',
      sanskritName: 'Setu Bandha Sarvangasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '30 Seconds',
      targetMuscles: ['Glutes', 'Hamstrings', 'Erector Spinae', 'Chest'],
      description: ['Lie supine with knees bent and feet hip-width apart.', 'Lift hips toward ceiling, pressing arms and shoulders firmly into mat.', 'Hold hips high and breathe deeply into chest.'],
      bodyPositioning: 'Hands flat or interlaced under hips; arms grounded; knees bent ~90°; feet flat parallel; hips lifted; spine gently arched; head still looking up.',
      targetAreas: 'Primary: Glutes, hamstrings, erector spinae. Secondary: Chest, quads, core.',
      holdMove: 'Hold: 20–45 s (5–8 breaths); Breathing: Deep belly/chest breaths.',
      romTolerance: 'Hip extension 175° ± 8°; knees 85° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Bridge hip line: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 167–183° (mistake: < 150 (low hips))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.2 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Floor-level side profile on mat.',
      mistakes: ['Splaying knees outward', 'Turning head sideways while in bridge'],
      proTip: 'Imagine squeezing a yoga block between knees to maintain parallel legs.',
      avoidIf: 'Acute neck injury.',
      mappedExerciseType: ExerciseType.bodyweightSquat,
      triggerJoint: 'hip',
      minTriggerAngle: 167.0,
      maxTriggerAngle: 183.0,
      restAngle: 120.0,
    ),
    ExerciseItem(
      id: 'Y21',
      name: 'Bow Pose',
      sanskritName: 'Dhanurasana',
      difficulty: ExerciseDifficulty.advanced,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '20 Seconds',
      targetMuscles: ['Erector Spinae', 'Chest', 'Anterior Shoulders', 'Quads'],
      description: ['Lie prone, bend knees and reach hands back to grasp outer ankles.', 'Inhale, kick feet back firmly into hands to lift chest and thighs off mat.', 'Balance on belly and breathe smoothly.'],
      bodyPositioning: 'Hands grip ankles; arms taut; knees bent; feet flexed/pointed; hips grounded; spine deeply extended; head lifted neutral.',
      targetAreas: 'Primary: Erector spinae, chest, anterior shoulders, quads. Secondary: Glutes, hip flexors.',
      holdMove: 'Hold: 15–25 s (3–5 breaths); Breathing: Steady breathing despite belly pressure.',
      romTolerance: 'Knee flexion 65° ± 15°; shoulder extension ~145° ± 15°.',
      landmarks: ['left_shoulder (#11)', 'left_elbow (#13)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Knee bend: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 50–85° (mistake: > 110 (insufficient kick/lift))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.25 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Floor-level side view capturing bow arch.',
      mistakes: ['Splaying knees wider than hips'],
      proTip: 'Kick legs strongly into hands rather than pulling with arms.',
      avoidIf: 'Hernia, pregnancy, or lumbar injury.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'knee',
      minTriggerAngle: 50.0,
      maxTriggerAngle: 85.0,
      restAngle: 170.0,
    ),
    ExerciseItem(
      id: 'Y22',
      name: 'Camel Pose',
      sanskritName: 'Ustrasana',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.upperBody,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '25 Seconds',
      targetMuscles: ['Chest', 'Hip Flexors', 'Erector Spinae', 'Quads'],
      description: ['Kneel hip-width apart with shins pressed down firmly.', 'Place hands on lower back or reach to touch heels.', 'Lift chest skyward and gently arch backward, pressing hips forward.'],
      bodyPositioning: 'Hands on sacrum or heels; arms straight if on heels; knees 90° vertical; tops of feet flat; hips pressed forward over knees; spine arched; head neutral.',
      targetAreas: 'Primary: Chest, hip flexors, erector spinae. Secondary: Quads, shoulders.',
      holdMove: 'Hold: 15–30 s (3–5 breaths); Breathing: Deep chest breaths.',
      romTolerance: 'Thigh-to-floor 90° ± 10°; hip extension 165° ± 15°.',
      landmarks: ['left_ear (#7)', 'left_shoulder (#11)', 'left_wrist (#15)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Vertical thigh alignment: [\'left_hip\', \'left_knee\', \'left_ankle\'] -> 80–100° (mistake: < 70 (leaning hips back behind knees))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Hip/knee height (0.45 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Side kneeling profile.',
      mistakes: ['Sitting hips back toward heels', 'Dropping head sharply back'],
      proTip: 'Keep hips pressing forward directly over knees.',
      avoidIf: 'Severe neck/back injury or low BP.',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'knee',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 100.0,
      restAngle: 160.0,
    ),
    ExerciseItem(
      id: 'Y23',
      name: 'Seated Forward Fold',
      sanskritName: 'Paschimottanasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '45 Seconds',
      targetMuscles: ['Hamstrings', 'Calves', 'Erector Spinae'],
      description: ['Sit tall with legs extended straight forward on mat.', 'Inhale arms up, exhale hinge from hips to reach toward shins, ankles, or feet.', 'Lengthen spine forward and breathe into back body.'],
      bodyPositioning: 'Hands reach shins/feet; arms extended; legs straight; feet flexed; sit-bones grounded; spine lengthened forward; head neutral.',
      targetAreas: 'Primary: Hamstrings, calves, erector spinae. Secondary: Glutes.',
      holdMove: 'Hold: 30–60 s (5–10 breaths); Breathing: Exhale to lengthen forward.',
      romTolerance: 'Hip flexion 55° ± 20°; knees 175° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Seated hip fold: [\'left_shoulder\', \'left_hip\', \'left_knee\'] -> 35–80° (mistake: > 100 (slumping upright))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.25 m)',
      cameraDistance: '2.0 m away',
      cameraTips: 'Floor-level side seated profile.',
      mistakes: ['Yanking feet with rounded lower back'],
      proTip: 'Sit on a folded blanket or bend knees slightly to hinge cleanly from hips.',
      avoidIf: 'Acute sciatica or disc herniation.',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'hip',
      minTriggerAngle: 35.0,
      maxTriggerAngle: 80.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y24',
      name: 'Legs Up the Wall',
      sanskritName: 'Viparita Karani',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '90 Seconds',
      targetMuscles: ['Hamstrings', 'Venous Return', 'Nervous System Recovery'],
      description: ['Sit sideways next to a wall, then swing legs up vertically as you lie back.', 'Rest arms relaxed at sides with palms turned upward.', 'Allow legs to rest effortlessly against the wall.'],
      bodyPositioning: 'Hands palms up by sides; arms relaxed; legs straight vertically up wall; feet relaxed; hips near wall; spine flat on floor; head neutral.',
      targetAreas: 'Primary: Hamstrings (gentle), venous return, nervous system recovery. Secondary: Lower back.',
      holdMove: 'Hold: 60–180 s (10–20 breaths); Breathing: Slow deep restorative breaths.',
      romTolerance: 'Hip flexion 90° ± 10°; knees 175° ± 10°.',
      landmarks: ['left_shoulder (#11)', 'left_hip (#23)', 'left_knee (#25)', 'left_ankle (#27)'],
      angleRules: ['Wall L-angle: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 80–105° (mistake: > 120 (hips too far from wall))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Side',
      cameraHeight: 'Floor level (0.3 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Side floor view with both wall and mat in frame.',
      mistakes: ['Forcing hips too tight against wall when hamstrings are stiff'],
      proTip: 'Slide hips 10–15 cm back from wall for comfortable hamstring support.',
      avoidIf: 'Glaucoma or uncontrolled high BP.',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'hip',
      minTriggerAngle: 80.0,
      maxTriggerAngle: 105.0,
      restAngle: 175.0,
    ),
    ExerciseItem(
      id: 'Y25',
      name: 'Corpse Pose',
      sanskritName: 'Savasana',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.fullBodyCardio,
      isYoga: true,
      isHoldExercise: true,
      defaultTarget: '120 Seconds',
      targetMuscles: ['Parasympathetic Nervous System', 'Full Body Release'],
      description: ['Lie flat on back, legs slightly apart with feet splayed open naturally.', 'Rest arms slightly away from sides, palms facing up.', 'Close eyes and relax every muscle completely.'],
      bodyPositioning: 'Hands relaxed palms up; arms 20–30° from torso; legs straight relaxed; feet splayed; hips neutral; spine resting naturally; head centered.',
      targetAreas: 'Primary: Parasympathetic nervous system, full-body muscular release. Secondary: Breathing awareness.',
      holdMove: 'Hold: 60–300 s; Breathing: Natural effortless nasal breathing.',
      romTolerance: 'Hip/knee angle 175° ± 5°; symmetry across left/right landmarks.',
      landmarks: ['nose (#0)', 'left_shoulder (#11)', 'right_shoulder (#12)', 'left_hip (#23)', 'right_hip (#24)', 'left_knee (#25)', 'right_knee (#26)', 'left_ankle (#27)', 'right_ankle (#28)'],
      angleRules: ['Supine symmetry: [\'left_shoulder\', \'left_hip\', \'left_ankle\'] -> 170–185° (mistake: < 160 (tilted/asymmetrical rest))'],
      cameraOrientation: 'Landscape',
      cameraAngle: 'Overhead 45° or Side',
      cameraHeight: 'Floor/low height (0.4 m)',
      cameraDistance: '2.0–2.5 m away',
      cameraTips: 'Angled floor view capturing supine symmetry.',
      mistakes: ['Tensing jaw, shoulders, or holding active breath'],
      proTip: 'Place a bolster or rolled pillow under knees to release lower back.',
      avoidIf: 'Late pregnancy (use side-lying recovery instead).',
      mappedExerciseType: ExerciseType.treePose,
      triggerJoint: 'spine',
      minTriggerAngle: 170.0,
      maxTriggerAngle: 185.0,
      restAngle: 150.0,
    ),
  ];

  static ExerciseItem findById(String id) {
    return allExercises.firstWhere(
      (e) => e.id == id,
      orElse: () => allExercises.first,
    );
  }

  // Pre-configured Leap Fitness Group style Workout Routines
  static List<WorkoutRoutine> getRoutines() {
    final upperBeginner = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.upperBody && e.difficulty == ExerciseDifficulty.beginner).toList();
    final upperInter = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.upperBody && e.difficulty == ExerciseDifficulty.intermediate).toList();
    final upperAdv = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.upperBody && e.difficulty == ExerciseDifficulty.advanced).toList();

    final absBeginner = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.absAndCore && e.difficulty == ExerciseDifficulty.beginner).toList();
    final absInter = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.absAndCore && e.difficulty == ExerciseDifficulty.intermediate).toList();
    final absAdv = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.absAndCore && e.difficulty == ExerciseDifficulty.advanced).toList();

    final legsBeginner = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.glutesAndLegs && e.difficulty == ExerciseDifficulty.beginner).toList();
    final legsInter = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.glutesAndLegs && e.difficulty == ExerciseDifficulty.intermediate).toList();
    final legsAdv = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.glutesAndLegs && e.difficulty == ExerciseDifficulty.advanced).toList();

    final fullBeginner = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.fullBodyCardio && e.difficulty == ExerciseDifficulty.beginner).toList();
    final fullInter = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.fullBodyCardio && e.difficulty == ExerciseDifficulty.intermediate).toList();
    final fullAdv = allExercises.where((e) => !e.isYoga && e.bodyFocus == BodyFocusCategory.fullBodyCardio && e.difficulty == ExerciseDifficulty.advanced).toList();

    final yogaBeginner = allExercises.where((e) => e.isYoga && e.difficulty == ExerciseDifficulty.beginner).toList();
    final yogaInter = allExercises.where((e) => e.isYoga && e.difficulty == ExerciseDifficulty.intermediate).toList();
    final yogaAdv = allExercises.where((e) => e.isYoga && e.difficulty == ExerciseDifficulty.advanced).toList();

    return [
      // UPPER BODY (Three sub: Beginner, Intermediate, Advanced)
      WorkoutRoutine(
        id: 'upper_body_beginner',
        title: 'Upper Body • Beginner',
        subtitle: 'Foundational chest & triceps strength with Knee Pushups',
        category: BodyFocusCategory.upperBody,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 8,
        estimatedCalories: 65,
        exercises: upperBeginner,
        gradientColors: const [Color(0xFF1E3C72), Color(0xFF2A5298)],
      ),
      WorkoutRoutine(
        id: 'upper_body_intermediate',
        title: 'Upper Body • Intermediate',
        subtitle: 'Standard Pushup mastery with full-plank control',
        category: BodyFocusCategory.upperBody,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 12,
        estimatedCalories: 110,
        exercises: upperInter,
        gradientColors: const [Color(0xFF2962FF), Color(0xFF1565C0)],
      ),
      WorkoutRoutine(
        id: 'upper_body_advanced',
        title: 'Upper Body • Advanced',
        subtitle: 'Deltoid pike press & chair dips for peak pressing power',
        category: BodyFocusCategory.upperBody,
        difficulty: ExerciseDifficulty.advanced,
        durationMinutes: 16,
        estimatedCalories: 160,
        exercises: upperAdv,
        gradientColors: const [Color(0xFF311B92), Color(0xFF512DA8)],
      ),

      // ABS & CORE (Three sub: Beginner, Intermediate, Advanced)
      WorkoutRoutine(
        id: 'abs_core_beginner',
        title: 'Abs & Core • Beginner',
        subtitle: 'Isometric plank holding & standing oblique crunches',
        category: BodyFocusCategory.absAndCore,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 10,
        estimatedCalories: 75,
        exercises: absBeginner,
        gradientColors: const [Color(0xFFE65100), Color(0xFFF57C00)],
      ),
      WorkoutRoutine(
        id: 'abs_core_intermediate',
        title: 'Abs & Core • Intermediate',
        subtitle: 'Dynamic rotational bicycle crunches for deep abdominal burn',
        category: BodyFocusCategory.absAndCore,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 12,
        estimatedCalories: 105,
        exercises: absInter,
        gradientColors: const [Color(0xFFEF6C00), Color(0xFFFF9800)],
      ),
      WorkoutRoutine(
        id: 'abs_core_advanced',
        title: 'Abs & Core • Advanced',
        subtitle: 'Plank Jacks plyometric core bracing & stabilization',
        category: BodyFocusCategory.absAndCore,
        difficulty: ExerciseDifficulty.advanced,
        durationMinutes: 14,
        estimatedCalories: 135,
        exercises: absAdv,
        gradientColors: const [Color(0xFFBF360C), Color(0xFFD84315)],
      ),

      // GLUTES & LEGS (Three sub: Beginner, Intermediate, Advanced)
      WorkoutRoutine(
        id: 'glutes_legs_beginner',
        title: 'Glutes & Legs • Beginner',
        subtitle: 'Squats, lunges, glute bridges, butt kicks & chair support',
        category: BodyFocusCategory.glutesAndLegs,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 15,
        estimatedCalories: 120,
        exercises: legsBeginner,
        gradientColors: const [Color(0xFFC2185B), Color(0xFFE91E63)],
      ),
      WorkoutRoutine(
        id: 'glutes_legs_intermediate',
        title: 'Glutes & Legs • Intermediate',
        subtitle: 'Squat jumps, forward/reverse lunges & lateral speed skaters',
        category: BodyFocusCategory.glutesAndLegs,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 18,
        estimatedCalories: 165,
        exercises: legsInter,
        gradientColors: const [Color(0xFFAD1457), Color(0xFFD81B60)],
      ),
      WorkoutRoutine(
        id: 'glutes_legs_advanced',
        title: 'Glutes & Legs • Advanced',
        subtitle: 'High-impact explosive unilateral jumping split lunges',
        category: BodyFocusCategory.glutesAndLegs,
        difficulty: ExerciseDifficulty.advanced,
        durationMinutes: 14,
        estimatedCalories: 150,
        exercises: legsAdv,
        gradientColors: const [Color(0xFF880E4F), Color(0xFFC2185B)],
      ),

      // FULL BODY & CARDIO (Three sub: Beginner, Intermediate, Advanced)
      WorkoutRoutine(
        id: 'full_body_beginner',
        title: 'Full Body • Beginner',
        subtitle: 'Jumping jacks, high knees, lateral shuffles & toe taps',
        category: BodyFocusCategory.fullBodyCardio,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 14,
        estimatedCalories: 125,
        exercises: fullBeginner,
        gradientColors: const [Color(0xFF00695C), Color(0xFF00897B)],
      ),
      WorkoutRoutine(
        id: 'full_body_intermediate',
        title: 'Full Body • Intermediate',
        subtitle: 'Reverse tabletop crab walk posterior chain endurance',
        category: BodyFocusCategory.fullBodyCardio,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 12,
        estimatedCalories: 110,
        exercises: fullInter,
        gradientColors: const [Color(0xFF00796B), Color(0xFF009688)],
      ),
      WorkoutRoutine(
        id: 'full_body_advanced',
        title: 'Full Body • Advanced',
        subtitle: 'Mountain climbers, full burpees & inchworm walkouts',
        category: BodyFocusCategory.fullBodyCardio,
        difficulty: ExerciseDifficulty.advanced,
        durationMinutes: 20,
        estimatedCalories: 210,
        exercises: fullAdv,
        gradientColors: const [Color(0xFF004D40), Color(0xFF00695C)],
      ),

      // YOGA (SEPARATE: Beginner, Intermediate, Advanced)
      WorkoutRoutine(
        id: 'yoga_beginner',
        title: 'Yoga • Beginner Foundation',
        subtitle: '12 restorative & alignment asanas (Tadasana to Savasana)',
        category: BodyFocusCategory.yogaMobility,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 25,
        estimatedCalories: 85,
        exercises: yogaBeginner,
        gradientColors: const [Color(0xFF4A148C), Color(0xFF6A1B9A)],
      ),
      WorkoutRoutine(
        id: 'yoga_intermediate',
        title: 'Yoga • Intermediate Flow',
        subtitle: '10 strength & balance asanas (Warrior I/II, Downward Dog, Tree)',
        category: BodyFocusCategory.yogaMobility,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 22,
        estimatedCalories: 115,
        exercises: yogaInter,
        gradientColors: const [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
      ),
      WorkoutRoutine(
        id: 'yoga_advanced',
        title: 'Yoga • Advanced Mastery',
        subtitle: 'Warrior III balance, Side Plank & prone Bow Pose',
        category: BodyFocusCategory.yogaMobility,
        difficulty: ExerciseDifficulty.advanced,
        durationMinutes: 15,
        estimatedCalories: 95,
        exercises: yogaAdv,
        gradientColors: const [Color(0xFF311B92), Color(0xFF4A148C)],
      ),
    ];
  }

  // ---------------------------------------------------------------------------
  // CONTEXT-AWARE ROUTINE CATALOGS FOR LEAP FITNESS ARCHITECTURE
  // ---------------------------------------------------------------------------

  /// Returns workouts tailored to the selected Body Focus category:
  /// - Abs (Beginner, Intermediate, Advanced)
  /// - Chest (Beginner, Intermediate, Advanced)
  /// - Arm (Beginner, Intermediate, Advanced)
  /// - Leg (Beginner, Intermediate, Advanced)
  /// - Shoulder & Back (Beginner, Intermediate, Advanced)
  static List<WorkoutRoutine> getRoutinesForFocus(String focus) {
    switch (focus) {
      case 'Abs':
        return [
          WorkoutRoutine(
            id: 'abs_beginner',
            title: 'ABS BEGINNER',
            subtitle: '16 Workouts • 20 mins • Core Activation',
            category: BodyFocusCategory.absAndCore,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 20,
            estimatedCalories: 110,
            exercises: [
              findById('A01'), // Jumping Jacks (warm-up)
              findById('A19'), // Forearm Plank (30s)
              findById('A24'), // Standing Oblique Crunches (16 reps)
              findById('A23'), // Bicycle Crunches (16 reps)
              findById('Y12'), // Cat-Cow Stretch (10 breaths)
              findById('Y11'), // Child's Pose (45s cooldown)
            ],
            gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
          ),
          WorkoutRoutine(
            id: 'abs_intermediate',
            title: 'ABS INTERMEDIATE',
            subtitle: '21 Workouts • 26 mins • Deep Core Sculpt',
            category: BodyFocusCategory.absAndCore,
            difficulty: ExerciseDifficulty.intermediate,
            durationMinutes: 26,
            estimatedCalories: 165,
            exercises: [
              findById('A21'), // Mountain Climbers (24 reps)
              findById('A23'), // Bicycle Crunches (20 reps)
              findById('A19'), // Forearm Plank (45s)
              findById('A20'), // Side Plank (20s/side)
              findById('Y19'), // Boat Pose (25s)
              findById('Y10'), // Cobra Pose (25s)
            ],
            gradientColors: const [Color(0xFF0052CC), Color(0xFF003E99)],
          ),
          WorkoutRoutine(
            id: 'abs_advanced',
            title: 'ABS ADVANCED',
            subtitle: '24 Workouts • 32 mins • Hardcore Six-Pack Burn',
            category: BodyFocusCategory.absAndCore,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 32,
            estimatedCalories: 230,
            exercises: [
              findById('A25'), // Plank Jacks (20 reps)
              findById('A21'), // Mountain Climbers (32 reps)
              findById('Y18'), // Side Plank Vasisthasana (30s/side)
              findById('A23'), // Bicycle Crunches (24 reps)
              findById('Y19'), // Boat Pose (35s)
              findById('A22'), // Burpees (10 reps)
              findById('Y11'), // Child's Pose (45s)
            ],
            gradientColors: const [Color(0xFF003E99), Color(0xFF002766)],
          ),
        ];

      case 'Chest':
        return [
          WorkoutRoutine(
            id: 'chest_beginner',
            title: 'CHEST BEGINNER',
            subtitle: '11 Workouts • 14 mins • Pressing Fundamentals',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 14,
            estimatedCalories: 95,
            exercises: [
              findById('A01'), // Jumping Jacks
              findById('A10'), // Wall Pushups
              findById('A11'), // Knee Pushups
              findById('Y10'), // Cobra Pose
              findById('Y11'), // Child's Pose
            ],
            gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
          ),
          WorkoutRoutine(
            id: 'chest_intermediate',
            title: 'CHEST INTERMEDIATE',
            subtitle: '15 Workouts • 20 mins • Pectoral Hypertrophy',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.intermediate,
            durationMinutes: 20,
            estimatedCalories: 150,
            exercises: [
              findById('A12'), // Standard Pushups
              findById('A13'), // Wide Arm Pushups
              findById('A11'), // Knee Pushups
              findById('A19'), // Forearm Plank
              findById('Y09'), // Upward Dog
              findById('Y11'), // Child's Pose
            ],
            gradientColors: const [Color(0xFF0052CC), Color(0xFF003E99)],
          ),
          WorkoutRoutine(
            id: 'chest_advanced',
            title: 'CHEST ADVANCED',
            subtitle: '19 Workouts • 26 mins • High-Volume Calisthenics',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 26,
            estimatedCalories: 215,
            exercises: [
              findById('A15'), // Decline Pushups
              findById('A14'), // Diamond Pushups
              findById('A13'), // Wide Arm Pushups
              findById('A12'), // Standard Pushups
              findById('A22'), // Burpees
              findById('Y10'), // Cobra Pose
            ],
            gradientColors: const [Color(0xFF003E99), Color(0xFF002766)],
          ),
        ];

      case 'Arm':
        return [
          WorkoutRoutine(
            id: 'arm_beginner',
            title: 'ARM BEGINNER',
            subtitle: '12 Workouts • 15 mins • Bicep & Tricep Toning',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 15,
            estimatedCalories: 90,
            exercises: [
              findById('A18'), // Punches
              findById('A11'), // Knee Pushups
              findById('A24'), // Standing Oblique Crunches
              findById('Y01'), // Mountain Pose
              findById('Y11'), // Child's Pose
            ],
            gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
          ),
          WorkoutRoutine(
            id: 'arm_intermediate',
            title: 'ARM INTERMEDIATE',
            subtitle: '17 Workouts • 22 mins • Tricep Dip & Press Power',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.intermediate,
            durationMinutes: 22,
            estimatedCalories: 155,
            exercises: [
              findById('A17'), // Chair Dips
              findById('A18'), // Punches
              findById('A12'), // Standard Pushups
              findById('Y17'), // Plank Pose (Phalakasana)
              findById('Y04'), // Warrior II
            ],
            gradientColors: const [Color(0xFF0052CC), Color(0xFF003E99)],
          ),
          WorkoutRoutine(
            id: 'arm_advanced',
            title: 'ARM ADVANCED',
            subtitle: '21 Workouts • 28 mins • Peak Calisthenic Arms',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 28,
            estimatedCalories: 220,
            exercises: [
              findById('A16'), // Pike Pushups
              findById('A14'), // Diamond Pushups
              findById('A17'), // Chair Dips
              findById('A18'), // Punches
              findById('A20'), // Side Plank
            ],
            gradientColors: const [Color(0xFF003E99), Color(0xFF002766)],
          ),
        ];

      case 'Leg':
        return [
          WorkoutRoutine(
            id: 'leg_beginner',
            title: 'LEG BEGINNER',
            subtitle: '14 Workouts • 17 mins • Glute & Quad Foundation',
            category: BodyFocusCategory.glutesAndLegs,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 17,
            estimatedCalories: 120,
            exercises: [
              findById('A03'), // Butt Kicks
              findById('A04'), // Bodyweight Squat
              findById('A05'), // Chair Squat
              findById('A07'), // Stationary Lunge
              findById('Y20'), // Bridge Pose
            ],
            gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
          ),
          WorkoutRoutine(
            id: 'leg_intermediate',
            title: 'LEG INTERMEDIATE',
            subtitle: '18 Workouts • 24 mins • Plyometric Explosiveness',
            category: BodyFocusCategory.glutesAndLegs,
            difficulty: ExerciseDifficulty.intermediate,
            durationMinutes: 24,
            estimatedCalories: 185,
            exercises: [
              findById('A02'), // High Knees
              findById('A06'), // Squat Jumps
              findById('A08'), // Forward & Backward Lunge
              findById('Y13'), // Chair Pose
              findById('Y03'), // Warrior I
            ],
            gradientColors: const [Color(0xFF0052CC), Color(0xFF003E99)],
          ),
          WorkoutRoutine(
            id: 'leg_advanced',
            title: 'LEG ADVANCED',
            subtitle: '23 Workouts • 30 mins • Unilateral Leg Power',
            category: BodyFocusCategory.glutesAndLegs,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 30,
            estimatedCalories: 260,
            exercises: [
              findById('A09'), // Lunge Jumps
              findById('A06'), // Squat Jumps
              findById('Y05'), // Warrior III
              findById('Y14'), // Eagle Pose
              findById('Y15'), // Half Moon Pose
            ],
            gradientColors: const [Color(0xFF003E99), Color(0xFF002766)],
          ),
        ];

      case 'Butt':
        return [
          WorkoutRoutine(
            id: 'butt_beginner',
            title: 'BUTT BEGINNER',
            subtitle: '14 Workouts • 15 mins • Glute Activation & Toning',
            category: BodyFocusCategory.glutesAndLegs,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 15,
            estimatedCalories: 105,
            exercises: [
              findById('A03'), // Butt Kicks
              findById('A05'), // Chair Squat
              findById('Y20'), // Bridge Pose
              findById('A07'), // Stationary Lunge
              findById('Y11'), // Child's Pose
            ],
            gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
          ),
          WorkoutRoutine(
            id: 'butt_intermediate',
            title: 'BUTT INTERMEDIATE',
            subtitle: '18 Workouts • 21 mins • Booty Shaping & Glute Hypertrophy',
            category: BodyFocusCategory.glutesAndLegs,
            difficulty: ExerciseDifficulty.intermediate,
            durationMinutes: 21,
            estimatedCalories: 165,
            exercises: [
              findById('A04'), // Bodyweight Squat
              findById('A08'), // Forward & Backward Lunge
              findById('Y20'), // Bridge Pose
              findById('Y05'), // Warrior III
              findById('Y07'), // Extended Side Angle
            ],
            gradientColors: const [Color(0xFF0052CC), Color(0xFF003E99)],
          ),
          WorkoutRoutine(
            id: 'butt_advanced',
            title: 'BUTT ADVANCED',
            subtitle: '22 Workouts • 28 mins • Hip Thrusts, Bridges & Glute Power',
            category: BodyFocusCategory.glutesAndLegs,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 28,
            estimatedCalories: 240,
            exercises: [
              findById('A06'), // Squat Jumps
              findById('A09'), // Lunge Jumps
              findById('Y05'), // Warrior III
              findById('Y13'), // Chair Pose
              findById('Y24'), // Reclining Butterfly Stretch
            ],
            gradientColors: const [Color(0xFF003E99), Color(0xFF002766)],
          ),
        ];

      case 'Shoulder & Back':
      default:
        return [
          WorkoutRoutine(
            id: 'shoulder_back_beginner',
            title: 'SHOULDER & BACK BEGINNER',
            subtitle: '12 Workouts • 15 mins • Postural Alignment',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 15,
            estimatedCalories: 95,
            exercises: [
              findById('A18'), // Punches
              findById('Y08'), // Downward-Facing Dog
              findById('Y10'), // Cobra Pose
              findById('Y12'), // Cat-Cow Stretch
              findById('Y11'), // Child's Pose
            ],
            gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
          ),
          WorkoutRoutine(
            id: 'shoulder_back_intermediate',
            title: 'SHOULDER & BACK INTERMEDIATE',
            subtitle: '16 Workouts • 21 mins • Scapular & Deltoid Strength',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.intermediate,
            durationMinutes: 21,
            estimatedCalories: 160,
            exercises: [
              findById('A16'), // Pike Pushups
              findById('Y08'), // Downward Dog
              findById('Y09'), // Upward Dog
              findById('A17'), // Chair Dips
              findById('Y22'), // Camel Pose
            ],
            gradientColors: const [Color(0xFF0052CC), Color(0xFF003E99)],
          ),
          WorkoutRoutine(
            id: 'shoulder_back_advanced',
            title: 'SHOULDER & BACK ADVANCED',
            subtitle: '20 Workouts • 28 mins • Posterior Chain Mastery',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 28,
            estimatedCalories: 225,
            exercises: [
              findById('A16'), // Pike Pushups
              findById('Y21'), // Bow Pose (Dhanurasana)
              findById('Y17'), // Plank Pose
              findById('Y09'), // Upward Dog
              findById('Y05'), // Warrior III
            ],
            gradientColors: const [Color(0xFF003E99), Color(0xFF002766)],
          ),
        ];
    }
  }

  /// Popular Goals Routines (Keep Fit, Build Muscle, Burn Fat)
  static List<WorkoutRoutine> getRoutinesForGoal(String goal) {
    switch (goal) {
      case 'Build Muscle':
        return [
          WorkoutRoutine(
            id: 'intense_leg_transformation',
            title: 'Intense Leg Transformation',
            subtitle: 'Hypertrophic squat & lunge combinations for powerful legs',
            category: BodyFocusCategory.glutesAndLegs,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 31,
            estimatedCalories: 280,
            exercises: [
              findById('A04'), // Bodyweight Squat
              findById('A06'), // Squat Jumps
              findById('A08'), // Forward & Backward Lunge
              findById('A09'), // Lunge Jumps
              findById('Y13'), // Chair Pose
              findById('Y20'), // Bridge Pose
            ],
            gradientColors: const [Color(0xFF1E3A8A), Color(0xFF1D4ED8)],
          ),
          WorkoutRoutine(
            id: 'seven_min_strong_arms',
            title: '7 Min Strong Arms',
            subtitle: 'Rapid high-intensity arm toning circuit without equipment',
            category: BodyFocusCategory.upperBody,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 7,
            estimatedCalories: 65,
            exercises: [
              findById('A18'), // Punches
              findById('A11'), // Knee Pushups
              findById('A17'), // Chair Dips
              findById('A10'), // Wall Pushups
            ],
            gradientColors: const [Color(0xFF2563EB), Color(0xFF3B82F6)],
          ),
          WorkoutRoutine(
            id: 'booty_shaping_lifting',
            title: 'Booty Shaping & Butt Lifting',
            subtitle: 'Targeted glute activation, hip abduction and bridging',
            category: BodyFocusCategory.glutesAndLegs,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 30,
            estimatedCalories: 260,
            exercises: [
              findById('A03'), // Butt Kicks
              findById('A07'), // Stationary Lunge
              findById('A04'), // Bodyweight Squat
              findById('Y20'), // Bridge Pose
              findById('Y05'), // Warrior III
            ],
            gradientColors: const [Color(0xFF7C3AED), Color(0xFF6D28D9)],
          ),
        ];

      case 'Burn Fat':
        return [
          WorkoutRoutine(
            id: 'belly_fat_burner_hiit',
            title: 'Belly Fat Burner HIIT',
            subtitle: 'Metabolic calorie torching with core intervals',
            category: BodyFocusCategory.fullBodyCardio,
            difficulty: ExerciseDifficulty.intermediate,
            durationMinutes: 20,
            estimatedCalories: 185,
            exercises: [
              findById('A01'), // Jumping Jacks
              findById('A21'), // Mountain Climbers
              findById('A23'), // Bicycle Crunches
              findById('A02'), // High Knees
              findById('A19'), // Forearm Plank
            ],
            gradientColors: const [Color(0xFFEA580C), Color(0xFFC2410C)],
          ),
          WorkoutRoutine(
            id: 'lose_fat_no_jumping',
            title: 'Lose Fat (No Jumping!)',
            subtitle: 'Low impact joint-friendly fat loss for apartment workouts',
            category: BodyFocusCategory.fullBodyCardio,
            difficulty: ExerciseDifficulty.intermediate,
            durationMinutes: 18,
            estimatedCalories: 145,
            exercises: [
              findById('A04'), // Bodyweight Squat
              findById('A07'), // Stationary Lunge
              findById('A18'), // Punches
              findById('A24'), // Standing Oblique Crunches
              findById('Y17'), // Plank Pose
            ],
            gradientColors: const [Color(0xFF059669), Color(0xFF047857)],
          ),
          WorkoutRoutine(
            id: 'full_body_calorie_killer',
            title: 'Full Body Calorie Killer',
            subtitle: 'Maximum cardiovascular burn & full body metabolic output',
            category: BodyFocusCategory.fullBodyCardio,
            difficulty: ExerciseDifficulty.advanced,
            durationMinutes: 25,
            estimatedCalories: 240,
            exercises: [
              findById('A22'), // Burpees
              findById('A06'), // Squat Jumps
              findById('A25'), // Plank Jacks
              findById('A09'), // Lunge Jumps
              findById('A21'), // Mountain Climbers
            ],
            gradientColors: const [Color(0xFFDC2626), Color(0xFFB91C1C)],
          ),
        ];

      case 'Keep Fit':
      default:
        return [
          WorkoutRoutine(
            id: 'daily_morning_warmup',
            title: 'Daily Morning Warm-Up',
            subtitle: 'Energizing full body flow to awaken mobility & circulation',
            category: BodyFocusCategory.fullBodyCardio,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 8,
            estimatedCalories: 50,
            exercises: [
              findById('A01'), // Jumping Jacks
              findById('A18'), // Punches
              findById('Y12'), // Cat-Cow Stretch
              findById('Y08'), // Downward Dog
              findById('Y01'), // Mountain Pose
            ],
            gradientColors: const [Color(0xFF0284C7), Color(0xFF0369A1)],
          ),
          WorkoutRoutine(
            id: 'desk_worker_posture_fix',
            title: 'Desk Worker Posture Fix',
            subtitle: 'Undo anterior tilt, forward head posture & tight hips',
            category: BodyFocusCategory.yogaMobility,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 10,
            estimatedCalories: 60,
            exercises: [
              findById('Y10'), // Cobra Pose
              findById('Y08'), // Downward Dog
              findById('Y11'), // Child's Pose
              findById('Y20'), // Bridge Pose
              findById('Y23'), // Seated Forward Fold
            ],
            gradientColors: const [Color(0xFF4F46E5), Color(0xFF4338CA)],
          ),
          WorkoutRoutine(
            id: 'core_activation_balance',
            title: 'Core Activation & Balance',
            subtitle: 'Gentle core bracing and unilateral postural balance',
            category: BodyFocusCategory.absAndCore,
            difficulty: ExerciseDifficulty.beginner,
            durationMinutes: 12,
            estimatedCalories: 85,
            exercises: [
              findById('A19'), // Forearm Plank
              findById('Y02'), // Tree Pose
              findById('A24'), // Standing Oblique Crunches
              findById('Y11'), // Child's Pose
            ],
            gradientColors: const [Color(0xFF0D9488), Color(0xFF0F766E)],
          ),
        ];
    }
  }

  /// Challenge routines (28 Days Full Body & Sculpt Body)
  static List<WorkoutRoutine> getChallengeRoutines() {
    return [
      WorkoutRoutine(
        id: 'challenge_full_body_day1',
        title: '28 DAYS FULL BODY CHALLENGE',
        subtitle: 'Start your body-toning journey to target all muscle groups in 4 weeks!',
        category: BodyFocusCategory.fullBodyCardio,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 16,
        estimatedCalories: 130,
        exercises: [
          findById('A01'), // Jumping Jacks
          findById('A04'), // Bodyweight Squat
          findById('A12'), // Standard Pushups
          findById('A19'), // Forearm Plank
          findById('A02'), // High Knees
          findById('Y11'), // Child's Pose
        ],
        gradientColors: const [Color(0xFF0066FF), Color(0xFF004FD6)],
      ),
      WorkoutRoutine(
        id: 'challenge_sculpt_body_day1',
        title: '28 DAYS SCULPT BODY CHALLENGE',
        subtitle: 'Sculpt and firm target zones with progressive daily routines.',
        category: BodyFocusCategory.glutesAndLegs,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 18,
        estimatedCalories: 155,
        exercises: [
          findById('A03'), // Butt Kicks
          findById('A07'), // Stationary Lunge
          findById('A06'), // Squat Jumps
          findById('A24'), // Standing Oblique Crunches
          findById('Y20'), // Bridge Pose
        ],
        gradientColors: const [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
      ),
    ];
  }

  /// Stretch & Warm-Up routines
  static List<WorkoutRoutine> getStretchRoutines() {
    return [
      WorkoutRoutine(
        id: 'back_stretching',
        title: 'Back Stretching',
        subtitle: 'Decompress lumbar vertebrae & open thoracic cage',
        category: BodyFocusCategory.yogaMobility,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 10,
        estimatedCalories: 45,
        exercises: [
          findById('Y12'), // Cat-Cow Stretch
          findById('Y08'), // Downward-Facing Dog
          findById('Y10'), // Cobra Pose
          findById('Y11'), // Child's Pose
          findById('Y25'), // Corpse Pose
        ],
        gradientColors: const [Color(0xFF6366F1), Color(0xFF4F46E5)],
      ),
      WorkoutRoutine(
        id: 'full_body_stretching',
        title: 'Full Body Stretching',
        subtitle: 'Release full-body muscle tension after strenuous workouts',
        category: BodyFocusCategory.yogaMobility,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 12,
        estimatedCalories: 55,
        exercises: [
          findById('Y16'), // Standing Forward Fold
          findById('Y06'), // Triangle Pose
          findById('Y07'), // Extended Side Angle
          findById('Y23'), // Seated Forward Fold
          findById('Y11'), // Child's Pose
        ],
        gradientColors: const [Color(0xFF8B5CF6), Color(0xFF7C3AED)],
      ),
    ];
  }

  /// Discover Tab curated workouts
  static List<WorkoutRoutine> getDiscoverCurations() {
    return [
      WorkoutRoutine(
        id: 'moves_4_abs',
        title: 'Only 4 Moves for Abs',
        subtitle: '4 simple exercises only! Burn belly fat and firm your abs fast.',
        category: BodyFocusCategory.absAndCore,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 10,
        estimatedCalories: 90,
        exercises: [
          findById('A21'), // Mountain Climbers
          findById('A23'), // Bicycle Crunches
          findById('A19'), // Forearm Plank
          findById('A25'), // Plank Jacks
        ],
        gradientColors: const [Color(0xFF1E293B), Color(0xFF0F172A)],
      ),
      WorkoutRoutine(
        id: 'belly_fat_burner_hiit_beginner',
        title: 'Belly Fat Burner HIIT Beginner',
        subtitle: 'Calorie torching without complex equipment',
        category: BodyFocusCategory.fullBodyCardio,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 20,
        estimatedCalories: 150,
        exercises: [
          findById('A01'), // Jumping Jacks
          findById('A04'), // Bodyweight Squat
          findById('A24'), // Standing Oblique Crunches
          findById('A18'), // Punches
          findById('Y11'), // Child's Pose
        ],
        gradientColors: const [Color(0xFF0284C7), Color(0xFF0369A1)],
      ),
      WorkoutRoutine(
        id: 'lose_fat_no_jumping_curation',
        title: 'Lose Fat (No Jumping!)',
        subtitle: 'Low-impact cardiovascular endurance without knee strain',
        category: BodyFocusCategory.fullBodyCardio,
        difficulty: ExerciseDifficulty.intermediate,
        durationMinutes: 20,
        estimatedCalories: 160,
        exercises: [
          findById('A04'), // Bodyweight Squat
          findById('A07'), // Stationary Lunge
          findById('A18'), // Punches
          findById('A24'), // Standing Oblique Crunches
          findById('A19'), // Forearm Plank
        ],
        gradientColors: const [Color(0xFF10B981), Color(0xFF059669)],
      ),
      WorkoutRoutine(
        id: 'stay_active_stay_in_shape',
        title: 'Stay active, stay in shape',
        subtitle: '5 balanced exercises to keep you energized every single day',
        category: BodyFocusCategory.fullBodyCardio,
        difficulty: ExerciseDifficulty.beginner,
        durationMinutes: 15,
        estimatedCalories: 110,
        exercises: [
          findById('A01'), // Jumping Jacks
          findById('A04'), // Bodyweight Squat
          findById('A11'), // Knee Pushups
          findById('Y04'), // Warrior II
          findById('Y11'), // Child's Pose
        ],
        gradientColors: const [Color(0xFF334155), Color(0xFF1E293B)],
      ),
    ];
  }
}
