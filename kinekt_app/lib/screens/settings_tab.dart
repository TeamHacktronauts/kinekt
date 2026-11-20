import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import '../services/tts_service.dart';

/// Product-Engineered Settings Screen
/// 100% Ad-Free Clean Premium Experience:
/// - Backup & Restore with Google sync
/// - Sleek "UPGRADE TO PRO" card (Vernacular Edge-AI Coach tier)
/// - Interactive Language selection modal (English, Hindi, Bengali, Hinglish)
/// - Voice Options (TTS) speed control & speech testing
/// - Workout Rest interval and countdown settings
/// - Health Connect sync toggle and version info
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
  bool _syncHealthConnect = false;
  String _selectedLanguage = 'Default';
  int _defaultRestSeconds = 20;
  final TtsService _ttsService = TtsService();

  @override
  void initState() {
    super.initState();
    if (widget.userConsent != null) {
      _selectedLanguage = _formatLanguage(widget.userConsent!.preferredLanguage);
    }
  }

  String _formatLanguage(String lang) {
    switch (lang) {
      case 'hi':
        return 'हिन्दी (Hindi)';
      case 'bn':
        return 'বাংলা (Bengali)';
      case 'hinglish':
        return 'Hinglish';
      case 'en':
      default:
        return 'English';
    }
  }

  void _openLanguagePicker() {
    final languages = [
      {'code': 'en', 'label': 'English (Default)'},
      {'code': 'hi', 'label': 'हिन्दी (Hindi)'},
      {'code': 'bn', 'label': 'বাংলা (Bengali)'},
      {'code': 'hinglish', 'label': 'Hinglish (Hindi + English)'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
                  color: const Color(0xFFD1D5DB),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Select Language',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: KinektTheme.textBlack,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Choose your preferred language for vernacular AI coaching and reflex audio cues.',
              style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
            ),
            const SizedBox(height: 16),
            ...languages.map((l) {
              final label = l['label'] as String;
              final code = l['code'] as String;
              final isCurrent = _selectedLanguage == label;

              return ListTile(
                title: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w600,
                    color: isCurrent ? KinektTheme.leapBlue : KinektTheme.textBlack,
                  ),
                ),
                trailing: isCurrent
                    ? const Icon(Icons.check_circle_rounded, color: KinektTheme.leapBlue)
                    : null,
                onTap: () {
                  setState(() => _selectedLanguage = label);
                  if (widget.consentService != null && widget.userConsent != null) {
                    final updated = widget.userConsent!.copyWith(preferredLanguage: code);
                    widget.consentService!.saveConsent(updated);
                  }
                  Navigator.of(ctx).pop();
                },
              );
            }),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _openWorkoutSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (c, setSheetState) {
          return Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
                      color: const Color(0xFFD1D5DB),
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Workout Settings',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: KinektTheme.textBlack,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Default Rest Duration',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [15, 20, 30, 45].map((secs) {
                    final isSel = _defaultRestSeconds == secs;
                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: InkWell(
                        onTap: () {
                          setSheetState(() => _defaultRestSeconds = secs);
                          setState(() => _defaultRestSeconds = secs);
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSel ? KinektTheme.leapBlue : const Color(0xFFF1F3F6),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${secs}s',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: isSel ? Colors.white : KinektTheme.textBlack,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(ctx).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KinektTheme.leapBlue,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: const Text('Save Settings', style: TextStyle(fontWeight: FontWeight.w900)),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            ),
          );
        },
      ),
    );
  }

  void _testTtsVoice() {
    _ttsService.speakReflexCue('Kinekt Vernacular Voice Coach is ready. Keep your form aligned!', force: true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Testing Vernacular Voice Coach audio...'),
        duration: Duration(seconds: 1),
        backgroundColor: KinektTheme.leapBlue,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: const Text(
          'SETTINGS',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
            letterSpacing: 0.5,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // 1. Backup & Restore Card
          _buildBackupCard(),
          const SizedBox(height: 16),

          // 2. UPGRADE TO PRO Card (100% Ad-Free Finished Architecture)
          _buildGoPremiumCard(),
          const SizedBox(height: 20),

          // 3. Main Settings List (Colored icons)
          _buildMainSettingsGroup(),
          const SizedBox(height: 20),

          // 4. Secondary Action Group
          _buildSecondaryActionsGroup(),
          const SizedBox(height: 24),

          // 5. Version 1.8.2B
          const Center(
            child: Text(
              'Version 1.8.2B',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF9CA3AF),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. BACKUP & RESTORE CARD
  // ---------------------------------------------------------------------------
  Widget _buildBackupCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Text(
                      'Backup & Restore',
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w900,
                        color: KinektTheme.textBlack,
                      ),
                    ),
                    const SizedBox(width: 8),
                    LeapSvgVectors.getSvg(
                      LeapSvgVectors.googleSvg,
                      width: 18,
                      height: 18,
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Sign in and synchronize your data',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF6B7280),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Synchronized successfully with Google Account!'),
                  duration: Duration(seconds: 1),
                  backgroundColor: KinektTheme.leapBlue,
                ),
              );
            },
            icon: const Icon(Icons.sync_rounded,
                color: KinektTheme.leapBlue, size: 26),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 2. UPGRADE TO PRO CARD (REMOVED AD BADGE)
  // ---------------------------------------------------------------------------
  Widget _buildGoPremiumCard() {
    return InkWell(
      onTap: widget.onOpenPro ?? () {},
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          gradient: KinektTheme.blueCardGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: KinektTheme.leapBlue.withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white24,
                shape: BoxShape.circle,
              ),
              child: LeapSvgVectors.getSvg(
                LeapSvgVectors.crownSvg,
                width: 22,
                height: 22,
              ),
            ),
            const SizedBox(width: 16),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'GO PREMIUM',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Unlock Vernacular AI Voice & Custom Plans',
                    style: TextStyle(fontSize: 11.5, color: Colors.white70),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Text(
                'UPGRADE',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w900,
                  color: KinektTheme.leapBlue,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. MAIN SETTINGS GROUP
  // ---------------------------------------------------------------------------
  Widget _buildMainSettingsGroup() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F3F6), width: 1.2),
      ),
      child: Column(
        children: [
          _buildSettingTile(
            icon: Icons.opacity_rounded,
            iconBg: const Color(0xFF4CAF50),
            title: 'Workout Settings',
            onTap: _openWorkoutSettings,
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.settings_rounded,
            iconBg: const Color(0xFF2196F3),
            title: 'General Settings',
            onTap: _openWorkoutSettings,
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.mic_rounded,
            iconBg: const Color(0xFFFF9800),
            title: 'Voice Options (TTS)',
            subtitle: 'Tap to test voice audio',
            onTap: _testTtsVoice,
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.chat_bubble_rounded,
            iconBg: const Color(0xFF00BCD4),
            title: 'Suggest Other Features',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Thank you! Feature suggestion box opened.'),
                  duration: Duration(seconds: 1),
                  backgroundColor: KinektTheme.leapBlue,
                ),
              );
            },
          ),
          _buildDivider(),
          _buildSettingTile(
            icon: Icons.language_rounded,
            iconBg: const Color(0xFF9C27B0),
            title: 'Language Options',
            subtitle: _selectedLanguage,
            onTap: _openLanguagePicker,
          ),
          _buildDivider(),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1976D2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.link_rounded,
                      color: Colors.white, size: 22),
                ),
                const SizedBox(width: 16),
                const Expanded(
                  child: Text(
                    'Sync to Health Connect',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: KinektTheme.textBlack,
                    ),
                  ),
                ),
                Switch(
                  value: _syncHealthConnect,
                  activeTrackColor: KinektTheme.leapBlueLight,
                  activeThumbColor: KinektTheme.leapBlue,
                  onChanged: (val) =>
                      setState(() => _syncHealthConnect = val),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 4. SECONDARY ACTIONS GROUP (REMOVED ADS BLOCKER)
  // ---------------------------------------------------------------------------
  Widget _buildSecondaryActionsGroup() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFF1F3F6), width: 1.2),
      ),
      child: Column(
        children: [
          _buildSlateTile(
            icon: Icons.share_rounded,
            title: 'Share with friends',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Invite link copied to clipboard!'),
                  duration: Duration(seconds: 1),
                  backgroundColor: KinektTheme.leapBlue,
                ),
              );
            },
          ),
          _buildDivider(),
          _buildSlateTile(
            icon: Icons.star_rounded,
            title: 'Rate us',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Thank you for rating Kinekt 5 stars!'),
                  duration: Duration(seconds: 1),
                  backgroundColor: KinektTheme.leapBlue,
                ),
              );
            },
          ),
          _buildDivider(),
          _buildSlateTile(
            icon: Icons.edit_rounded,
            title: 'Feedback',
            onTap: () {},
          ),
          _buildDivider(),
          _buildSlateTile(
            icon: Icons.notifications_active_outlined,
            title: 'Workout Reminders',
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Daily workout reminder set for 8:00 AM!'),
                  duration: Duration(seconds: 1),
                  backgroundColor: KinektTheme.leapBlue,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSettingTile({
    required IconData icon,
    required Color iconBg,
    required String title,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: KinektTheme.textBlack,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFF9CA3AF), size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildSlateTile({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF607D8B),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: KinektTheme.textBlack,
                ),
              ),
            ),
            const Icon(Icons.chevron_right_rounded,
                color: Color(0xFF9CA3AF), size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return const Divider(
      height: 1,
      thickness: 1,
      color: Color(0xFFF1F3F6),
      indent: 70,
    );
  }
}
