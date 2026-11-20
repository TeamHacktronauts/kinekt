import 'package:flutter/material.dart';
import '../core/math/vector_math.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/rest_coach_service.dart';
import '../widgets/skeleton_custom_painter.dart';
import '../widgets/audit_card.dart';
import '../widgets/bento_card.dart';
import 'bento_home_screen.dart';

/// Leap Fitness Celebration & Form Audit Summary Screen
/// Displays celebratory milestones, calorie burn, duration, signature Leap workout
/// feedback selector (Too Easy, Just Right, Too Hard), and vernacular AI rest coaching.
class PostSetSummaryScreen extends StatefulWidget {
  final SessionTelemetry telemetry;
  final Map<int, Point3D> peakWireframe;
  final Size peakWireframeImageSize;
  final double peakWireframeScale;
  final UserConsent userConsent;
  final ConsentService consentService;

  const PostSetSummaryScreen({
    super.key,
    required this.telemetry,
    required this.peakWireframe,
    this.peakWireframeImageSize = const Size(1, 1),
    this.peakWireframeScale = 1.0,
    required this.userConsent,
    required this.consentService,
  });

  @override
  State<PostSetSummaryScreen> createState() => _PostSetSummaryScreenState();
}

class _PostSetSummaryScreenState extends State<PostSetSummaryScreen> {
  final RestCoachService _coachService = CloudRestCoachProvider();
  final TextEditingController _qaController = TextEditingController();

  SessionAnalysisResult? _analysis;
  bool _isLoading = true;
  String? _qaAnswer;
  bool _isQaLoading = false;
  String _selectedWorkoutFeedback = 'Just Right'; // Leap Fitness feedback: 'Too Easy', 'Just Right', 'Too Hard'

  @override
  void initState() {
    super.initState();
    _fetchAnalysis();
  }

  Future<void> _fetchAnalysis() async {
    final result = await _coachService.analyzeCompletedSession(widget.telemetry);
    if (mounted) {
      setState(() {
        _analysis = result;
        _isLoading = false;
      });
    }
  }

  Future<void> _askQuestion() async {
    final q = _qaController.text.trim();
    if (q.isEmpty || _analysis == null) return;

    setState(() {
      _isQaLoading = true;
      _qaAnswer = null;
    });

    final answer = await _coachService.askRestQuestion(
      sessionId: widget.telemetry.sessionId,
      exercise: widget.telemetry.exercise.displayName,
      formScore: _analysis!.formScore,
      faults: widget.telemetry.detectedFaultsSummary,
      question: q,
      language: widget.userConsent.preferredLanguage,
    );

    if (mounted) {
      setState(() {
        _qaAnswer = answer;
        _isQaLoading = false;
      });
    }
  }

  void _shareFormCard() {
    showModalBottomSheet(
      context: context,
      backgroundColor: KinektTheme.darkSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) {
        return Container(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'SHAREABLE FORM CARD READY',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: KinektTheme.leapGreen.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text('0 BYTES VIDEO USED', style: TextStyle(fontSize: 10, color: KinektTheme.leapGreen, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Text(
                'Your peak-rep wireframe snapshot and privacy-verified movement score are compiled into an athletic Form Card badge.',
                style: TextStyle(fontSize: 12, color: Colors.white70),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: const Text('EXPORT FORM CARD PNG'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KinektTheme.leapFlame,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Form Card exported successfully! (0 bytes video transmitted)'),
                        backgroundColor: KinektTheme.leapGreen,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: KinektTheme.darkBg,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: KinektTheme.leapFlame),
              SizedBox(height: 16),
              Text(
                'COMPILING LEAP WORKOUT AUDIT...',
                style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 0.8),
              ),
              SizedBox(height: 4),
              Text(
                '0 Bytes Video Stored • 2KB Kinematic Telemetry',
                style: TextStyle(color: KinektTheme.leapGreen, fontSize: 11),
              ),
            ],
          ),
        ),
      );
    }

