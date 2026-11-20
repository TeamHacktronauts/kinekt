import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepWeightHeight extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepWeightHeight({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 1.0,
    this.buttonText = 'GET MY PLAN',
  });

  @override
  State<StepWeightHeight> createState() => _StepWeightHeightState();
}

class _StepWeightHeightState extends State<StepWeightHeight> {
  late ScrollController _weightScrollController;
  late ScrollController _heightScrollController;

  final double _weightStepWidth = 12.0; // 12px per tick (0.2 lbs / 0.1 kg)
  final double _heightStepWidth = 14.0; // 14px per inch / cm

  @override
  void initState() {
    super.initState();
    _weightScrollController = ScrollController();
    _heightScrollController = ScrollController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncControllersToValues();
    });
  }

  void _syncControllersToValues() {
    if (!mounted) return;
    if (widget.data.weightUnit == 'lbs') {
      // 100.0 to 300.0
      final offset = (widget.data.weightValue - 100.0) * 5 * _weightStepWidth;
      if (_weightScrollController.hasClients) {
        _weightScrollController.jumpTo(offset.clamp(0.0, _weightScrollController.position.maxScrollExtent));
      }
    } else {
      // 40.0 to 150.0
      final offset = (widget.data.weightValue - 40.0) * 10 * _weightStepWidth;
      if (_weightScrollController.hasClients) {
        _weightScrollController.jumpTo(offset.clamp(0.0, _weightScrollController.position.maxScrollExtent));
      }
    }

    if (widget.data.heightUnit == 'ft') {
      final totalInches = widget.data.heightFt * 12 + widget.data.heightIn; // e.g. 5*12+9 = 69
      final offset = (totalInches - 48) * _heightStepWidth; // from 4ft (48 in)
      if (_heightScrollController.hasClients) {
        _heightScrollController.jumpTo(offset.clamp(0.0, _heightScrollController.position.maxScrollExtent));
      }
    } else {
      final offset = (widget.data.heightCm - 120) * _heightStepWidth;
      if (_heightScrollController.hasClients) {
        _heightScrollController.jumpTo(offset.clamp(0.0, _heightScrollController.position.maxScrollExtent));
      }
    }
  }

  @override
  void dispose() {
    _weightScrollController.dispose();
    _heightScrollController.dispose();
    super.dispose();
  }

  void _onWeightUnitChanged(String unit) {
    if (widget.data.weightUnit == unit) return;
    setState(() {
      if (unit == 'kg') {
        // lbs to kg
        widget.data.weightValue = double.parse((widget.data.weightValue * 0.453592).toStringAsFixed(1));
      } else {
        // kg to lbs
        widget.data.weightValue = double.parse((widget.data.weightValue * 2.20462).toStringAsFixed(1));
      }
      widget.data.weightUnit = unit;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncControllersToValues());
  }

  void _onHeightUnitChanged(String unit) {
    if (widget.data.heightUnit == unit) return;
    setState(() {
      if (unit == 'cm') {
        final totalInches = widget.data.heightFt * 12 + widget.data.heightIn;
        widget.data.heightCm = (totalInches * 2.54).round();
      } else {
        final totalInches = (widget.data.heightCm / 2.54).round();
        widget.data.heightFt = totalInches ~/ 12;
        widget.data.heightIn = totalInches % 12;
      }
      widget.data.heightUnit = unit;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncControllersToValues());
  }

  Widget _buildUnitPill({
    required String labelLeft,
    required String labelRight,
    required String currentUnit,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      width: 110,
      height: 32,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(labelLeft),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: currentUnit == labelLeft ? const Color(0xFF0066FF) : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  labelLeft,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: currentUnit == labelLeft ? Colors.white : const Color(0xFF6B7280),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: GestureDetector(
              onTap: () => onChanged(labelRight),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  color: currentUnit == labelRight ? const Color(0xFF0066FF) : Colors.transparent,
                  borderRadius: BorderRadius.circular(14),
                ),
                alignment: Alignment.center,
                child: Text(
                  labelRight,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: currentUnit == labelRight ? Colors.white : const Color(0xFF6B7280),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHorizontalRuler({
    required ScrollController controller,
    required int itemCount,
    required Widget Function(int index) tickBuilder,
    required ValueChanged<double> onScrollOffsetChanged,
  }) {
    return SizedBox(
      height: 96,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollUpdateNotification) {
                onScrollOffsetChanged(notification.metrics.pixels);
              }
              return false;
            },
            child: ListView.builder(
              controller: controller,
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 160),
              itemCount: itemCount,
              itemBuilder: (context, index) => tickBuilder(index),
            ),
          ),
          // Subtle Edge Fade Gradient (Ruler Mask)
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            width: 48,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      Colors.white,
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            bottom: 0,
            width: 48,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerRight,
                    end: Alignment.centerLeft,
                    colors: [
                      Colors.white,
                      Colors.white.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Center Indicator Needle
          Positioned(
            bottom: 0,
            child: Container(
              width: 3.0,
              height: 60,
              decoration: BoxDecoration(
                color: const Color(0xFF0066FF),
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x330066FF),
                    blurRadius: 4,
                  ),
                ],
              ),
            ),
          ),
        ],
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
                  children: [
                    const Text(
                      'Let us know you better',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF030712),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Let us know you better to help boost your workout results',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        color: Color(0xFF1F2937),
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ================= SECTION 1: WEIGHT =================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Weight',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        _buildUnitPill(
                          labelLeft: 'kg',
                          labelRight: 'lbs',
                          currentUnit: widget.data.weightUnit,
                          onChanged: _onWeightUnitChanged,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Weight Value Display
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          widget.data.weightValue.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF0066FF),
                            height: 1.0,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          widget.data.weightUnit,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF111827),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Weight Ruler
                    _buildHorizontalRuler(
                      controller: _weightScrollController,
                      itemCount: widget.data.weightUnit == 'lbs' ? 1000 : 1100,
                      onScrollOffsetChanged: (offset) {
                        setState(() {
                          if (widget.data.weightUnit == 'lbs') {
                            final raw = 100.0 + (offset / (_weightStepWidth * 5));
                            widget.data.weightValue = double.parse(raw.clamp(80.0, 350.0).toStringAsFixed(1));
                          } else {
                            final raw = 40.0 + (offset / (_weightStepWidth * 10));
                            widget.data.weightValue = double.parse(raw.clamp(35.0, 160.0).toStringAsFixed(1));
                          }
                        });
                      },
                      tickBuilder: (index) {
                        final isMajor = widget.data.weightUnit == 'lbs' ? (index % 5 == 0) : (index % 10 == 0);
                        final valNumber = widget.data.weightUnit == 'lbs' ? (100 + index ~/ 5) : (40 + index ~/ 10);
                        return SizedBox(
                          width: _weightStepWidth,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (isMajor)
                                Text(
                                  '$valNumber',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF94A3B8),
                                  ),
                                )
                              else
                                const SizedBox(height: 14),
                              const SizedBox(height: 6),
                              Container(
                                width: isMajor ? 1.5 : 1.0,
                                height: isMajor ? 30 : 16,
                                color: isMajor ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0),
                              ),
                            ],
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // ================= SECTION 2: HEIGHT =================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Height',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                        _buildUnitPill(
                          labelLeft: 'cm',
                          labelRight: 'ft',
                          currentUnit: widget.data.heightUnit,
                          onChanged: _onHeightUnitChanged,
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    // Height Value Display
                    if (widget.data.heightUnit == 'ft')
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${widget.data.heightFt}',
                            style: const TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0066FF),
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Text(
                            'ft',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            '${widget.data.heightIn}',
                            style: const TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0066FF),
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Text(
                            'in',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      )
                    else
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            '${widget.data.heightCm}',
                            style: const TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.w900,
                              color: Color(0xFF0066FF),
                              height: 1.0,
                            ),
                          ),
                          const SizedBox(width: 4),
                          const Text(
                            'cm',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF111827),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),

                    // Height Ruler
                    _buildHorizontalRuler(
                      controller: _heightScrollController,
                      itemCount: widget.data.heightUnit == 'ft' ? 48 : 110,
                      onScrollOffsetChanged: (offset) {
                        setState(() {
                          if (widget.data.heightUnit == 'ft') {
                            final totalInches = (48 + offset / _heightStepWidth).round().clamp(48, 88);
                            widget.data.heightFt = totalInches ~/ 12;
                            widget.data.heightIn = totalInches % 12;
                          } else {
                            final cm = (120 + offset / _heightStepWidth).round().clamp(120, 230);
                            widget.data.heightCm = cm;
                          }
                        });
                      },
                      tickBuilder: (index) {
                        final isMajor = widget.data.heightUnit == 'ft' ? (index % 12 == 0) : (index % 10 == 0);
                        final valNumber = widget.data.heightUnit == 'ft' ? (4 + index ~/ 12) : (120 + index);
                        return SizedBox(
                          width: _heightStepWidth,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              if (isMajor)
                                Text(
                                  widget.data.heightUnit == 'ft' ? '$valNumber\'' : '$valNumber',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF94A3B8),
                                  ),
                                )
                              else
                                const SizedBox(height: 14),
                              const SizedBox(height: 6),
                              Container(
                                width: isMajor ? 1.5 : 1.0,
                                height: isMajor ? 30 : 16,
                                color: isMajor ? const Color(0xFFCBD5E1) : const Color(0xFFE2E8F0),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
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
