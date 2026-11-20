import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import '../widgets/kinetic_ui.dart';
import 'live_hud_screen.dart';
import 'workout_player_screen.dart';

/// Kinetic Pulse — Exercise Details (Bodyweight Squat reference screen).
///
/// Hero demonstration, quick stats ribbon, MediaPipe vision card, focus-area
/// heatmap, execution phases, biomechanics cue card, common mistakes and the
/// persistent action dock.
class ExerciseDetailScreen extends StatefulWidget {
  final ExerciseItem? exercise;
  final UserConsent? userConsent;
  final ConsentService? consentService;

  const ExerciseDetailScreen({
    super.key,
    this.exercise,
    this.userConsent,
    this.consentService,
  });

  @override
  State<ExerciseDetailScreen> createState() => _ExerciseDetailScreenState();
}

class _ExerciseDetailScreenState extends State<ExerciseDetailScreen> {
  bool _isBookmarked = false;

  ExerciseItem get _ex {
    if (widget.exercise != null) return widget.exercise!;
    return ExerciseCatalog.allExercises.firstWhere(
      (e) => e.id == 'A04',
      orElse: () => ExerciseCatalog.allExercises.first,
    );
  }

  bool get _isSquat =>
      _ex.id == 'A04' || _ex.name.toLowerCase().contains('squat');

  UserConsent get _consent =>
      widget.userConsent ??
      const UserConsent(
        is18PlusConfirmed: true,
        kinematicJsonSyncGranted: true,
        vernacularVoiceGranted: true,
        preferredLanguage: 'en',
      );

  void _toggleBookmark() {
    setState(() => _isBookmarked = !_isBookmarked);
    _toast(_isBookmarked
        ? '${_ex.name} added to your Favorites'
        : '${_ex.name} removed from Favorites');
  }

