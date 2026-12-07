
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

// Displays the user's study time across seven days using a custom bar chart.
class WeeklyStudyChart extends StatelessWidget {
  const WeeklyStudyChart({
    super.key,
    required this.dates,
    required this.seconds,
  });

  // Dates represented by the bars in the weekly chart.
  final List<DateTime> dates;

  // Total study time in seconds for each corresponding date.
  final List<int> seconds;

  // Convert a duration in seconds into a readable minutes and seconds format.
  String _duration(int seconds) {
    final int minutes = seconds ~/ 60;
    final int remaining = seconds % 60;

    if (minutes == 0) return '${remaining}s';
    if (remaining == 0) return '${minutes}m';

    return '${minutes}m ${remaining}s';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Retrieve theme information for consistent chart styling.
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    // Use matching entries from both lists.
    final int count = math.min(dates.length, seconds.length);

    // Calculate the total study time across the displayed days.
    final int totalSeconds = seconds
        .take(count)
        .fold<int>(0, (sum, value) => sum + value);

    // Calculate the average study time per displayed day in minutes.
    final double averageMinutes =
        count == 0 ? 0 : totalSeconds / 60 / count;

    // Find the highest daily study duration to determine the chart scale.
    final int peak = seconds
        .take(count)
        .fold<int>(0, (largest, value) => value > largest ? value : largest);

    // Prevent division by zero when all values are zero.
    final double ceiling = math.max(1, (peak / 60).ceil()).toDouble();

    // Retrieve today's date to highlight the current day's bar and label.
    final DateTime today = DateTime.now();

    // Select weekday abbreviations based on the current language.
    final List<String> days =
        Localizations.localeOf(context).languageCode == 'fr'
            ? const ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim']
            : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Display the total study time and average daily study time.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.weeklyTotal,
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

            // Show the average number of minutes studied per day.
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  l10n.dailyAverage,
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

        // Identify the unit used to measure the bar heights.
        Text(
          l10n.minutesStudied,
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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

                    // Generate one bar for each matching date and duration.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: List.generate(count, (index) {
                        final bool isToday = DateUtils.isSameDay(
                          dates[index],
                          today,
                        );

                        // Calculate the bar height relative to the weekly peak.
                        final double fraction =
                            ((seconds[index] / 60) / ceiling)
                                .clamp(0.0, 1.0)
                                .toDouble();

                        // Highlight today's bar using the primary theme colour.
                        final Color barColor = isToday
                            ? colors.primary
                            : colors.secondaryContainer;

                        return Expanded(
                          child: Semantics(
                            label:
                                '${dates[index].day}/${dates[index].month}: '
                                '${seconds[index] ~/ 60} min '
                                '${seconds[index] % 60} s',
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
                  final bool isToday = DateUtils.isSameDay(
                    dates[index],
                    today,
                  );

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
