import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'core/theme/kinekt_theme.dart';
import 'services/auth_service.dart';
import 'services/consent_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/main_shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.white,
    systemNavigationBarIconBrightness: Brightness.dark,
    systemNavigationBarDividerColor: Colors.transparent,
  ));

  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    await AuthService().initialize();
  } catch (e) {
    debugPrint('[Firebase] Startup notice (running in local/offline mode): $e');
  }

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
      title: 'Kinekt',
      debugShowCheckedModeBanner: false,
      theme: KinektTheme.lightTheme,
      home: isAlreadyOnboarded
          ? MainShellScreen(consentService: consentService)
          : OnboardingScreen(consentService: consentService),
    );
  }
}
