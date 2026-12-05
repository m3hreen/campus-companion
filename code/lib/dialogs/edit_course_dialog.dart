import 'package:flutter/material.dart';

// A popup dialog that lets the user rename an existing course.
// Returns the new course name, or null if cancelled.
// It is Stateful because the error message can change while it is open.
class EditCourseDialog extends StatefulWidget {
  const EditCourseDialog({
    super.key,
    required this.courses,
    required this.course,
  });

  // All existing courses, used to check for duplicate names.
  final List<String> courses;

  // The current name of the course being edited.
  final String course;

  // Creates the State object that holds this dialog's changing data.
  @override
  State<EditCourseDialog> createState() => _EditCourseDialogState();
}

class _EditCourseDialogState extends State<EditCourseDialog> {
  // Reads and sets the text inside the TextField.
  final TextEditingController _controller = TextEditingController();

  // The error shown under the TextField. Null means there is no error.
  String? _error;

  // Runs once, when the dialog is first created.
  @override
  void initState() {
    super.initState();

    // Pre-fill the TextField with the current course name.
    _controller.text = widget.course;
  }

  // Runs when the dialog is removed from the screen.
  @override
  void dispose() {
    // Free the memory used by the controller.
    _controller.dispose();
    super.dispose();
  }

  // Checks the new name and closes the dialog if it is valid.
  void _save() {
    // trim() removes extra spaces from the start and end.
    final String name = _controller.text.trim();

    // Don't allow an empty name.
    if (name.isEmpty) {
      // setState rebuilds the dialog so the error appears.
      setState(() {
        _error = 'Enter a course name';
      });

      // Stop here and keep the dialog open.
      return;
    }

    // Don't allow two courses with the same name.
    for (final String course in widget.courses) {
      // Skip the course being edited, so its capitalization can be changed.
      // toLowerCase() makes the comparison ignore capital letters.
      if (course != widget.course &&
          course.toLowerCase() == name.toLowerCase()) {
        setState(() {
          _error = 'This course already exists';
        });
        return;
      }
    }

    // Close the dialog and send the new name back to MainScreen.
    Navigator.pop(context, name);
  }

  // Builds what the user sees.
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit course'),

      // The input box for the course name.
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: 'Course name',

          // Shows the error message, if there is one.
          errorText: _error,
        ),
      ),

      // The buttons at the bottom of the dialog.
      actions: [
        // Cancel closes the dialog without returning a name.
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),

        // Save validates the name before closing.
        FilledButton(
          onPressed: _save,
          child: const Text('Save'),
        ),
      ],
    );
  }
}