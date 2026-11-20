import 'package:flutter/material.dart';
import '../core/theme/kinekt_theme.dart';
import '../services/fitness_data_service.dart';
import 'history_screen.dart';

/// Product-Engineered Report & Analytics Screen
/// 100% Ad-Free Clean Health & Fitness Hub:
/// - 3 Top Metrics: Total Workouts, Kcal burned, Minutes trained
/// - Weekday Calendar Strip with active day selector & real completion indicators
/// - Persistent Body Weight tracker with Current, Heaviest, Lightest metrics
/// - Recent Activity Log tracking all finished workouts
class ReportTab extends StatefulWidget {
  const ReportTab({super.key});

  @override
  State<ReportTab> createState() => _ReportTabState();
}

class _ReportTabState extends State<ReportTab> {
  int _selectedDay = 20;
  String _currentWeight = '--';
  String _heaviestWeight = '--';
  String _lightestWeight = '--';

  int _totalWorkouts = 0;
  int _totalCalories = 0;
  int _totalMinutes = 0;
  int _dayStreak = 0;
  Set<int> _completedDaysSet = {};
  List<CompletedWorkoutRecord> _recentRecords = [];
  List<WeightRecord> _weightHistory = [];

  final List<Map<String, dynamic>> _weekDays = [
    {'day': 'S', 'date': 15},
    {'day': 'M', 'date': 16},
    {'day': 'T', 'date': 17},
    {'day': 'W', 'date': 18},
    {'day': 'T', 'date': 19},
    {'day': 'F', 'date': 20},
    {'day': 'S', 'date': 21},
  ];

  @override
  void initState() {
    super.initState();
    _loadReportData();
  }

  Future<void> _loadReportData() async {
    final workouts = await FitnessDataService().getTotalWorkouts();
    final calories = await FitnessDataService().getTotalCalories();
    final minutes = await FitnessDataService().getTotalMinutes();
    final streak = await FitnessDataService().getDayStreak();
    final completedDays = await FitnessDataService().getCompletedDayDatesForCurrentWeek();
    final weightMetrics = await FitnessDataService().getWeightMetrics();
    final history = await FitnessDataService().getCompletedWorkouts();
    final weightHistory = await FitnessDataService().getWeightHistory();

    if (mounted) {
      setState(() {
        _totalWorkouts = workouts;
        _totalCalories = calories;
        _totalMinutes = minutes;
        _dayStreak = streak;
        _completedDaysSet = completedDays;
        _currentWeight = weightMetrics['current']!;
        _heaviestWeight = weightMetrics['heaviest']!;
        _lightestWeight = weightMetrics['lightest']!;
        _recentRecords = history;
        _weightHistory = weightHistory;
      });
    }
  }

