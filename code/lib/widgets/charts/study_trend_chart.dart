
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../models/study_session.dart';
import '../../l10n/app_localizations.dart';

// Displays a line chart showing daily study activity over a week or month.
class StudyTrendChart extends StatefulWidget {
  // Creates the chart with the saved study sessions to display.
  const StudyTrendChart({
    super.key,
    required this.sessions,
  });

  final List<StudySession> sessions;

  // Creates the State object that manages the selected chart period.
  @override
  State<StudyTrendChart> createState() => _StudyTrendChartState();
}

class _StudyTrendChartState extends State<StudyTrendChart> {
  bool _showMonth = false;

  // Formats a date as month/day for chart labels and tooltips.
  String _formatDate(DateTime date) {
    final isFrench =
        Localizations.localeOf(context).languageCode == 'fr';

    return isFrench
        ? '${date.day}/${date.month}'
        : '${date.month}/${date.day}';
  }

  // Builds the study trends chart, time period selector, and summary statistics.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final DateTime now = DateTime.now();
    final DateTime today = DateTime(now.year, now.month, now.day);

    final int numberOfDays = _showMonth ? 30 : 7;

    final List<DateTime> dates = List.generate(
      numberOfDays,
          (index) => today.subtract(
        Duration(days: numberOfDays - 1 - index),
      ),
    );

    final List<int> dailySeconds = dates.map((date) {
      int total = 0;

      for (final session in widget.sessions) {
        if (DateUtils.isSameDay(session.completedAt, date)) {
          total += session.seconds;
        }
      }

      return total;
    }).toList();

    final List<FlSpot> spots = List.generate(
      dailySeconds.length,
          (index) => FlSpot(
        index.toDouble(),
        dailySeconds[index] / 60,
      ),
    );

    final int totalSeconds = dailySeconds.fold<int>(
      0,
          (sum, value) => sum + value,
    );

    final double maxMinutes = dailySeconds.fold<double>(
      0,
          (largest, value) =>
      value / 60 > largest ? value / 60 : largest,
    );

    final double chartMaxY = maxMinutes == 0
        ? 60
        : ((maxMinutes / 30).ceil() * 30).toDouble();

    final double averageMinutes =
        totalSeconds / 60 / numberOfDays;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.studyTrends,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              l10n.trendDescription,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 16),

            // Select the time period.
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(l10n.week),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(l10n.month),
                ),
              ],
              selected: {_showMonth},
              onSelectionChanged: (selection) {
                setState(() {
                  _showMonth = selection.first;
                });
              },
            ),

            const SizedBox(height: 20),

            // Summary statistics.
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.totalStudyTime,
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      '${totalSeconds ~/ 3600}h ${(totalSeconds % 3600) ~/ 60}m',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      l10n.dailyAverage,
                      style: theme.textTheme.bodySmall,
                    ),
                    Text(
                      '${averageMinutes.toStringAsFixed(1)} min',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Line chart.
            SizedBox(
              height: 200,
              child: LineChart(
                LineChartData(
                  minX: 0,
                  maxX: (numberOfDays - 1).toDouble(),
                  minY: 0,
                  maxY: chartMaxY,

                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: chartMaxY / 4,
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: colors.outlineVariant.withValues(
                          alpha: 0.5,
                        ),
                        strokeWidth: 1,
                      );
                    },
                  ),

                  borderData: FlBorderData(show: false),

                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),

                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 38,
                        interval: chartMaxY / 4,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            '${value.toInt()}',
                            style: theme.textTheme.labelSmall,
                          );
                        },
                      ),
                    ),

                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        interval: _showMonth ? 5 : 1,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final int index = value.toInt();

                          if (index < 0 || index >= dates.length) {
                            return const SizedBox.shrink();
                          }

                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              _showMonth
                                  ? _formatDate(dates[index])
                                  : (Localizations.localeOf(context).languageCode == 'fr'
                                  ? ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim']
                                  : ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                              )[dates[index].weekday - 1],
                              style: theme.textTheme.labelSmall,
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipItems: (spots) {
                        return spots.map((spot) {
                          final int index = spot.x.toInt();

                          return LineTooltipItem(
                            '${_formatDate(dates[index])}\n'
                                '${spot.y.toStringAsFixed(1)} min',
                            TextStyle(
                              color: colors.onInverseSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),

                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: colors.primary,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, bar, index) {
                          return FlDotCirclePainter(
                            radius: 3,
                            color: colors.primary,
                            strokeWidth: 2,
                            strokeColor: colors.surface,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: colors.primary.withValues(
                          alpha: 0.12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 12),

            Text(
              l10n.studyDurationMinutes,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}