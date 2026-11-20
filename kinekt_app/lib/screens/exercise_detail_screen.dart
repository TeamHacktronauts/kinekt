import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/exercise_data.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import 'live_hud_screen.dart';
import 'workout_player_screen.dart';

/// Dedicated Exercise Details Screen matching the Leap Fitness / Home Workout reference:
/// - Hero demonstration module with BlazePose AI calibrated badge & play preview
/// - Quick stats metric ribbon (Target Volume, Est. Time, Burn kcal)
/// - MediaPipe BlazePose AI Vision card with knee flexion & hip hinge targets
/// - Target muscle groups heatmap section with anatomical front/back vector diagrams
/// - 4-phase step-by-step execution instructions
/// - Correct posture biomechanics cue card checklist
/// - Common mistakes with risk badges & AI correction cues
/// - Safety & contraindications clinical guidance
/// - Persistent floating action dock: "Add to Routine" + "START AI SESSION"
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
  bool _isPlayingPreview = false;

  ExerciseItem get _ex {
    if (widget.exercise != null) return widget.exercise!;
    // Default to A04 Bodyweight Squat from catalog
    return ExerciseCatalog.allExercises.firstWhere(
      (e) => e.id == 'A04',
      orElse: () => ExerciseCatalog.allExercises.first,
    );
  }

  void _toggleBookmark() {
    setState(() => _isBookmarked = !_isBookmarked);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isBookmarked
            ? '${_ex.name} added to your Favorites'
            : '${_ex.name} removed from Favorites'),
        duration: const Duration(seconds: 1),
        backgroundColor: KinektTheme.leapBlue,
      ),
    );
  }

  void _shareExercise() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Sharing ${_ex.name} technique link...'),
        duration: const Duration(seconds: 1),
        backgroundColor: KinektTheme.leapBlue,
      ),
    );
  }

  void _startAiSession() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.videocam_rounded, color: KinektTheme.leapBlue, size: 28),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Launch ${_ex.name} Session',
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: KinektTheme.textBlack),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFE0E7FF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.camera_alt_rounded, color: Color(0xFF0056F6), size: 20),
              ),
              title: const Text('Live AI Posture Coaching HUD', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('On-device 33-landmark MediaPipe pose tracking & real-time angles'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: () {
                Navigator.pop(ctx);
                final consent = widget.userConsent ??
                    const UserConsent(
                      is18PlusConfirmed: true,
                      kinematicJsonSyncGranted: true,
                      vernacularVoiceGranted: true,
                      preferredLanguage: 'en',
                    );
                final consentSvc = widget.consentService ?? ConsentService();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => LiveHudScreen(
                      exercise: _ex.mappedExerciseType,
                      exerciseItem: _ex,
                      userConsent: consent,
                      consentService: consentSvc,
                    ),
                  ),
                );
              },
            ),
            const Divider(height: 12),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: Color(0xFFDCFCE7),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.fitness_center_rounded, color: Color(0xFF16A34A), size: 20),
              ),
              title: const Text('Guided Athletic Player', style: TextStyle(fontWeight: FontWeight.w800)),
              subtitle: const Text('Paced reps, animated vector cues, audio coach & rest timers'),
              trailing: const Icon(Icons.arrow_forward_ios_rounded, size: 14),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => WorkoutPlayerScreen(
                      exercises: [_ex],
                      exerciseName: _ex.name,
                      totalExercises: 1,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void _addToRoutine() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.playlist_add_rounded, color: KinektTheme.leapBlue, size: 28),
                const SizedBox(width: 10),
                Text(
                  'Add ${_ex.name} to Routine',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: KinektTheme.textBlack),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.fitness_center_rounded, color: KinektTheme.leapBlue),
              title: const Text('Custom Workout Routine', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Save into your personalized daily training list'),
              onTap: () {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${_ex.name} added to Custom Routine!'),
                    backgroundColor: KinektTheme.leapBlue,
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.bookmark_border_rounded, color: KinektTheme.leapBlue),
              title: const Text('Favorite Moves', style: TextStyle(fontWeight: FontWeight.w700)),
              subtitle: const Text('Pin to quick-start library bookmark strip'),
              onTap: () {
                Navigator.pop(ctx);
                setState(() => _isBookmarked = true);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${_ex.name} pinned to Favorites!'),
                    backgroundColor: KinektTheme.leapBlue,
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ex = _ex;
    final isSquat = ex.id == 'A04' || ex.name.toLowerCase().contains('squat');

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FE),
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            // Scrollable Content
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. Top Context Header
                    _buildTopHeader(ex),
                    const SizedBox(height: 14),

                    // 2. Hero Demonstration Module
                    _buildHeroModule(ex, isSquat),
                    const SizedBox(height: 14),

                    // 3. Quick Stats Metric Ribbon
                    _buildMetricRibbon(ex),
                    const SizedBox(height: 20),

                    // 4. MediaPipe BlazePose AI Vision Card
                    _buildBlazePoseVisionCard(ex),
                    const SizedBox(height: 20),

                    // 5. Target Muscle Groups Heatmap Section
                    _buildMuscleHeatmapSection(ex, isSquat),
                    const SizedBox(height: 20),

                    // 6. Step-by-Step Execution Instructions
                    _buildExecutionSteps(ex, isSquat),
                    const SizedBox(height: 20),

                    // 7. Correct Posture Biomechanics Checklist
                    _buildBiomechanicsChecklist(),
                    const SizedBox(height: 20),

                    // 8. Common Mistakes & AI Corrections
                    _buildCommonMistakes(ex, isSquat),
                    const SizedBox(height: 20),

                    // 9. Safety & Contraindications Notice
                    _buildSafetyNotice(ex),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),

            // 10. Persistent Floating Interactive Action Dock
            Positioned(
              left: 16,
              right: 16,
              bottom: 20,
              child: _buildFloatingActionDock(ex),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. TOP CONTEXT HEADER
  // ---------------------------------------------------------------------------
  Widget _buildTopHeader(ExerciseItem ex) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        InkWell(
          onTap: () => Navigator.of(context).pop(),
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F3F9),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.arrow_back_rounded, size: 20, color: Color(0xFF1A1C20)),
          ),
        ),
        Column(
          children: [
            Text(
              'ID: ${ex.id} • ${ex.bodyFocus.name.toUpperCase()}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                color: Color(0xFF0056F6),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              ex.name,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: Color(0xFF1A1C20),
              ),
            ),
          ],
        ),
        Row(
          children: [
            InkWell(
              onTap: _toggleBookmark,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F9),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  _isBookmarked ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
                  size: 20,
                  color: _isBookmarked ? KinektTheme.leapBlue : const Color(0xFF1A1C20),
                ),
              ),
            ),
            const SizedBox(width: 8),
            InkWell(
              onTap: _shareExercise,
              borderRadius: BorderRadius.circular(20),
              child: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F9),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.share_rounded, size: 20, color: Color(0xFF1A1C20)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 2. HERO DEMONSTRATION MODULE
  // ---------------------------------------------------------------------------
  Widget _buildHeroModule(ExerciseItem ex, bool isSquat) {
    return Container(
      width: double.infinity,
      height: 260,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0F182646),
            blurRadius: 24,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background Gradient Tint
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0xFFF8FAFC), Color(0xFFEDEDF3)],
                ),
              ),
            ),
          ),

          // Vector Illustration Demonstration
          Center(
            child: isSquat
                ? LeapSvgVectors.getSvg(LeapSvgVectors.bodyweightSquatSvg, width: 280, height: 210)
                : LeapSvgVectors.getSvg(_getExerciseVector(ex), width: 260, height: 200),
          ),

          // Top Left: BlazePose AI Calibrated Pill
          Positioned(
            top: 14,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x10000000), blurRadius: 8, offset: Offset(0, 2)),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.view_in_ar_rounded, size: 16, color: Color(0xFF0056F6)),
                  const SizedBox(width: 6),
                  const Text(
                    'BlazePose AI Calibrated',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1A1C20),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Bottom Left: Level & Focus Badges
          Positioned(
            bottom: 14,
            left: 14,
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt_rounded, size: 14, color: Color(0xFF0056F6)),
                      const SizedBox(width: 4),
                      Text(
                        ex.difficulty.name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF0056F6),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.95),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    ex.bodyFocus.name,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1C20),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Bottom Right: Play Video / Animation Preview Action
          Positioned(
            bottom: 14,
            right: 14,
            child: InkWell(
              onTap: () {
                setState(() => _isPlayingPreview = !_isPlayingPreview);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(_isPlayingPreview ? 'Playing 3D Vector Technique...' : 'Paused Preview'),
                    duration: const Duration(seconds: 1),
                    backgroundColor: KinektTheme.leapBlue,
                  ),
                );
              },
              borderRadius: BorderRadius.circular(24),
              child: Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: Color(0xFF0056F6),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(color: Color(0x330056F6), blurRadius: 12, offset: Offset(0, 4)),
                  ],
                ),
                child: Icon(
                  _isPlayingPreview ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: Colors.white,
                  size: 26,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. QUICK STATS METRIC RIBBON
  // ---------------------------------------------------------------------------
  Widget _buildMetricRibbon(ExerciseItem ex) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(color: Color(0x08182646), blurRadius: 12, offset: Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          // Target Volume
          Expanded(
            child: Column(
              children: [
                const Text('Target Volume', style: TextStyle(fontSize: 11, color: Color(0xFF737687), fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(
                  ex.isHoldExercise ? '3 × 30s' : '3 × 15',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
                ),
                const Text('reps / sets', style: TextStyle(fontSize: 10, color: Color(0xFF737687))),
              ],
            ),
          ),
          Container(width: 1, height: 32, color: const Color(0xFFEDEDF3)),

          // Est. Time
          Expanded(
            child: Column(
              children: [
                const Text('Est. Time', style: TextStyle(fontSize: 11, color: Color(0xFF737687), fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                const Text(
                  '12-15',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
                ),
                const Text('minutes', style: TextStyle(fontSize: 10, color: Color(0xFF737687))),
              ],
            ),
          ),
          Container(width: 1, height: 32, color: const Color(0xFFEDEDF3)),

          // Burn kcal
          Expanded(
            child: Column(
              children: [
                const Text('Burn', style: TextStyle(fontSize: 11, color: Color(0xFF737687), fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.local_fire_department_rounded, size: 16, color: Color(0xFFB9082C)),
                    SizedBox(width: 2),
                    Text('~85', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20))),
                  ],
                ),
                const Text('kcal', style: TextStyle(fontSize: 10, color: Color(0xFF737687))),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. MEDIAPIPE BLAZEPOSE AI VISION CARD
  // ---------------------------------------------------------------------------
  Widget _buildBlazePoseVisionCard(ExerciseItem ex) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFDCE1FF), Color(0xFFFFFFFF), Color(0xFFF3F3F9)],
        ),
        borderRadius: BorderRadius.circular(20),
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
                  color: Color(0xFF0056F6),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Flexible(
                          child: Text(
                            'MediaPipe Vision',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0056F6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text('READY', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.white)),
                        ),
                      ],
                    ),
                    const Text(
                      'Real-time biomechanical skeleton alignment',
                      style: TextStyle(fontSize: 12, color: Color(0xFF434656)),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Two Bento Preview Metric Tiles
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Knee Flexion', style: TextStyle(fontSize: 11, color: Color(0xFF434656), fontWeight: FontWeight.w600)),
                          Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF0056F6)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ex.id == 'A04' ? '90° Target' : '${ex.maxTriggerAngle > 0 ? ex.maxTriggerAngle.toInt() : 90}° Target',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0056F6)),
                      ),
                      const Text('Depth verification', style: TextStyle(fontSize: 10, color: Color(0xFF737687))),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: const [
                          Text('Hip Hinge Track', style: TextStyle(fontSize: 11, color: Color(0xFF434656), fontWeight: FontWeight.w600)),
                          Icon(Icons.insights_rounded, size: 14, color: Color(0xFF0056F6)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        '45° Plane',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
                      ),
                      const Text('Neutral lumbar trace', style: TextStyle(fontSize: 10, color: Color(0xFF737687))),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Preview Camera Button
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: _startAiSession,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF0056F6),
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
              ),
              icon: const Icon(Icons.photo_camera_rounded, size: 18),
              label: const Text('Preview AI Camera Guide', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 5. TARGET MUSCLE GROUPS HEATMAP SECTION
  // ---------------------------------------------------------------------------
  Widget _buildMuscleHeatmapSection(ExerciseItem ex, bool isSquat) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 20, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'FOCUS AREA',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0056F6), letterSpacing: 1.0),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF3F3F9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Kinetic Heatmap', style: TextStyle(fontSize: 11, color: Color(0xFF434656), fontWeight: FontWeight.w600)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            isSquat
                ? 'This foundational closed-chain movement engages the lower kinetic chain with primary force generation from the anterior thigh and hip extenders.'
                : 'Targeted activation engages ${ex.targetMuscles.join(", ")} with closed-loop stability verification.',
            style: const TextStyle(fontSize: 13, color: Color(0xFF434656), height: 1.4),
          ),
          const SizedBox(height: 14),

          // Muscle Activation Chips
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildMuscleChip(ex.targetMuscles.isNotEmpty ? ex.targetMuscles[0] : 'Quadriceps', isPrimary: true),
              if (ex.targetMuscles.length > 1)
                _buildMuscleChip(ex.targetMuscles[1], isPrimary: true),
              if (ex.targetMuscles.length > 2)
                _buildMuscleChip(ex.targetMuscles[2], isPrimary: false),
              if (ex.targetMuscles.length > 3)
                _buildMuscleChip(ex.targetMuscles[3], isPrimary: false),
              _buildMuscleChip('Core Stabilizers', isPrimary: false),
            ],
          ),
          const SizedBox(height: 20),

          // Dual Anatomical Vector Heatmap (Front View & Back View)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9FE),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Front View Heatmap
                Column(
                  children: [
                    SizedBox(
                      width: 110,
                      height: 220,
                      child: LeapSvgVectors.getSvg(
                        LeapSvgVectors.squatAnteriorHeatmapSvg,
                        width: 110,
                        height: 220,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Anterior (Front)',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF434656)),
                    ),
                  ],
                ),

                // Back View Heatmap
                Column(
                  children: [
                    SizedBox(
                      width: 110,
                      height: 220,
                      child: LeapSvgVectors.getSvg(
                        LeapSvgVectors.squatPosteriorHeatmapSvg,
                        width: 110,
                        height: 220,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Posterior (Back)',
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF434656)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMuscleChip(String name, {required bool isPrimary}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: isPrimary ? const Color(0xFF0056F6) : const Color(0xFFB6C4FF),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(name, style: TextStyle(fontSize: 12, fontWeight: isPrimary ? FontWeight.w700 : FontWeight.w500, color: const Color(0xFF1A1C20))),
          if (isPrimary) ...[
            const SizedBox(width: 4),
            const Text('Primary', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF0056F6))),
          ],
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 6. STEP-BY-STEP EXECUTION INSTRUCTIONS (4 PHASES)
  // ---------------------------------------------------------------------------
  Widget _buildExecutionSteps(ExerciseItem ex, bool isSquat) {
    final List<Map<String, String>> steps = isSquat
        ? [
            {
              'title': 'Setup & Stance',
              'desc': 'Stand with feet shoulder-width apart, toes pointed slightly outward (15°–30°). Engage your core and keep your chest lifted.',
            },
            {
              'title': 'The Controlled Descent',
              'desc': 'Hinge backward at your hips as if sitting into an invisible chair. Bend knees in direct alignment with your toes while keeping weight midfoot.',
            },
            {
              'title': 'The Bottom Depth',
              'desc': 'Descend until thighs are at least parallel to the floor (hip crease just below the top of the patella) without rounding your lower back.',
            },
            {
              'title': 'The Powerful Ascent',
              'desc': 'Drive hard through your heels and midfoot. Exhale dynamically, extending knees and hips simultaneously until standing upright with glute lock.',
            },
          ]
        : (ex.description.isNotEmpty
            ? ex.description.asMap().entries.map((entry) => {
                  'title': 'Phase ${entry.key + 1}',
                  'desc': entry.value,
                }).toList()
            : [
                {'title': 'Preparation', 'desc': ex.bodyPositioning},
                {'title': 'Movement', 'desc': ex.holdMove},
                {'title': 'Form Control', 'desc': ex.romTolerance},
                {'title': 'Finish', 'desc': ex.proTip},
              ]);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 20, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Execution Steps',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
              ),
              Text(
                '${steps.length} Phases',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF0056F6)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...steps.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final step = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28,
                    height: 28,
                    decoration: const BoxDecoration(
                      color: Color(0xFF0056F6),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$idx',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          step['title']!,
                          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF1A1C20)),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          step['desc']!,
                          style: const TextStyle(fontSize: 13, color: Color(0xFF434656), height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 7. CORRECT POSTURE BIOMECHANICS CHECKLIST
  // ---------------------------------------------------------------------------
  Widget _buildBiomechanicsChecklist() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F9),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.verified_rounded, size: 20, color: Color(0xFF0056F6)),
              SizedBox(width: 8),
              Text(
                'Biomechanics Cue Card',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF1A1C20)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 3.2,
            children: [
              _buildBiomechanicPill(Icons.straighten_rounded, 'Neutral Spine'),
              _buildBiomechanicPill(Icons.adjust_rounded, 'Knees Track Toes'),
              _buildBiomechanicPill(Icons.balance_rounded, 'Midfoot Balance'),
              _buildBiomechanicPill(Icons.accessibility_new_rounded, 'Proud Open Chest'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBiomechanicPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: const Color(0xFF0056F6)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: Color(0xFF1A1C20)),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 8. COMMON MISTAKES & AI CORRECTIONS
  // ---------------------------------------------------------------------------
  Widget _buildCommonMistakes(ExerciseItem ex, bool isSquat) {
    final List<Map<String, String>> mistakes = isSquat
        ? [
            {
              'title': 'Knees Caving Inward (Valgus)',
              'risk': 'High Risk',
              'cue': 'Actively push the ground apart and drive knees outward over your 4th toe during ascent.',
            },
            {
              'title': 'Heels Lifting Off Floor',
              'risk': 'Balance Loss',
              'cue': 'Shift hip hinge backwards first. Elevate heels with a 5mm wedge if ankle dorsiflexion is restricted.',
            },
            {
              'title': 'Excessive Lumbar Forward Lean',
              'risk': 'Form Leak',
              'cue': 'Fix visual focus on an eye-level focal point and brace anterior abdominal wall before descent.',
            },
          ]
        : (ex.mistakes.isNotEmpty
            ? ex.mistakes.asMap().entries.map((entry) => {
                  'title': entry.value,
                  'risk': 'Watch Form',
                  'cue': ex.proTip.isNotEmpty ? ex.proTip : 'Maintain posture and steady breathing.',
                }).toList()
            : [
                {
                  'title': 'Rushing Movement Tempo',
                  'risk': 'Tempo Leak',
                  'cue': 'Follow the 2s eccentric and 1s concentric cadence tracker.',
                },
              ]);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x0A182646), blurRadius: 20, offset: Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text(
                'COMMON MISTAKES',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Color(0xFF0056F6), letterSpacing: 1.0),
              ),
              Icon(Icons.warning_amber_rounded, size: 20, color: Color(0xFFB9082C)),
            ],
          ),
          const SizedBox(height: 14),
          ...mistakes.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final m = entry.value;
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFDAD9),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$idx',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Color(0xFFB9082C)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Flexible(
                              child: Text(
                                m['title']!,
                                style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1A1C20)),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            Text(
                              m['risk']!,
                              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: Color(0xFFB9082C)),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 12, color: Color(0xFF434656), height: 1.3),
                            children: [
                              const TextSpan(
                                text: 'AI Correction Cue: ',
                                style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF0056F6)),
                              ),
                              TextSpan(text: m['cue']!),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 9. SAFETY & CONTRAINDICATIONS NOTICE
  // ---------------------------------------------------------------------------
  Widget _buildSafetyNotice(ExerciseItem ex) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3F9),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.health_and_safety_rounded, size: 22, color: Color(0xFF737687)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Safety & Contraindications',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1A1C20)),
                ),
                const SizedBox(height: 3),
                Text(
                  ex.avoidIf.isNotEmpty
                      ? ex.avoidIf
                      : 'If recovering from acute patellofemoral pain or lumbar disc irritation, limit depth to 45° (quarter squat) or perform box squat variations.',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF434656), height: 1.35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 10. PERSISTENT FLOATING INTERACTIVE ACTION DOCK
  // ---------------------------------------------------------------------------
  Widget _buildFloatingActionDock(ExerciseItem ex) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(32),
        boxShadow: const [
          BoxShadow(color: Color(0x280056F6), blurRadius: 28, offset: Offset(0, 8)),
        ],
      ),
      child: Row(
        children: [
          // Add to Routine Button
          InkWell(
            onTap: _addToRoutine,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: Color(0xFFF3F3F9),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.playlist_add_rounded, size: 22, color: Color(0xFF1A1C20)),
            ),
          ),
          const SizedBox(width: 10),

          // Main Trigger: Start AI Session Button
          Expanded(
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                onPressed: _startAiSession,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0056F6),
                  foregroundColor: Colors.white,
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                ),
                icon: const Icon(Icons.videocam_rounded, size: 20),
                label: Text(
                  'START AI ${ex.name.toUpperCase()} SESSION',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _getExerciseVector(ExerciseItem ex) {
    final lower = ex.name.toLowerCase();
    if (lower.contains('jack')) return LeapSvgVectors.jumpingJacksJumpingSvg;
    if (lower.contains('crunch') || lower.contains('sit up')) return LeapSvgVectors.abdominalCrunchesSvg;
    if (lower.contains('squat')) return LeapSvgVectors.bodyweightSquatSvg;
    if (lower.contains('push')) return LeapSvgVectors.wallPushUpsSvg;
    if (lower.contains('punch')) return LeapSvgVectors.punchesSvg;
    if (lower.contains('arm') || lower.contains('raise')) return LeapSvgVectors.sideArmRaiseSvg;
    if (lower.contains('stretch') && lower.contains('shoulder')) return LeapSvgVectors.shoulderStretchSvg;
    if (lower.contains('butterfly')) return LeapSvgVectors.lyingButterflyStretchSvg;
    if (lower.contains('child')) return LeapSvgVectors.childPoseSvg;
    if (lower.contains('lunge')) return LeapSvgVectors.runnerLungeStretchSvg;
    return LeapSvgVectors.jumpingJacksStandingSvg;
  }
}
