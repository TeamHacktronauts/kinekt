import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kinekt_app/core/theme/kinekt_theme.dart';
import 'package:kinekt_app/services/consent_service.dart';
import 'package:kinekt_app/services/fitness_data_service.dart';
import 'package:kinekt_app/screens/onboarding/models/onboarding_data.dart';
import 'package:kinekt_app/screens/onboarding/onboarding_flow_screen.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_weekly_goal.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_focus_area.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_weight_height.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_activity_level.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_body_concerns.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_fitness_level.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_motivation.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_main_goals.dart';
import 'package:kinekt_app/screens/onboarding/steps/step_gender_selection.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.physicalSize = const Size(1080, 2400);
    binding.platformDispatcher.views.first.devicePixelRatio = 2.0;
  });

  tearDown(() {
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    binding.platformDispatcher.views.first.resetPhysicalSize();
    binding.platformDispatcher.views.first.resetDevicePixelRatio();
  });

  Widget wrapWithMaterial(Widget child) {
    return MaterialApp(
      theme: KinektTheme.lightTheme,
      home: child,
    );
  }

  group('Onboarding Step 1: Weekly Goal', () {
    testWidgets('Renders title, subtitle, training days, and first day selector', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepWeeklyGoal(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Set your weekly goal'), findsOneWidget);
      expect(
        find.text('We recommend training at least 3 days weekly for a better result.'),
        findsOneWidget,
      );
      expect(find.text('Weekly training days'), findsOneWidget);
      expect(find.text('First day of week'), findsOneWidget);
      expect(find.text('SUNDAY'), findsOneWidget);

      // Verify numbers 1 to 7 are present
      for (int i = 1; i <= 7; i++) {
        expect(find.text('$i'), findsOneWidget);
      }

      // Tap day 5
      await tester.tap(find.text('5'));
      await tester.pumpAndSettle();
      expect(data.weeklyTrainingDays, equals(5));

      // Tap NEXT
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Onboarding Step 2: Focus Area', () {
    testWidgets('Renders title and 5 focus area cards with selection', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepFocusArea(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Please choose your focus area'), findsOneWidget);
      expect(find.text('Full Body'), findsOneWidget);
      expect(find.text('Arm'), findsOneWidget);
      expect(find.text('Chest'), findsOneWidget);
      expect(find.text('Abs'), findsOneWidget);
      expect(find.text('Leg'), findsOneWidget);

      // Default selected is Abs
      expect(data.focusArea, equals('Abs'));

      // Tap Chest
      await tester.tap(find.text('Chest'));
      await tester.pumpAndSettle();
      expect(data.focusArea, equals('Chest'));

      // Tap NEXT
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Onboarding Step 3: Weight and Height', () {
    testWidgets('Renders weight and height pickers with unit controls', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepWeightHeight(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Let us know you better'), findsOneWidget);
      expect(
        find.text('Let us know you better to help boost your workout results'),
        findsOneWidget,
      );
      expect(find.text('Weight'), findsOneWidget);
      expect(find.text('Height'), findsOneWidget);
      expect(find.text('165.0'), findsOneWidget);
      expect(find.text('lbs'), findsWidgets);
      expect(find.text('5'), findsOneWidget);
      expect(find.text('ft'), findsWidgets);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('in'), findsOneWidget);

      // Switch weight to kg
      await tester.tap(find.text('kg'));
      await tester.pumpAndSettle();
      expect(data.weightUnit, equals('kg'));

      // Switch height to cm
      await tester.tap(find.text('cm'));
      await tester.pumpAndSettle();
      expect(data.heightUnit, equals('cm'));

      // Tap CTA button
      await tester.tap(find.text('GET MY PLAN'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Onboarding Step 4: Activity Level', () {
    testWidgets('Renders activity question and 4 level cards', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepActivityLevel(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("What's your activity\nlevel?"), findsOneWidget);
      expect(find.text('Sedentary'), findsOneWidget);
      expect(find.text('Lightly active'), findsOneWidget);
      expect(find.text('Moderately active'), findsOneWidget);
      expect(find.text('Very active'), findsOneWidget);

      // Tap Very active
      await tester.tap(find.text('Very active'));
      await tester.pumpAndSettle();
      expect(data.activityLevel, equals('Very active'));

      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Onboarding Step 5: Body Concerns', () {
    testWidgets('Renders callout and discomfort options with interactive multi-select', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepBodyConcerns(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Any discomfort or concerns with your body?'), findsOneWidget);
      expect(
        find.text('This helps us focus on areas needing extra care and customize your fitness journey.'),
        findsOneWidget,
      );
      expect(find.text('None'), findsOneWidget);
      expect(find.text('Knee'), findsOneWidget);
      expect(find.text('Lower back'), findsOneWidget);
      expect(find.text('Shoulder'), findsOneWidget);
      expect(find.text('Ankle'), findsOneWidget);
      expect(find.text('Wrist'), findsOneWidget);

      // Default is None
      expect(data.bodyConcerns, contains('None'));

      // Tap Ankle -> selects Ankle, deselects None
      await tester.tap(find.text('Ankle'));
      await tester.pumpAndSettle();
      expect(data.bodyConcerns.contains('Ankle'), isTrue);
      expect(data.bodyConcerns.contains('None'), isFalse);

      // Tap Wrist -> both Ankle and Wrist selected
      await tester.tap(find.text('Wrist'));
      await tester.pumpAndSettle();
      expect(data.bodyConcerns.contains('Ankle'), isTrue);
      expect(data.bodyConcerns.contains('Wrist'), isTrue);

      // Tap Knee -> deselects None, selects Knee
      await tester.tap(find.text('Knee'));
      await tester.pumpAndSettle();
      expect(data.bodyConcerns.contains('Knee'), isTrue);
      expect(data.bodyConcerns.contains('None'), isFalse);

      // Tap Lower back -> both Knee and Lower back selected
      await tester.tap(find.text('Lower back'));
      await tester.pumpAndSettle();
      expect(data.bodyConcerns.contains('Knee'), isTrue);
      expect(data.bodyConcerns.contains('Lower back'), isTrue);

      // Tap None -> clears others
      await tester.tap(find.text('None'));
      await tester.pumpAndSettle();
      expect(data.bodyConcerns, equals(['None']));

      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Onboarding Step 6: Fitness Level (Push-ups)', () {
    testWidgets('Renders pushups question and levels', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepFitnessLevel(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('How many push-ups can you do at one time?'), findsOneWidget);
      expect(find.text('Beginner'), findsOneWidget);
      expect(find.text('3-5 push-ups'), findsOneWidget);
      expect(find.text('Intermediate'), findsOneWidget);
      expect(find.text('5-10 push-ups'), findsOneWidget);
      expect(find.text('Advanced'), findsOneWidget);
      expect(find.text('At least 10'), findsOneWidget);

      // Tap Intermediate
      await tester.tap(find.text('Intermediate'));
      await tester.pumpAndSettle();
      expect(data.fitnessLevel, equals('Intermediate'));

      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Onboarding Step 7: Motivation', () {
    testWidgets('Renders motivation question and 4 choices', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepMotivation(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('What motivates you the most?'), findsOneWidget);
      expect(find.text('Feel confident'), findsOneWidget);
      expect(find.text('Release stress'), findsOneWidget);
      expect(find.text('Improve health'), findsOneWidget);
      expect(find.text('Boost energy'), findsOneWidget);

      // Tap Release stress
      await tester.tap(find.text('Release stress'));
      await tester.pumpAndSettle();
      expect(data.motivation, equals('Release stress'));

      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Onboarding Step 8: Main Goals', () {
    testWidgets('Renders 3 main goal options with illustrations', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepMainGoals(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('What are your main\ngoals?'), findsOneWidget);
      expect(find.text('Lose Weight'), findsOneWidget);
      expect(find.text('Burn fat & get lean'), findsOneWidget);
      expect(find.text('Build Muscle'), findsOneWidget);
      expect(find.text('Tone & increase mass'), findsOneWidget);
      expect(find.text('Keep Fit'), findsOneWidget);
      expect(find.text('Health & everyday vitality'), findsOneWidget);

      // Tap Build Muscle
      await tester.tap(find.text('Build Muscle'));
      await tester.pumpAndSettle();
      expect(data.mainGoal, equals('Build Muscle'));

      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Onboarding Step 9: Gender Selection', () {
    testWidgets('Renders gender question and Male / Female choices', (tester) async {
      final data = OnboardingData();
      bool nextCalled = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          StepGenderSelection(
            data: data,
            onNext: () => nextCalled = true,
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text("What's your gender?"), findsOneWidget);
      expect(find.text('Let us know you better'), findsOneWidget);
      expect(find.text('Male'), findsOneWidget);
      expect(find.text('Female'), findsOneWidget);
      // Verify no network image placeholders are used
      expect(find.byType(Image), findsNothing);
      // Verify custom male and female vector elements are present
      expect(find.byType(CustomPaint), findsWidgets);

      // Tap Male
      await tester.tap(find.text('Male'));
      await tester.pumpAndSettle();
      expect(data.gender, equals('Male'));

      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();
      expect(nextCalled, isTrue);
    });
  });

  group('Full OnboardingFlowScreen Sequence', () {
    testWidgets('Steps through the flow in exact requested order and saves profile', (tester) async {
      final consentService = ConsentService();
      bool completed = false;

      await tester.pumpWidget(
        wrapWithMaterial(
          OnboardingFlowScreen(
            consentService: consentService,
            onComplete: (data) {
              completed = true;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Gender Selection
      expect(find.text("What's your gender?"), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Step 2: Focus Area
      expect(find.text('Please choose your focus area'), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Step 3: Main Goals
      expect(find.text('What are your main\ngoals?'), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Step 4: Motivation
      expect(find.text('What motivates you the most?'), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Step 5: Fitness Level
      expect(find.text('How many push-ups can you do at one time?'), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Step 6: Body Concerns
      expect(find.text('Any discomfort or concerns with your body?'), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Step 7: Activity Level
      expect(find.text("What's your activity\nlevel?"), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Step 8: Weekly Goal
      expect(find.text('Set your weekly goal'), findsOneWidget);
      await tester.tap(find.text('NEXT'));
      await tester.pumpAndSettle();

      // Step 9: Weight and Height (Final Step: GET MY PLAN)
      expect(find.text('Let us know you better'), findsOneWidget);
      expect(find.text('GET MY PLAN'), findsOneWidget);
      await tester.tap(find.text('GET MY PLAN'));
      await tester.pumpAndSettle();

      expect(completed, isTrue);

      // Verify height is persisted in FitnessDataService
      final savedHeight = await FitnessDataService().getUserHeightData();
      expect(savedHeight['heightCm'], isNotNull);
    });
  });
}
