import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kinekt_app/core/theme/kinekt_theme.dart';
import 'package:kinekt_app/screens/training_tab.dart';
import 'package:kinekt_app/screens/discover_tab.dart';
import 'package:kinekt_app/screens/exercise_detail_screen.dart';
import 'package:kinekt_app/screens/report_tab.dart';
import 'package:kinekt_app/screens/settings_tab.dart';
import 'package:kinekt_app/screens/custom_workout_screen.dart';
import 'package:kinekt_app/screens/add_exercises_screen.dart';
import 'package:kinekt_app/screens/workout_player_screen.dart';
import 'package:kinekt_app/screens/workout_detail_screen.dart';
import 'package:kinekt_app/screens/post_set_summary_screen.dart';
import 'package:kinekt_app/screens/history_screen.dart';
import 'package:kinekt_app/screens/live_hud_screen.dart';
import 'package:kinekt_app/models/exercise_data.dart';
import 'package:kinekt_app/models/session_telemetry.dart';
import 'package:kinekt_app/services/consent_service.dart';
import 'package:kinekt_app/widgets/exercise_anatomy_modal.dart';
import 'package:kinekt_app/widgets/kinetic_ui.dart';

void main() {
  setUp(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    // Tall logical viewport (540 x 10000) so lazily-built ListView children
    // below the fold are realised during copy assertions.
    binding.platformDispatcher.views.first.physicalSize = const Size(1080, 20000);
    binding.platformDispatcher.views.first.devicePixelRatio = 2.0;
  });

  tearDown(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.resetPhysicalSize();
    binding.platformDispatcher.views.first.resetDevicePixelRatio();
  });

  testWidgets('TrainingTab renders Kinekt header (no Home Workout/Training subtext), weekly goal, challenges, and real routines',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const TrainingTab(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Header: shows Kinekt, not HOME WORKOUT or Training subtext
    expect(find.text('Kinekt'), findsOneWidget);
    expect(find.text('HOME WORKOUT'), findsNothing);
    expect(find.text('Training'), findsNothing);
    expect(find.text('PRO'), findsOneWidget);
    expect(find.text('Search 50 workouts, plans, poses...'), findsOneWidget);

    // Verify Weekly Goal
    expect(find.text('Weekly Goal'), findsOneWidget);
    expect(
      find.textContaining('The best time to start building your new self is always'),
      findsOneWidget,
    );

    // Verify Challenge
    expect(find.textContaining('CHALLENGE'), findsOneWidget);
    expect(find.text('28 DAYS'), findsWidgets);
    expect(find.text('START DAY 1'), findsWidgets);

    // Verify Body Focus with real routine data
    expect(find.text('Body Focus'), findsOneWidget);
    expect(find.text('Abs'), findsOneWidget);
    expect(find.text('Abs Beginner'), findsOneWidget);
    expect(find.text('Abs Intermediate'), findsOneWidget);
  });

  testWidgets('DiscoverTab renders Only 4 Moves for Abs, Picks for you, and Exercise Library with 50 moves',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const DiscoverTab(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('DISCOVER'), findsOneWidget);
    expect(find.text('Only 4 Moves for Abs'), findsOneWidget);
    expect(find.text('Picks for you'), findsOneWidget);
    expect(find.text('All (50)'), findsOneWidget);
    expect(find.text('Aerobics (25)'), findsOneWidget);
    expect(find.text('Yoga & Zen (25)'), findsOneWidget);
    expect(find.text('Exercise Library'), findsOneWidget);
    expect(find.text('Build Custom Workout'), findsOneWidget);
    // Verify fire streak icon with 5 is removed from DiscoverTab header
    expect(find.descendant(of: find.byType(KineticAppBar), matching: find.byIcon(Icons.local_fire_department_rounded)), findsNothing);
  });

  testWidgets('ExerciseDetailScreen renders exact Bodyweight Squat technique, BlazePose vision, and muscle heatmap',
      (WidgetTester tester) async {
    final squat = ExerciseCatalog.allExercises.firstWhere((e) => e.id == 'A04');

    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: ExerciseDetailScreen(exercise: squat),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Header & Hero
    expect(find.text('Bodyweight Squat'), findsOneWidget);
    expect(find.text('BlazePose AI Calibrated'), findsOneWidget);
    expect(find.descendant(of: find.byType(KineticAppBar), matching: find.byIcon(Icons.local_fire_department_rounded)), findsNothing);

    // Verify Metric Ribbon
    expect(find.text('Target Volume'), findsOneWidget);
    expect(find.text('Est. Time'), findsOneWidget);
    expect(find.text('Burn'), findsOneWidget);

    // Verify BlazePose Vision Card
    expect(find.text('MediaPipe Vision'), findsOneWidget);
    expect(find.text('90° Target'), findsOneWidget);
    expect(find.text('45° Plane'), findsOneWidget);

    // Verify Muscle Heatmap Section
    expect(find.text('FOCUS AREA'), findsOneWidget);
    expect(find.text('Kinetic Heatmap'), findsOneWidget);
    expect(find.text('Anterior (Front)'), findsOneWidget);
    expect(find.text('Posterior (Back)'), findsOneWidget);

    // Verify 4-phase execution steps
    expect(find.text('Execution Steps'), findsOneWidget);
    expect(find.text('Setup & Stance'), findsOneWidget);
    expect(find.text('The Controlled Descent'), findsOneWidget);
    expect(find.text('The Bottom Depth'), findsOneWidget);
    expect(find.text('The Powerful Ascent'), findsOneWidget);

    // Verify Biomechanics Cue Card
    expect(find.text('Biomechanics Cue Card'), findsOneWidget);
    expect(find.text('Neutral Spine'), findsOneWidget);
    expect(find.text('Knees Track Toes'), findsOneWidget);
    expect(find.text('Midfoot Balance'), findsOneWidget);
    expect(find.text('Chest Proud'), findsOneWidget);

    // Verify Common Mistakes
    expect(find.text('COMMON MISTAKES'), findsOneWidget);
    expect(find.text('Knees Caving Inward (Valgus)'), findsOneWidget);
    expect(find.text('Heels Lifting Off Floor'), findsOneWidget);
    expect(find.text('Excessive Lumbar Forward Lean'), findsOneWidget);

    // Verify Safety Notice & Floating CTA
    expect(find.text('Safety & Contraindications'), findsOneWidget);
    expect(find.text('START AI SQUAT SESSION'), findsOneWidget);
  });

  testWidgets('LiveHudScreen renders clean single-sentence camera setup and body alignment message below camera HUD',
      (WidgetTester tester) async {
    final squat = ExerciseCatalog.allExercises.firstWhere((e) => e.id == 'A04');

    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: LiveHudScreen(
          exercise: squat.mappedExerciseType,
          exerciseItem: squat,
          userConsent: const UserConsent(),
          consentService: ConsentService(),
        ),
      ),
    );
    await tester.pump();

    // Verify single-sentence setup and alignment messages below the camera HUD
    expect(find.descendant(of: find.byType(KineticAppBar), matching: find.byIcon(Icons.local_fire_department_rounded)), findsNothing);
    expect(
      find.text('Place your phone upright 2 meters away at waist level for an optimal angle.'),
      findsOneWidget,
    );
    expect(
      find.text('Step back until your head, torso, and feet are completely visible inside the camera frame.'),
      findsOneWidget,
    );
    expect(find.text('Play Audio'), findsOneWidget);

    // Verify Mirror mode is removed from AI session
    expect(find.text('Mirror Mode'), findsNothing);
    expect(find.byIcon(Icons.flip_camera_ios_rounded), findsNothing);

    // Verify Heart Rate and Burned kcal are removed from telemetry
    expect(find.text('Heart Rate'), findsNothing);
    expect(find.text('Burned'), findsNothing);
    expect(find.text('kcal'), findsNothing);

    // Verify Telemetry card and Angle Guides controls remain intact
    expect(find.text('Telemetry'), findsOneWidget);
    expect(find.text('Angle Guides'), findsOneWidget);
  });

  testWidgets('ReportTab renders 3 stats, history week strip, weight chart, and milestone (no ads, Kinekt header)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const ReportTab(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Kinekt'), findsOneWidget);
    expect(find.text('KINETIC PULSE'), findsNothing);
    expect(find.text('REPORT'), findsNothing);
    expect(find.text('Workouts'), findsOneWidget);
    expect(find.text('Kcal'), findsOneWidget);
    expect(find.text('Minutes'), findsOneWidget);
    expect(find.text('History'), findsOneWidget);
    expect(find.text('Day Streak'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Log'), findsOneWidget);
    expect(find.text('Consistency pays off!'), findsOneWidget);
    // Verify fire streak icon with 5 is removed from ReportTab header
    expect(find.descendant(of: find.byType(KineticAppBar), matching: find.byIcon(Icons.local_fire_department_rounded)), findsNothing);
  });

  testWidgets('SettingsTab renders Backup & Restore, GO PREMIUM, and settings options (no ads)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const SettingsTab(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('PREFERENCES'), findsOneWidget);
    expect(find.text('Backup & Restore'), findsOneWidget);
    expect(find.text('GO PREMIUM'), findsOneWidget);
    expect(find.text('Workout Settings'), findsOneWidget);
    expect(find.text('Voice Options (TTS)'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Terms of Service'), findsOneWidget);
    // Verify fire streak icon with 5 is removed from SettingsTab header
    expect(find.descendant(of: find.byType(KineticAppBar), matching: find.byIcon(Icons.local_fire_department_rounded)), findsNothing);
    expect(find.text('Version 2.4.0 (Build 182) • BlazePose Core v3.2'), findsOneWidget);

    // Verify removed sections are absent
    expect(find.text('Sync to Health Connect'), findsNothing);
    expect(find.text('Suggest Other Features'), findsNothing);
    expect(find.text('Remove All Ads'), findsNothing);
    expect(find.text('DEVELOPER & DIAGNOSTICS'), findsNothing);
    expect(find.text('Open Source Licenses'), findsNothing);

    // Test Privacy Policy modal popup
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.text('DPDP Act 2026 & Zero-Video Guarantee'), findsOneWidget);
    expect(find.text('Zero-Video-Upload Guarantee'), findsOneWidget);
    await tester.tap(find.text('CLOSE'));
    await tester.pumpAndSettle();

    // Test Terms of Service modal popup
    await tester.tap(find.text('Terms of Service'));
    await tester.pumpAndSettle();
    expect(find.text('CDSCO 2026 General Movement Wellness Terms'), findsOneWidget);
    expect(find.text('General Movement Wellness Notice'), findsOneWidget);
    await tester.tap(find.text('CLOSE'));
    await tester.pumpAndSettle();
  });

  testWidgets('CustomWorkoutScreen renders coach avatar and Create button',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const CustomWorkoutScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CUSTOM WORKOUT'), findsOneWidget);
    expect(find.text('You can design your personalized plans to align with your goals.'), findsOneWidget);
    expect(find.text('Create'), findsOneWidget);
  });

  testWidgets('AddExercisesScreen renders the Morning Core & Burn custom builder',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const AddExercisesScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Morning Core & Burn'), findsOneWidget);
    expect(find.text('Custom Builder Mode'), findsOneWidget);
    expect(find.text('Save Plan'), findsOneWidget);
    expect(find.text('Routine Flow'), findsOneWidget);
    expect(find.text('Add Exercises'), findsOneWidget);
    expect(find.text('Muscle Group Activation'), findsOneWidget);
    expect(find.text('START WORKOUT'), findsOneWidget);
    expect(find.descendant(of: find.byType(KineticAppBar), matching: find.byIcon(Icons.local_fire_department_rounded)), findsNothing);
    expect(find.text('BlazePose AI On'), findsOneWidget);
    expect(find.text('Preview Flow'), findsOneWidget);
    expect(find.text('Reset Defaults'), findsOneWidget);
  });

  testWidgets('WorkoutPlayerScreen renders Ready to Go countdown and exercise name (no ads)',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const WorkoutPlayerScreen(
          exerciseName: 'JUMPING JACKS',
        ),
      ),
    );
    await tester.pump();

    expect(find.text('READY TO GO!'), findsOneWidget);
    expect(find.text('JUMPING JACKS'), findsOneWidget);
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('WorkoutDetailScreen renders routine breakdown, exercises list, and Start Workout',
      (WidgetTester tester) async {
    final routine = ExerciseCatalog.getRoutines().first;

    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: WorkoutDetailScreen(
          routine: routine,
          userConsent: const UserConsent(),
          consentService: ConsentService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(routine.title), findsOneWidget);
    expect(find.text('START WORKOUT'), findsOneWidget);
    expect(find.descendant(of: find.byType(KineticAppBar), matching: find.byIcon(Icons.local_fire_department_rounded)), findsNothing);
    expect(find.text('EXERCISES IN THIS ROUTINE'), findsOneWidget);
  });

  testWidgets('ExerciseAnatomyModal renders focus areas and muscle map',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const Scaffold(
          body: ExerciseAnatomyModal(
            exerciseName: 'JUMPING JACKS',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('JUMPING JACKS'), findsOneWidget);
    expect(find.text('FOCUS AREA'), findsOneWidget);
    expect(find.text('Shoulders'), findsOneWidget);
    expect(find.text('Quadriceps'), findsOneWidget);
    expect(find.text('COMMON MISTAKES'), findsOneWidget);
    expect(find.text('Landing too hard'), findsOneWidget);
    expect(find.text('CLOSE'), findsOneWidget);
  });

  testWidgets('TrainingTab allows switching to Butt focus showing Butt Beginner',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const TrainingTab(),
      ),
    );
    await tester.pumpAndSettle();

    // Tap Butt chip
    final buttChip = find.text('Butt');
    expect(buttChip, findsOneWidget);
    await tester.tap(buttChip);
    await tester.pumpAndSettle();

    expect(find.text('Butt Beginner'), findsOneWidget);
    expect(find.text('Butt Intermediate'), findsOneWidget);
  });

  testWidgets('HistoryScreen renders past sessions header, calendar, and metrics',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const HistoryScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('WORKOUT HISTORY'), findsOneWidget);
    expect(find.text('WORKOUTS'), findsOneWidget);
    expect(find.text('NOVEMBER 2026'), findsOneWidget);
    expect(find.text('PAST SESSIONS & RECORDS'), findsOneWidget);
  });

  testWidgets('PostSetSummaryScreen renders celebration, metrics, AI form score, feedback and weight card',
      (WidgetTester tester) async {
    final telemetry = SessionTelemetry(
      sessionId: 'test_session_123',
      userId: 'test_user',
      exercise: ExerciseType.jumpingJacks,
      totalReps: 30,
      durationSeconds: 120.0,
      detectedFaultsSummary: const {},
      language: 'en',
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: PostSetSummaryScreen(
          telemetry: telemetry,
          peakWireframe: const {},
          userConsent: const UserConsent(),
          consentService: ConsentService(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Nice, you've completed exercise!"), findsOneWidget);
    expect(find.text('AI Biomechanical Form'), findsOneWidget);
    expect(find.text('How do you feel?'), findsOneWidget);
    expect(find.text('Too hard'), findsOneWidget);
    expect(find.text('Just right'), findsOneWidget);
    expect(find.text('Too easy'), findsOneWidget);
    expect(find.text('AI Rest Coach'), findsOneWidget);
    expect(find.text('Weight & BMI'), findsOneWidget);
    expect(find.text('NEXT'), findsOneWidget);
    expect(find.descendant(of: find.byType(KineticAppBar), matching: find.byIcon(Icons.local_fire_department_rounded)), findsNothing);
  });

  testWidgets('WorkoutPlayerScreen: rep exercises show total reps (e.g. 16x) and DONE button starts rest timer',
      (WidgetTester tester) async {
    const squatEx = ExerciseItem(
      id: 'A04',
      name: 'Bodyweight Squat',
      difficulty: ExerciseDifficulty.beginner,
      bodyFocus: BodyFocusCategory.glutesAndLegs,
      isYoga: false,
      isHoldExercise: false,
      defaultTarget: '16 Reps',
      targetMuscles: ['Quads', 'Glutes'],
      description: ['Squat down', 'Stand up'],
      bodyPositioning: 'Feet shoulder-width',
      targetAreas: 'Legs',
      holdMove: 'None',
      romTolerance: 'None',
      landmarks: [],
      angleRules: [],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Front',
      cameraHeight: 'Hip',
      cameraDistance: '2m',
      cameraTips: 'Clear view',
      mistakes: [],
      proTip: 'Keep chest high',
      avoidIf: 'Knee pain',
      mappedExerciseType: ExerciseType.bodyweightSquat,
      triggerJoint: 'knee',
      minTriggerAngle: 80,
      maxTriggerAngle: 110,
      restAngle: 160,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const WorkoutPlayerScreen(
          exercises: [squatEx, squatEx],
        ),
      ),
    );
    await tester.pump();

    // Skip ready countdown to get to active exercise
    final skipReady = find.byIcon(Icons.chevron_right_rounded);
    if (skipReady.evaluate().isNotEmpty) {
      await tester.tap(skipReady);
      await tester.pump();
    }

    // Must show total reps (16x) and TOTAL REPS, not "+1 REP"
    expect(find.text('16x'), findsOneWidget);
    expect(find.text('TOTAL REPS'), findsOneWidget);
    expect(find.text('+1 REP'), findsNothing);
    expect(find.text('DONE'), findsOneWidget);

    // Tapping DONE finishes the reps and starts rest timer immediately
    await tester.tap(find.text('DONE'));
    await tester.pump();

    expect(find.text('REST'), findsOneWidget);
    expect(find.text('00:20'), findsOneWidget);
  });

  testWidgets('WorkoutPlayerScreen: timed exercises show countdown timer and transition to rest timer on end',
      (WidgetTester tester) async {
    const plankEx = ExerciseItem(
      id: 'P01',
      name: 'Forearm Plank',
      difficulty: ExerciseDifficulty.intermediate,
      bodyFocus: BodyFocusCategory.absAndCore,
      isYoga: false,
      isHoldExercise: true,
      defaultTarget: '30 Seconds',
      targetMuscles: ['Core'],
      description: ['Hold forearm plank'],
      bodyPositioning: 'Straight line',
      targetAreas: 'Core',
      holdMove: 'Hold 30s',
      romTolerance: 'None',
      landmarks: [],
      angleRules: [],
      cameraOrientation: 'Portrait',
      cameraAngle: 'Side',
      cameraHeight: 'Floor',
      cameraDistance: '2m',
      cameraTips: 'Full body view',
      mistakes: [],
      proTip: 'Brace core',
      avoidIf: 'Lower back pain',
      mappedExerciseType: ExerciseType.plank,
      triggerJoint: 'hip',
      minTriggerAngle: 165,
      maxTriggerAngle: 180,
      restAngle: 175,
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: KinektTheme.lightTheme,
        home: const WorkoutPlayerScreen(
          exercises: [plankEx, plankEx],
        ),
      ),
    );
    await tester.pump();

    // Skip ready countdown
    final skipReady = find.byIcon(Icons.chevron_right_rounded);
    if (skipReady.evaluate().isNotEmpty) {
      await tester.tap(skipReady);
      await tester.pump();
    }

    // Must show countdown timer and COUNTDOWN TIMER, and PAUSE button
    expect(find.text('00:30'), findsOneWidget);
    expect(find.text('COUNTDOWN TIMER'), findsOneWidget);
    expect(find.text('PAUSE'), findsOneWidget);

    // Advance 30 seconds for timer to end
    await tester.pump(const Duration(seconds: 30));

    // Rest interval starts immediately!
    expect(find.text('REST'), findsOneWidget);
    expect(find.text('00:20'), findsOneWidget);
  });
}
