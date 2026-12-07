import 'package:flutter/material.dart';

import '../models/assignment.dart';
import '../widgets/assignment_card.dart';
import '../widgets/daily_goal_card.dart';
import '../widgets/quick_action_card.dart';
import '../widgets/section_title.dart';
import '../widgets/weather_card.dart';
import '../l10n/app_localizations.dart';

// Shows the study goal and assignments that MainScreen passes in.
class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.assignments,
    required this.studiedSeconds,
    required this.goalMinutes,
    required this.onAddAssignment,
    required this.onOpenAcademics,
    required this.onOpenStudy,
    required this.onToggleAssignment,
  });

  final List<Assignment> assignments;
  final int studiedSeconds;
  final int goalMinutes;

  // MainScreen handles these actions when the user taps something on Home.
  final VoidCallback onAddAssignment;
  final VoidCallback onOpenAcademics;
  final VoidCallback onOpenStudy;
  final ValueChanged<Assignment> onToggleAssignment;

  // Builds the home dashboard with study goals, quick actions and assignment progress.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final int completedCount = assignments
        .where((assignment) => assignment.isCompleted)
        .length;
    final int totalCount = assignments.length;

    // Use a new list so sorting here doesn't change the shared list.
    final List<Assignment> upcomingAssignments = assignments
        .where((assignment) => !assignment.isCompleted)
        .toList();
    upcomingAssignments.sort(
      (first, second) => first.dueDate.compareTo(second.dueDate),
    );

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(
          l10n.welcomeBack,
          style: const TextStyle(fontSize: 27, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 5),
        Text(
          l10n.homeSubtitle,
          style: TextStyle(fontSize: 14, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 25),
        DailyGoalCard(studiedSeconds: studiedSeconds, goalMinutes: goalMinutes),
        const SizedBox(height: 20),
        SectionTitle(title: l10n.quickActions),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: QuickActionCard(
                icon: Icons.add_task,
                title: l10n.addAssignment,
                onTap: onAddAssignment,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: QuickActionCard(
                icon: Icons.play_circle_outline,
                title: l10n.startStudying,
                onTap: onOpenStudy,
              ),
            ),
          ],
        ),
        const SizedBox(height: 25),
        SectionTitle(title: l10n.assignmentProgress),
        const SizedBox(height: 12),
        _buildProgressCard(l10n, colors, completedCount, totalCount),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: SectionTitle(title: l10n.upcomingAssignments),
            ),
            TextButton(
              onPressed: onOpenAcademics,
              child: Text(l10n.viewAll),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (upcomingAssignments.isEmpty)
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Text(
                l10n.noUpcomingAssignments,
                textAlign: TextAlign.center,
              ),
            ),
          ),

        // Keep the dashboard short by showing only the first four.
        for (final Assignment assignment in upcomingAssignments.take(4))
          AssignmentCard(
            assignment: assignment,
            onToggle: () => onToggleAssignment(assignment),
          ),

        const SizedBox(height: 25),
        SectionTitle(title: l10n.localWeather),
        const SizedBox(height: 12),
        const WeatherCard(),
        const SizedBox(height: 20),
      ],
    );
  }

  // Builds the assignment progress card using the completed and total assignment counts.
  Widget _buildProgressCard(
      AppLocalizations l10n,
      ColorScheme colors,
      int completedCount,
      int totalCount,
  ) {
    // Show 0% when the list is empty so we don't divide by zero.
    final double progress = totalCount == 0 ? 0.0 : completedCount / totalCount;
    final int percentCompleted = (progress * 100).round();

    return Card(
      elevation: 0,
      color: colors.surface,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.completedAssignments,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  '$completedCount / $totalCount',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 15),
            LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              borderRadius: BorderRadius.circular(10),
              backgroundColor: colors.surfaceContainerHighest,
              color: const Color(0xFF397D78),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.percentCompleted(percentCompleted),
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}