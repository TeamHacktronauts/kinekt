import 'package:flutter/material.dart';
import '../models/onboarding_data.dart';
import '../widgets/onboarding_shared_widgets.dart';

class StepGenderSelection extends StatefulWidget {
  final OnboardingData data;
  final VoidCallback onNext;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final double progress;
  final String buttonText;

  const StepGenderSelection({
    super.key,
    required this.data,
    required this.onNext,
    this.onBack,
    this.onSkip,
    this.progress = 0.11,
    this.buttonText = 'NEXT',
  });

  @override
  State<StepGenderSelection> createState() => _StepGenderSelectionState();
}

class _StepGenderSelectionState extends State<StepGenderSelection> {
  static const String _maleImageUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrAxQXkbQlrk6BsCovRS1tW2llmAvGgIz6VaBQ9YgjBOlcCtPNu5p-uE7-ee4oGJs_H7bFIa6CKZxZjebXDhrai2vocifVMXl1xoHb69Csmso6kzTPC9dEUg0iTwUQ2MP1JcrLSXvBnepRgOONR7WXoSqBGfxLyT9fK19y63s2kpGUP9D4mrBebjaqEVKfnwZiB6uHSsYis_UNoqD3itA-NNvfp-wmR5iFZ_2JvVokYV';

  static const String _femaleImageUrl =
      'https://lh3.googleusercontent.com/aida/ALJJyrAOhJPnDKJMtEoe1jG6kWWLU1LReqg0gg0UjznbNWWRE4ilyYopd0PneTg4hDoLhTIlGr2OOCi458jocDei4si8EZHS64uE-sPZT9f5Ma0XDIFBi3H0wwRCv5XRW9Pj4DcS532_2ujlfHZOATjQi5Rj1H9umKwVHhJEu4UkWj3CEDbwbClGeMaBF0irQZ1yWjrCExrAdnAixAgbHg4l0X45EybKvwjBt3LcJ0pUD6Ea';

  Widget _buildGenderCard({
    required String gender,
    required String imageUrl,
    required bool isMale,
  }) {
    final isSelected = widget.data.gender.toLowerCase() == gender.toLowerCase();

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            widget.data.gender = gender;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          height: 340,
          padding: const EdgeInsets.all(16.0),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFF0F6FF) : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isSelected ? const Color(0xFF0066FF) : Colors.transparent,
              width: 2.0,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0A000000),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Selection Badge
              if (isSelected)
                Positioned(
                  top: 0,
                  right: 0,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF0066FF),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              Column(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8.0, bottom: 12.0),
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        alignment: Alignment.bottomCenter,
                        errorBuilder: (ctx, err, stack) {
                          // Offline fallback athletic silhouette
                          return CustomPaint(
                            size: const Size(120, 220),
                            painter: AthleticCharacterPainter(
                              isMale: isMale,
                              tint: isSelected ? const Color(0xFF0066FF) : const Color(0xFF94A3B8),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Text(
                    gender,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? const Color(0xFF0066FF) : const Color(0xFF030712),
                    ),
                  ),
                ],
              ),
            ],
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
                padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      "What's your gender?",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 27,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF030712),
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Let us know you better',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                    const SizedBox(height: 36),
                    // Side-by-side Gender Cards
                    Row(
                      children: [
                        _buildGenderCard(
                          gender: 'Male',
                          imageUrl: _maleImageUrl,
                          isMale: true,
                        ),
                        const SizedBox(width: 14),
                        _buildGenderCard(
                          gender: 'Female',
                          imageUrl: _femaleImageUrl,
                          isMale: false,
                        ),
                      ],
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
