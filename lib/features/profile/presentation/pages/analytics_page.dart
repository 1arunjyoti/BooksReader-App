import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../domain/repositories/profile_repository.dart';
import '../providers/profile_provider.dart';
import '../widgets/app_drawer.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(analyticsProvider);
    final notifier = ref.read(analyticsProvider.notifier);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Analytics',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => notifier.loadSessions(),
          ),
        ],
        centerTitle: true,
      ),
      drawer: const AppDrawer(),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : state.error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                    const SizedBox(height: 16),
                    Text(
                      'Failed to load analytics',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.titleMedium?.color,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.error!,
                      style: GoogleFonts.inter(
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                        fontSize: 14,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () => notifier.loadSessions(),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Time Range Selector
                  Center(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      padding: const EdgeInsets.all(4),
                      child: SegmentedButton<TimeRange>(
                        style: ButtonStyle(
                          backgroundColor:
                              WidgetStateProperty.resolveWith<Color>((
                                Set<WidgetState> states,
                              ) {
                                if (states.contains(WidgetState.selected)) {
                                  return Theme.of(context).colorScheme.primary;
                                }
                                return Colors.transparent;
                              }),
                          elevation: WidgetStateProperty.resolveWith<double>((
                            Set<WidgetState> states,
                          ) {
                            if (states.contains(WidgetState.selected)) {
                              return 2;
                            }
                            return 0;
                          }),
                          shape: WidgetStateProperty.all(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          padding: WidgetStateProperty.all(EdgeInsets.zero),
                          visualDensity: VisualDensity.compact,
                          side: WidgetStateProperty.all(BorderSide.none),
                        ),
                        segments: const [
                          ButtonSegment(
                            value: TimeRange.week,
                            label: Text('Week'),
                          ),
                          ButtonSegment(
                            value: TimeRange.month,
                            label: Text('Month'),
                          ),
                          ButtonSegment(
                            value: TimeRange.year,
                            label: Text('Year'),
                          ),
                          ButtonSegment(
                            value: TimeRange.all,
                            label: Text('All'),
                          ),
                        ],
                        selected: {state.timeRange},
                        onSelectionChanged: (Set<TimeRange> newSelection) {
                          notifier.setTimeRange(newSelection.first);
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Stats Grid
                  GridView.count(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    childAspectRatio: 1.5,
                    children: [
                      _buildStatCard(
                        context,
                        'Books Finished',
                        state.booksFinished.toString(),
                        '${state.booksReading} currently reading',
                        Icons.menu_book_rounded,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        context,
                        'Reading Time',
                        '${(state.totalReadingTime / 3600).toStringAsFixed(1)}h',
                        '${state.sessionsCount} reading sessions',
                        Icons.timer_rounded,
                        Colors.purple,
                      ),
                      _buildStatCard(
                        context,
                        'Pages Read',
                        state.totalPagesRead.toString(),
                        '~${state.readingSpeed.toStringAsFixed(1)} pages/hour',
                        Icons.trending_up_rounded,
                        Colors.green,
                      ),
                      _buildStatCard(
                        context,
                        'Current Streak',
                        state.currentStreak.toString(),
                        '${state.currentStreak} days in a row',
                        Icons.local_fire_department_rounded,
                        Colors.orange,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Charts
                  // Daily Reading Time Chart
                  _buildChartContainer(
                    context,
                    'Daily Reading Time',
                    'Minutes spent reading per day',
                    Icons.bar_chart,
                    Colors.blue,
                    LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 30,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Theme.of(
                                context,
                              ).dividerColor.withValues(alpha: 0.5),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 1,
                              getTitlesWidget: (value, meta) =>
                                  _getBottomTitle(value, state),
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              interval: 30,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toInt().toString(),
                                  style: GoogleFonts.inter(
                                    color: Colors.grey[600],
                                    fontSize: 10,
                                  ),
                                );
                              },
                              reservedSize: 30,
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: (state.sessions.length - 1).toDouble(),
                        minY: 0,
                        lineBarsData: [
                          LineChartBarData(
                            spots: state.sessions.asMap().entries.map((e) {
                              return FlSpot(
                                e.key.toDouble(),
                                (e.value.durationSeconds / 60),
                              );
                            }).toList(),
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: false),
                            belowBarData: BarAreaData(
                              show: true,
                              color: Colors.blue.withValues(alpha: 0.2),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Pages Per Day Chart
                  _buildChartContainer(
                    context,
                    'Pages Per Day',
                    'Number of pages read daily',
                    Icons.calendar_today,
                    Colors.orange,
                    BarChart(
                      BarChartData(
                        alignment: BarChartAlignment.spaceAround,
                        maxY: _getMaxY(state),
                        barTouchData: BarTouchData(
                          enabled: true,
                          touchTooltipData: BarTouchTooltipData(
                            tooltipBgColor: Colors.blueGrey,
                            getTooltipItem: (group, groupIndex, rod, rodIndex) {
                              return BarTooltipItem(
                                '${rod.toY.toInt()} pages',
                                const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              );
                            },
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                return _getBottomTitle(value, state);
                              },
                              reservedSize: 30,
                            ),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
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
                          drawHorizontalLine: true,
                          horizontalInterval: _getMaxY(state) / 4,
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: Theme.of(context).dividerColor,
                              strokeWidth: 1,
                              dashArray: const [6, 6],
                            );
                          },
                        ),
                        borderData: FlBorderData(show: false),
                        barGroups: state.sessions.asMap().entries.map((entry) {
                          return BarChartGroupData(
                            x: entry.key,
                            barRods: [
                              BarChartRodData(
                                toY: entry.value.pagesRead.toDouble(),
                                color: Colors.orange,
                                width: 12,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(4),
                                ),
                              ),
                            ],
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Reading Activity Overview Chart
                  _buildChartContainer(
                    context,
                    'Reading Activity Overview',
                    'Combined view of reading time and pages',
                    Icons.show_chart,
                    Colors.purple,
                    LineChart(
                      LineChartData(
                        gridData: FlGridData(show: false),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toInt().toString(),
                                  style: GoogleFonts.inter(
                                    color: Colors.green,
                                    fontSize: 10,
                                  ),
                                );
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              interval: 1,
                              getTitlesWidget: (value, meta) =>
                                  _getBottomTitle(value, state),
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              getTitlesWidget: (value, meta) {
                                return Text(
                                  value.toInt().toString(),
                                  style: GoogleFonts.inter(
                                    color: Colors.blue,
                                    fontSize: 10,
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: (state.sessions.length - 1).toDouble(),
                        lineBarsData: [
                          // Minutes Line
                          LineChartBarData(
                            spots: state.sessions.asMap().entries.map((e) {
                              return FlSpot(
                                e.key.toDouble(),
                                (e.value.durationSeconds / 60),
                              );
                            }).toList(),
                            isCurved: true,
                            color: Colors.blue,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: true),
                          ),
                          // Pages Line
                          LineChartBarData(
                            spots: state.sessions.asMap().entries.map((e) {
                              return FlSpot(
                                e.key.toDouble(),
                                e.value.pagesRead.toDouble(),
                              );
                            }).toList(),
                            isCurved: true,
                            color: Colors.green,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  double _getMaxY(AnalyticsState state) {
    if (state.sessions.isEmpty) return 100;
    final maxPages = state.sessions
        .map((s) => s.pagesRead)
        .reduce((a, b) => a > b ? a : b);
    return (maxPages * 1.2).ceilToDouble();
  }

  Widget _getBottomTitle(double value, AnalyticsState state) {
    // Note: BuildContext is not available here, so we'll keep the style static
    final style = GoogleFonts.inter(
      color: Colors.grey[600],
      fontWeight: FontWeight.w500,
      fontSize: 10,
    );

    String text = '';
    final index = value.toInt();

    if (index >= 0 && index < state.sessions.length) {
      final session = state.sessions[index];

      switch (state.timeRange) {
        case TimeRange.week:
          // Format: Mon
          const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
          if (session.date.weekday >= 1 && session.date.weekday <= 7) {
            text = days[session.date.weekday - 1];
          }
          break;
        case TimeRange.month:
          // Format: 1, 5, 10...
          if (index % 5 == 0) {
            text = '${session.date.day}';
          }
          break;
        case TimeRange.year:
          // Format: Jan
          const months = [
            'Jan',
            'Feb',
            'Mar',
            'Apr',
            'May',
            'Jun',
            'Jul',
            'Aug',
            'Sep',
            'Oct',
            'Nov',
            'Dec',
          ];
          if (session.date.month >= 1 && session.date.month <= 12) {
            text = months[session.date.month - 1];
          }
          break;
        case TimeRange.all:
          // Format: 1, 5, 10...
          if (index % 5 == 0) {
            text = '${session.date.day}';
          }
          break;
      }
    }

    return SideTitleWidget(
      axisSide: AxisSide.bottom,
      space: 8,
      child: Text(text, style: style),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String value,
    String subtext,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: GoogleFonts.inter(
                  color: Theme.of(context).textTheme.bodySmall?.color,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.headlineSmall?.color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtext,
            style: GoogleFonts.inter(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartContainer(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color iconColor,
    Widget chart,
  ) {
    return Container(
      height: 350,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, color: iconColor, size: 20),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Theme.of(context).textTheme.titleMedium?.color,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      color: Theme.of(context).textTheme.bodySmall?.color,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(child: chart),
        ],
      ),
    );
  }
}
