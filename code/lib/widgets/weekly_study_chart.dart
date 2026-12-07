
import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

// Displays the user's study time across seven days using a custom bar chart.
class WeeklyStudyChart extends StatelessWidget {
  // Receive the dates and corresponding study durations from the parent widget.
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
    // Separate the full minutes from any remaining seconds.
    final int minutes = seconds ~/ 60;
    final int remaining = seconds % 60;

    // Display only seconds when the duration is less than one minute.
    if (minutes == 0) return '${remaining}s';

    // Display only minutes when there are no remaining seconds.
    if (remaining == 0) return '${minutes}m';

    // Include both minutes and seconds when necessary.
    return '${minutes}m ${remaining}s';
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final l10n = AppLocalizations.of(context)!;
=======
    // Retrieve theme information for consistent chart styling.
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    // Use matching entries from both lists.
    // Prevent accessing an index that exists in one list but not the other.
    final int count = math.min(dates.length, seconds.length);

    // Calculate the total study time across the displayed days.
    final int totalSeconds = seconds
        .take(count)
        .fold<int>(0, (sum, value) => sum + value);

    // Calculate the average study time per displayed day in minutes.
    final double averageMinutes = count == 0 ? 0 : totalSeconds / 60 / count;

    // Find the highest daily study duration to determine the chart scale.
    final int peak = seconds
        .take(count)
        .fold<int>(0, (largest, value) => value > largest ? value : largest);

    // Set the vertical scale using the highest study duration.
    // A minimum ceiling of one prevents division by zero when all values are zero.
    final double ceiling = math.max(1, (peak / 60).ceil()).toDouble();

    // Retrieve today's date to highlight the current day's bar and label.
    final DateTime today = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Display the total study time and average daily study time.
        // Weekly statistics.
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Show the combined study duration for the displayed week.
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
        Text(l10n.weeklyTotal, style: theme.textTheme.bodySmall),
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
                Text(l10n.dailyAverage, style: theme.textTheme.bodySmall),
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
        // Set the chart height and organize its bars and date labels vertically.
        SizedBox(
          height: 190,
          child: Column(
            children: [
              // Use the remaining available height for the actual bar chart.
              Expanded(
                child: Stack(
                  children: [
                    // Horizontal reference lines.
                    // Divide the chart into sections to make bar heights easier to compare.
                    Positioned.fill(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: List.generate(
                          4,
                          (_) => Divider(
                            height: 1,
                            color: colors.outlineVariant.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                    ),

                    // Individual daily bars.
                    // Generate one bar for each matching date and study duration.
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: List.generate(count, (index) {
                        // Check whether the current bar represents today's date.
                        final bool isToday = DateUtils.isSameDay(
                          dates[index],
                          today,
                        );

                        // Convert the daily study duration into a height fraction.
                        // Clamp the result so the bar stays within the chart boundaries.
                        final double fraction =
                            ((seconds[index] / 60) / ceiling)
                                .clamp(0.0, 1.0)
                                .toDouble();

                        // Highlight today's bar using the primary theme colour.
                        final Color barColor = isToday
                            ? colors.primary
                            : colors.secondaryContainer;

                        // Give each day an equal amount of horizontal chart space.
                        return Expanded(
                          child: Semantics(
                            // Provide the date and exact study duration for accessibility.
                            label:
                                '${dates[index].day}/${dates[index].month}: '
                                    '${seconds[index] ~/ 60} min '
                                    '${seconds[index] % 60} s',
                            child: Tooltip(
                              // Show the exact study duration when the bar is hovered over or tapped.
                              message: _duration(seconds[index]),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    // Align each bar with the bottom of the chart.
                                    Expanded(
                                      child: Align(
                                        alignment: Alignment.bottomCenter,

                                        // Scale the bar height according to its daily study time.
                                        child: FractionallySizedBox(
                                          heightFactor: fraction,
                                          widthFactor: 1,
                                          child: DecoratedBox(
                                            // Apply rounded top corners and the appropriate bar colour.
                                            decoration: BoxDecoration(
                                              color: barColor,
                                              borderRadius:
                                                  const BorderRadius.only(
                                                    topLeft: Radius.circular(8),
                                                    topRight: Radius.circular(
                                                      8,
                                                    ),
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
              // Generate labels underneath the corresponding daily bars.
              Row(
                children: List.generate(count, (index) {
                  // Highlight today's label to match its bar.
                  final bool isToday = DateUtils.isSameDay(dates[index], today);

<<<<<<< HEAD
                  final List<String> days =
                  Localizations.localeOf(context).languageCode == 'fr'
                      ? const ['Lun', 'Mar', 'Mer', 'Jeu', 'Ven', 'Sam', 'Dim']
                      : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
=======
                  // Map Dart's weekday numbers to their abbreviated names.
                  const List<String> days = [
                    'Mon',
                    'Tue',
                    'Wed',
                    'Thu',
                    'Fri',
                    'Sat',
                    'Sun',
                  ];
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece

                  return Expanded(
                    child: Column(
                      children: [
                        // Display the abbreviated weekday name.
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

                        // Display the day of the month beneath the weekday.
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