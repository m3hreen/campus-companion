import 'package:flutter/material.dart';

// A popup dialog that lets the user rename a scanned note.
// Returns the new title, or null if cancelled.
class EditNoteDialog extends StatefulWidget {
  // Creates the dialog and receives the note's current title.
  const EditNoteDialog({super.key, required this.title});

  // The current title of the note being renamed.
  final String title;

  // Creates the State object that holds this dialog's changing data.
  @override
  State<EditNoteDialog> createState() => _EditNoteDialogState();
}

class _EditNoteDialogState extends State<EditNoteDialog> {
  // Controls the text entered in the title TextField.
  final TextEditingController _controller = TextEditingController();

  // The error shown under the TextField. Null means there is no error.
  String? _error;

  // Runs once, when the dialog is first created.
  @override
  void initState() {
    super.initState();

    // Pre-fill the TextField with the current title.
    _controller.text = widget.title;
  }

  // Runs when the dialog is removed from the screen.
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Checks the new title and closes the dialog if it is valid.
  void _save() {
    final String title = _controller.text.trim();

    // Don't allow an empty title.
    if (title.isEmpty) {
      setState(() {
        _error = 'Enter a title';
      });
      return;
    }

    // Close the dialog and send the new title back.
    Navigator.pop(context, title);
  }

  // Builds what the user sees.
  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Rename note'),
      content: TextField(
        controller: _controller,
        maxLength: 80,
        decoration: InputDecoration(labelText: 'Title', errorText: _error),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save')),
      ],
    );
  }
}