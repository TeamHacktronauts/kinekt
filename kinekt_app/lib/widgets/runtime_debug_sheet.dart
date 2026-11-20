import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/theme/kinekt_theme.dart';
import '../services/runtime_log_service.dart';

/// Full-featured on-device Runtime Debug Log modal.
///
/// Enables real-time inspection of BlazePose inferences, joint angles,
/// fault triggers, TTS alerts, and Gemini 2.5 Flash API calls directly
/// on the physical Android phone without needing logcat open.
class RuntimeDebugSheet extends StatefulWidget {
  const RuntimeDebugSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const RuntimeDebugSheet(),
    );
  }

  @override
  State<RuntimeDebugSheet> createState() => _RuntimeDebugSheetState();
}

class _RuntimeDebugSheetState extends State<RuntimeDebugSheet> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  String _selectedCategory = 'ALL';
  String _searchFilter = '';
  bool _autoScroll = true;

  static const List<String> _categories = [
    'ALL',
    'BLAZEPOSE',
    'BIOMECHANICS',
    'FAULT',
    'AI_STUDIO',
    'TTS',
    'IMU',
    'SYSTEM',
  ];

  @override
  void initState() {
    super.initState();
    RuntimeLogService().logsNotifier.addListener(_onNewLog);
  }

  @override
  void dispose() {
    RuntimeLogService().logsNotifier.removeListener(_onNewLog);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onNewLog() {
    if (!mounted || !_autoScroll) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'BLAZEPOSE':
        return const Color(0xFF38BDF8); // Cyan
      case 'BIOMECHANICS':
        return KinektTheme.emeraldAligned;
      case 'FAULT':
        return KinektTheme.coralFault;
      case 'AI_STUDIO':
        return const Color(0xFFA855F7); // Purple
      case 'TTS':
        return const Color(0xFF3B82F6); // Blue
      case 'IMU':
        return const Color(0xFFF59E0B); // Amber
      default:
        return Colors.white70;
    }
  }

  Color _levelColor(LogLevel level) {
    switch (level) {
      case LogLevel.success:
        return KinektTheme.emeraldAligned;
      case LogLevel.warning:
        return const Color(0xFFF59E0B);
      case LogLevel.error:
        return KinektTheme.coralFault;
      case LogLevel.info:
        return Colors.white70;
    }
  }

  void _copyLogs() {
    final text = RuntimeLogService().exportLogsAsText();
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Runtime logs copied to clipboard!'),
        duration: Duration(seconds: 1),
        backgroundColor: KinektTheme.leapBlue,
      ),
    );
  }

  void _clearLogs() {
    RuntimeLogService().clear();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      height: screenHeight * 0.85,
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A), // Dark cyber navy
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 44,
              height: 4.5,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),

          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF38BDF8).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.terminal_rounded,
                          size: 18, color: Color(0xFF38BDF8)),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Runtime Diagnostics & Logs',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.copy_rounded, color: Colors.white70, size: 19),
                      tooltip: 'Copy all logs',
                      onPressed: _copyLogs,
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_sweep_rounded, color: Colors.white70, size: 21),
                      tooltip: 'Clear logs',
                      onPressed: _clearLogs,
                    ),
                    IconButton(
                      icon: const Icon(Icons.close_rounded, color: Colors.white70, size: 21),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Telemetry Stats Strip
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black38,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white12),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _MetricPill(label: 'VIDEO DISK/CLOUD', value: '0 BYTES', color: Color(0xFF22C55E)),
                  _MetricPill(label: 'BLAZEPOSE', value: '33 JOINTS', color: Color(0xFF38BDF8)),
                  _MetricPill(label: 'AI MODEL', value: 'GEMINI 2.5', color: Color(0xFFA855F7)),
                  _MetricPill(label: 'SYNC JSON', value: '< 16 KB', color: Colors.cyanAccent),
                ],
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Search input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 38,
              child: TextField(
                controller: _searchController,
                onChanged: (val) => setState(() => _searchFilter = val.toLowerCase().trim()),
                style: const TextStyle(color: Colors.white, fontSize: 12),
                decoration: InputDecoration(
                  hintText: 'Search runtime logs (e.g. "fault", "rep", "gemini")...',
                  hintStyle: const TextStyle(color: Colors.white38, fontSize: 11),
                  prefixIcon: const Icon(Icons.search_rounded, size: 16, color: Colors.white38),
                  suffixIcon: _searchFilter.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 14, color: Colors.white38),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchFilter = '');
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.black26,
                  contentPadding: EdgeInsets.zero,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: Colors.white12),
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Category Filter Horizontal Strip
          SizedBox(
            height: 32,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (context, index) => const SizedBox(width: 6),
              itemBuilder: (context, idx) {
                final cat = _categories[idx];
                final isSelected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(
                    cat,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? Colors.black : Colors.white70,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: Colors.white,
                  backgroundColor: Colors.white10,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  onSelected: (_) => setState(() => _selectedCategory = cat),
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Logs List
          Expanded(
            child: ValueListenableBuilder<List<RuntimeLogEntry>>(
              valueListenable: RuntimeLogService().logsNotifier,
              builder: (context, allLogs, _) {
                final filtered = allLogs.where((entry) {
                  if (_selectedCategory != 'ALL' && entry.category != _selectedCategory) {
                    return false;
                  }
                  if (_searchFilter.isNotEmpty) {
                    return entry.message.toLowerCase().contains(_searchFilter) ||
                        entry.category.toLowerCase().contains(_searchFilter);
                  }
                  return true;
                }).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.code_off_rounded, color: Colors.white24, size: 40),
                        const SizedBox(height: 8),
                        Text(
                          _searchFilter.isNotEmpty
                              ? 'No logs match "$_searchFilter"'
                              : 'No runtime events recorded yet.',
                          style: const TextStyle(color: Colors.white38, fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                  itemCount: filtered.length,
                  itemBuilder: (context, i) {
                    final log = filtered[i];
                    final catColor = _categoryColor(log.category);
                    final lvlColor = _levelColor(log.level);

                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 3.5),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                        decoration: BoxDecoration(
                          color: Colors.black26,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              log.formattedTime,
                              style: const TextStyle(
                                color: Colors.white38,
                                fontSize: 9.5,
                                fontFamily: 'monospace',
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1.5),
                              decoration: BoxDecoration(
                                color: catColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                log.category,
                                style: TextStyle(
                                  color: catColor,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                log.message,
                                style: TextStyle(
                                  color: lvlColor,
                                  fontSize: 11,
                                  height: 1.35,
                                  fontFamily: 'monospace',
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),

          // Bottom Bar with Auto-Scroll toggle
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: const BoxDecoration(
              color: Colors.black45,
              border: Border(top: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ValueListenableBuilder<List<RuntimeLogEntry>>(
                  valueListenable: RuntimeLogService().logsNotifier,
                  builder: (context, logs, child) => Text(
                    '${logs.length} events logged',
                    style: const TextStyle(color: Colors.white54, fontSize: 11),
                  ),
                ),
                InkWell(
                  onTap: () => setState(() => _autoScroll = !_autoScroll),
                  child: Row(
                    children: [
                      Icon(
                        _autoScroll ? Icons.check_box_rounded : Icons.check_box_outline_blank_rounded,
                        size: 16,
                        color: _autoScroll ? const Color(0xFF38BDF8) : Colors.white38,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Auto-scroll',
                        style: TextStyle(
                          color: _autoScroll ? Colors.white : Colors.white38,
                          fontSize: 11,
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
}

class _MetricPill extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _MetricPill({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: color),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 8, fontWeight: FontWeight.w600, color: Colors.white38),
        ),
      ],
    );
  }
}
