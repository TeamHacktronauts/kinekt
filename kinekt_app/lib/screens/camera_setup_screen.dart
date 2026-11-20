import 'package:flutter/material.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import 'live_hud_screen.dart';

/// Legacy CameraSetupScreen replaced by quick single-sentence TTS and text
/// directly below the camera viewport in [LiveHudScreen].
class CameraSetupScreen extends StatelessWidget {
  final ExerciseItem exercise;
  final UserConsent userConsent;
  final ConsentService consentService;

  const CameraSetupScreen({
    super.key,
    required this.exercise,
    required this.userConsent,
    required this.consentService,
  });

  @override
  Widget build(BuildContext context) {
    return LiveHudScreen(
      exercise: exercise.mappedExerciseType,
      exerciseItem: exercise,
      userConsent: userConsent,
      consentService: consentService,
    );
  }
}
