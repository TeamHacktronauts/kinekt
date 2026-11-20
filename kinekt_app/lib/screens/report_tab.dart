import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/theme/kinekt_theme.dart';
import '../services/fitness_data_service.dart';
import '../widgets/kinetic_ui.dart';
import 'history_screen.dart';

/// Kinetic Pulse — Progress & Report Analytics.
class ReportTab extends StatefulWidget {
  const ReportTab({super.key});

  @override
  State<ReportTab> createState() => _ReportTabState();
}

class _ReportTabState extends State<ReportTab> {
  int _totalWorkouts = 0;
  int _totalCalories = 0;
  int _totalMinutes = 0;
  int _dayStreak = 0;
  int _bestStreak = 0;
  Set<int> _completedDays = {};
  List<WeightRecord> _weightHistory = [];
  String _currentWeight = '--';
  String _heaviestWeight = '--';
  String _lightestWeight = '--';
  bool _useLbs = true;
  double _userHeightCm = 177.8;
  String _userHeightUnit = 'ft';
  int _userHeightFt = 5;
  int _userHeightIn = 10;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final service = FitnessDataService();
    final workouts = await service.getTotalWorkouts();
    final calories = await service.getTotalCalories();
    final minutes = await service.getTotalMinutes();
    final streak = await service.getDayStreak();
    final days = await service.getCompletedDayDatesForCurrentWeek();
    final metrics = await service.getWeightMetrics();
    final records = await service.getCompletedWorkouts();
    final weights = await service.getWeightHistory();
    final heightData = await service.getUserHeightData();

