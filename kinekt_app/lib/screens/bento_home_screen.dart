import 'package:flutter/material.dart';
import '../services/consent_service.dart';
import 'main_shell_screen.dart';

/// BentoHomeScreen wraps the Main 4-Tab Shell (Training, Discover, Report, Settings)
/// replicating the exact Leap Fitness Group Home Workout design system.
class BentoHomeScreen extends StatelessWidget {
  final ConsentService consentService;

  const BentoHomeScreen({super.key, required this.consentService});

  @override
  Widget build(BuildContext context) {
    return MainShellScreen(consentService: consentService);
  }
}
