import 'package:flutter/material.dart';

import '../models/assignment.dart';
import '../l10n/app_localizations.dart';
// Use the same form to add a new assignment or edit an existing one.
class AddAssignmentDialog extends StatefulWidget {
  // Creates the assignment dialog with the available courses and optional existing assignment.
  const AddAssignmentDialog({
    super.key,
    required this.courses,
    this.assignment,
  });

  final List<String> courses;
  final Assignment? assignment;

  // Creates the state object that manages the assignment form.
  @override
  State<AddAssignmentDialog> createState() => _AddAssignmentDialogState();
}

class _AddAssignmentDialogState extends State<AddAssignmentDialog> {
  static const List<String> _priorities = ['Low', 'Medium', 'High'];
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late DateTime _deadline;
  String? _course;
  late String _priority;

  // Initializes the form fields using existing assignment details or default values.
  @override
  void initState() {
    super.initState();

    // Fill in the old values when editing. Use defaults for a new assignment.
    final Assignment? existing = widget.assignment;
    _title = TextEditingController(text: existing?.title ?? '');
    _description = TextEditingController(text: existing?.description ?? '');
    _deadline =
        existing?.dueDate ?? DateTime.now().add(const Duration(days: 7));
    _course = existing?.course;
    _priority = existing?.priority ?? 'Medium';
  }

  // Returns the localized label for the selected priority.
  String _priorityLabel(String priority, AppLocalizations l10n,) {
    switch (priority) {
      case 'Low':
        return l10n.low;
      case 'Medium':
        return l10n.medium;
      case 'High':
        return l10n.high;
      default:
        return priority;
    }
  }

  // Releases the text controllers when the dialog is disposed.
  @override
  void dispose() {
    // Release the text controllers when the dialog closes.
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  // Opens a date picker and updates the assignment deadline's date.
  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime defaultLastDate =
    now.add(const Duration(days: 1825));

    // Keep the current deadline available, even if it's outside the usual range.
    final DateTime earliest =
    _deadline.isBefore(now) ? _deadline : now;

    final DateTime latest =
    _deadline.isAfter(defaultLastDate)
        ? _deadline
        : defaultLastDate;

    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: _deadline,
      firstDate: DateTime(
        earliest.year,
        earliest.month,
        earliest.day,
      ),
      lastDate: latest,
    );

    if (!mounted || date == null) return;

    // Change the day and keep the time the user already chose.
    setState(() {
      _deadline = DateTime(
        date.year,
        date.month,
        date.day,
        _deadline.hour,
        _deadline.minute,
      );
    });
  }

  // Opens a time picker and updates the assignment deadline's time.
  Future<void> _pickTime() async {
    final TimeOfDay? time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_deadline),
    );

    if (!mounted || time == null) return;

    // Change the time and keep the selected day.
    setState(() {
      _deadline = DateTime(
        _deadline.year,
        _deadline.month,
        _deadline.day,
        time.hour,
        time.minute,
      );
    });
  }

  // Validates the form, creates the assignment and returns it to the calling screen.
  void _save() {
    // The form needs both a title and a course before it can be saved.
    if (!_formKey.currentState!.validate()) return;

    final Assignment assignment = Assignment(
      // Keep the same notification ID when editing.
      // New assignments receive an ID automatically.
      id: widget.assignment?.id,
      title: _title.text.trim(),
      course: _course!,
      dueDate: _deadline,
      description: _description.text.trim(),
      priority: _priority,
      isCompleted: widget.assignment?.isCompleted ?? false,
    );
    // Send the finished assignment back so MainScreen can update the list.
    Navigator.pop(context, assignment);
  }

  // Builds the assignment form and its save and cancel actions.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final String dateLabel =
        '${_deadline.day}/${_deadline.month}/${_deadline.year}';

    final String timeLabel =
    TimeOfDay.fromDateTime(_deadline).format(context);

    return AlertDialog(
      title: Text(
        widget.assignment == null
            ? l10n.addAssignment
            : l10n.editAssignment,
      ),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: _title,
                  maxLength: 100,
                  decoration: InputDecoration(
                    labelText: l10n.assignmentTitle,
                  ),
                  validator: (value) {
                    if ((value ?? '').trim().isEmpty) {
                      return l10n.enterAssignmentTitle;
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: _course,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: l10n.course,
                  ),
                  items: [
                    for (final String course in widget.courses)
                      DropdownMenuItem<String>(
                        value: course,
                        child: Text(
                          course,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _course = value;
                    });
                  },
                  validator: (value) =>
                  value == null ? l10n.chooseCourse : null,
                ),

                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  initialValue: _priority,
                  decoration: InputDecoration(
                    labelText: l10n.priority,
                  ),
                  items: [
                    for (final String priority in _priorities)
                      DropdownMenuItem<String>(
                        value: priority,
                        child: Text(
                          _priorityLabel(priority, l10n),
                        ),
                      ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _priority = value ?? 'Medium';
                    });
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  controller: _description,
                  maxLines: 3,
                  maxLength: 500,
                  decoration: InputDecoration(
                    labelText: l10n.descriptionOptional,
                  ),
                ),

                TextButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(l10n.due(dateLabel)),
                ),

                TextButton.icon(
                  onPressed: _pickTime,
                  icon: const Icon(Icons.access_time),
                  label: Text(timeLabel),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}