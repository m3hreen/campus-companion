// Home and Study receive the same saved time and goal from MainScreen.
import 'package:flutter/material.dart';
import '../l10n/app_localizations.dart';

// Displays the user's daily study progress toward their saved goal.
class DailyGoalCard extends StatelessWidget {
  // Receive the total study time and daily goal from the parent widget.
  const DailyGoalCard({super.key, required this.studiedSeconds, required this.goalMinutes});

  // Total number of seconds studied during the day.
  final int studiedSeconds;

  // Daily study target expressed in minutes.
  final int goalMinutes;

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final l10n = AppLocalizations.of(context)!;
=======
    // Calculate progress as a value between 0.0 and 1.0.
    // Clamp prevents the progress indicator from exceeding its maximum value.
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
    final double progress = (studiedSeconds / (goalMinutes * 60)).clamp(0.0, 1.0).toDouble();

    // Create the coloured card containing the daily study progress.
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFF397D78), borderRadius: BorderRadius.circular(18)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
<<<<<<< HEAD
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
        Text('${studiedSeconds ~/ 60} / $goalMinutes ${l10n.minutes}',
=======
        // Display the goal icon and card heading.
        const Row(children: [Icon(Icons.flag_outlined, color: Colors.white), SizedBox(width: 10),
          Text('Daily Study Goal', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 17))]),
        const SizedBox(height: 18),

        // Show the number of minutes studied compared with the daily target.
        Text('${studiedSeconds ~/ 60} / $goalMinutes minutes',
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
          style: const TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),

        // Visually represent how much of the daily study goal has been completed.
        LinearProgressIndicator(value: progress, minHeight: 9, color: Colors.white,
          backgroundColor: const Color(0xFF8FB9B5), borderRadius: BorderRadius.circular(10)),
        const SizedBox(height: 10),
<<<<<<< HEAD
        Text(
            progress >= 1
                ? l10n.dailyGoalReached
                : l10n.dailyGoalDescription,
=======

        // Display a completion message or encouragement based on the current progress.
        Text(progress >= 1 ? 'Daily goal reached!' : 'Every saved study session counts toward your goal.',
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
          style: const TextStyle(color: Colors.white, fontSize: 13)),
      ]),
    );
  }
}
