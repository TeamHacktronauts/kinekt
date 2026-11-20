import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepFitnessLevel extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepFitnessLevel({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 0.55,
    this.buttonText = 'NEXT',
  });

  @override
  State<StepFitnessLevel> createState() => _StepFitnessLevelState();
}

class _StepFitnessLevelState extends State<StepFitnessLevel> {
  final List<Map<String, String>> _levels = [
    {
      'level': 'Beginner',
      'reps': '3-5 push-ups',
      'emoji': '☝️',
    },
    {
      'level': 'Intermediate',
      'reps': '5-10 push-ups',
      'emoji': '✌️',
    },
    {
      'level': 'Advanced',
      'reps': 'At least 10',
      'emoji': '👍',
    },
  ];

  @override
  Widget build(BuildContext context) {
    final hasSelection = widget.data.fitnessLevel.isNotEmpty;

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
                    const SizedBox(height: 12),
                    const Text(
                      'How many push-ups can you do at one time?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF111827),
                        letterSpacing: -0.6,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Selection Cards Group
                    Column(
                      children: _levels.map((item) {
                        final isSelected = widget.data.fitnessLevel.toLowerCase() ==
                            item['level']!.toLowerCase();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                widget.data.fitnessLevel = item['level']!;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20.0),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFF8FAFC) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF0066FF) : const Color(0xFFE5E7EB),
                                  width: isSelected ? 1.8 : 1.0,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        const BoxShadow(
                                          color: Color(0x1F0066FF),
                                          blurRadius: 12,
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
                                  const SizedBox(width: 18),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item['level']!,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                          color: Color(0xFF030712),
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item['reps']!,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.normal,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const Spacer(),
                                  if (isSelected)
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      color: Color(0xFF0066FF),
                                      size: 24,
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
              isEnabled: hasSelection,
            ),
          ],
        ),
      ),
    );
  }
}
