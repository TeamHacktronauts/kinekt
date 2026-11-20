import 'package:flutter/material.dart';
import 'core/theme/kinekt_theme.dart';
import 'services/consent_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final consentService = ConsentService();
  final consent = await consentService.loadConsent();

  runApp(KinektApp(
    consentService: consentService,
    isAlreadyOnboarded: consent.is18PlusConfirmed,
  ));
}

class KinektApp extends StatelessWidget {
  final ConsentService consentService;
  final bool isAlreadyOnboarded;

  const KinektApp({
    super.key,
    required this.consentService,
    required this.isAlreadyOnboarded,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Home Workout — No Equipment',
      debugShowCheckedModeBanner: false,
      theme: KinektTheme.lightTheme,
      home: isAlreadyOnboarded
          ? MainShellScreen(consentService: consentService)
          : OnboardingScreen(consentService: consentService),
    );
  }
}
