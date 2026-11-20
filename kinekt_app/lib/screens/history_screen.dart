import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../widgets/bento_card.dart';

class HistoryItem {
  final String exerciseName;
  final int formScore;
  final String date;
  final String detail;
  final int calories;
  final int durationMinutes;

  const HistoryItem({
    required this.exerciseName,
    required this.formScore,
    required this.date,
    required this.detail,
    required this.calories,
    required this.durationMinutes,
  });
}

/// Leap Fitness Workout History & Monthly Habit Calendar
/// Features interactive monthly calendar with workout checkmark days,
/// total calorie & minute trackers, and detailed past workout telemetry cards.
class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  static const List<HistoryItem> mockHistory = [
    HistoryItem(
      exerciseName: 'Full Body Fat Burning (Day 4)',
      formScore: 94,
      date: 'Today, 8:40 AM',
      detail: '14 Exercises • Knee depth 92° • 0 Valgus faults',
      calories: 185,
      durationMinutes: 16,
    ),
    HistoryItem(
      exerciseName: 'Chest & Arms Push-Up Blitz',
      formScore: 82,
      date: 'Yesterday, 6:15 PM',
      detail: '12 Push-ups • Spine line 164° • 1 Sag alert',
      calories: 160,
      durationMinutes: 14,
    ),
    HistoryItem(
      exerciseName: 'Warrior II & Balance Flow',
      formScore: 89,
      date: '17 Nov, 7:30 AM',
      detail: '45s Hold • Front knee 94° • Arms 178°',
      calories: 110,
      durationMinutes: 12,
    ),
    HistoryItem(
      exerciseName: 'Six Pack Abs & Core',
      formScore: 96,
      date: '16 Nov, 8:00 AM',
      detail: '16 Crunches • Core contraction 95%',
      calories: 140,
      durationMinutes: 15,
    ),
    HistoryItem(
      exerciseName: 'Plank & Spine Alignment',
      formScore: 86,
      date: '15 Nov, 6:45 PM',
      detail: '60s Hold • Spine alignment 172°',
      calories: 95,
      durationMinutes: 10,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KinektTheme.darkBg,
      appBar: AppBar(
        title: const Text('WORKOUT HISTORY & HABITS'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined, color: Colors.white),
            tooltip: 'Share Streak',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Streak badge ready to share!'),
                  backgroundColor: KinektTheme.leapFlame,
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Total Overview Stats (Leap Fitness Banner)
          Row(
            children: [
              Expanded(child: _buildStatTile('24', 'TOTAL WORKOUTS', KinektTheme.leapFlame, Icons.fitness_center)),
              const SizedBox(width: 8),
              Expanded(child: _buildStatTile('3,680', 'EST. KCAL', KinektTheme.leapOrange, Icons.local_fire_department)),
              const SizedBox(width: 8),
              Expanded(child: _buildStatTile('340', 'TOTAL MINS', KinektTheme.leapCyan, Icons.timer_outlined)),
            ],
          ),

          const SizedBox(height: 18),

          // --- LEAP FITNESS MONTHLY CALENDAR GRID ---
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: KinektTheme.darkSurface,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: KinektTheme.darkBorder),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: KinektTheme.leapFlame),
                        SizedBox(width: 8),
                        Text(
                          'NOVEMBER 2026',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: KinektTheme.leapGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        '5 WORKOUTS COMPLETED',
                        style: TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: KinektTheme.leapGreen),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Days of week header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                      .map((d) => Text(
                            d,
                            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white38),
                          ))
                      .toList(),
                ),
                const SizedBox(height: 8),

                // Mini Calendar Grid (simulated November dates)
                _buildCalendarDaysRow([1, 2, 3, 4, 5, 6, 7], []),
                _buildCalendarDaysRow([8, 9, 10, 11, 12, 13, 14], []),
                _buildCalendarDaysRow([15, 16, 17, 18, 19, 20, 21], [15, 16, 17, 18, 19]),
                _buildCalendarDaysRow([22, 23, 24, 25, 26, 27, 28], []),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Header
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'PAST SESSIONS & TELEMETRY',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                  color: Colors.white60,
                ),
              ),
              Text(
                '0 Video Bytes • DPDP 2026',
                style: TextStyle(fontSize: 10, color: KinektTheme.leapGreen, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // History Log Items
          ...mockHistory.map((item) {
            final isHigh = item.formScore >= 85;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10.0),
              child: BentoCard(
                padding: const EdgeInsets.all(14.0),
                child: Row(
                  children: [
                    // Form Score Ring / Badge
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: (isHigh ? KinektTheme.leapGreen : KinektTheme.leapYellow).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: (isHigh ? KinektTheme.leapGreen : KinektTheme.leapYellow).withValues(alpha: 0.4),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${item.formScore}%',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: isHigh ? KinektTheme.leapGreen : KinektTheme.leapYellow,
                            fontFamily: 'monospace',
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),

                    // Exercise Title & Metrics
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.exerciseName,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.detail,
                            style: const TextStyle(fontSize: 11, color: Colors.white70),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                item.date,
                                style: const TextStyle(fontSize: 10, color: Colors.white38),
                              ),
                              const Spacer(),
                              Text(
                                '${item.calories} Kcal • ${item.durationMinutes} Mins',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: KinektTheme.leapOrange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }

  Widget _buildStatTile(String value, String label, Color accent, IconData icon) {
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
          Icon(icon, size: 16, color: accent),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: Colors.white54, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _buildCalendarDaysRow(List<int> days, List<int> completedDays) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: days.map((day) {
          final isCompleted = completedDays.contains(day);
          final isToday = day == 19;

          return Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? KinektTheme.leapGreen
                  : (isToday ? KinektTheme.leapFlame.withValues(alpha: 0.2) : Colors.transparent),
              border: isToday ? Border.all(color: KinektTheme.leapFlame, width: 1.5) : null,
            ),
            child: Center(
              child: isCompleted
                  ? const Icon(Icons.check, size: 16, color: Colors.black)
                  : Text(
                      '$day',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: isToday ? KinektTheme.leapFlame : Colors.white70,
                      ),
                    ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
