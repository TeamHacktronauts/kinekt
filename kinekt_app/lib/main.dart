import 'package:flutter/material.dart';
import 'core/theme/kinekt_theme.dart';
import 'services/consent_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/bento_home_screen.dart';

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
      title: 'Kinekt — Vernacular Edge-AI Coach',
      debugShowCheckedModeBanner: false,
      theme: KinektTheme.darkTheme,
      home: isAlreadyOnboarded
          ? BentoHomeScreen(consentService: consentService)
          : OnboardingScreen(consentService: consentService),
    );
  }
}
