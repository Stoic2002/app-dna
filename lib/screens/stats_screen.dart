import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/app_info.dart';
import '../widgets/pixel_widgets.dart';
import '../theme/pixel_theme.dart';

class StatsScreen extends StatefulWidget {
  final List<AppInfo> apps;

  const StatsScreen({super.key, required this.apps});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  late Map<String, int> frameworkCounts;
  late List<MapEntry<String, int>> sortedEntries;
  late String topFramework;
  late List<BarChartGroupData> _barGroups;

  @override
  void initState() {
    super.initState();
    _calculateStats();
  }

  @override
  void didUpdateWidget(StatsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.apps != oldWidget.apps) {
      _calculateStats();
    }
  }

  void _calculateStats() {
    frameworkCounts = {};
    for (var app in widget.apps) {
      frameworkCounts[app.framework] =
          (frameworkCounts[app.framework] ?? 0) + 1;
    }

    sortedEntries = frameworkCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    topFramework = sortedEntries.isNotEmpty ? sortedEntries.first.key : 'N/A';

    _barGroups = sortedEntries.asMap().entries.map((entry) {
      return BarChartGroupData(
        x: entry.key,
        barRods: [
          BarChartRodData(
            toY: entry.value.value.toDouble(),
            color: PixelTheme.getFrameworkColor(entry.value.key),
            width: 20,
            borderRadius: BorderRadius.zero,
          ),
        ],
      );
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.apps.isEmpty) {
      return const Center(child: Text('NO APPS TO ANALYZE'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSummaryContainer(context, topFramework, frameworkCounts.length),
          const SizedBox(height: 16),
          PixelContainer(
            child: Column(
              children: [
                Text(
                  'FRAMEWORK DISTRIBUTION',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 250,
                  child: RepaintBoundary(
                    child: _PieChartWidget(
                      entries: sortedEntries,
                      totalApps: widget.apps.length,
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                _buildLegend(sortedEntries),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PixelContainer(
            child: Column(
              children: [
                Text(
                  'APPS PER FRAMEWORK',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 32),
                SizedBox(
                  height: 250,
                  child: RepaintBoundary(
                    child: BarChart(
                      duration: Duration.zero,
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: (sortedEntries.first.value * 1.2).toDouble(),
                        barTouchData: BarTouchData(enabled: false),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (double value, TitleMeta meta) {
                                if (value.toInt() >= sortedEntries.length) {
                                  return const SizedBox.shrink();
                                }
                                final icon = getFrameworkIcon(
                                  sortedEntries[value.toInt()].key,
                                  size: 24,
                                );
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: icon,
                                );
                              },
                              reservedSize: 30,
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                if (value % 1 != 0) {
                                  return const SizedBox.shrink();
                                }
                                return Text(
                                  value.toInt().toString(),
                                  style: Theme.of(context).textTheme.bodySmall,
                                );
                              },
                              reservedSize: 40,
                            ),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                        ),
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 1,
                          getDrawingHorizontalLine: (value) => const FlLine(
                            color: PixelTheme.borderColor,
                            strokeWidth: 1,
                            dashArray: [5, 5],
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: _barGroups,
                      ),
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

  Widget _buildSummaryContainer(
    BuildContext context,
    String topFramework,
    int frameworkCount,
  ) {
    return Row(
      children: [
        Expanded(
          child: PixelContainer(
            backgroundColor: PixelTheme.primaryAccess.withValues(alpha: 0.1),
            borderColor: PixelTheme.primaryAccess,
            child: Column(
              children: [
                Text('TOTAL', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Text(
                  '${widget.apps.length}',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PixelContainer(
            child: Column(
              children: [
                Text('KINDS', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                Text(
                  '$frameworkCount',
                  style: Theme.of(context).textTheme.displayLarge,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: PixelContainer(
            child: Column(
              children: [
                Text('TOP', style: Theme.of(context).textTheme.bodySmall),
                const SizedBox(height: 8),
                getFrameworkIcon(topFramework, size: 32),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegend(List<MapEntry<String, int>> entries) {
    return Column(
      children: entries.map((entry) {
        final percentage = (entry.value / widget.apps.length * 100)
            .toStringAsFixed(1);
        final color = PixelTheme.getFrameworkColor(entry.key);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: color,
                  border: Border.all(color: Colors.white, width: 1),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.key.toUpperCase(),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
              Text(
                '${entry.value} ($percentage%)',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _PieChartWidget extends StatefulWidget {
  final List<MapEntry<String, int>> entries;
  final int totalApps;

  const _PieChartWidget({required this.entries, required this.totalApps});

  @override
  State<_PieChartWidget> createState() => _PieChartWidgetState();
}

class _PieChartWidgetState extends State<_PieChartWidget> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    return PieChart(
      duration: Duration.zero,
      PieChartData(
        pieTouchData: PieTouchData(
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            setState(() {
              if (!event.isInterestedForInteractions ||
                  pieTouchResponse == null ||
                  pieTouchResponse.touchedSection == null) {
                _touchedIndex = -1;
                return;
              }
              _touchedIndex =
                  pieTouchResponse.touchedSection!.touchedSectionIndex;
            });
          },
        ),
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: _showingSections(),
      ),
    );
  }

  List<PieChartSectionData> _showingSections() {
    return widget.entries.asMap().entries.map((entry) {
      final isTouched = entry.key == _touchedIndex;
      final fontSize = isTouched ? 20.0 : 14.0;
      final radius = isTouched ? 70.0 : 60.0;
      final widgetCount = entry.value.value;
      final percentage = (widgetCount / widget.totalApps * 100).toStringAsFixed(
        1,
      );

      return PieChartSectionData(
        color: PixelTheme.getFrameworkColor(entry.value.key),
        value: widgetCount.toDouble(),
        title: isTouched ? '$percentage%' : '',
        radius: radius,
        titleStyle: Theme.of(context).textTheme.bodySmall?.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      );
    }).toList();
  }
}
