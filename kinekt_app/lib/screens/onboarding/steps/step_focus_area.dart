import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepFocusArea extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepFocusArea({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 0.25,
    this.buttonText = 'NEXT',
  });

  @override
  State<StepFocusArea> createState() => _StepFocusAreaState();
}

class _StepFocusAreaState extends State<StepFocusArea> {
  final List<String> _areas = [
    'Full Body',
    'Arm',
    'Chest',
    'Abs',
    'Leg',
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'Please choose your focus area',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF0F172A),
                        letterSpacing: -0.5,
                        height: 1.25,
                      ),
                    ),
                    const SizedBox(height: 28),
                    // Options List
                    Column(
                      children: _areas.map((area) {
                        final isSelected = widget.data.focusArea == area;
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14.0),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                widget.data.focusArea = area;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              height: 64,
                              padding: const EdgeInsets.symmetric(horizontal: 24.0),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFFF8FAFC) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF0066FF) : const Color(0xFFE2E8F0),
                                  width: isSelected ? 2.0 : 1.0,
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
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    area,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: isSelected ? const Color(0xFF0066FF) : const Color(0xFF1E293B),
                                    ),
                                  ),
                                  AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected ? const Color(0xFF0066FF) : Colors.transparent,
                                      border: Border.all(
                                        color: isSelected ? const Color(0xFF0066FF) : const Color(0xFFCBD5E1),
                                        width: 2.0,
                                      ),
                                    ),
                                    child: isSelected
                                        ? const Center(
                                            child: Icon(
                                              Icons.check_rounded,
                                              size: 14,
                                              color: Colors.white,
                                            ),
                                          )
                                        : null,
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
