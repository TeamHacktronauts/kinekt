import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepActivityLevel extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepActivityLevel({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 0.77,
    this.buttonText = 'NEXT',
  });

  @override
  State<StepActivityLevel> createState() => _StepActivityLevelState();
}

class _StepActivityLevelState extends State<StepActivityLevel> {
  final List<Map<String, String>> _levels = [
    {
      'id': 'sedentary',
      'title': 'Sedentary',
      'emoji': '👨‍💻',
    },
    {
      'id': 'lightly-active',
      'title': 'Lightly active',
      'emoji': '🚶',
    },
    {
      'id': 'moderately-active',
      'title': 'Moderately active',
      'emoji': '🏃',
    },
    {
      'id': 'very-active',
      'title': 'Very active',
      'emoji': '🥰',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            OnboardingHeader(
              progress: widget.progress,
              onBack: widget.onBack,
              onSkip: widget.onSkip,
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      "What's your activity\nlevel?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: Colors.black,
                        letterSpacing: -0.8,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Activity Cards
                    Column(
                      children: _levels.map((item) {
                        final isSelected = widget.data.activityLevel.toLowerCase() ==
                                item['title']!.toLowerCase() ||
                            widget.data.activityLevel.toLowerCase() == item['id'];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                widget.data.activityLevel = item['title']!;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 76,
                              padding: const EdgeInsets.symmetric(horizontal: 24.0),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFF4F8FF) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF0066FF) : const Color(0xFFE2E8F0),
                                  width: isSelected ? 1.8 : 1.0,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        const BoxShadow(
                                          color: Color(0x1F0066FF),
                                          blurRadius: 14,
                                          offset: Offset(0, 4),
                                        ),
                                      ]
                                    : [
                                        const BoxShadow(
                                          color: Color(0x05000000),
                                          blurRadius: 4,
                                          offset: Offset(0, 1),
                                        ),
                                      ],
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    item['emoji']!,
                                    style: const TextStyle(fontSize: 26),
                                  ),
                                  const SizedBox(width: 20),
                                  Text(
                                    item['title']!,
                                    style: const TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF111827),
                                      letterSpacing: -0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            OnboardingBottomAction(
              text: widget.buttonText,
              onPressed: widget.onNext,
            ),
          ],
        ),
      ),
    );
  }
}
