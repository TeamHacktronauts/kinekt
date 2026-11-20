import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepWeeklyGoal extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepWeeklyGoal({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 0.88,
    this.buttonText = 'NEXT',
  });

  @override
  State<StepWeeklyGoal> createState() => _StepWeeklyGoalState();
}

class _StepWeeklyGoalState extends State<StepWeeklyGoal> {
  final List<String> _daysOfWeek = [
    'SUNDAY',
    'MONDAY',
    'TUESDAY',
    'WEDNESDAY',
    'THURSDAY',
    'FRIDAY',
    'SATURDAY',
  ];

  void _showFirstDayPicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(bottom: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text(
                    'Select First Day of Week',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                ),
                const Divider(),
                ..._daysOfWeek.map((day) {
                  final isSelected = widget.data.firstDayOfWeek == day;
                  return ListTile(
                    title: Text(
                      day,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                        color: isSelected ? const Color(0xFF0066FF) : const Color(0xFF1E293B),
                        letterSpacing: 1.0,
                      ),
                    ),
                    trailing: isSelected
                        ? const Icon(Icons.check_circle_rounded, color: Color(0xFF0066FF))
                        : null,
                    onTap: () {
                      setState(() {
                        widget.data.firstDayOfWeek = day;
                      });
                      Navigator.of(ctx).pop();
                    },
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDayButton(int day) {
    final isSelected = widget.data.weeklyTrainingDays == day;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            widget.data.weeklyTrainingDays = day;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 56,
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFF0066FF) : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isSelected ? const Color(0xFF0066FF) : const Color(0xFFE5E7EB),
              width: 1.2,
            ),
            boxShadow: isSelected
                ? [
                    const BoxShadow(
                      color: Color(0x400066FF),
                      blurRadius: 10,
                      offset: Offset(0, 4),
                    ),
                  ]
                : [
                    const BoxShadow(
                      color: Color(0x0A000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    ),
                  ],
          ),
          child: Center(
            child: Text(
              '$day',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: isSelected ? Colors.white : const Color(0xFF111827),
              ),
            ),
          ),
        ),
      ),
    );
  }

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
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const SizedBox(height: 12),
                    // Title Header
                    const Text(
                      'Set your weekly goal',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF090A0C),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'We recommend training at least 3 days weekly for a better result.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14.5,
                        color: Color(0xFF6B7280),
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Section 1: Weekly training days
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🎯', style: TextStyle(fontSize: 18)),
                        SizedBox(width: 8),
                        Text(
                          'Weekly training days',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Day Selection Grid (Row 1: 1-4)
                    Row(
                      children: [
                        _buildDayButton(1),
                        const SizedBox(width: 12),
                        _buildDayButton(2),
                        const SizedBox(width: 12),
                        _buildDayButton(3),
                        const SizedBox(width: 12),
                        _buildDayButton(4),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Day Selection Grid (Row 2: 5-7 Centered 3/4 width)
                    FractionallySizedBox(
                      widthFactor: 0.75,
                      child: Row(
                        children: [
                          _buildDayButton(5),
                          const SizedBox(width: 12),
                          _buildDayButton(6),
                          const SizedBox(width: 12),
                          _buildDayButton(7),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    const Divider(color: Color(0xFFF3F4F6), thickness: 1),
                    const SizedBox(height: 24),

                    // Section 2: First day of week
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('🗓️', style: TextStyle(fontSize: 17)),
                        SizedBox(width: 8),
                        Text(
                          'First day of week',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Dropdown Selector Button
                    GestureDetector(
                      onTap: _showFirstDayPicker,
                      child: Container(
                        width: double.infinity,
                        height: 56,
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                          boxShadow: const [
                            BoxShadow(
                              color: Color(0x08000000),
                              blurRadius: 4,
                              offset: Offset(0, 1),
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const SizedBox(width: 20), // spacer for true center
                            Text(
                              widget.data.firstDayOfWeek,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFF111827),
                                letterSpacing: 1.5,
                              ),
                            ),
                            const Icon(
                              Icons.keyboard_arrow_down_rounded,
                              color: Color(0xFF374151),
                              size: 24,
                            ),
                          ],
                        ),
                      ),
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
