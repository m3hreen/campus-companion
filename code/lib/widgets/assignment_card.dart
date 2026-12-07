// Display one assignment and report checkbox changes through a callback.

import 'package:flutter/material.dart';
import '../models/assignment.dart';
import '../l10n/app_localizations.dart';

// A reusable card that displays assignment details and completion status.
class AssignmentCard extends StatelessWidget {

  // The assignment whose information should appear in the card.
  final Assignment assignment;

  // Callback triggered when the user changes the completion checkbox.
  final VoidCallback onToggle;

  // Receive the assignment and callback from the parent widget.
  const AssignmentCard({
    super.key,
    required this.assignment,
    required this.onToggle,
  });

  // Convert a DateTime into a simple day/month/year format.
  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
<<<<<<< HEAD
    final l10n = AppLocalizations.of(context)!;
=======

    // Build the assignment card using the app's current theme.
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,

      // Add spacing between assignment cards.
      margin: const EdgeInsets.only(bottom: 10),

      child: Padding(
        padding: const EdgeInsets.all(14),

        // Arrange the checkbox and assignment information horizontally.
        child: Row(
          children: [

            // Allow the user to mark the assignment as completed or incomplete.
            Checkbox(
              value: assignment.isCompleted,
              onChanged: (_) => onToggle(),
              activeColor: const Color(0xFF397D78),
            ),

            const SizedBox(width: 8),

            // Use the remaining space to display the assignment details.
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [

                  // Display the assignment title and strike it through when completed.
                  Text(
                    assignment.title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      decoration: assignment.isCompleted
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Show the course associated with the assignment.
                  Text(
                    assignment.course,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),

                  const SizedBox(height: 5),

                  // Display the assignment's due date with a calendar icon.
                  Row(
                    children: [

                      Icon(
                        Icons.calendar_today,
                        size: 13,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),

                      const SizedBox(width: 5),

                      // Format the due date before displaying it.
                      Text(
                        l10n.due(formatDate(assignment.dueDate)),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
