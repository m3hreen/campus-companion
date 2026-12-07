// Reusable dashboard section heading.

import 'package:flutter/material.dart';

// Displays a consistently styled heading for dashboard sections.
class SectionTitle extends StatelessWidget {

  // Text displayed as the section heading.
  final String title;

  // Receive the heading text from the parent widget.
  const SectionTitle({
    super.key,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {

    // Display the title using a bold, slightly larger font.
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
