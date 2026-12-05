import 'package:flutter/material.dart';

import '../models/assignment.dart';
import '../widgets/assignment_calendar.dart';

// Displays shared courses and assignments in list or calendar view.
class AcademicsScreen extends StatefulWidget {
  const AcademicsScreen({
    super.key,
    required this.courses,
    required this.assignments,
    required this.onAddCourse,
    required this.onAddAssignment,
    required this.onEditCourse,
    required this.onDeleteCourse,
    required this.onEdit,
    required this.onDelete,
    required this.onToggle,
  });

  final List<String> courses;
  final List<Assignment> assignments;

  // MainScreen owns changes, storage, notifications and Undo.
  final VoidCallback onAddCourse;
  final VoidCallback onAddAssignment;
  final ValueChanged<String> onEditCourse;
  final ValueChanged<String> onDeleteCourse;
  final ValueChanged<Assignment> onEdit;
  final ValueChanged<Assignment> onDelete;
  final ValueChanged<Assignment> onToggle;

  @override
  State<AcademicsScreen> createState() => _AcademicsScreenState();
}

class _AcademicsScreenState extends State<AcademicsScreen> {
  // --------------------------------------------------
  // FILTER AND VIEW STATE
  // --------------------------------------------------

  // Null means all courses.
  String? _selectedCourse;
  bool _showCompleted = true;
  bool _calendarView = false;

  @override
  void didUpdateWidget(covariant AcademicsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // A renamed or deleted course must not leave an obsolete filter active.
    if (_selectedCourse != null && !widget.courses.contains(_selectedCourse)) {
      _selectedCourse = null;
    }
  }

  void _selectCourse(String? course) {
    setState(() {
      _selectedCourse = course;
    });
  }

  List<Assignment> _getVisibleAssignments() {
    // Filter a separate list without changing the parent's shared data.
    final List<Assignment> visible = widget.assignments.where((assignment) {
      final bool matchesCourse =
          _selectedCourse == null || assignment.course == _selectedCourse;

      final bool matchesCompletion = _showCompleted || !assignment.isCompleted;

      return matchesCourse && matchesCompletion;
    }).toList();

    visible.sort((first, second) => first.dueDate.compareTo(second.dueDate));

    return visible;
  }

  // --------------------------------------------------
  // ASSIGNMENT LIST CARD
  // --------------------------------------------------

  Widget _buildAssignmentCard(BuildContext context, Assignment assignment) {
    final DateTime dueDate = assignment.dueDate;
    final String date = '${dueDate.day}/${dueDate.month}/${dueDate.year}';
    final String time = TimeOfDay.fromDateTime(dueDate).format(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: assignment.isCompleted,
              onChanged: (_) => widget.onToggle(assignment),
              title: Text(
                assignment.title,
                style: TextStyle(
                  decoration: assignment.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
              subtitle: Text(assignment.course),
            ),
            Text('Due: $date at $time'),
            Text('Priority: ${assignment.priority}'),
            if (assignment.description.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(assignment.description),
              ),

            // Wrap keeps actions usable when the available width is small.
            Wrap(
              spacing: 8,
              children: [
                TextButton.icon(
                  onPressed: () => widget.onEdit(assignment),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Edit'),
                ),
                TextButton.icon(
                  onPressed: () => widget.onDelete(assignment),
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Delete'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --------------------------------------------------
  // BUILD ACADEMICS SCREEN
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final List<Assignment> visible = _getVisibleAssignments();
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Courses & assignments', style: textTheme.headlineSmall),
        const SizedBox(height: 12),

        // Add actions remain available in either view.
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: widget.onAddCourse,
              icon: const Icon(Icons.add),
              label: const Text('Add Course'),
            ),
            FilledButton.icon(
              onPressed: widget.onAddAssignment,
              icon: const Icon(Icons.add_task),
              label: const Text('Add Assignment'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Courses (${widget.courses.length})',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),

        // The same course filter applies to both the list and calendar.
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('All courses'),
              selected: _selectedCourse == null,
              onSelected: (_) => _selectCourse(null),
            ),
            for (final String course in widget.courses)
              ChoiceChip(
                label: Text(course),
                selected: _selectedCourse == course,
                onSelected: (selected) {
                  _selectCourse(selected ? course : null);
                },
              ),
          ],
        ),

        // Preserve the existing course rename and delete actions.
        if (_selectedCourse != null)
          Wrap(
            spacing: 8,
            children: [
              TextButton.icon(
                onPressed: () => widget.onEditCourse(_selectedCourse!),
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit course'),
              ),
              TextButton.icon(
                onPressed: () => widget.onDeleteCourse(_selectedCourse!),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete course'),
              ),
            ],
          ),

        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Show completed assignments'),
          value: _showCompleted,
          onChanged: (value) {
            setState(() {
              _showCompleted = value;
            });
          },
        ),
        const SizedBox(height: 12),

        // Change presentation without changing assignment data.
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<bool>(
            segments: const [
              ButtonSegment<bool>(
                value: false,
                label: Text('List'),
                icon: Icon(Icons.list_outlined),
              ),
              ButtonSegment<bool>(
                value: true,
                label: Text('Calendar'),
                icon: Icon(Icons.calendar_month_outlined),
              ),
            ],
            selected: {_calendarView},
            onSelectionChanged: (selection) {
              setState(() {
                _calendarView = selection.first;
              });
            },
          ),
        ),
        const SizedBox(height: 20),

        if (_calendarView)
          AssignmentCalendar(assignments: visible, onToggle: widget.onToggle)
        else ...[
          Text('Assignments (${visible.length})', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          if (visible.isEmpty)
            const Padding(
              padding: EdgeInsets.all(24),
              child: Text('No assignments match this view.'),
            ),
          for (final Assignment assignment in visible)
            _buildAssignmentCard(context, assignment),
        ],
      ],
    );
  }
}