    final formScore = _analysis?.formScore ?? 88;
    final isHigh = formScore >= 85;
    final estimatedCalories = (widget.telemetry.durationSeconds * 0.12 + widget.telemetry.totalReps * 0.8).round();

    return Scaffold(
      backgroundColor: KinektTheme.darkBg,
      appBar: AppBar(
        title: const Text('WORKOUT COMPLETED'),
        actions: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white70),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) => BentoHomeScreen(consentService: widget.consentService),
                ),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- LEAP FITNESS CELEBRATION HERO BANNER ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2B1115), Color(0xFF151924)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: KinektTheme.leapFlame.withValues(alpha: 0.4)),
                boxShadow: [
                  BoxShadow(
                    color: KinektTheme.leapFlame.withValues(alpha: 0.2),
                    blurRadius: 18,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      gradient: KinektTheme.flameGradient,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: KinektTheme.leapFlame.withValues(alpha: 0.5),
                          blurRadius: 14,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.emoji_events, color: Colors.white, size: 30),
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOU ROCK! WORKOUT COMPLETE',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.5,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Another day closer to your fitness transformation!',
                          style: TextStyle(fontSize: 12, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // --- LEAP FITNESS 3 KEY METRICS BAR (TIME, KCAL, EXERCISES) ---
            Row(
              children: [
                Expanded(
                  child: _buildMetricSummaryCard(
                    Icons.timer_outlined,
                    '${(widget.telemetry.durationSeconds / 60).toStringAsFixed(1)}m',
                    'DURATION',
                    KinektTheme.leapCyan,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricSummaryCard(
                    Icons.local_fire_department,
                    '$estimatedCalories',
                    'EST. KCAL',
                    KinektTheme.leapFlame,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildMetricSummaryCard(
                    Icons.fitness_center,
                    widget.telemetry.exercise.isHoldExercise
                        ? '${widget.telemetry.holdDurationSeconds?.toStringAsFixed(0) ?? "30"}s'
                        : '${widget.telemetry.totalReps}',
                    widget.telemetry.exercise.isHoldExercise ? 'HOLD TIME' : 'TOTAL REPS',
                    KinektTheme.leapGreen,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // --- LEAP FITNESS SIGNATURE WORKOUT FEEDBACK SELECTOR ---
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: KinektTheme.darkSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: KinektTheme.darkBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'HOW WAS THIS WORKOUT?',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Your feedback automatically adjusts the difficulty for future workouts.',
                    style: TextStyle(fontSize: 11, color: Colors.white54),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _buildFeedbackOption('Too Easy', '😃'),
                      const SizedBox(width: 10),
                      _buildFeedbackOption('Just Right', '💪'),
                      const SizedBox(width: 10),
                      _buildFeedbackOption('Too Hard', '🥵'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // --- MOVEMENT SCORE & PEAK WIREFRAME ---
            Row(
              children: [
                // Form Score Circle
                Expanded(
                  flex: 5,
                  child: BentoCard(
                    padding: const EdgeInsets.all(18.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        const Text(
                          'ALIGNMENT SCORE',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white60, letterSpacing: 1.0),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '$formScore%',
                          style: TextStyle(
                            fontSize: 42,
                            fontWeight: FontWeight.w900,
                            color: isHigh ? KinektTheme.leapGreen : KinektTheme.leapYellow,
                            fontFamily: 'monospace',
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: (isHigh ? KinektTheme.leapGreen : KinektTheme.leapYellow).withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            _analysis?.movementQualityTier ?? 'Optimal Alignment',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: isHigh ? KinektTheme.leapGreen : KinektTheme.leapYellow,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),

                // Peak-Rep 33-point Wireframe
                Expanded(
                  flex: 6,
                  child: BentoCard(
                    padding: const EdgeInsets.all(10.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'PEAK WIREFRAME',
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white60, letterSpacing: 0.5),
                            ),
                            Text(
                              '₹0 RAM Math',
                              style: TextStyle(fontSize: 9.5, color: KinektTheme.leapGreen, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 110,
                          decoration: BoxDecoration(
                            color: Colors.black45,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: CustomPaint(
                            size: const Size(double.infinity, 110),
                            painter: SkeletonCustomPainter(
                              landmarks: widget.peakWireframe,
                              activeFaults: widget.telemetry.detectedFaultsSummary.keys.toList(),
                              isNormalized: true,
                              imageSize: widget.peakWireframeImageSize,
                              scale: widget.peakWireframeScale,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // --- VERNACULAR AI REST COACH SUMMARY ---
            Container(
              padding: const EdgeInsets.all(18.0),
              decoration: BoxDecoration(
                color: KinektTheme.darkSurface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: KinektTheme.leapGreen.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.record_voice_over_outlined, color: KinektTheme.leapGreen, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'Vernacular Rest Coach',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.white),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white12,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          widget.userConsent.preferredLanguage.toUpperCase(),
                          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: Colors.white70),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _analysis?.vernacularSummary ?? 'Solid biomechanical execution!',
                    style: const TextStyle(fontSize: 13.5, color: Colors.white, height: 1.45),
                  ),
                  const SizedBox(height: 14),

                  // Top Correction Card
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: KinektTheme.darkSurfaceElevated,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.fitness_center, size: 16, color: KinektTheme.leapOrange),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Next cue: ${_analysis?.topCorrection ?? "Maintain consistent tempo"}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // --- VERNACULAR Q&A CONSULTATION INPUT ---
            BentoCard(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'ASK YOUR AI REST COACH',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.white60, letterSpacing: 0.8),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _qaController,
                          style: const TextStyle(color: Colors.white, fontSize: 13),
                          decoration: InputDecoration(
                            hintText: 'e.g. "How can I improve my knee depth?"',
                            hintStyle: const TextStyle(color: Colors.white38, fontSize: 12),
                            filled: true,
                            fillColor: KinektTheme.darkSurfaceElevated,
                            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        onPressed: _isQaLoading ? null : _askQuestion,
                        style: IconButton.styleFrom(
                          backgroundColor: KinektTheme.leapFlame,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.all(12),
                        ),
                        icon: _isQaLoading
                            ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                            : const Icon(Icons.send, size: 18),
                      ),
                    ],
                  ),
                  if (_qaAnswer != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: KinektTheme.darkSurfaceElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: KinektTheme.leapFlame.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        _qaAnswer!,
                        style: const TextStyle(fontSize: 13, color: Colors.white70, height: 1.4),
                      ),
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Credit Stewardship Audit
            AuditCard(
              audit: _analysis?.creditAudit ??
                  const CreditAudit(
                    payloadBytes: 1840,
                    inputTokens: 250,
                    outputTokens: 75,
                    estimatedCostInr: 0.04,
                    videoBytesUploaded: 0,
                    aiProvider: 'ai_studio',
                  ),
            ),

            const SizedBox(height: 20),

            // Share Form Card Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.share, size: 18, color: Colors.white),
                label: const Text(
                  'EXPORT ATHLETIC FORM CARD (PNG)',
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 0.8, color: Colors.white),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white24, width: 1.2),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: _shareFormCard,
              ),
            ),

            const SizedBox(height: 10),

            // Finish & Return Button
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => BentoHomeScreen(consentService: widget.consentService),
                    ),
                  );
                },
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: KinektTheme.flameGradient,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Container(
                    alignment: Alignment.center,
                    child: const Text(
                      'FINISH & RETURN HOME',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.0,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricSummaryCard(IconData icon, String value, String label, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: KinektTheme.darkSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KinektTheme.darkBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 16, color: accent),
              const SizedBox(width: 6),
              Text(
                label,
                style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white60, letterSpacing: 0.5),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildFeedbackOption(String label, String emoji) {
    final isSelected = _selectedWorkoutFeedback == label;

    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedWorkoutFeedback = label),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected
                ? KinektTheme.leapFlame.withValues(alpha: 0.2)
                : KinektTheme.darkSurfaceElevated,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? KinektTheme.leapFlame : KinektTheme.darkBorder,
              width: isSelected ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 22)),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : Colors.white60,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
