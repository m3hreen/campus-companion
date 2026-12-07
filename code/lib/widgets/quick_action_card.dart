// Reusable tappable dashboard action; the parent supplies the action callback.

import 'package:flutter/material.dart';

// Displays a dashboard action with an icon and title that the user can tap.
class QuickActionCard extends StatelessWidget {

  // Icon representing the action.
  final IconData icon;

  // Text label displayed below the icon.
  final String title;

  // Callback that determines what happens when the card is tapped.
  final VoidCallback onTap;

  // Receive the icon, title and tap callback from the parent widget.
  const QuickActionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {

    // Build the card using the app's current surface colour.
    return Card(
      elevation: 0,
      color: Theme.of(context).colorScheme.surface,

      // Make the entire card respond to taps.
      child: InkWell(
        // Keep the tap highlight aligned with the card's rounded corners.
        borderRadius: BorderRadius.circular(12),

        // Execute the action provided by the parent widget.
        onTap: onTap,

        // Add spacing around the icon and title.
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 20,
            horizontal: 10,
          ),

          // Arrange the icon and title vertically.
          child: Column(
            children: [

              // Display the action icon using the app's accent colour.
              Icon(
                icon,
                size: 30,
                color: const Color(0xFF397D78),
              ),

              const SizedBox(height: 10),

              // Display the action title centred beneath the icon.
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
