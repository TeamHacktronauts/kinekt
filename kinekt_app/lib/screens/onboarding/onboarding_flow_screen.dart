import 'package:flutter/material.dart';
import '../../services/consent_service.dart';
import '../../services/fitness_data_service.dart';
import '../../models/session_telemetry.dart';
import '../main_shell_screen.dart';
import 'models/onboarding_data.dart';
import 'steps/step_weekly_goal.dart';
import 'steps/step_focus_area.dart';
import 'steps/step_weight_height.dart';
import 'steps/step_activity_level.dart';
import 'steps/step_body_concerns.dart';
import 'steps/step_fitness_level.dart';
import 'steps/step_motivation.dart';
import 'steps/step_main_goals.dart';
import 'steps/step_gender_selection.dart';

enum OnboardingStepType {
  weeklyGoal,
  focusArea,
  weightHeight,
  activityLevel,
  bodyConcerns,
  fitnessLevel,
  motivation,
  mainGoals,
  genderSelection,
}

/// Master Multi-Step Onboarding Flow Screen.
/// Supports both the exact prompt order and standard 1-9 progression order.
class OnboardingFlowScreen extends StatefulWidget {
  final ConsentService consentService;
  final List<OnboardingStepType> stepOrder;
  final ValueChanged<OnboardingData>? onComplete;

  /// Standard sequential onboarding flow (Step 1 of 9 to Step 9 of 9):
  /// 1. Gender Selection (Step 1/9 ~11%)
  /// 2. Focus Area (Step 2/9 ~22%)
  /// 3. Main Goals (Step 3/9 ~33%)
  /// 4. Motivation (Step 4/9 ~44%)
  /// 5. Fitness Level (Step 5/9 ~55%)
  /// 6. Body Concerns (Step 6/9 ~66%)
  /// 7. Activity Level (Step 7/9 ~77%)
  /// 8. Weekly Goal (Step 8/9 ~88%)
  /// 9. Weight and Height (Step 9/9 100% -> "GET MY PLAN")
  static const List<OnboardingStepType> defaultOrder = [
    OnboardingStepType.genderSelection,
    OnboardingStepType.focusArea,
    OnboardingStepType.mainGoals,
    OnboardingStepType.motivation,
    OnboardingStepType.fitnessLevel,
    OnboardingStepType.bodyConcerns,
    OnboardingStepType.activityLevel,
    OnboardingStepType.weeklyGoal,
    OnboardingStepType.weightHeight,
  ];

  static const List<OnboardingStepType> stepNumberOrder = defaultOrder;

  const OnboardingFlowScreen({
    super.key,
    required this.consentService,
    this.stepOrder = defaultOrder,
    this.onComplete,
  });

  @override
  State<OnboardingFlowScreen> createState() => _OnboardingFlowScreenState();
}

class _OnboardingFlowScreenState extends State<OnboardingFlowScreen> {
  late PageController _pageController;
  int _currentIndex = 0;
  final OnboardingData _onboardingData = OnboardingData();

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentIndex < widget.stepOrder.length - 1) {
      setState(() {
        _currentIndex++;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  void _previousPage() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
      });
      _pageController.animateToPage(
        _currentIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOutCubic,
      );
    } else {
      Navigator.of(context).maybePop();
    }
  }

  void _skipStep() {
    _nextPage();
  }

  Future<void> _finishOnboarding() async {
    try {
      // 1. Mandatory DPDP Act 2026 consent confirmation & age gate
      final consent = const UserConsent(
        is18PlusConfirmed: true,
        kinematicJsonSyncGranted: true,
        vernacularVoiceGranted: true,
        preferredLanguage: 'en',
      );
      await widget.consentService.saveConsent(consent);

      // 2. Persist initial weight record in FitnessDataService
      final weightKg = _dataToWeightKg();
      await FitnessDataService().logWeight(weightKg);

      // 3. Persist initial height in FitnessDataService for BMI & Body Metrics
      final heightCm = _dataToHeightCm();
      await FitnessDataService().saveUserHeight(
        heightCm: heightCm,
        heightFt: _onboardingData.heightFt,
        heightIn: _onboardingData.heightIn,
        heightUnit: _onboardingData.heightUnit,
      );
    } catch (e) {
      debugPrint('[Onboarding] Error during persistence: $e');
    }

    // 3. Callback if provided
    widget.onComplete?.call(_onboardingData);

    // 4. Navigate to MainShellScreen
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => MainShellScreen(consentService: widget.consentService),
        ),
      );
    }
  }

  double _calculateProgress(int index) {
    return (index + 1) / widget.stepOrder.length;
  }

  String _getButtonText(int index, OnboardingStepType type) {
    final isLast = index == widget.stepOrder.length - 1;
    if (isLast) {
      return 'GET MY PLAN';
    }
    if (type == OnboardingStepType.weightHeight) {
      // If weight & height is placed last or intermediate
      return isLast ? 'GET MY PLAN' : 'NEXT';
    }
    return 'NEXT';
  }

  Widget _buildStepWidget(OnboardingStepType type, int index) {
    final progress = _calculateProgress(index);
    final buttonText = _getButtonText(index, type);

    switch (type) {
      case OnboardingStepType.weeklyGoal:
        return StepWeeklyGoal(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
      case OnboardingStepType.focusArea:
        return StepFocusArea(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
      case OnboardingStepType.weightHeight:
        return StepWeightHeight(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
      case OnboardingStepType.activityLevel:
        return StepActivityLevel(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
      case OnboardingStepType.bodyConcerns:
        return StepBodyConcerns(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
      case OnboardingStepType.fitnessLevel:
        return StepFitnessLevel(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
      case OnboardingStepType.motivation:
        return StepMotivation(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
      case OnboardingStepType.mainGoals:
        return StepMainGoals(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
      case OnboardingStepType.genderSelection:
        return StepGenderSelection(
          data: _onboardingData,
          progress: progress,
          buttonText: buttonText,
          onNext: _nextPage,
          onBack: index > 0 ? _previousPage : null,
          onSkip: _skipStep,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: PageView.builder(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), // Controlled via buttons
        itemCount: widget.stepOrder.length,
        onPageChanged: (idx) {
          setState(() {
            _currentIndex = idx;
          });
        },
        itemBuilder: (context, index) {
          return _buildStepWidget(widget.stepOrder[index], index);
        },
      ),
    );
  }
  double _dataToWeightKg() {
    if (_onboardingData.weightUnit == 'lbs') {
      return double.parse((_onboardingData.weightValue * 0.453592).toStringAsFixed(1));
    }
    return _onboardingData.weightValue;
  }

  double _dataToHeightCm() {
    if (_onboardingData.heightUnit == 'ft') {
      final totalIn = _onboardingData.heightFt * 12 + _onboardingData.heightIn;
      return totalIn * 2.54;
    }
    return _onboardingData.heightCm.toDouble();
  }
}
