import 'package:flutter/material.dart';
import '../services/consent_service.dart';
import 'onboarding/onboarding_flow_screen.dart';

/// Leap Fitness & Kinekt Onboarding Screen.
/// Wraps the 9-step Onboarding Flow translated from the official UI specs.
class OnboardingScreen extends StatelessWidget {
  final ConsentService consentService;
  final List<OnboardingStepType> stepOrder;

  const OnboardingScreen({
    super.key,
    required this.consentService,
    this.stepOrder = OnboardingFlowScreen.defaultOrder,
  });

  @override
  Widget build(BuildContext context) {
    return OnboardingFlowScreen(
      consentService: consentService,
      stepOrder: stepOrder,
    );
  }
}
