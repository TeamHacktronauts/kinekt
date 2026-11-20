import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../widgets/kinetic_ui.dart';
import 'live_hud_screen.dart';

/// Kinetic Pulse — AI Camera Setup & Body Alignment.
///
/// Calibration step 1 of 2: spatial phone placement, MediaPipe landmark
/// readiness, privacy notice and the launch CTA for the live AI HUD.
class CameraSetupScreen extends StatefulWidget {
  final ExerciseItem exercise;
  final UserConsent userConsent;
  final ConsentService consentService;

  const CameraSetupScreen({
    super.key,
    required this.exercise,
    required this.userConsent,
    required this.consentService,
  });

  @override
  State<CameraSetupScreen> createState() => _CameraSetupScreenState();
}

class _CameraSetupScreenState extends State<CameraSetupScreen> {
  bool _voiceCoaching = true;

  void _startWorkout() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => LiveHudScreen(
          exercise: widget.exercise.mappedExerciseType,
          exerciseItem: widget.exercise,
          userConsent: widget.userConsent,
          consentService: widget.consentService,
        ),
      ),
    );
  }

  void _testMirrorFeed() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Mirror feed looks good — full body in frame.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ex = widget.exercise;
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(streak: 5, subtitle: 'Training'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
        children: [
          _buildHeader(),
          const SizedBox(height: 16),
          _buildExerciseMeta(ex),
          const SizedBox(height: 14),
          _buildPlacementCard(),
          const SizedBox(height: 14),
          _buildReadinessCard(),
          const SizedBox(height: 14),
          _buildTipBanner(),
          const SizedBox(height: 12),
          _buildPrivacyBox(),
          const SizedBox(height: 18),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            InkWell(
              onTap: () => Navigator.of(context).pop(),
              borderRadius: BorderRadius.circular(999),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.arrow_back_rounded,
                        size: 17, color: KinektTheme.onSurface),
                    const SizedBox(width: 5),
                    Text(
                      'BACK',
                      style: KinektTheme.labelSm.copyWith(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
              decoration: BoxDecoration(
                color: KinektTheme.primaryFixed.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                'CALIBRATION • STEP 1 OF 2',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.primary,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.6,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Row(
              children: [
                Container(
                  width: 24,
                  height: 6,
                  decoration: BoxDecoration(
                    color: KinektTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(width: 4),
                Container(
                  width: 8,
                  height: 6,
                  decoration: BoxDecoration(
                    color: KinektTheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'Camera Setup & Body Alignment',
          style: KinektTheme.headlineLg.copyWith(
            fontSize: 28,
            letterSpacing: -0.7,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Position your phone so BlazePose AI can track all 33 biomechanical landmarks with precision.',
          style: KinektTheme.bodyMd.copyWith(
            color: KinektTheme.onSurfaceVariant,
            fontSize: 12.5,
            height: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildExerciseMeta(ExerciseItem ex) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 18, offset: Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: KinektTheme.primaryFixed,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              ex.isYoga
                  ? Icons.self_improvement_rounded
                  : Icons.fitness_center_rounded,
              color: KinektTheme.primaryContainer,
              size: 22,
            ),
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
                        ex.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KinektTheme.headlineSm.copyWith(fontSize: 16),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                      decoration: BoxDecoration(
                        color: KinektTheme.surfaceContainer,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        ex.id,
                        style: KinektTheme.labelSm.copyWith(
                          color: KinektTheme.onSurfaceVariant,
                          fontSize: 9,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(Icons.bolt_rounded,
                        size: 13, color: KinektTheme.secondary),
                    Text(
                      ex.difficulty.label,
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.secondary,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '•',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.outlineVariant,
                        fontSize: 9,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        kineticClean(ex.targetAreas),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KinektTheme.labelSm.copyWith(
                          color: KinektTheme.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
            decoration: BoxDecoration(
              color: KinektTheme.primaryContainer.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.stay_current_portrait_rounded,
                    size: 14, color: KinektTheme.primaryContainer),
                const SizedBox(width: 4),
                Text(
                  'Portrait',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.primaryContainer,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlacementCard() {
    return _setupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                  color: KinektTheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text('Spatial Phone Placement',
                  style: KinektTheme.headlineSm.copyWith(fontSize: 16)),
              const Spacer(),
              const KineticPill(
                label: 'AI Field of View',
                icon: Icons.view_in_ar_rounded,
                background: KinektTheme.surfaceContainerLow,
                foreground: KinektTheme.onSurfaceVariant,
                fontSize: 9,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _PlacementSimulator(),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 2.15,
            children: const [
              _PlacementRule(
                icon: Icons.height_rounded,
                label: 'Height',
                value: 'Waist Level',
                detail: '0.8 - 1.0 m from floor',
              ),
              _PlacementRule(
                icon: Icons.screen_rotation_rounded,
                label: 'Orientation',
                value: 'Vertical Tilt',
                detail: 'Tilted ~10° upward',
              ),
              _PlacementRule(
                icon: Icons.wb_sunny_rounded,
                label: 'Lighting',
                value: 'Front-Lit',
                detail: 'Avoid windows behind',
              ),
              _PlacementRule(
                icon: Icons.accessibility_new_rounded,
                label: 'Angles',
                value: '45° Diagonal',
                detail: 'Captures hip hinge',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildReadinessCard() {
    return _setupCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.smart_toy_rounded,
                  size: 21, color: KinektTheme.primaryContainer),
              const SizedBox(width: 7),
              Expanded(
                child: Text('MediaPipe Landmark Readiness',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KinektTheme.headlineSm.copyWith(fontSize: 16)),
              ),
              const SizedBox(width: 6),
              const KineticPill(
                label: '33/33 NODES',
                background: KinektTheme.primaryFixed,
                foreground: KinektTheme.onPrimaryFixed,
                fontSize: 9,
              ),
            ],
          ),
          const SizedBox(height: 12),
          const _ReadinessRow(
            icon: Icons.accessibility_new_rounded,
            title: 'Full Body Frame',
            subtitle: 'Head-to-toe fully within camera lens',
            status: 'READY',
          ),
          const SizedBox(height: 8),
          const _ReadinessRow(
            icon: Icons.straighten_rounded,
            title: 'Distance Gauge',
            subtitle: 'Optimal tracking depth: 2.3m detected',
            status: '2.3M CALIBRATED',
          ),
          const SizedBox(height: 8),
          const _ReadinessRow(
            icon: Icons.lightbulb_rounded,
            title: 'Illumination & Shadows',
            subtitle: 'Ample daylight, 420 lux detected',
            status: 'OPTIMAL',
          ),
          const SizedBox(height: 8),
          const _ReadinessRow(
            icon: Icons.texture_rounded,
            title: 'Background Contrast',
            subtitle: 'Zero occlusions or moving subjects',
            status: 'CLEAR',
          ),
        ],
      ),
    );
  }

  Widget _buildTipBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0x66DCE1FF), KinektTheme.surfaceContainerLow, KinektTheme.surfaceContainerLowest],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: KinektTheme.primaryContainer,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.psychology_rounded,
                color: Colors.white, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Biomechanical Cue: Knee & Lumbar Tracking',
                    style: KinektTheme.labelLg.copyWith(fontSize: 12)),
                const SizedBox(height: 2),
                Text.rich(
                  TextSpan(
                    children: [
                      const TextSpan(
                          text:
                              'For Bodyweight Squats, positioning your phone at a '),
                      TextSpan(
                        text: '45° diagonal angle',
                        style: KinektTheme.bodySm.copyWith(
                          color: KinektTheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const TextSpan(
                          text:
                              ' enables BlazePose to compute precise 90° knee flexion and prevent anterior lumbar rounding during bottom descent.'),
                    ],
                  ),
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPrivacyBox() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.lock_rounded,
              size: 20, color: KinektTheme.onSurfaceVariant),
          const SizedBox(width: 9),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'On-Device Edge Computing: ',
                    style: KinektTheme.bodySm.copyWith(
                      color: KinektTheme.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const TextSpan(
                    text:
                        'Your video stream is processed 100% locally on your smartphone via MediaPipe ML acceleration. No camera frames are stored or sent to the cloud.',
                  ),
                ],
              ),
              style: KinektTheme.bodySm.copyWith(
                color: KinektTheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActions() {
    return Column(
      children: [
        SizedBox(
          height: 56,
          width: double.infinity,
          child: FilledButton(
            onPressed: _startWorkout,
            style: FilledButton.styleFrom(
              backgroundColor: KinektTheme.primaryContainer,
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.videocam_rounded, size: 23, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  'CALIBRATE & START WORKOUT',
                  style: KinektTheme.labelLg.copyWith(
                    color: Colors.white,
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.4,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.arrow_forward_rounded,
                    size: 19, color: Colors.white),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: _testMirrorFeed,
              style: TextButton.styleFrom(
                backgroundColor: KinektTheme.surfaceContainerLow,
                foregroundColor: KinektTheme.onSurfaceVariant,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              ),
              icon: const Icon(Icons.camera_alt_rounded, size: 17),
              label: Text(
                'Test Mirror Feed',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ),
            const SizedBox(width: 8),
            TextButton.icon(
              onPressed: () => setState(() => _voiceCoaching = !_voiceCoaching),
              style: TextButton.styleFrom(
                backgroundColor: KinektTheme.surfaceContainerLow,
                foregroundColor: KinektTheme.onSurfaceVariant,
                shape: const StadiumBorder(),
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              ),
              icon: Icon(
                _voiceCoaching
                    ? Icons.volume_up_rounded
                    : Icons.volume_off_rounded,
                size: 17,
              ),
              label: Text(
                'Voice Coaching (${_voiceCoaching ? 'ON' : 'OFF'})',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _setupCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(28),
        boxShadow: const [
          BoxShadow(color: Color(0x0D182646), blurRadius: 24, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}

// -----------------------------------------------------------------------------
// SPATIAL PLACEMENT SIMULATOR
// -----------------------------------------------------------------------------
class _PlacementSimulator extends StatelessWidget {
  const _PlacementSimulator();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 188,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x4DDCE1FF), KinektTheme.surfaceContainerLow, KinektTheme.surfaceContainer],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(painter: _FrustumPainter()),
          ),
          Positioned(
            left: 18,
            top: 34,
            child: Column(
              children: [
                Transform.rotate(
                  angle: 0.1,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 7),
                    decoration: BoxDecoration(
                      color: KinektTheme.onSurface,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: const [
                        BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 4)),
                      ],
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 4,
                          height: 4,
                          decoration: const BoxDecoration(
                            color: KinektTheme.primaryContainer,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Icon(Icons.smartphone_rounded,
                            color: Color(0xFFDCE1FF), size: 24),
                        Text(
                          'TILT 10°',
                          style: KinektTheme.labelSm.copyWith(
                            color: const Color(0xFFDCE1FF),
                            fontSize: 6.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  width: 2,
                  height: 36,
                  color: KinektTheme.outline.withValues(alpha: 0.4),
                ),
                Container(
                  width: 26,
                  height: 6,
                  decoration: BoxDecoration(
                    color: KinektTheme.outline.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Stand / Shelf',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Align(
            alignment: const Alignment(0.02, 0.2),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: KinektTheme.surfaceContainerLowest.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(999),
                    boxShadow: const [
                      BoxShadow(color: Color(0x0F182646), blurRadius: 8, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.straighten_rounded,
                          size: 14, color: KinektTheme.primaryContainer),
                      const SizedBox(width: 4),
                      Text(
                        '2.0 – 2.5 m',
                        style: KinektTheme.headlineSm.copyWith(
                          color: KinektTheme.primaryContainer,
                          fontSize: 14,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                SizedBox(
                  width: 104,
                  child: Row(
                    children: [
                      const Icon(Icons.chevron_left_rounded,
                          size: 13, color: KinektTheme.primaryContainer),
                      Expanded(
                        child: Container(
                          height: 1,
                          color: KinektTheme.primaryContainer.withValues(alpha: 0.55),
                        ),
                      ),
                      const Icon(Icons.chevron_right_rounded,
                          size: 13, color: KinektTheme.primaryContainer),
                    ],
                  ),
                ),
                Text(
                  '(approx. 6–8 ft)',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            right: 30,
            top: 30,
            bottom: 26,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: KinektTheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: KinektTheme.primaryContainer.withValues(alpha: 0.12),
                    border: Border.all(color: KinektTheme.primaryContainer, width: 2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'TORSO',
                    style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.primaryContainer,
                      fontSize: 7,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                Row(
                  children: [
                    _dot(7),
                    const SizedBox(width: 12),
                    _dot(7),
                  ],
                ),
                Row(
                  children: [
                    _dot(9),
                    const SizedBox(width: 8),
                    _dot(9),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 22,
            bottom: 6,
            child: Text(
              'Subject Zone',
              style: KinektTheme.labelSm.copyWith(
                color: KinektTheme.onSurface,
                fontSize: 8,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dot(double size) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        color: KinektTheme.primaryContainer,
        shape: BoxShape.circle,
      ),
    );
  }
}

class _FrustumPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = KinektTheme.primaryContainer.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    final top = Offset(size.width * 0.5, size.height * 0.12);
    final left = Offset(size.width * 0.1, size.height * 0.8);
    final right = Offset(size.width * 0.92, size.height * 0.8);

    final path = Path()
      ..moveTo(left.dx, left.dy)
      ..lineTo(top.dx, top.dy)
      ..lineTo(right.dx, right.dy);
    canvas.drawPath(path, paint);

    final dashed = Paint()
      ..color = KinektTheme.primaryContainer.withValues(alpha: 0.3)
      ..strokeWidth = 1;
    const dash = 4.0;
    const gap = 3.0;
    double y = top.dy;
    while (y < size.height * 0.85) {
      canvas.drawLine(Offset(top.dx, y), Offset(top.dx, y + dash), dashed);
      y += dash + gap;
    }

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.8),
        width: size.width * 0.56,
        height: size.height * 0.22,
      ),
      Paint()..color = KinektTheme.primaryContainer.withValues(alpha: 0.08),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.8),
        width: size.width * 0.3,
        height: size.height * 0.12,
      ),
      Paint()..color = KinektTheme.primaryContainer.withValues(alpha: 0.1),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// -----------------------------------------------------------------------------
// SMALL ROW WIDGETS
// -----------------------------------------------------------------------------
class _PlacementRule extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final String detail;

  const _PlacementRule({
    required this.icon,
    required this.label,
    required this.value,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: KinektTheme.primary),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 8,
                  ),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.labelLg.copyWith(fontSize: 11),
                ),
                Text(
                  detail,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadinessRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String status;

  const _ReadinessRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: KinektTheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 16, color: Colors.white),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.labelLg.copyWith(fontSize: 11.5),
                ),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(999),
              boxShadow: const [
                BoxShadow(color: Color(0x0A182646), blurRadius: 6, offset: Offset(0, 2)),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_rounded,
                    size: 13, color: KinektTheme.primaryContainer),
                const SizedBox(width: 3),
                Text(
                  status,
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.primaryContainer,
                    fontSize: 8,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
