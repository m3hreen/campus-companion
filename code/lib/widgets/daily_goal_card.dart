// Home and Study receive the same saved time and goal from MainScreen.

import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

// Home and Study receive the same saved time and goal from MainScreen.

// Displays the user's daily study progress toward their saved goal.
class DailyGoalCard extends StatelessWidget {
  // Receive the total study time and daily goal from the parent widget.
  const DailyGoalCard({
    super.key,
    required this.studiedSeconds,
    required this.goalMinutes,
  });

  // Total number of seconds studied during the day.
  final int studiedSeconds;

  // Daily study target expressed in minutes.
  final int goalMinutes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    // Calculate progress as a value between 0.0 and 1.0.
    // Clamp prevents the progress indicator from exceeding its maximum value.
    final double progress =
        (studiedSeconds / (goalMinutes * 60)).clamp(0.0, 1.0).toDouble();

    // Create the coloured card containing the daily study progress.
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF397D78),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Display the goal icon and localized card heading.
          Row(
            children: [
              const Icon(Icons.flag_outlined, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  l10n.dailyStudyGoal,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          // Show the number of minutes studied compared with the daily target.
          Text(
            '${studiedSeconds ~/ 60} / $goalMinutes ${l10n.minutes}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 23,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          // Visually represent how much of the daily study goal is complete.
          LinearProgressIndicator(
            value: progress,
            minHeight: 9,
            color: Colors.white,
            backgroundColor: const Color(0xFF8FB9B5),
            borderRadius: BorderRadius.circular(10),
          ),

          const SizedBox(height: 10),

          // Display a completion message or encouragement.
          Text(
            progress >= 1
                ? l10n.dailyGoalReached
                : l10n.dailyGoalDescription,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}
