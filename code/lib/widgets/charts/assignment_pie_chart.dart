
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../l10n/app_localizations.dart';

// Displays assignment completion progress using a pie chart and legend.
class AssignmentPieChart extends StatelessWidget {
  // Creates the chart with the completed and remaining assignment counts.
  const AssignmentPieChart({
    super.key,
    required this.completed,
    required this.remaining,
  });

  final int completed;
  final int remaining;

  // Builds the pie chart, completion percentage, and assignment legend.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;

    final int total = completed + remaining;

    if (total == 0) {
      return Card(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Center(
            child: Text(l10n.noAssignments),
          ),
        ),
      );
    }

    final double percentage = completed / total * 100;

    final List<PieChartSectionData> sections = [
      PieChartSectionData(
        value: completed.toDouble(),
        color: colors.primary,
        radius: 22,
        showTitle: false,
      ),
      if (remaining > 0)
        PieChartSectionData(
          value: remaining.toDouble(),
          color: colors.secondaryContainer,
          radius: 22,
          showTitle: false,
        ),
    ];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.assignmentProgressChart,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 160,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        PieChart(
                          PieChartData(
                            sections: sections,
                            centerSpaceRadius: 52,
                            sectionsSpace: 3,
                            startDegreeOffset: -90,
                          ),
                        ),

                        Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${percentage.round()}%',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: colors.primary,
                              ),
                            ),
                            Text(
                              l10n.completed,
                              style: theme.textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 20),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLegend(
                        context,
                        l10n.completed,
                        completed,
                        colors.primary,
                      ),
                      const SizedBox(height: 20),
                      _buildLegend(
                        context,
                        l10n.remaining,
                        remaining,
                        colors.secondaryContainer,
                      ),
                      const SizedBox(height: 20),
                      Text(
                        '$total ${l10n.assignmentsTotal}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Builds a legend row showing a category, its color, and its assignment count.
  Widget _buildLegend(
      BuildContext context,
      String label,
      int count,
      Color color,
      ) {
    final ThemeData theme = Theme.of(context);

    return Row(
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium,
          ),
        ),
        Text(
          '$count',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}