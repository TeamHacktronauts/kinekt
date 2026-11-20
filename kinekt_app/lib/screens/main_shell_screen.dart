import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../core/theme/leap_svg_vectors.dart';
import '../models/session_telemetry.dart';
import '../services/consent_service.dart';
import 'training_tab.dart';
import 'discover_tab.dart';
import 'report_tab.dart';
import 'settings_tab.dart';

/// The root 4-tab Navigation Shell matching Leap Fitness UI/UX:
/// - Tab 0: Training (Body Focus, Challenges, Goals, Custom Workout)
/// - Tab 1: Discover (Curated collections & 50-exercise search)
/// - Tab 2: Report (3-metric summary, 7-day calendar, interactive weight log)
/// - Tab 3: Settings (Backup, Pro upgrade, Vernacular voice, TTS options)
class MainShellScreen extends StatefulWidget {
  final ConsentService consentService;
  final int initialIndex;

  const MainShellScreen({
    super.key,
    required this.consentService,
    this.initialIndex = 0,
  });

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  late int _currentIndex;
  UserConsent _consent = const UserConsent();

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _loadConsent();
  }

  Future<void> _loadConsent() async {
    final c = await widget.consentService.loadConsent();
    if (mounted) setState(() => _consent = c);
  }

  void _openProDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DB),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: KinektTheme.proBadgeBg,
                shape: BoxShape.circle,
              ),
              child: LeapSvgVectors.getSvg(
                LeapSvgVectors.crownSvg,
                width: 32,
                height: 32,
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'HOME WORKOUT PRO',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w900,
                color: KinektTheme.textBlack,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Unlock 500+ customized workouts, unlimited vernacular AI coach feedback, and 100% ad-free experience.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
                height: 1.4,
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: KinektTheme.leapBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(26),
                  ),
                ),
                child: const Text(
                  'START 7-DAY FREE TRIAL',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screens = [
      TrainingTab(
        onOpenPro: _openProDialog,
        userConsent: _consent,
        consentService: widget.consentService,
      ),
      DiscoverTab(
        userConsent: _consent,
        consentService: widget.consentService,
      ),
      const ReportTab(),
      SettingsTab(
        onOpenPro: _openProDialog,
        userConsent: _consent,
        consentService: widget.consentService,
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: screens,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Color(0xFFE5E7EB), width: 1.0),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (idx) => setState(() => _currentIndex = idx),
          backgroundColor: Colors.white,
          elevation: 0,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: KinektTheme.leapBlue,
          unselectedItemColor: const Color(0xFF8E95A2),
          selectedFontSize: 11,
          unselectedFontSize: 11,
          selectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w900,
            letterSpacing: 0.3,
          ),
          unselectedLabelStyle: const TextStyle(
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
          items: const [
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Icon(Icons.access_time_rounded, size: 24),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Icon(Icons.timer_rounded, size: 24),
              ),
              label: 'Training',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Icon(Icons.explore_outlined, size: 24),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Icon(Icons.explore_rounded, size: 24),
              ),
              label: 'Discover',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Icon(Icons.bar_chart_rounded, size: 24),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Icon(Icons.bar_chart_rounded, size: 24),
              ),
              label: 'Report',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Icon(Icons.person_outline_rounded, size: 24),
              ),
              activeIcon: Padding(
                padding: EdgeInsets.only(bottom: 3),
                child: Icon(Icons.person_rounded, size: 24),
              ),
              label: 'Settings',
            ),
          ],
        ),
      ),
    );
  }
}
