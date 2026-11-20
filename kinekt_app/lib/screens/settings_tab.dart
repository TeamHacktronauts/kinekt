import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/session_telemetry.dart';
import '../services/auth_service.dart';
import '../services/consent_service.dart';
import '../services/fitness_data_service.dart';
import '../services/firestore_data_service.dart';
import '../services/tts_service.dart';
import '../widgets/kinetic_ui.dart';

/// Kinetic Pulse — Settings, Backup & Restore.
class SettingsTab extends StatefulWidget {
  final VoidCallback? onOpenPro;
  final UserConsent? userConsent;
  final ConsentService? consentService;

  const SettingsTab({
    super.key,
    this.onOpenPro,
    this.userConsent,
    this.consentService,
  });

  @override
  State<SettingsTab> createState() => _SettingsTabState();
}

class _SettingsTabState extends State<SettingsTab> {
  String _language = 'English (US)';
  int _restSeconds = 20;
  int _countdownSeconds = 10;
  bool _voiceCoach = true;
  bool _isSyncing = false;

  final TtsService _ttsService = TtsService();
  final AuthService _authService = AuthService();
  final FirestoreDataService _firestoreService = FirestoreDataService();
  final FitnessDataService _fitnessDataService = FitnessDataService();

  static const List<String> _languages = [
    'English (US)',
    'हिन्दी (Hindi)',
    'বাংলা (Bengali)',
    'Hinglish',
  ];

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final rest = await _fitnessDataService.getRestDuration();
    final countdown = await _fitnessDataService.getCountdownDuration();
    final voice = await _fitnessDataService.isVoiceCoachEnabled();
    if (!mounted) return;
    setState(() {
      _restSeconds = rest;
      _countdownSeconds = countdown;
      _voiceCoach = voice;
    });
  }

  Future<void> _syncNow() async {
    if (!_authService.isAuthenticated) {
      _openAuthSheet();
      return;
    }
    setState(() => _isSyncing = true);
    final consent =
        widget.userConsent ?? await (widget.consentService ?? ConsentService()).loadConsent();
    await _firestoreService.fullSync(
      fitnessService: _fitnessDataService,
      consent: consent,
    );
    if (!mounted) return;
    setState(() => _isSyncing = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Backup synced to your Google account.')),
    );
  }

  void _openAuthSheet() {
    final emailController = TextEditingController(
      text: _authService.currentEmail ?? 'dilip.dhara74@gmail.com',
    );
    final passwordController = TextEditingController();
    bool busy = false;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          final authenticated = _authService.isAuthenticated;
          final messenger = ScaffoldMessenger.of(context);

          Future<void> run(Future<void> Function() action) async {
            setSheetState(() => busy = true);
            try {
              await action();
              if (ctx.mounted) Navigator.of(ctx).pop();
              if (mounted) setState(() {});
            } catch (e) {
              if (!mounted) return;
              messenger.showSnackBar(
                SnackBar(content: Text('Could not complete sign-in: $e')),
              );
            } finally {
              if (ctx.mounted) setSheetState(() => busy = false);
            }
          }

          return Padding(
            padding:
                EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              decoration: const BoxDecoration(
                color: KinektTheme.surfaceContainerLowest,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: KinektTheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Container(
                        width: 42,
                        height: 42,
                        decoration: const BoxDecoration(
                          color: KinektTheme.surfaceContainerLow,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: LeapSvgVectors.getSvg(
                          LeapSvgVectors.googleSvg,
                          width: 22,
                          height: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Backup & Restore',
                              style: KinektTheme.headlineSm.copyWith(fontSize: 18),
                            ),
                            Text(
                              authenticated
                                  ? 'Connected as ${_authService.currentEmail}'
                                  : 'Sign in with Google to protect your workouts & data',
                              style: KinektTheme.bodySm.copyWith(
                                color: KinektTheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (authenticated) ...[
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: KinektTheme.successContainer,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.cloud_done_rounded,
                              color: KinektTheme.success),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Your workouts, custom plans and weight history are protected.',
                              style: KinektTheme.bodySm.copyWith(
                                color: KinektTheme.success,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    KineticPrimaryButton(
                      label: 'SYNC NOW',
                      leadingIcon: Icons.sync_rounded,
                      onPressed: busy ? null : () => run(_syncNow),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: busy
                            ? null
                            : () => run(() async {
                                  await _authService.signOut();
                                }),
                        child: const Text('SIGN OUT'),
                      ),
                    ),
                  ] else ...[
                    // Primary Google Sign-In Action
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: KinektTheme.outlineVariant),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0A000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(24),
                          onTap: busy
                              ? null
                              : () => run(() async {
                                    try {
                                      final cred = await _authService.signInWithGoogle();
                                      if (cred != null) {
                                        await _syncNow();
                                      }
                                    } catch (e) {
                                      if (mounted) {
                                        messenger.showSnackBar(
                                          SnackBar(
                                            content: Text('Google Sign-In: $e'),
                                            backgroundColor: KinektTheme.error,
                                          ),
                                        );
                                      }
                                    }
                                  }),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: 13,
                              horizontal: 16,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                LeapSvgVectors.getSvg(
                                  LeapSvgVectors.googleSvg,
                                  width: 20,
                                  height: 20,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'CONTINUE WITH GOOGLE',
                                  style: KinektTheme.labelLg.copyWith(
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.5,
                                    color: const Color(0xFF1F1F1F),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Expanded(
                            child: Divider(color: KinektTheme.outlineVariant)),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Text(
                            'OR WITH EMAIL',
                            style: KinektTheme.labelSm.copyWith(
                              color: KinektTheme.outline,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Expanded(
                            child: Divider(color: KinektTheme.outlineVariant)),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        hintText: 'Email address',
                        prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        hintText: 'Password',
                        prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
                      ),
                    ),
                    const SizedBox(height: 14),
                    KineticPrimaryButton(
                      label: 'SIGN IN & SYNC',
                      onPressed: busy
                          ? null
                          : () => run(() async {
                                await _authService.signInWithEmailPassword(
                                  email: emailController.text,
                                  password: passwordController.text,
                                );
                                await _syncNow();
                              }),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: busy
                            ? null
                            : () => run(() async {
                                  await _authService.registerWithEmailPassword(
                                    email: emailController.text,
                                    password: passwordController.text,
                                  );
                                  await _syncNow();
                                }),
                        child: const Text('CREATE ACCOUNT'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 6),
                  Center(
                    child: Text(
                      'On-device processing • Zero video upload',
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.outline,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openWorkoutSettings() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setSheetState) {
          return Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            decoration: const BoxDecoration(
              color: KinektTheme.surfaceContainerLowest,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text('Workout Settings',
                    style: KinektTheme.headlineSm.copyWith(fontSize: 19)),
                const SizedBox(height: 4),
                Text(
                  'Tune rest, countdown and voice pacing.',
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 18),
                Text('Default rest duration',
                    style: KinektTheme.labelLg.copyWith(fontSize: 12.5)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [15, 20, 30, 45].map((secs) {
                    final selected = _restSeconds == secs;
                    return GestureDetector(
                      onTap: () {
                        setSheetState(() => _restSeconds = secs);
                        setState(() => _restSeconds = secs);
                        _fitnessDataService.setRestDuration(secs);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? KinektTheme.primaryContainer
                              : KinektTheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${secs}s',
                          style: KinektTheme.labelMd.copyWith(
                            color: selected
                                ? Colors.white
                                : KinektTheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 18),
                Text('Countdown before start',
                    style: KinektTheme.labelLg.copyWith(fontSize: 12.5)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [3, 5, 10].map((secs) {
                    final selected = _countdownSeconds == secs;
                    return GestureDetector(
                      onTap: () {
                        setSheetState(() => _countdownSeconds = secs);
                        setState(() => _countdownSeconds = secs);
                        _fitnessDataService.setCountdownDuration(secs);
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: selected
                              ? KinektTheme.primaryContainer
                              : KinektTheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          '${secs}s',
                          style: KinektTheme.labelMd.copyWith(
                            color: selected
                                ? Colors.white
                                : KinektTheme.onSurface,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                KineticPrimaryButton(
                  label: 'SAVE SETTINGS',
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _openLanguagePicker() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
        decoration: const BoxDecoration(
          color: KinektTheme.surfaceContainerLowest,
          borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text('Language Options',
                style: KinektTheme.headlineSm.copyWith(fontSize: 19)),
            const SizedBox(height: 10),
            ..._languages.map(
              (lang) => ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(lang, style: KinektTheme.labelLg),
                trailing: _language == lang
                    ? const Icon(Icons.check_circle_rounded,
                        color: KinektTheme.primaryContainer)
                    : null,
                onTap: () {
                  setState(() => _language = lang);
                  Navigator.of(ctx).pop();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _testVoice() {
    _ttsService.speakReflexCue(
      'Kinekt vernacular voice coach is ready. Keep your form aligned!',
      force: true,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Testing coach voice...')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(showStreak: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 36),
        children: [
          _buildPageHeader(),
          const SizedBox(height: 16),
          _buildBackupCard(),
          const SizedBox(height: 16),
          _buildPremiumCard(),
          const SizedBox(height: 20),
          _groupLabel('WORKOUT & APP CONTROLS'),
          const SizedBox(height: 8),
          KineticSurfaceCard(
            padding: EdgeInsets.zero,
            radius: 22,
            child: Column(
              children: [
                _settingTile(
                  icon: Icons.fitness_center_rounded,
                  iconBg: const Color(0xFFDDF6EE),
                  iconColor: const Color(0xFF00875A),
                  title: 'Workout Settings',
                  subtitle: 'Rest intervals, countdown & rep paces',
                  onTap: _openWorkoutSettings,
                ),
                _divider(),
                _settingTile(
                  icon: Icons.record_voice_over_rounded,
                  iconBg: KinektTheme.tertiaryFixed,
                  iconColor: KinektTheme.tertiary,
                  title: 'Voice Options (TTS)',
                  subtitle: 'Coach Aria • High quality AI voice',
                  trailing: Switch.adaptive(
                    value: _voiceCoach,
                    onChanged: (value) {
                      setState(() => _voiceCoach = value);
                      _fitnessDataService.setVoiceCoachEnabled(value);
                    },
                  ),
                  onTap: _testVoice,
                ),
                _divider(),
                _settingTile(
                  icon: Icons.language_rounded,
                  iconBg: const Color(0xFFEDE7FF),
                  iconColor: const Color(0xFF6D4AE0),
                  title: 'Language Options',
                  subtitle: '$_language • System Default',
                  trailing: KineticPill(
                    label: _language == 'English (US)' ? 'EN' : 'IN',
                    background: KinektTheme.surfaceContainerLow,
                    foreground: KinektTheme.onSurfaceVariant,
                    fontSize: 9,
                  ),
                  onTap: _openLanguagePicker,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          _groupLabel('COMMUNITY & SUPPORT'),
          const SizedBox(height: 8),
          KineticSurfaceCard(
            padding: EdgeInsets.zero,
            radius: 22,
            child: Column(
              children: [
                _settingTile(
                  icon: Icons.share_rounded,
                  title: 'Share with friends',
                  trailing: KineticPill(
                    label: '+3 Days PRO',
                    background: KinektTheme.secondaryFixed,
                    foreground: KinektTheme.secondary,
                    fontSize: 9,
                  ),
                  onTap: () {},
                ),
                _divider(),
                _settingTile(
                  icon: Icons.star_rounded,
                  iconBg: const Color(0xFFFFF4D9),
                  iconColor: const Color(0xFFD99A00),
                  title: 'Rate us on Google Play',
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      5,
                      (_) => const Icon(Icons.star_rounded,
                          size: 14, color: Color(0xFFFFB400)),
                    ),
                  ),
                  onTap: () {},
                ),
                _divider(),
                _settingTile(
                  icon: Icons.feedback_outlined,
                  title: 'Send Feedback & Bug Report',
                  onTap: () {},
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _buildQuoteCard(),
          const SizedBox(height: 20),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildPageHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PREFERENCES',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.primaryContainer,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                  fontSize: 9.5,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Settings',
                style: KinektTheme.headlineLg.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: KinektTheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(999),
          ),
          child: Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: const BoxDecoration(
                  color: KinektTheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                'Cloud Active',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 9.5,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBackupCard() {
    final authenticated = _authService.isAuthenticated;
    final email = _authService.currentEmail;
    return KineticSurfaceCard(
      onTap: _openAuthSheet,
      padding: const EdgeInsets.all(14),
      radius: 22,
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: KinektTheme.surfaceContainerLow,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: LeapSvgVectors.getSvg(
                  LeapSvgVectors.googleSvg,
                  width: 22,
                  height: 22,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Backup & Restore',
                          style: KinektTheme.headlineSm.copyWith(fontSize: 16),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.verified_rounded,
                            size: 14, color: KinektTheme.primaryContainer),
                      ],
                    ),
                    Text(
                      authenticated && email != null
                          ? email
                          : 'Sign in to protect your progress',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KinektTheme.bodySm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 10.5,
                      ),
                    ),
                    const SizedBox(height: 1),
                    Row(
                      children: [
                        const Icon(Icons.schedule_rounded,
                            size: 11, color: KinektTheme.outline),
                        const SizedBox(width: 3),
                        Text(
                          authenticated
                              ? 'Synced: Today, 10:45 AM'
                              : 'Not synced yet',
                          style: KinektTheme.labelSm.copyWith(
                            color: KinektTheme.outline,
                            fontSize: 9,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_isSyncing)
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                KineticIconCircle(
                  icon: Icons.sync_rounded,
                  background: KinektTheme.primaryFixed,
                  foreground: KinektTheme.primaryContainer,
                  size: 38,
                  iconSize: 20,
                  onTap: _syncNow,
                ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: KinektTheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                const Icon(Icons.cloud_done_rounded,
                    size: 15, color: KinektTheme.primaryContainer),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '124 Workouts & Rep Histories Backed Up',
                    style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      fontSize: 9.5,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _openAuthSheet,
                  child: Text(
                    'Manage',
                    style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.primaryContainer,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!authenticated) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: KinektTheme.outlineVariant),
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(14),
                  onTap: _isSyncing
                      ? null
                      : () async {
                          setState(() => _isSyncing = true);
                          try {
                            final cred = await _authService.signInWithGoogle();
                            if (cred != null) {
                              await _syncNow();
                            }
                          } catch (e) {
                            _openAuthSheet();
                          } finally {
                            if (mounted) setState(() => _isSyncing = false);
                          }
                        },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 9,
                      horizontal: 12,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        LeapSvgVectors.getSvg(
                          LeapSvgVectors.googleSvg,
                          width: 18,
                          height: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Sign in with Google to Auto-Sync',
                          style: KinektTheme.labelSm.copyWith(
                            color: const Color(0xFF1F1F1F),
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPremiumCard() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        gradient: KinektTheme.blueCardGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [
          BoxShadow(
            color: Color(0x330056F6),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -8,
            top: -8,
            child: Icon(Icons.workspace_premium_rounded,
                size: 90, color: Colors.white.withValues(alpha: 0.08)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.auto_awesome_rounded,
                            size: 11, color: Colors.white),
                        const SizedBox(width: 4),
                        Text(
                          'KINETIC PRO',
                          style: KinektTheme.labelSm.copyWith(
                            color: Colors.white,
                            fontSize: 8.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 7),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                    decoration: BoxDecoration(
                      color: KinektTheme.secondary,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      '50% OFF',
                      style: KinektTheme.labelSm.copyWith(
                        color: Colors.white,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                'GO PREMIUM',
                style: KinektTheme.headlineMd.copyWith(
                  color: Colors.white,
                  fontSize: 23,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.4,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Unlock real-time AI posture feedback, personalized daily routines & 100% ad-free focus.',
                style: KinektTheme.bodySm.copyWith(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 10.5,
                  height: 1.35,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 58,
                    height: 22,
                    child: Stack(
                      children: List.generate(3, (i) {
                        return Positioned(
                          left: i * 16,
                          child: Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(
                              color: [
                                KinektTheme.primaryFixed,
                                KinektTheme.secondaryFixed,
                                KinektTheme.tertiaryFixed,
                              ][i],
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 1.4),
                            ),
                            child: Icon(
                              [Icons.person, Icons.person, Icons.person][i],
                              size: 12,
                              color: KinektTheme.onSurfaceVariant,
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Joined by 14.8k athletes',
                    style: KinektTheme.labelSm.copyWith(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: 8.5,
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: widget.onOpenPro,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          Text(
                            'UPGRADE',
                            style: KinektTheme.labelSm.copyWith(
                              color: KinektTheme.primaryContainer,
                              fontSize: 9.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(width: 3),
                          const Icon(Icons.arrow_forward_rounded,
                              size: 12, color: KinektTheme.primaryContainer),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _groupLabel(String label) {
    return Text(
      label,
      style: KinektTheme.labelSm.copyWith(
        color: KinektTheme.onSurfaceVariant,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.9,
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, indent: 58);

  Widget _settingTile({
    required IconData icon,
    required String title,
    String? subtitle,
    Color? iconBg,
    Color? iconColor,
    Widget? trailing,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconBg ?? KinektTheme.surfaceContainerLow,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 19,
                  color: iconColor ?? KinektTheme.onSurfaceVariant),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: KinektTheme.labelLg.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 1),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KinektTheme.bodySm.copyWith(
                        color: KinektTheme.onSurfaceVariant,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            trailing ??
                const Icon(Icons.chevron_right_rounded,
                    size: 19, color: KinektTheme.outline),
          ],
        ),
      ),
    );
  }

  Widget _buildQuoteCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: KinektTheme.tertiaryFixed,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.format_quote_rounded,
                size: 20, color: KinektTheme.tertiary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '"Consistency is the real superpower."',
                  style: KinektTheme.labelLg.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 11.5,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  '5-day streak maintained • Keep it going tomorrow!',
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 9.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showPrivacyPolicy() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KinektTheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'DPDP Act 2026 & Zero-Video Guarantee',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Zero-Video-Upload Guarantee',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                'Kinekt operates strictly under the Digital Personal Data Protection (DPDP) Act 2026. '
                'All camera frames are processed exclusively on-device in real-time RAM via Google ML Kit BlazePose. '
                'Zero camera feeds, pictures, or video files are ever recorded, cached, or transmitted to any server. '
                'Only anonymous, lightweight 33-point numeric kinematic coordinates (<=16KB) are synchronized with Cloud Firestore.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  void _showTermsOfService() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: KinektTheme.surfaceContainerLowest,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'CDSCO 2026 General Movement Wellness Terms',
          style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'General Movement Wellness Notice',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
              ),
              SizedBox(height: 8),
              Text(
                'Kinekt is an interactive home fitness and movement training tool. '
                'It is intended strictly for general movement wellness and recreational conditioning under CDSCO 2026 guidelines. '
                'It does not diagnose, treat, or replace professional medical guidance or physical therapy.',
                style: TextStyle(fontSize: 12, height: 1.4),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'KINETIC PULSE HOME WORKOUT',
          style: KinektTheme.labelSm.copyWith(
            color: KinektTheme.outline,
            fontSize: 8.5,
            letterSpacing: 0.8,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'Version 2.4.0 (Build 182) • BlazePose Core v3.2',
          style: KinektTheme.bodySm.copyWith(
            color: KinektTheme.onSurfaceVariant,
            fontSize: 9.5,
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _showPrivacyPolicy,
              child: Text('Privacy Policy',
                  style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.onSurfaceVariant, fontSize: 8.5)),
            ),
            const SizedBox(width: 8),
            Text('•',
                style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.outline, fontSize: 8.5)),
            const SizedBox(width: 8),
            GestureDetector(
              onTap: _showTermsOfService,
              child: Text('Terms of Service',
                  style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.onSurfaceVariant, fontSize: 8.5)),
            ),
          ],
        ),
      ],
    );
  }
}