    if (!mounted) return;
    setState(() {
      _totalWorkouts = workouts;
      _totalCalories = calories;
      _totalMinutes = minutes;
      _dayStreak = streak;
      _bestStreak = _computeBestStreak(records);
      _completedDays = days;
      _weightHistory = weights;
      _currentWeight = metrics['current'] ?? '--';
      _heaviestWeight = metrics['heaviest'] ?? '--';
      _lightestWeight = metrics['lightest'] ?? '--';
      _userHeightCm = (heightData['heightCm'] as num?)?.toDouble() ?? 177.8;
      _userHeightUnit = heightData['heightUnit'] as String? ?? 'ft';
      _userHeightFt = heightData['heightFt'] as int? ?? 5;
      _userHeightIn = heightData['heightIn'] as int? ?? 10;
    });
  }

  int _computeBestStreak(List<CompletedWorkoutRecord> records) {
    if (records.isEmpty) return 0;
    final dates = records
        .map((r) => DateTime(r.date.year, r.date.month, r.date.day))
        .toSet()
        .toList()
      ..sort();
    int best = 1;
    int current = 1;
    for (int i = 1; i < dates.length; i++) {
      final gap = dates[i].difference(dates[i - 1]).inDays;
      if (gap == 1) {
        current++;
        best = math.max(best, current);
      } else if (gap > 1) {
        current = 1;
      }
    }
    return best;
  }

  double get _weightValue {
    final raw = _currentWeight.replaceAll(RegExp(r'[^0-9.]'), '');
    final kg = double.tryParse(raw);
    if (kg == null) return 66.0;
    return _useLbs ? kg * 2.20462 : kg;
  }

  String _formatWeight(String raw) {
    final value = double.tryParse(raw.replaceAll(RegExp(r'[^0-9.]'), ''));
    if (value == null) return '--';
    final display = _useLbs ? value * 2.20462 : value;
    return display.toStringAsFixed(1);
  }

  double get _bmi {
    final kg = _weightValue / (_useLbs ? 2.20462 : 1);
    final heightM = _userHeightCm / 100.0;
    if (heightM <= 0) return 22.0;
    return kg / (heightM * heightM);
  }

  String get _bmiLabel {
    final bmi = _bmi;
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Healthy weight';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }

  Color get _bmiColor {
    final bmi = _bmi;
    if (bmi < 18.5) return const Color(0xFF6C8CFF);
    if (bmi < 25) return const Color(0xFF11C5A3);
    if (bmi < 30) return const Color(0xFFF4B400);
    if (bmi < 35) return const Color(0xFFF2793D);
    return const Color(0xFFE84855);
  }

  void _openWeightLog() {
    final controller = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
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
              Text('Log Body Weight',
                  style: KinektTheme.headlineMd.copyWith(fontSize: 21)),
              const SizedBox(height: 4),
              Text(
                'Track your physical transformation over time.',
                style: KinektTheme.bodySm
                    .copyWith(color: KinektTheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                style: KinektTheme.headlineMd,
                decoration: InputDecoration(
                  hintText: 'e.g. 68.5',
                  suffixText: 'kg',
                  suffixStyle: KinektTheme.labelLg
                      .copyWith(color: KinektTheme.primaryContainer),
                ),
              ),
              const SizedBox(height: 16),
              KineticPrimaryButton(
                label: 'SAVE WEIGHT',
                onPressed: () async {
                  final value = double.tryParse(controller.text.trim());
                  if (value != null) {
                    await FitnessDataService().logWeight(value);
                    await _load();
                  }
                  if (ctx.mounted) Navigator.of(ctx).pop();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openBmiEdit() {
    String unit = _userHeightUnit;
    int ft = _userHeightFt;
    int inch = _userHeightIn;
    double cm = _userHeightCm;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          double computedCm;
          if (unit == 'ft') {
            computedCm = (ft * 12 + inch) * 2.54;
          } else {
            computedCm = cm;
          }
          final kg = _weightValue / (_useLbs ? 2.20462 : 1);
          final heightM = computedCm / 100.0;
          final previewBmi = heightM > 0 ? kg / (heightM * heightM) : 22.0;

          String bmiCat;
          Color bmiCatCol;
          if (previewBmi < 18.5) {
            bmiCat = 'Underweight';
            bmiCatCol = const Color(0xFF6C8CFF);
          } else if (previewBmi < 25) {
            bmiCat = 'Healthy weight';
            bmiCatCol = const Color(0xFF11C5A3);
          } else if (previewBmi < 30) {
            bmiCat = 'Overweight';
            bmiCatCol = const Color(0xFFF4B400);
          } else {
            bmiCat = 'Obese';
            bmiCatCol = const Color(0xFFE84855);
          }

          return Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
            ),
            padding: EdgeInsets.fromLTRB(
              24,
              20,
              24,
              24 + MediaQuery.of(ctx).viewInsets.bottom + MediaQuery.of(ctx).padding.bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: KinektTheme.surfaceVariant.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Edit Height',
                            style: KinektTheme.headlineSm.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 2),
                        Text('Update your height to recalibrate BMI',
                            style: KinektTheme.labelSm.copyWith(color: KinektTheme.onSurfaceVariant)),
                      ],
                    ),
                    // Unit toggle pill (FT / CM)
                    Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: KinektTheme.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          GestureDetector(
                            onTap: () {
                              setModalState(() {
                                if (unit != 'ft') {
                                  final totalIn = (cm / 2.54).round();
                                  ft = totalIn ~/ 12;
                                  inch = totalIn % 12;
                                  unit = 'ft';
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: unit == 'ft' ? KinektTheme.primaryContainer : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'FT',
                                style: KinektTheme.labelSm.copyWith(
                                  color: unit == 'ft' ? Colors.white : KinektTheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              setModalState(() {
                                if (unit != 'cm') {
                                  cm = ((ft * 12 + inch) * 2.54).roundToDouble();
                                  unit = 'cm';
                                }
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: unit == 'cm' ? KinektTheme.primaryContainer : Colors.transparent,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'CM',
                                style: KinektTheme.labelSm.copyWith(
                                  color: unit == 'cm' ? Colors.white : KinektTheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (unit == 'ft') ...[
                  Row(
                    children: [
                      Expanded(
                        child: _buildHeightStepper(
                          label: 'FEET',
                          value: '$ft ft',
                          onDecrement: () => setModalState(() {
                            if (ft > 3) ft--;
                          }),
                          onIncrement: () => setModalState(() {
                            if (ft < 7) ft++;
                          }),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _buildHeightStepper(
                          label: 'INCHES',
                          value: '$inch in',
                          onDecrement: () => setModalState(() {
                            if (inch > 0) inch--;
                          }),
                          onIncrement: () => setModalState(() {
                            if (inch < 11) inch++;
                          }),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  _buildHeightStepper(
                    label: 'CENTIMETERS',
                    value: '${cm.round()} cm',
                    onDecrement: () => setModalState(() {
                      if (cm > 100) cm -= 1;
                    }),
                    onIncrement: () => setModalState(() {
                      if (cm < 250) cm += 1;
                    }),
                  ),
                ],
                const SizedBox(height: 20),
                // Live preview badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: KinektTheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Calculated BMI',
                              style: KinektTheme.labelSm.copyWith(color: KinektTheme.onSurfaceVariant)),
                          Text(previewBmi.toStringAsFixed(1),
                              style: KinektTheme.headlineSm.copyWith(fontWeight: FontWeight.w900)),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: bmiCatCol.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          bmiCat,
                          style: KinektTheme.labelSm.copyWith(
                            color: bmiCatCol,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      final newCm = unit == 'ft' ? (ft * 12 + inch) * 2.54 : cm;
                      final finalFt = unit == 'ft' ? ft : (cm / 2.54).round() ~/ 12;
                      final finalIn = unit == 'ft' ? inch : (cm / 2.54).round() % 12;
                      await FitnessDataService().saveUserHeight(
                        heightCm: newCm,
                        heightFt: finalFt,
                        heightIn: finalIn,
                        heightUnit: unit,
                      );
                      setState(() {
                        _userHeightCm = newCm;
                        _userHeightFt = finalFt;
                        _userHeightIn = finalIn;
                        _userHeightUnit = unit;
                      });
                      if (ctx.mounted) Navigator.of(ctx).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: KinektTheme.primaryContainer,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: const Text('SAVE HEIGHT',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.5)),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeightStepper({
    required String label,
    required String value,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: KinektTheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KinektTheme.surfaceVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: [
          Text(label,
              style: KinektTheme.labelSm
                  .copyWith(color: KinektTheme.onSurfaceVariant, fontSize: 10, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              KineticIconCircle(
                icon: Icons.remove_rounded,
                size: 32,
                iconSize: 18,
                background: KinektTheme.surfaceContainerLow,
                onTap: onDecrement,
              ),
              Text(value, style: KinektTheme.headlineSm.copyWith(fontSize: 18, fontWeight: FontWeight.w800)),
              KineticIconCircle(
                icon: Icons.add_rounded,
                size: 32,
                iconSize: 18,
                background: KinektTheme.surfaceContainerLow,
                onTap: onIncrement,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final labels = ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Scaffold(
      backgroundColor: KinektTheme.surface,
      appBar: const KineticAppBar(showStreak: false),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 36),
        children: [
          _buildMetrics(),
          const SizedBox(height: 16),
          _buildHistoryCard(now, monday, labels),
          const SizedBox(height: 16),
          _buildWeightCard(),
          const SizedBox(height: 16),
          _buildBmiCard(),
          const SizedBox(height: 16),
          _buildInsightBanner(),
          const SizedBox(height: 18),
          Center(
            child: TextButton.icon(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const HistoryScreen()),
              ),
              icon: const Icon(Icons.history_rounded, size: 18),
              label: const Text('VIEW FULL WORKOUT HISTORY'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetrics() {
    return KineticSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
      radius: 22,
      child: Row(
        children: [
          Expanded(
            child: _metricTile(
              value: _formatNumber(_totalWorkouts),
              label: 'Workouts',
              icon: Icons.fitness_center_rounded,
              tint: KinektTheme.primaryFixed,
              iconColor: KinektTheme.primaryContainer,
            ),
          ),
          Expanded(
            child: _metricTile(
              value: _formatNumber(_totalCalories),
              label: 'Kcal',
              icon: Icons.local_fire_department_rounded,
              tint: KinektTheme.secondaryFixed,
              iconColor: KinektTheme.secondary,
            ),
          ),
          Expanded(
            child: _metricTile(
              value: _formatNumber(_totalMinutes),
              label: 'Minutes',
              icon: Icons.schedule_rounded,
              tint: KinektTheme.tertiaryFixed,
              iconColor: KinektTheme.tertiary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _metricTile({
    required String value,
    required String label,
    required IconData icon,
    required Color tint,
    required Color iconColor,
  }) {
    return Column(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: tint,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(icon, size: 18, color: iconColor),
        ),
        const SizedBox(height: 7),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: KinektTheme.statCounter.copyWith(
            fontSize: 23,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: KinektTheme.bodySm.copyWith(
            color: KinektTheme.onSurfaceVariant,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }

  String _formatNumber(int value) {
    final str = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < str.length; i++) {
      if (i > 0 && (str.length - i) % 3 == 0) buffer.write(',');
      buffer.write(str[i]);
    }
    return buffer.toString();
  }

  Widget _buildHistoryCard(DateTime now, DateTime monday, List<String> labels) {
    return KineticSurfaceCard(
      padding: const EdgeInsets.all(16),
      radius: 22,
      child: Column(
        children: [
          Row(
            children: [
              Text('History', style: KinektTheme.headlineSm.copyWith(fontSize: 17)),
              const SizedBox(width: 7),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: KinektTheme.successContainer,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Active',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.success,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const HistoryScreen()),
                ),
                child: Text(
                  'All records',
                  style: KinektTheme.labelSm.copyWith(
                    color: KinektTheme.primaryContainer,
                    fontWeight: FontWeight.w700,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final date = monday.add(Duration(days: i));
              final isToday = date.year == now.year &&
                  date.month == now.month &&
                  date.day == now.day;
              final isDone = _completedDays.contains(date.day);
              final highlighted = isToday || isDone;
              return Column(
                children: [
                  Text(
                    labels[(date.weekday % 7)],
                    style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.outline,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Container(
                    width: 33,
                    height: 33,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: highlighted
                          ? KinektTheme.primaryContainer
                          : Colors.transparent,
                      shape: BoxShape.circle,
                    ),
                    child: Text(
                      '${date.day}',
                      style: KinektTheme.labelMd.copyWith(
                        color: highlighted
                            ? Colors.white
                            : KinektTheme.onSurfaceVariant,
                        fontWeight:
                            highlighted ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 11),
          Row(
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  size: 18, color: KinektTheme.secondary),
              const SizedBox(width: 5),
              Text(
                'Day Streak',
                style: KinektTheme.bodySm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 10.5,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$_dayStreak day${_dayStreak == 1 ? '' : 's'}',
                style: KinektTheme.labelLg.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                'Personal Best',
                style: KinektTheme.bodySm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 10.5,
                ),
              ),
              const SizedBox(width: 5),
              Text(
                '$_bestStreak days',
                style: KinektTheme.labelLg.copyWith(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWeightCard() {
    final points = _chartPoints();
    return KineticSurfaceCard(
      padding: const EdgeInsets.all(16),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: KinektTheme.primaryFixed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.monitor_weight_outlined,
                    size: 17, color: KinektTheme.primaryContainer),
              ),
              const SizedBox(width: 8),
              Text('Weight', style: KinektTheme.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: KinektTheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    _unitChip('lbs', _useLbs),
                    _unitChip('kg', !_useLbs),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: _openWeightLog,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                  decoration: BoxDecoration(
                    color: KinektTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Log',
                    style: KinektTheme.labelSm.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Current',
                    style: KinektTheme.bodySm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _currentWeight == '--'
                            ? '--'
                            : _formatWeight(_currentWeight),
                        style: KinektTheme.headlineLg.copyWith(
                          fontSize: 27,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 3),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          _useLbs ? 'lbs' : 'kg',
                          style: KinektTheme.bodySm.copyWith(
                            color: KinektTheme.onSurfaceVariant,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Heaviest  ${_heaviestWeight == '--' ? '--' : _formatWeight(_heaviestWeight)}',
                    style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Lightest  ${_lightestWeight == '--' ? '--' : _formatWeight(_lightestWeight)}',
                    style: KinektTheme.labelSm.copyWith(
                      color: KinektTheme.onSurfaceVariant,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 108,
            width: double.infinity,
            child: CustomPaint(
              painter: _WeightChartPainter(points: points),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(7, (i) {
              final date = DateTime.now()
                  .subtract(Duration(days: 6 - i));
              return Text(
                '${date.day}',
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.outline,
                  fontSize: 9,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _unitChip(String label, bool selected) {
    return GestureDetector(
      onTap: () => setState(() => _useLbs = label == 'lbs'),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: selected ? KinektTheme.surfaceContainerLowest : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          label,
          style: KinektTheme.labelSm.copyWith(
            fontSize: 9,
            color: selected
                ? KinektTheme.onSurface
                : KinektTheme.onSurfaceVariant,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  List<double> _chartPoints() {
    if (_weightHistory.isEmpty) {
      return const [146.2, 145.9, 145.6, 145.8, 145.4, 145.2, 145.5];
    }
    final values = _weightHistory
        .map((r) => _useLbs ? r.weightKg * 2.20462 : r.weightKg)
        .toList();
    if (values.length == 1) {
      return [values.first, values.first];
    }
    return values.length > 7
        ? values.sublist(values.length - 7)
        : values;
  }

  Widget _buildBmiCard() {
    final bmi = _bmi;
    final pointer = ((bmi - 15) / 25).clamp(0.0, 1.0);
    return KineticSurfaceCard(
      padding: const EdgeInsets.all(16),
      radius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: KinektTheme.successContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.accessibility_new_rounded,
                    size: 17, color: KinektTheme.success),
              ),
              const SizedBox(width: 8),
              Text('BMI', style: KinektTheme.headlineSm.copyWith(fontSize: 17)),
              const Spacer(),
              GestureDetector(
                onTap: _openBmiEdit,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 6),
                  decoration: BoxDecoration(
                    color: KinektTheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    'Edit',
                    style: KinektTheme.labelSm.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 10.5,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                bmi.toStringAsFixed(1),
                style: KinektTheme.headlineLg.copyWith(
                  fontSize: 29,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _userHeightUnit == 'ft'
                    ? "($_userHeightFt'$_userHeightIn\" • ${_userHeightCm.round()} cm)"
                    : "(${_userHeightCm.round()} cm • $_userHeightFt'$_userHeightIn\")",
                style: KinektTheme.labelSm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: _bmiColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: _bmiColor,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _bmiLabel,
                      style: KinektTheme.labelSm.copyWith(
                        color: _bmiColor,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 22,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(
                      left: 0,
                      right: 0,
                      top: 8,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: Row(
                          children: const [
                            Expanded(
                              flex: 18,
                              child: SizedBox(
                                  height: 8,
                                  child: ColoredBox(color: Color(0xFF6C8CFF))),
                            ),
                            Expanded(
                              flex: 25,
                              child: SizedBox(
                                  height: 8,
                                  child: ColoredBox(color: Color(0xFF11C5A3))),
                            ),
                            Expanded(
                              flex: 25,
                              child: SizedBox(
                                  height: 8,
                                  child: ColoredBox(color: Color(0xFFF4B400))),
                            ),
                            Expanded(
                              flex: 20,
                              child: SizedBox(
                                  height: 8,
                                  child: ColoredBox(color: Color(0xFFF2793D))),
                            ),
                            Expanded(
                              flex: 12,
                              child: SizedBox(
                                  height: 8,
                                  child: ColoredBox(color: Color(0xFFE84855))),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: constraints.maxWidth * pointer - 5,
                      top: 3,
                      child: Container(
                        width: 10,
                        height: 18,
                        decoration: BoxDecoration(
                          color: KinektTheme.onSurface,
                          borderRadius: BorderRadius.circular(3),
                          border: Border.all(color: Colors.white, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const ['15', '18.5', '25', '30', '35', '40']
                .map((label) => Text(
                      label,
                      style: KinektTheme.labelSm.copyWith(
                        color: KinektTheme.outline,
                        fontSize: 8.5,
                      ),
                    ))
                .toList(),
          ),
          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Height',
                style: KinektTheme.bodySm.copyWith(
                  color: KinektTheme.onSurfaceVariant,
                  fontSize: 10.5,
                ),
              ),
              const Spacer(),
              Text(
                '5 ft 10 in',
                style: KinektTheme.labelMd.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInsightBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFEAF1FF), Color(0xFFF4EDFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.auto_awesome_rounded,
                size: 20, color: KinektTheme.primaryContainer),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Consistency pays off!',
                  style: KinektTheme.labelLg.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: 12.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'You are ${math.max(1, 4 - _dayStreak)} days away from breaking your personal best streak. Keep up the rhythm!',
                  style: KinektTheme.bodySm.copyWith(
                    color: KinektTheme.onSurfaceVariant,
                    fontSize: 10.5,
                    height: 1.35,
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

class _WeightChartPainter extends CustomPainter {
  final List<double> points;
  _WeightChartPainter({required this.points});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;
    final gridPaint = Paint()
      ..color = KinektTheme.surfaceContainer
      ..strokeWidth = 1;
    for (int i = 0; i < 4; i++) {
      final y = size.height * i / 3;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final min = points.reduce(math.min);
    final max = points.reduce(math.max);
    final range = math.max(0.5, max - min);
    final path = Path();
    final dotPositions = <Offset>[];
    for (int i = 0; i < points.length; i++) {
      final x = points.length == 1
          ? size.width / 2
          : size.width * i / (points.length - 1);
      final normalized = (points[i] - min) / range;
      final y = size.height - (normalized * (size.height - 18)) - 8;
      dotPositions.add(Offset(x, y));
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        final prev = dotPositions[i - 1];
        final midX = (prev.dx + x) / 2;
        path.cubicTo(midX, prev.dy, midX, y, x, y);
      }
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    final fillPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x330056F6), Color(0x000056F6)],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawPath(fillPath, fillPaint);

    final linePaint = Paint()
      ..color = KinektTheme.primaryContainer
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, linePaint);

    final last = dotPositions.last;
    canvas.drawCircle(
      last,
      5.5,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      last,
      4,
      Paint()..color = KinektTheme.primaryContainer,
    );
  }

  @override
  bool shouldRepaint(covariant _WeightChartPainter oldDelegate) =>
      oldDelegate.points != points;
}
