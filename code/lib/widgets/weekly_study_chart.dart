// Seven vertical bars, a shared minutes scale, and exact-value tooltips.
// No chart dependency: layout widgets keep the chart easy to explain and theme.

import 'dart:math' as math;
import 'package:flutter/material.dart';

class WeeklyStudyChart extends StatelessWidget {
  const WeeklyStudyChart({super.key, required this.dates, required this.seconds,});

  final List<DateTime> dates;
  final List<int> seconds;

  String _minutes(int value) {
    if (value == 0) return '0';
    if (value % 60 == 0) return '${value ~/ 60}';
    return (value / 60).toStringAsFixed(1);
  }

  String _duration(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remaining = seconds % 60;

    if (minutes == 0) return '${remaining}s';
    if (remaining == 0) return '${minutes}m';
    return '${minutes}m ${remaining}s';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    // Use matching entries from both lists.
    final int count = math.min(dates.length, seconds.length);

    final int totalSeconds = seconds
        .take(count)
        .fold<int>(0, (sum, value) => sum + value);

    final double averageMinutes =
    count == 0 ? 0 : totalSeconds / 60 / count;

    final int peak = seconds
        .take(count)
        .fold<int>(0, (largest, value) =>
    value > largest ? value : largest);

    final double ceiling =
    math.max(1, (peak / 60).ceil()).toDouble();

    final DateTime today = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Weekly statistics.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Weekly total',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  _duration(totalSeconds),
                  style: theme.textTheme.titleLarge?.copyWith(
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
                  'Daily average',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 4),
                Text(
                  '${averageMinutes.toStringAsFixed(1)} min',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 24),

        Text(
          'Minutes studied',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 12),

        // Bar chart.
        SizedBox(
          height: 190,
          child: Column(
            children: [
              Expanded(
                child: Stack(
                  children: [
                    // Horizontal reference lines.
                    Positioned.fill(
                      child: Column(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          4,
                              (_) => Divider(
                            height: 1,
                            color: colors.outlineVariant.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Individual daily bars.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: List.generate(count, (index) {
                        final bool isToday =
                        DateUtils.isSameDay(dates[index], today);

                        final double fraction =
                        ((seconds[index] / 60) / ceiling)
                            .clamp(0.0, 1.0)
                            .toDouble();

                        final Color barColor = isToday
                            ? colors.primary
                            : colors.secondaryContainer;

                        final Color textColor = isToday
                            ? colors.onPrimary
                            : colors.onSecondaryContainer;

                        return Expanded(
                          child: Semantics(
                            label:
                            '${dates[index].day}/${dates[index].month}: '
                                '${seconds[index] ~/ 60} minutes '
                                '${seconds[index] % 60} seconds',
                            child: Tooltip(
                              message: _duration(seconds[index]),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.bottomCenter,
                                        child: FractionallySizedBox(
                                          heightFactor: fraction,
                                          widthFactor: 1,
                                          child: DecoratedBox(
                                            decoration: BoxDecoration(
                                              color: barColor,
                                              borderRadius:
                                              const BorderRadius.only(
                                                topLeft: Radius.circular(8),
                                                topRight: Radius.circular(8),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 8),

              // Day and date labels.
              Row(
                children: List.generate(count, (index) {
                  final bool isToday =
                  DateUtils.isSameDay(dates[index], today);

                  const List<String> days = [
                    'Mon', 'Tue', 'Wed', 'Thu',
                    'Fri', 'Sat', 'Sun',
                  ];

                  return Expanded(
                    child: Column(
                      children: [
                        Text(
                          days[dates[index].weekday - 1],
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: isToday
                                ? colors.primary
                                : colors.onSurfaceVariant,
                            fontWeight: isToday
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                        Text(
                          '${dates[index].day}',
                          style: theme.textTheme.labelSmall,
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