  void _openWeightLogModal() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom),
        child: Container(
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
                'Log Body Weight',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: KinektTheme.textBlack,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Track your physical transformation progress over time.',
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7280)),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
                decoration: InputDecoration(
                  hintText: 'e.g. 68.5',
                  suffixText: 'kg',
                  suffixStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: KinektTheme.leapBlue),
                  filled: true,
                  fillColor: const Color(0xFFF1F3F6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () async {
                    final text = controller.text.trim();
                    final val = double.tryParse(text);
                    if (val != null) {
                      await FitnessDataService().logWeight(val);
                      await _loadReportData();
                    }
                    if (ctx.mounted) {
                      Navigator.of(ctx).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KinektTheme.leapBlue,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                  ),
                  child: const Text(
                    'Save Weight',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              const SizedBox(height: 8),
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
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        titleSpacing: 16,
        title: const Text(
          'REPORT',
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
          // 1. Top 3-Metric Stats Card (Workout, Kcal, Minute)
          _buildTopStatsCard(),
          const SizedBox(height: 24),

          // 2. History Section with Calendar Strip & Day Streak
          _buildHistorySection(),
          const SizedBox(height: 24),

          // 3. Weight Section with Log Button & Grid Chart
          _buildWeightSection(),
          const SizedBox(height: 24),

          // 4. Recent Completed Workouts (Clean Product Log, Zero Ads)
          _buildRecentWorkoutsSection(),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 1. TOP STATS CARD
  // ---------------------------------------------------------------------------
  Widget _buildTopStatsCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEEF2F6), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildMetricCol(
              icon: Icons.military_tech_outlined,
              value: '$_totalWorkouts',
              label: 'Workout',
            ),
          ),
          Container(width: 1, height: 48, color: const Color(0xFFF1F3F6)),
          Expanded(
            child: _buildMetricCol(
              icon: Icons.local_fire_department_outlined,
              value: '$_totalCalories',
              label: 'Kcal',
            ),
          ),
          Container(width: 1, height: 48, color: const Color(0xFFF1F3F6)),
          Expanded(
            child: _buildMetricCol(
              icon: Icons.access_time_rounded,
              value: '$_totalMinutes',
              label: 'Minute',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCol({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Column(
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: Color(0xFFE8F1FF),
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: KinektTheme.leapBlue, size: 22),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: Color(0xFF9CA3AF),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // 2. HISTORY SECTION
  // ---------------------------------------------------------------------------
  Widget _buildHistorySection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEEF2F6), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'History',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: KinektTheme.textBlack,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const HistoryScreen()),
                  ).then((_) => _loadReportData());
                },
                child: const Text(
                  'All records',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: KinektTheme.leapBlue,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Weekday calendar header & dates
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: _weekDays.map((item) {
              final date = item['date'] as int;
              final isCurrent = date == _selectedDay;
              final isCompleted = _completedDaysSet.contains(date);

              return InkWell(
                onTap: () => setState(() => _selectedDay = date),
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    Text(
                      item['day'] as String,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF9CA3AF),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isCompleted ? KinektTheme.leapBlue : Colors.transparent,
                        border: isCurrent
                            ? Border.all(color: KinektTheme.leapBlue, width: 2)
                            : null,
                      ),
                      child: Center(
                        child: Text(
                          '$date',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: isCurrent || isCompleted
                                ? FontWeight.w900
                                : FontWeight.w700,
                            color: isCompleted
                                ? Colors.white
                                : isCurrent
                                    ? KinektTheme.leapBlue
                                    : const Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),

          // Day Streak
          const Text(
            'Day Streak',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: KinektTheme.leapFlame, size: 22),
              const SizedBox(width: 6),
              Text(
                '$_dayStreak',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: KinektTheme.textBlack,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Keep going! Consistency is your superpower.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF6B7280)),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // 3. WEIGHT SECTION
  // ---------------------------------------------------------------------------
  Widget _buildWeightSection() {
    final yLabels = ['700', '600', '500', '400'];

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFEEF2F6), width: 1.2),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Weight',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: KinektTheme.textBlack,
                ),
              ),
              ElevatedButton(
                onPressed: _openWeightLogModal,
                style: ElevatedButton.styleFrom(
                  backgroundColor: KinektTheme.leapBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: const Text(
                  'Log',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Current',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _currentWeight,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w900,
                      color: KinektTheme.textBlack,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Heaviest   $_heaviestWeight',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Lightest    $_lightestWeight',
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF6B7280),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Weight Grid Chart
          SizedBox(
            height: 140,
            child: Stack(
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: yLabels.map((val) {
                    return Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            val,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF9CA3AF),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: const Color(0xFFF1F3F6),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
                if (_weightHistory.isNotEmpty)
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 40, top: 20, bottom: 20),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: _weightHistory.take(7).map((rec) {
                          return Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 10,
                                height: 10,
                                decoration: const BoxDecoration(
                                  color: KinektTheme.leapBlue,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${rec.weightKg.toInt()}k',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: KinektTheme.leapBlue,
                                ),
                              ),
                            ],
                          );
                        }).toList(),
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
  // 4. RECENT COMPLETED WORKOUTS (Clean Activity Hub, 100% Ad-Free)
  // ---------------------------------------------------------------------------
  Widget _buildRecentWorkoutsSection() {
    if (_recentRecords.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: KinektTheme.leapBlueLight.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.bolt_rounded,
                  color: KinektTheme.leapBlue, size: 24),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No Workouts Logged Yet',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: KinektTheme.textBlack,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Complete your first routine in Training to track calories and time here.',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w900,
            color: KinektTheme.textBlack,
          ),
        ),
        const SizedBox(height: 12),
        ..._recentRecords.take(5).map((rec) {
          final mins = (rec.durationSeconds / 60).ceil();
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: const BoxDecoration(
                    color: Color(0xFFE8F1FF),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_rounded,
                      color: KinektTheme.leapBlue, size: 20),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rec.title,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                          color: KinektTheme.textBlack,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$mins mins • ${rec.calories} Kcal • ${rec.reps} reps',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${rec.date.day}/${rec.date.month}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    );
  }
}