  void _shareExercise() {
    _toast('Sharing ${_ex.name} technique link...');
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 1)),
    );
  }

  Future<void> _addToRoutine() async {
    await FitnessDataService().saveCustomRoutine(
      title: '${_ex.name} Focus',
      exerciseIds: [_ex.id],
    );
    if (!mounted) return;
    _toast('${_ex.name} added to Custom Routine!');
  }

  void _openGuidedPlayer() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WorkoutPlayerScreen(
          exercises: [_ex],
          exerciseName: _ex.name,
          totalExercises: 1,
        ),
      ),
    );
  }

  void _openCameraSetup() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LiveHudScreen(
          exercise: _ex.mappedExerciseType,
          exerciseItem: _ex,
          userConsent: _consent,
          consentService: widget.consentService ?? ConsentService(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ex = _ex;
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(showStreak: false),
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 110 + bottomInset),
            children: [
              _buildContextHeader(ex),
              const SizedBox(height: 14),
              _buildHero(ex),
              const SizedBox(height: 20),
              _buildVisionCard(),
              const SizedBox(height: 20),
              _buildFocusArea(ex),
              const SizedBox(height: 20),
              _buildExecutionSteps(),
              const SizedBox(height: 20),
              _buildBiomechanics(),
              const SizedBox(height: 20),
              _buildMistakes(),
              const SizedBox(height: 20),
              _buildSafety(ex),
            ],
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 18 + bottomInset,
            child: _buildActionDock(),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // CONTEXT HEADER
  // ---------------------------------------------------------------------------
  Widget _buildContextHeader(ExerciseItem ex) {
    return Row(
      children: [
        KineticIconCircle(
          icon: Icons.arrow_back_rounded,
          background: KinektTheme.surfaceContainerLow,
          size: 40,
          iconSize: 20,
          onTap: () => Navigator.of(context).pop(),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                'ID: ${ex.id} • ${ex.isYoga ? 'YOGA' : 'STRENGTH'}',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.primaryContainer,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                ex.name,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KinektTheme.headlineSm.copyWith(fontSize: 18),
              ),
            ],
          ),
        ),
        KineticIconCircle(
          icon: _isBookmarked
              ? Icons.bookmark_rounded
              : Icons.bookmark_border_rounded,
          foreground: _isBookmarked
              ? KinektTheme.primaryContainer
              : KinektTheme.onSurface,
          background: KinektTheme.surfaceContainerLow,
          size: 40,
          iconSize: 20,
          onTap: _toggleBookmark,
        ),
        const SizedBox(width: 8),
        KineticIconCircle(
          icon: Icons.share_rounded,
          background: KinektTheme.surfaceContainerLow,
          size: 40,
          iconSize: 20,
          onTap: _shareExercise,
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // HERO
  // ---------------------------------------------------------------------------
  Widget _buildHero(ExerciseItem ex) {
    final heroUrl = _isSquat ? KineticImages.squatHero : KineticImages.forExercise(ex);
    return Container(
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 24, offset: Offset(0, 4)),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          SizedBox(
            height: 256,
            child: Stack(
              fit: StackFit.expand,
              children: [
                KineticNetworkImage(
                  url: heroUrl,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.zero,
                  fallbackIcon: ex.isYoga
                      ? Icons.self_improvement_rounded
                      : Icons.fitness_center_rounded,
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Color(0xCC1A1C20)],
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerLowest.withValues(alpha: 0.92),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.view_in_ar_rounded,
                            size: 15, color: KinektTheme.primaryContainer),
                        const SizedBox(width: 5),
                        Text(
                          'BlazePose AI Calibrated',
                          style: KinektTheme.labelMd.copyWith(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  right: 14,
                  bottom: 14,
                  child: InkWell(
                    onTap: _openGuidedPlayer,
                    customBorder: const CircleBorder(),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: KinektTheme.primaryContainer,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.play_arrow_rounded,
                          color: Colors.white, size: 26),
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  bottom: 14,
                  child: Row(
                    children: [
                      KineticPill(
                        label: ex.difficulty.label,
                        icon: Icons.bolt_rounded,
                        background: KinektTheme.surfaceContainerLowest
                            .withValues(alpha: 0.95),
                        foreground: KinektTheme.primaryContainer,
                        fontSize: 10,
                      ),
                      const SizedBox(width: 6),
                      KineticPill(
                        label: kineticClean(ex.bodyFocus.title),
                        background: KinektTheme.surfaceContainerLowest
                            .withValues(alpha: 0.95),
                        foreground: KinektTheme.onSurface,
                        fontSize: 10,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _buildStatsRibbon(ex),
        ],
      ),
    );
  }

  Widget _buildStatsRibbon(ExerciseItem ex) {
    final target = ex.defaultTarget;
    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: KinektTheme.surfaceContainer),
        ),
      ),
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: _statColumn(
              'Target Volume',
              _isSquat ? '3 × 15' : target,
              'reps / sets',
            ),
          ),
          Expanded(
            child: _statColumn(
              'Est. Time',
              _isSquat ? '12-15' : '${(ex.isHoldExercise ? 8 : 12)}-15',
              'minutes',
              divider: true,
            ),
          ),
          Expanded(
            child: _statColumn(
              'Burn',
              '~${_isSquat ? 85 : 70}',
              'kcal',
              flame: true,
              divider: true,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statColumn(
    String label,
    String value,
    String sub, {
    bool divider = false,
    bool flame = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        border: divider
            ? const Border(left: BorderSide(color: KinektTheme.surfaceContainer))
            : null,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.onSurfaceVariant,
              ),
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (flame) ...[
                  const Icon(Icons.local_fire_department_rounded,
                      size: 16, color: KinektTheme.secondary),
                  const SizedBox(width: 2),
                ],
                Text(
                  value,
                  maxLines: 1,
                  style: KinektTheme.headlineSm.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              sub,
              maxLines: 1,
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.outline,
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // MEDIAPIPE VISION CARD
  // ---------------------------------------------------------------------------
  Widget _buildVisionCard() {
    final knee = _isSquat ? '90°' : '${_ex.maxTriggerAngle.toInt()}°';
    final plane = _isSquat ? '45°' : '${_ex.restAngle.toInt()}°';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x99DCE1FF), KinektTheme.surfaceContainerLowest, KinektTheme.surfaceContainerLow],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x0F0041C0), blurRadius: 20, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: const BoxDecoration(
                  color: KinektTheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.smart_toy_rounded,
                    color: Colors.white, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'MediaPipe Vision',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KinektTheme.headlineSm.copyWith(fontSize: 17),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const KineticPill(
                          label: 'READY',
                          background: KinektTheme.primaryContainer,
                          foreground: Colors.white,
                          fontSize: 8,
                          padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        ),
                      ],
                    ),
                    Text(
                      'Real-time biomechanical skeleton alignment',
                      style: KinektTheme.bodySm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _visionMetric(
                  'Knee Flexion',
                  '$knee Target',
                  'Depth verification',
                  Icons.check_circle_rounded,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _visionMetric(
                  'Hip Hinge Track',
                  '$plane Plane',
                  'Neutral lumbar trace',
                  Icons.insights_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: TextButton.icon(
              onPressed: _openCameraSetup,
              style: TextButton.styleFrom(
                backgroundColor: KinektTheme.surfaceContainerLowest,
                foregroundColor: KinektTheme.primaryContainer,
                shape: const StadiumBorder(),
                elevation: 0,
              ),
              icon: const Icon(Icons.photo_camera_rounded, size: 18),
              label: Text(
                'Preview AI Camera Guide',
                style: KinektTheme.labelLg.copyWith(
                  color: KinektTheme.primaryContainer,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _visionMetric(String label, String value, String sub, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 10,
                  ),
                ),
              ),
              Icon(icon, size: 14, color: KinektTheme.primaryContainer),
            ],
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              maxLines: 1,
              style: KinektTheme.headlineSm.copyWith(
                color: KinektTheme.primaryContainer,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Text(
            sub,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: KinektTheme.bodySm.copyWith(
              color: KinektTheme.outline,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // FOCUS AREA / MUSCLE HEATMAP
  // ---------------------------------------------------------------------------
  Widget _buildFocusArea(ExerciseItem ex) {
    final primary = _isSquat
        ? ['Quadriceps', 'Gluteus Maximus']
        : ex.targetMuscles.take(2).toList();
    final secondary = _isSquat
        ? ['Hamstrings', 'Calves (Gastrocnemius)', 'Core Stabilizers']
        : ex.targetMuscles.skip(2).toList();
    final description = _isSquat
        ? 'This foundational closed-chain movement engages the lower kinetic chain with primary force generation from the anterior thigh and hip extenders.'
        : kineticClean(ex.description.isNotEmpty ? ex.description.first : ex.targetAreas);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 20, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'FOCUS AREA',
                style: KinektTheme.labelLg.copyWith(
                  color: KinektTheme.primaryContainer,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              const KineticPill(label: 'Kinetic Heatmap'),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: KinektTheme.bodyMd.copyWith(
              color: KinektTheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final muscle in primary)
                _muscleChip(muscle, primary: true),
              for (final muscle in secondary)
                _muscleChip(muscle, primary: false),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceBright,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _heatmap(
                  LeapSvgVectors.squatAnteriorHeatmapSvg,
                  'Anterior (Front)',
                ),
                _heatmap(
                  LeapSvgVectors.squatPosteriorHeatmapSvg,
                  'Posterior (Back)',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _muscleChip(String name, {required bool primary}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: primary
                  ? KinektTheme.primaryContainer
                  : KinektTheme.primaryFixedDim,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            kineticClean(name),
            style: KinektTheme.labelMd.copyWith(
              color: primary
                  ? KinektTheme.onSurface
                  : KinektTheme.onSurfaceVariant,
              fontSize: 11,
            ),
          ),
          if (primary) ...[
            const SizedBox(width: 6),
            Text(
              'Primary',
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.primary,
                fontWeight: FontWeight.w700,
                fontSize: 9,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _heatmap(String svg, String label) {
    return Column(
      children: [
        SizedBox(
          width: 104,
          height: 224,
          child: LeapSvgVectors.getSvg(svg, width: 104, height: 224),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: KinektTheme.labelSm.copyWith(
            color: KinektTheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // EXECUTION STEPS
  // ---------------------------------------------------------------------------
  Widget _buildExecutionSteps() {
    final steps = _isSquat
        ? const [
            ('Setup & Stance',
                'Stand with feet shoulder-width apart, toes pointed slightly outward (15°–30°). Engage your core and keep your chest lifted.'),
            ('The Controlled Descent',
                'Hinge backward at your hips as if sitting into an invisible chair. Bend knees in direct alignment with your toes while keeping weight midfoot.'),
            ('The Bottom Depth',
                'Descend until thighs are at least parallel to the floor (hip crease just below the top of the patella) without rounding your lower back.'),
            ('The Powerful Ascent',
                'Drive through your heels and extend hips and knees together. Squeeze glutes at the top without hyperextending your lower back.'),
          ]
        : [
            ('Setup & Alignment',
                kineticClean(_ex.bodyPositioning)),
            ('Controlled Movement',
                kineticClean(_ex.description.isNotEmpty
                    ? _ex.description.first
                    : _ex.holdMove)),
            ('Target Depth',
                kineticClean(_ex.targetAreas)),
            ('Return & Reset',
                kineticClean(_ex.proTip)),
          ];

    return _plainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Execution Steps',
                  style: KinektTheme.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              Text(
                '4 Phases',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.primaryContainer,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < steps.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == steps.length - 1 ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: KinektTheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: KinektTheme.labelMd.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(steps[i].$1,
                            style: KinektTheme.labelLg.copyWith(fontSize: 13)),
                        const SizedBox(height: 2),
                        Text(
                          steps[i].$2,
                          style: KinektTheme.bodyMd.copyWith(
                            color: KinektTheme.onSurfaceVariant,
                            fontSize: 12,
                            height: 1.4,
                          ),
                        ),
                      ],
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
  // BIOMECHANICS CUE CARD
  // ---------------------------------------------------------------------------
  Widget _buildBiomechanics() {
    const cues = [
      (Icons.straighten_rounded, 'Neutral Spine'),
      (Icons.adjust_rounded, 'Knees Track Toes'),
      (Icons.balance_rounded, 'Midfoot Balance'),
      (Icons.accessibility_new_rounded, 'Chest Proud'),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.verified_rounded,
                  size: 20, color: KinektTheme.primaryContainer),
              const SizedBox(width: 6),
              Text('Biomechanics Cue Card',
                  style: KinektTheme.headlineSm.copyWith(fontSize: 17)),
            ],
          ),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 3.3,
            children: [
              for (final cue in cues)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    color: KinektTheme.surfaceContainerLowest,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(cue.$1, size: 18, color: KinektTheme.primaryContainer),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          cue.$2,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: KinektTheme.labelMd.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // COMMON MISTAKES
  // ---------------------------------------------------------------------------
  Widget _buildMistakes() {
    final mistakes = _isSquat
        ? const [
            ('Knees Caving Inward (Valgus)', 'High Risk',
                'Actively push the ground apart and drive knees outward over your 4th toe during ascent.'),
            ('Heels Lifting Off Floor', 'Balance Loss',
                'Shift hip hinge backwards first. Elevate heels with a 5mm wedge if ankle dorsiflexion is restricted.'),
            ('Excessive Lumbar Forward Lean', 'Form Leak',
                'Fix visual focus on an eye-level focal point and brace anterior abdominal wall before descent.'),
          ]
        : [
            for (final mistake in _ex.mistakes.take(3))
              (mistake, 'Watch', 'Slow the tempo and keep your joints stacked.'),
          ];

    return _plainCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'COMMON MISTAKES',
                style: KinektTheme.labelLg.copyWith(
                  color: KinektTheme.primaryContainer,
                  letterSpacing: 1.1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              const Icon(Icons.warning_amber_rounded,
                  size: 20, color: KinektTheme.secondary),
            ],
          ),
          const SizedBox(height: 12),
          for (int i = 0; i < mistakes.length; i++)
            Padding(
              padding: EdgeInsets.only(bottom: i == mistakes.length - 1 ? 0 : 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: KinektTheme.secondaryFixed,
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '${i + 1}',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.onSecondaryFixed,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                kineticClean(mistakes[i].$1),
                                style: KinektTheme.labelLg.copyWith(fontSize: 12.5),
                              ),
                            ),
                            Text(
                              mistakes[i].$2,
                              style: KinektTheme.labelSm.copyWith(
                                color: KinektTheme.secondary,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'AI Correction Cue: ',
                                style: KinektTheme.bodySm.copyWith(
                                  color: KinektTheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              TextSpan(text: mistakes[i].$3),
                            ],
                          ),
                          style: KinektTheme.bodySm.copyWith(
                            color: KinektTheme.onSurfaceVariant,
                            height: 1.4,
                          ),
                        ),
                      ],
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
  // SAFETY NOTICE
  // ---------------------------------------------------------------------------
  Widget _buildSafety(ExerciseItem ex) {
    final text = _isSquat
        ? 'If recovering from acute patellofemoral pain or lumbar disc irritation, limit depth to 45° (quarter squat) or perform box squat variations.'
        : kineticClean(ex.avoidIf);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.health_and_safety_rounded,
              size: 22, color: KinektTheme.outline),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Safety & Contraindications',
                    style: KinektTheme.labelMd.copyWith(
                      fontWeight: FontWeight.w700,
                      fontSize: 12,
                    )),
                const SizedBox(height: 2),
                Text(
                  text,
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    height: 1.4,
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
  // ACTION DOCK
  // ---------------------------------------------------------------------------
  Widget _buildActionDock() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(999),
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E0056F6),
            blurRadius: 32,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          KineticIconCircle(
            icon: Icons.playlist_add_rounded,
            background: KinektTheme.surfaceContainerLow,
            size: 48,
            iconSize: 20,
            onTap: _addToRoutine,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: SizedBox(
              height: 48,
              child: FilledButton.icon(
                onPressed: _openCameraSetup,
                style: FilledButton.styleFrom(
                  backgroundColor: KinektTheme.primaryContainer,
                  shape: const StadiumBorder(),
                ),
                icon: const Icon(Icons.videocam_rounded, size: 20),
                label: Text(
                  _isSquat ? 'START AI SQUAT SESSION' : 'START AI SESSION',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.labelLg.copyWith(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _plainCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 20, offset: Offset(0, 4)),
        ],
      ),
      child: child,
    );
  }
}
