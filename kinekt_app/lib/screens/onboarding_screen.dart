import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import 'bento_home_screen.dart';

/// Leap Fitness Onboarding & Privacy Architecture Screen
/// Ensures 18+ Age Gate compliance, Vernacular language preference selection,
/// and DPDP Act 2026 Zero-Video-Upload architecture verification.
class OnboardingScreen extends StatefulWidget {
  final ConsentService consentService;

  const OnboardingScreen({super.key, required this.consentService});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  bool _is18Plus = false;
  bool _kinematicSync = true;
  bool _voiceProcessing = true;
  String _selectedLanguage = 'en';
  final TextEditingController _coachCodeController = TextEditingController();

  final List<Map<String, String>> _languages = [
    {'code': 'en', 'name': 'English', 'native': 'English'},
    {'code': 'hi', 'name': 'Hindi', 'native': 'हिन्दी'},
    {'code': 'bn', 'name': 'Bengali', 'native': 'বাংলা'},
    {'code': 'hinglish', 'name': 'Hinglish', 'native': 'Hinglish'},
  ];

  @override
  void initState() {
    super.initState();
    _loadExistingConsent();
  }

  Future<void> _loadExistingConsent() async {
    final consent = await widget.consentService.loadConsent();
    if (mounted) {
      setState(() {
        _is18Plus = consent.is18PlusConfirmed;
        _kinematicSync = consent.kinematicJsonSyncGranted;
        _voiceProcessing = consent.vernacularVoiceGranted;
        _selectedLanguage = consent.preferredLanguage;
        if (consent.linkedCoachCode != null) {
          _coachCodeController.text = consent.linkedCoachCode!;
        }
      });
    }
  }

  Future<void> _saveAndProceed() async {
    if (!_is18Plus) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please confirm that you are 18 years or older to proceed.'),
          backgroundColor: KinektTheme.leapRed,
        ),
      );
      return;
    }

    final consent = UserConsent(
      is18PlusConfirmed: _is18Plus,
      kinematicJsonSyncGranted: _kinematicSync,
      vernacularVoiceGranted: _voiceProcessing,
      preferredLanguage: _selectedLanguage,
      linkedCoachCode: _coachCodeController.text.trim().toUpperCase(),
    );

    await widget.consentService.saveConsent(consent);

    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (_) => BentoHomeScreen(consentService: widget.consentService),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KinektTheme.darkBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Brand Badge
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      gradient: KinektTheme.flameGradient,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: KinektTheme.leapFlame.withValues(alpha: 0.4),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.flash_on, color: Colors.white, size: 24),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KINEKT FITNESS',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.0,
                          color: Colors.white,
                        ),
                      ),
                      Text(
                        'NO EQUIPMENT • EDGE-AI COACH',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: KinektTheme.leapFlame,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 28),

              const Text(
                'TRANSFORM YOUR BODY\nIN 30 DAYS AT HOME',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                  letterSpacing: 0.2,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Zero equipment needed. Real-time BlazePose joint posture tracking processed 100% in volatile phone RAM.',
                style: TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
              ),

              const SizedBox(height: 22),

              // DPDP Zero-Video-Upload Guarantee Badge
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: KinektTheme.darkSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: KinektTheme.leapGreen.withValues(alpha: 0.35)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: KinektTheme.leapGreen, size: 24),
                    SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'DPDP Act 2026 Zero-Video Guarantee: Only 2KB numeric joint coordinates are calculated. Video recording is impossible.',
                        style: TextStyle(fontSize: 11.5, color: Colors.white, height: 1.35),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // 18+ Mandatory Age Gate Checkbox
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: _is18Plus ? KinektTheme.leapFlame.withValues(alpha: 0.12) : KinektTheme.darkSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _is18Plus ? KinektTheme.leapFlame : KinektTheme.darkBorder,
                    width: 1.5,
                  ),
                ),
                child: CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _is18Plus,
                  activeColor: KinektTheme.leapFlame,
                  title: const Text(
                    'I confirm I am 18 years or older',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  subtitle: const Text(
                    'Mandatory age gate under DPDP Act 2023 / 2026 before camera posture analysis is initiated.',
                    style: TextStyle(fontSize: 11, color: Colors.white60),
                  ),
                  onChanged: (val) => setState(() => _is18Plus = val ?? false),
                ),
              ),

              const SizedBox(height: 20),

              // Vernacular Language Selection
              const Text(
                'PREFERRED AUDIO COACH LANGUAGE',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: Colors.white60,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _languages.map((lang) {
                  final isSelected = _selectedLanguage == lang['code'];
                  return InkWell(
                    onTap: () => setState(() => _selectedLanguage = lang['code']!),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                      decoration: BoxDecoration(
                        color: isSelected ? KinektTheme.leapFlame.withValues(alpha: 0.2) : KinektTheme.darkSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected ? KinektTheme.leapFlame : KinektTheme.darkBorder,
                          width: isSelected ? 1.5 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            lang['native']!,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              color: isSelected ? KinektTheme.leapFlame : Colors.white,
                            ),
                          ),
                          Text(
                            lang['name']!,
                            style: const TextStyle(fontSize: 10, color: Colors.white54),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),

              const SizedBox(height: 22),

              // Coach Referral Code (Optional)
              const Text(
                'COACH INVITATION CODE (OPTIONAL)',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: Colors.white60,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _coachCodeController,
                textCapitalization: TextCapitalization.characters,
                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                decoration: InputDecoration(
                  hintText: 'e.g. TRAINER999',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 13),
                  filled: true,
                  fillColor: KinektTheme.darkSurface,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: KinektTheme.darkBorder),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _saveAndProceed,
                  child: Ink(
                    decoration: BoxDecoration(
                      gradient: KinektTheme.flameGradient,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: KinektTheme.leapFlame.withValues(alpha: 0.45),
                          blurRadius: 16,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Container(
                      alignment: Alignment.center,
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.bolt, color: Colors.white, size: 22),
                          SizedBox(width: 8),
                          Text(
                            'START MY TRANSFORMATION',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
