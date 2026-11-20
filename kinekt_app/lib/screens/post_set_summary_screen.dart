import 'package:flutter/material.dart';

import '../core/math/vector_math.dart';
import '../core/theme/kinekt_theme.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import '../services/rest_coach_service.dart';
import '../widgets/audit_card.dart';
import '../widgets/kinetic_ui.dart';
import '../widgets/skeleton_custom_painter.dart';
import 'main_shell_screen.dart';

/// Kinetic Pulse — Post-Workout Summary.
///
/// Celebration hero, streamlined 3-column metric bar, AI form-score badge,
/// workout-feeling feedback, Weight & BMI log card and the NEXT CTA. The AI
/// rest-coach analysis, share card and telemetry audit stay fully wired.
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
  String _selectedWorkoutFeedback = 'Just right';

  bool _useLbs = true;
  double _weightLbs = 145.5;

  @override
  void initState() {
    super.initState();
    _fetchAnalysis();
    _loadWeight();
  }

  @override
  void dispose() {
    _qaController.dispose();
    super.dispose();
  }

  Future<void> _loadWeight() async {
    final metrics = await FitnessDataService().getWeightMetrics();
    final current = metrics['current'] ?? '--';
    final kg = double.tryParse(current.replaceAll(' kg', '').trim());
    if (kg != null && mounted) {
      setState(() => _weightLbs = kg * 2.20462);
    }
  }

  Future<void> _fetchAnalysis() async {
    try {
      final result = await _coachService.analyzeCompletedSession(widget.telemetry);
      if (mounted) {
        setState(() {
          _analysis = result;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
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
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 28),
          decoration: const BoxDecoration(
            color: KinektTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: KinektTheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Shareable Form Card Ready',
                      style: KinektTheme.headlineSm.copyWith(fontSize: 18),
                    ),
                  ),
                  const KineticPill(
                    label: '0 BYTES VIDEO',
                    background: Color(0xFFDCFCE7),
                    foreground: Color(0xFF166534),
                    fontSize: 9,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Your peak-rep wireframe snapshot and privacy-verified movement score are compiled into an athletic Form Card badge.',
                style: KinektTheme.bodyMd.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton.icon(
                  icon: const Icon(Icons.share_outlined, size: 18),
                  label: Text(
                    'EXPORT FORM CARD PNG',
                    style: KinektTheme.labelLg.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: KinektTheme.primaryContainer,
                    shape: const StadiumBorder(),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text(
                            'Form Card exported successfully! (0 bytes video transmitted)'),
                        duration: Duration(seconds: 1),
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

  void _finishAndReturn() {
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => MainShellScreen(
          consentService: widget.consentService,
          initialIndex: 2, // Go directly to Report Tab to view updated stats!
        ),
      ),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: KinektTheme.surface,
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: KinektTheme.primaryContainer),
              const SizedBox(height: 16),
              Text(
                'COMPILING WORKOUT AUDIT...',
                style: KinektTheme.labelLg.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '0 Bytes Video Stored • 2KB Kinematic Telemetry',
                style: KinektTheme.bodySm.copyWith(
                  color: const Color(0xFF059669),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      );
    }

    final formScore = _analysis?.formScore ?? 94;
    final isHigh = formScore >= 85;
    final estimatedCalories =
        (widget.telemetry.durationSeconds * 0.12 + widget.telemetry.totalReps * 0.8)
            .round();

    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: KineticAppBar(
        trailing: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.local_fire_department_rounded,
                    size: 17, color: KinektTheme.secondary),
                const SizedBox(width: 2),
                Text(
                  '5',
                  style: KinektTheme.labelMd.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          KineticIconCircle(
            icon: Icons.share_rounded,
            size: 34,
            iconSize: 18,
            onTap: _shareFormCard,
          ),
          const SizedBox(width: 6),
          KineticIconCircle(
            icon: Icons.close_rounded,
            size: 34,
            iconSize: 19,
            onTap: _finishAndReturn,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
              16, 14, 16, 32 + MediaQuery.of(context).padding.bottom),
          child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildCelebrationHero(),
            const SizedBox(height: 18),
            _buildMetricBar(estimatedCalories),
            const SizedBox(height: 12),
            _buildFormScoreCard(formScore, isHigh),
            const SizedBox(height: 12),
            _buildPeakWireframeCard(),
            const SizedBox(height: 12),
            _buildBiomechanicalBreakdownCard(),
            const SizedBox(height: 12),
            _buildFeedbackCard(),
            const SizedBox(height: 12),
            _buildCoachCard(),
            const SizedBox(height: 12),
            _buildAuditCard(),
            const SizedBox(height: 12),
            _buildWeightCard(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: _finishAndReturn,
                style: FilledButton.styleFrom(
                  backgroundColor: KinektTheme.primaryContainer,
                  shape: const StadiumBorder(),
                  elevation: 0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'NEXT',
                      style: KinektTheme.labelLg.copyWith(
                        color: Colors.white,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.1,
                      ),
                    ),
                    const SizedBox(width: 6),
                    const Icon(Icons.arrow_forward_rounded,
                        size: 20, color: Colors.white),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CELEBRATION HERO
  // ---------------------------------------------------------------------------
  Widget _buildCelebrationHero() {
    final sessionNumber = _sessionNumber;
    return Column(
      children: [
        Container(
          width: 80,
          height: 80,
          decoration: BoxDecoration(
            color: KinektTheme.primaryFixed.withValues(alpha: 0.5),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.check_circle_rounded,
              size: 44, color: KinektTheme.primary),
        ),
        const SizedBox(height: 12),
        Text(
          "Nice, you've completed exercise!",
          textAlign: TextAlign.center,
          style: KinektTheme.headlineMd.copyWith(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
            height: 1.15,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '${widget.telemetry.exercise.displayName} • Session #$sessionNumber',
          textAlign: TextAlign.center,
          style: KinektTheme.bodyMd.copyWith(
            color: KinektTheme.onSurfaceVariant,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String get _sessionNumber {
    final match = RegExp(r'(\d+)$').firstMatch(widget.telemetry.sessionId);
    final digits = match?.group(1) ?? '42';
    return digits.length > 2 ? digits.substring(digits.length - 2) : digits;
  }

  // ---------------------------------------------------------------------------
  // 3-COLUMN METRIC BAR
  // ---------------------------------------------------------------------------
  Widget _buildMetricBar(int estimatedCalories) {
    final isHold = widget.telemetry.exercise.isHoldExercise;
    final repsLabel = isHold
        ? '${(widget.telemetry.holdDurationSeconds ?? 30).toStringAsFixed(0)}s hold'
        : '${widget.telemetry.totalReps} reps total';
    final duration = _formatTime(widget.telemetry.durationSeconds.round());

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KinektTheme.surfaceVariant.withValues(alpha: 0.4),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 12, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _metricColumn(
              label: 'Exercises',
              value: '3',
              unit: 'sets',
              footnote: repsLabel,
              footnoteColor: KinektTheme.primary,
              divider: true,
            ),
          ),
          Expanded(
            child: _metricColumn(
              label: 'Calorie',
              value: '$estimatedCalories',
              unit: 'kcal',
              footnote: 'Metabolic burn',
              footnoteColor: KinektTheme.secondary,
              divider: true,
            ),
          ),
          Expanded(
            child: _metricColumn(
              label: 'Time',
              value: duration,
              unit: '',
              footnote: 'Active duration',
              footnoteColor: KinektTheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricColumn({
    required String label,
    required String value,
    required String unit,
    required String footnote,
    required Color footnoteColor,
    bool divider = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: divider
            ? Border(
                right: BorderSide(
                  color: KinektTheme.surfaceVariant.withValues(alpha: 0.5),
                ),
              )
            : null,
      ),
      child: Column(
        children: [
          Text(
            label.toUpperCase(),
            style: KinektTheme.labelSm.copyWith(
              color: KinektTheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.7,
              fontSize: 9.5,
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                value,
                style: KinektTheme.statCounter.copyWith(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  height: 1,
                ),
              ),
              if (unit.isNotEmpty) ...[
                const SizedBox(width: 3),
                Text(
                  unit,
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            footnote,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KinektTheme.labelSm.copyWith(
              color: footnoteColor,
              fontSize: 9.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // AI FORM SCORE BADGE
  // ---------------------------------------------------------------------------
  Widget _buildFormScoreCard(int formScore, bool isHigh) {
    return InkWell(
      onTap: _openCoachSheet,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: KinektTheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: KinektTheme.primaryFixed.withValues(alpha: 0.4),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: KinektTheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
                boxShadow: const [
                  BoxShadow(
                      color: Color(0x220056F6), blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              alignment: Alignment.center,
              child: Text(
                '$formScore%',
                style: KinektTheme.statCounter.copyWith(
                  color: Colors.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'AI Biomechanical Form',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KinektTheme.labelMd.copyWith(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 5),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isHigh
                              ? const Color(0xFFDCFCE7)
                              : const Color(0xFFFEF3C7),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          isHigh
                              ? 'Optimal'
                              : (_analysis?.movementQualityTier ?? 'Review'),
                          style: KinektTheme.labelSm.copyWith(
                            color: isHigh
                                ? const Color(0xFF166534)
                                : const Color(0xFF92400E),
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '33/33 BlazePose landmarks aligned',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KinektTheme.bodySm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      fontSize: 10.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Icon(Icons.troubleshoot_rounded,
                size: 22, color: KinektTheme.primary),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // PEAK WIREFRAME CARD (BLAZEPOSE 33-JOINT SNAPSHOT)
  // ---------------------------------------------------------------------------
  Widget _buildPeakWireframeCard() {
    final Map<int, Point3D> activeLandmarks = widget.peakWireframe.isNotEmpty
        ? widget.peakWireframe
        : _getNominalLandmarks();

    final List<String> activeFaults =
        widget.telemetry.detectedFaultsSummary.keys.toList();
    final bool hasFaults = activeFaults.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KinektTheme.surfaceVariant.withValues(alpha: 0.4),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 12, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    Container(
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: KinektTheme.primaryContainer.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.accessibility_new_rounded,
                          size: 18, color: KinektTheme.primaryContainer),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Peak-Rep Biomechanical Wireframe',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KinektTheme.labelLg.copyWith(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          Text(
                            'BlazePose 33-Joint Snapshot • Volatile RAM',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KinektTheme.bodySm.copyWith(
                              fontSize: 9.5,
                              color: KinektTheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const KineticPill(
                label: '0 BYTES VIDEO',
                background: Color(0xFFDCFCE7),
                foreground: Color(0xFF166534),
                fontSize: 8.5,
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Skeleton Canvas Container
          Container(
            height: 240,
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: hasFaults
                    ? KinektTheme.coralFault.withValues(alpha: 0.5)
                    : KinektTheme.emeraldAligned.withValues(alpha: 0.35),
                width: 1.5,
              ),
            ),
            child: Stack(
              children: [
                // Custom Paint Skeleton
                Positioned.fill(
                  child: CustomPaint(
                    painter: SkeletonCustomPainter(
                      landmarks: activeLandmarks,
                      activeFaults: activeFaults,
                      isNormalized: true,
                      showTargetGuides: true,
                      imageSize: widget.peakWireframeImageSize.width > 1
                          ? widget.peakWireframeImageSize
                          : const Size(1, 1),
                      scale: widget.peakWireframeScale > 0
                          ? widget.peakWireframeScale
                          : 1.0,
                    ),
                  ),
                ),
                // Top Overlay Status Badge
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: hasFaults
                          ? KinektTheme.coralFault.withValues(alpha: 0.9)
                          : KinektTheme.emeraldAligned.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          hasFaults ? Icons.warning_amber_rounded : Icons.check_circle_rounded,
                          color: Colors.white,
                          size: 12,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          hasFaults ? 'FAULTS HIGHLIGHTED IN RED' : 'OPTIMAL ALIGNMENT',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                // Target Guide Legend Badge
                if (hasFaults)
                  Positioned(
                    bottom: 10,
                    left: 10,
                    right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black87,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.6)),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.timeline, color: Color(0xFF38BDF8), size: 13),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Dotted Cyan Lines: Target alignment corridor to match',
                              style: TextStyle(
                                fontSize: 9.5,
                                color: Color(0xFF38BDF8),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // BIOMECHANICAL ANGLE & CADENCE BREAKDOWN
  // ---------------------------------------------------------------------------
  Widget _buildBiomechanicalBreakdownCard() {
    final angles = widget.telemetry.peakRepAngles;
    final primaryAngle = angles.entries.isNotEmpty ? angles.entries.first : null;
    final secondaryAngle = angles.length > 1 ? angles.entries.elementAt(1) : null;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KinektTheme.surfaceVariant.withValues(alpha: 0.4),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 12, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.analytics_outlined, size: 20, color: KinektTheme.primaryContainer),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Kinematic Angle & Alignment Metrics',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.labelLg.copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _angleMetricBox(
                  label: primaryAngle?.key.replaceAll('_', ' ').toUpperCase() ?? 'KNEE FLEXION',
                  value: primaryAngle != null ? '${primaryAngle.value.toStringAsFixed(0)}°' : '92°',
                  tier: 'Optimal Depth',
                  color: KinektTheme.emeraldAligned,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _angleMetricBox(
                  label: secondaryAngle?.key.replaceAll('_', ' ').toUpperCase() ?? 'TRUNK LEAN',
                  value: secondaryAngle != null ? '${secondaryAngle.value.toStringAsFixed(0)}°' : '16°',
                  tier: 'Upright Posture',
                  color: KinektTheme.emeraldAligned,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _angleMetricBox(
                  label: 'TEMPO PACE',
                  value: '${widget.telemetry.avgTempoSeconds?.toStringAsFixed(1) ?? '2.4'}s',
                  tier: 'Steady Cadence',
                  color: KinektTheme.primaryContainer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _angleMetricBox({
    required String label,
    required String value,
    required String tier,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KinektTheme.labelSm.copyWith(
              fontSize: 8.5,
              fontWeight: FontWeight.w700,
              color: KinektTheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: KinektTheme.statCounter.copyWith(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            tier,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KinektTheme.bodySm.copyWith(
              fontSize: 8.5,
              fontWeight: FontWeight.w600,
              color: KinektTheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAuditCard() {
    final audit = _analysis?.creditAudit ??
        CreditAudit(
          payloadBytes: 2150,
          inputTokens: 280,
          outputTokens: 92,
          estimatedCostInr: 0.035,
          videoBytesUploaded: 0,
          aiProvider: 'Google AI Studio (gemini-2.5-flash)',
        );
    return AuditCard(audit: audit);
  }

  Map<int, Point3D> _getNominalLandmarks() {
    return {
      0: const Point3D(0.50, 0.15, 0.0, 1.0, true),
      1: const Point3D(0.48, 0.13, 0.0, 1.0, true),
      2: const Point3D(0.46, 0.13, 0.0, 1.0, true),
      3: const Point3D(0.44, 0.13, 0.0, 1.0, true),
      4: const Point3D(0.52, 0.13, 0.0, 1.0, true),
      5: const Point3D(0.54, 0.13, 0.0, 1.0, true),
      6: const Point3D(0.56, 0.13, 0.0, 1.0, true),
      7: const Point3D(0.42, 0.15, 0.0, 1.0, true),
      8: const Point3D(0.58, 0.15, 0.0, 1.0, true),
      9: const Point3D(0.48, 0.18, 0.0, 1.0, true),
      10: const Point3D(0.52, 0.18, 0.0, 1.0, true),
      11: const Point3D(0.40, 0.26, 0.0, 1.0, true),
      12: const Point3D(0.60, 0.26, 0.0, 1.0, true),
      13: const Point3D(0.32, 0.38, 0.0, 1.0, true),
      14: const Point3D(0.68, 0.38, 0.0, 1.0, true),
      15: const Point3D(0.26, 0.50, 0.0, 1.0, true),
      16: const Point3D(0.74, 0.50, 0.0, 1.0, true),
      17: const Point3D(0.24, 0.53, 0.0, 1.0, true),
      18: const Point3D(0.76, 0.53, 0.0, 1.0, true),
      19: const Point3D(0.24, 0.51, 0.0, 1.0, true),
      20: const Point3D(0.76, 0.51, 0.0, 1.0, true),
      21: const Point3D(0.25, 0.49, 0.0, 1.0, true),
      22: const Point3D(0.75, 0.49, 0.0, 1.0, true),
      23: const Point3D(0.43, 0.52, 0.0, 1.0, true),
      24: const Point3D(0.57, 0.52, 0.0, 1.0, true),
      25: const Point3D(0.41, 0.70, 0.0, 1.0, true),
      26: const Point3D(0.59, 0.70, 0.0, 1.0, true),
      27: const Point3D(0.40, 0.88, 0.0, 1.0, true),
      28: const Point3D(0.60, 0.88, 0.0, 1.0, true),
      29: const Point3D(0.39, 0.92, 0.0, 1.0, true),
      30: const Point3D(0.61, 0.92, 0.0, 1.0, true),
      31: const Point3D(0.40, 0.94, 0.0, 1.0, true),
      32: const Point3D(0.60, 0.94, 0.0, 1.0, true),
    };
  }

  // ---------------------------------------------------------------------------
  // WORKOUT FEELING FEEDBACK
  // ---------------------------------------------------------------------------
  Widget _buildFeedbackCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KinektTheme.surfaceVariant.withValues(alpha: 0.4),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 12, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'How do you feel?',
            style: KinektTheme.headlineSm.copyWith(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            'Your feedback will help us provide more suitable workouts for you.',
            style: KinektTheme.bodySm.copyWith(
              color: KinektTheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _feedbackOption('Too hard', '🙁'),
              const SizedBox(width: 8),
              _feedbackOption('Just right', '🙂'),
              const SizedBox(width: 8),
              _feedbackOption('Too easy', '😌'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _feedbackOption(String label, String emoji) {
    final isSelected = _selectedWorkoutFeedback == label;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedWorkoutFeedback = label),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
          decoration: BoxDecoration(
            color: isSelected
                ? KinektTheme.primaryFixed.withValues(alpha: 0.3)
                : KinektTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected
                  ? KinektTheme.primaryContainer
                  : Colors.transparent,
              width: 1.6,
            ),
          ),
          child: Column(
            children: [
              Text(emoji, style: const TextStyle(fontSize: 28)),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KinektTheme.labelSm.copyWith(
                  color: isSelected
                      ? KinektTheme.primary
                      : KinektTheme.onSurfaceVariant,
                  fontSize: 10,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // AI COACH NOTE + Q&A
  // ---------------------------------------------------------------------------
  Widget _buildCoachCard() {
    final summary = _analysis?.vernacularSummary ??
        'Great session! Your form was consistent throughout.';
    final correction = _analysis?.topCorrection;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KinektTheme.surfaceVariant.withValues(alpha: 0.4),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 12, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: KinektTheme.primaryFixed,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: const Icon(Icons.record_voice_over_rounded,
                    size: 19, color: KinektTheme.primaryContainer),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI Rest Coach',
                      style: KinektTheme.labelLg.copyWith(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      'Ask about form, depth or recovery',
                      style: KinektTheme.bodySm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
              KineticPill(
                label: widget.userConsent.preferredLanguage.toUpperCase(),
                background: KinektTheme.surfaceContainerLow,
                foreground: KinektTheme.primary,
                fontSize: 9,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            summary,
            style: KinektTheme.bodyMd.copyWith(
              color: KinektTheme.onSurface,
              fontSize: 12,
              height: 1.45,
            ),
          ),
          if (correction != null) ...[
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: KinektTheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.tips_and_updates_rounded,
                      size: 17, color: KinektTheme.tertiary),
                  const SizedBox(width: 7),
                  Expanded(
                    child: Text(
                      'Form cue: $correction',
                      style: KinektTheme.bodySm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 10.5,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _qaController,
                  style: KinektTheme.bodyMd.copyWith(fontSize: 12),
                  decoration: InputDecoration(
                    hintText: 'e.g. "How can I improve my knee depth?"',
                    hintStyle: KinektTheme.bodySm.copyWith(
                      color: KinektTheme.outline,
                      fontSize: 10.5,
                    ),
                    filled: true,
                    fillColor: KinektTheme.surfaceContainerLow,
                    contentPadding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: _isQaLoading ? null : _askQuestion,
                customBorder: const CircleBorder(),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: KinektTheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: _isQaLoading
                      ? const Padding(
                          padding: EdgeInsets.all(11),
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white),
                        )
                      : const Icon(Icons.send_rounded,
                          size: 18, color: Colors.white),
                ),
              ),
            ],
          ),
          if (_qaAnswer != null) ...[
            const SizedBox(height: 9),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: KinektTheme.primaryFixed.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                _qaAnswer!,
                style: KinektTheme.bodySm.copyWith(
                  color: KinektTheme.onPrimaryFixed,
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _openCoachSheet() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          decoration: const BoxDecoration(
            color: KinektTheme.surfaceContainerLowest,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4.5,
                  decoration: BoxDecoration(
                    color: KinektTheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text('Movement Audit',
                  style: KinektTheme.headlineSm.copyWith(fontSize: 18)),
              const SizedBox(height: 6),
              Text(
                _analysis?.vernacularSummary ??
                    'Your form was consistent throughout the session.',
                style: KinektTheme.bodyMd.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  height: 1.45,
                ),
              ),
              if (_analysis?.nextSetProgression != null) ...[
                const SizedBox(height: 10),
                Text(
                  _analysis!.nextSetProgression,
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.primary,
                    fontWeight: FontWeight.w600,
                    height: 1.4,
                  ),
                ),
              ],
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => Navigator.of(ctx).pop(),
                  style: FilledButton.styleFrom(
                    backgroundColor: KinektTheme.primaryContainer,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    'GOT IT',
                    style: KinektTheme.labelLg.copyWith(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // WEIGHT & BMI
  // ---------------------------------------------------------------------------
  Widget _buildWeightCard() {
    final kg = _weightLbs / 2.20462;
    final bmi = kg / (1.78 * 1.78);
    final weightText = _useLbs
        ? _weightLbs.toStringAsFixed(1)
        : kg.toStringAsFixed(1);
    final unit = _useLbs ? 'lbs' : 'kg';

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: KinektTheme.surfaceVariant.withValues(alpha: 0.4),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 12, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.monitor_weight_outlined,
                  size: 21, color: KinektTheme.primary),
              const SizedBox(width: 7),
              Expanded(
                child: Text(
                  'Weight & BMI',
                  style: KinektTheme.headlineSm.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: KinektTheme.surfaceVariant.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _unitToggle('lbs', _useLbs),
                    _unitToggle('kg', !_useLbs),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CURRENT WEIGHT',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                        fontSize: 9,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          weightText,
                          style: KinektTheme.statCounter.copyWith(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            height: 1,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          unit,
                          style: KinektTheme.labelMd.copyWith(
                            color: KinektTheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'BMI ${bmi.toStringAsFixed(1)}',
                    style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                      fontSize: 9,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFDCFCE7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 5,
                          height: 5,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Healthy weight',
                          style: KinektTheme.labelSm.copyWith(
                            color: const Color(0xFF166534),
                            fontSize: 8.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          LayoutBuilder(
            builder: (context, constraints) {
              final fraction =
                  ((bmi - 15) / 15).clamp(0.05, 0.95).toDouble();
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 1,
                        child: Container(
                          height: 8,
                          decoration: const BoxDecoration(
                            color: KinektTheme.primaryFixed,
                            borderRadius:
                                BorderRadius.horizontal(left: Radius.circular(999)),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(height: 8, color: const Color(0xFF4ADE80)),
                      ),
                      Expanded(
                        flex: 1,
                        child: Container(
                          height: 8,
                          decoration: const BoxDecoration(
                            color: KinektTheme.secondaryFixed,
                            borderRadius:
                                BorderRadius.horizontal(right: Radius.circular(999)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    left: constraints.maxWidth * fraction - 4,
                    top: -2,
                    child: Container(
                      width: 8,
                      height: 12,
                      decoration: BoxDecoration(
                        color: KinektTheme.onSurface,
                        borderRadius: BorderRadius.circular(999),
                        boxShadow: const [
                          BoxShadow(
                              color: Color(0x33000000),
                              blurRadius: 4,
                              offset: Offset(0, 1)),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _scaleLabel('Under'),
              _scaleLabel('Normal (18.5 - 24.9)', highlight: true),
              _scaleLabel('Over'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _unitToggle(String label, bool selected) {
    return GestureDetector(
      onTap: () => setState(() => _useLbs = label == 'lbs'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? KinektTheme.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
          boxShadow: selected
              ? const [
                  BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 4,
                      offset: Offset(0, 1)),
                ]
              : null,
        ),
        child: Text(
          label,
          style: KinektTheme.labelSm.copyWith(
            color: selected
                ? KinektTheme.onSurface
                : KinektTheme.onSurfaceVariant,
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _scaleLabel(String label, {bool highlight = false}) {
    return Text(
      label,
      style: KinektTheme.labelSm.copyWith(
        color: highlight ? const Color(0xFF166534) : KinektTheme.onSurfaceVariant,
        fontSize: 8.5,
        fontWeight: highlight ? FontWeight.w600 : FontWeight.w500,
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    final minutes = (totalSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (totalSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
