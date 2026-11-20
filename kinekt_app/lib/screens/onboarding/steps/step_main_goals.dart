import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepMainGoals extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepMainGoals({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 0.33,
    this.buttonText = 'NEXT',
  });

  @override
  State<StepMainGoals> createState() => _StepMainGoalsState();
}

class _StepMainGoalsState extends State<StepMainGoals> {
  final List<Map<String, dynamic>> _goals = [
    {
      'title': 'Lose Weight',
      'subtitle': 'Burn fat & get lean',
      'painter': WeightScalePainter(),
    },
    {
      'title': 'Build Muscle',
      'subtitle': 'Tone & increase mass',
      'painter': DumbbellPainter(),
    },
    {
      'title': 'Keep Fit',
      'subtitle': 'Health & everyday vitality',
      'painter': KeepFitPainter(),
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
                      'What are your main\ngoals?',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF020617),
                        letterSpacing: -0.6,
                        height: 1.22,
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Goal Cards List
                    Column(
                      children: _goals.map((item) {
                        final isSelected = widget.data.mainGoal.toLowerCase() ==
                            (item['title'] as String).toLowerCase();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 16.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                widget.data.mainGoal = item['title'] as String;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 124,
                              padding: const EdgeInsets.symmetric(horizontal: 24.0),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFF8FAFF) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF0066FF) : const Color(0xFFE2E8F0),
                                  width: isSelected ? 2.0 : 1.0,
                                ),
                                boxShadow: isSelected
                                    ? [
                                        const BoxShadow(
                                          color: Color(0x1F0066FF),
                                          blurRadius: 20,
                                          offset: Offset(0, 4),
                                        ),
                                      ]
                                    : [
                                        const BoxShadow(
                                          color: Color(0x06000000),
                                          blurRadius: 6,
                                          offset: Offset(0, 2),
                                        ),
                                      ],
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          item['title'] as String,
                                          style: const TextStyle(
                                            fontSize: 20,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF0F172A),
                                            letterSpacing: -0.3,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          item['subtitle'] as String,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: isSelected
                                                ? const Color(0xFF2563EB)
                                                : const Color(0xFF94A3B8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Vector Illustration
                                  SizedBox(
                                    width: 90,
                                    height: 90,
                                    child: CustomPaint(
                                      painter: item['painter'] as CustomPainter,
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
