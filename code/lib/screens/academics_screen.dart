import 'package:flutter/material.dart';

import '../models/assignment.dart';
import '../widgets/assignment_calendar.dart';
import '../l10n/app_localizations.dart';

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
    required this.onOpenNotes,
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
  final VoidCallback onOpenNotes;
  final ValueChanged<Assignment> onEdit;
  final ValueChanged<Assignment> onDelete;
  final ValueChanged<Assignment> onToggle;

  @override
  // Creates the state object that manages the academics screen.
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
  // false = courses shown as a list, true = courses shown as a grid.
  bool _courseGridView = false;
  @override
  // Updates the screen state when its parent supplies new courses or assignments.
  void didUpdateWidget(covariant AcademicsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // A renamed or deleted course must not leave an obsolete filter active.
    if (_selectedCourse != null && !widget.courses.contains(_selectedCourse)) {
      _selectedCourse = null;
    }
  }

  // Selects a course filter, or clears it to show all courses.
  void _selectCourse(String? course) {
    setState(() {
      _selectedCourse = course;
    });
  }

  // Returns assignments matching the selected course and completion filter, sorted by due date.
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

<<<<<<< HEAD
  String _localizedPriority(
      String priority,
      AppLocalizations l10n,
      ) {
    switch (priority.toLowerCase()) {
      case 'low':
        return l10n.low;
      case 'medium':
        return l10n.medium;
      case 'high':
        return l10n.high;
      default:
        return priority;
    }
  }

=======
  // Builds a card showing an assignment's details and available actions.
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
  Widget _buildAssignmentCard(BuildContext context, Assignment assignment) {
    final l10n = AppLocalizations.of(context)!;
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
            Text(l10n.due('$date ${l10n.atTime} $time')),
            Text('${l10n.priority}: ${_localizedPriority(assignment.priority, l10n)}'),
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
                  label: Text(l10n.edit),
                ),
                TextButton.icon(
                  onPressed: () => widget.onDelete(assignment),
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l10n.delete),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }


  // --------------------------------------------------
  // COURSE TILE (USED BY BOTH LIST AND GRID)
  // --------------------------------------------------

  // Builds one course tile. Pass null to build the "All courses" tile.
  // grid = true gives the compact grid layout, false gives the list row.
  // Builds a selectable course tile in either list or grid layout.
  Widget _buildCourseTile(String? course, {required bool grid}) {
    final l10n = AppLocalizations.of(context)!;
    final ColorScheme colors = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    // The tile is highlighted when it matches the current filter.
    final bool selected = _selectedCourse == course;

    // Courses are stored as "CODE - Name", so split them into two parts.
    String code = l10n.allCourses;
    String name = l10n.showEveryAssignment;
    int count = widget.assignments.length;

    if (course != null) {
      final int separator = course.indexOf(' - ');

      if (separator >= 0) {
        code = course.substring(0, separator);
        name = course.substring(separator + 3);
      } else {
        // Fallback in case a course has no " - " in it.
        code = course;
        name = '';
      }

      // Count only the assignments that belong to this course.
      count = widget.assignments
          .where((assignment) => assignment.course == course)
          .length;
    }

    // Tapping a selected course again clears the filter.
    void handleTap() {
      if (course == null || selected) {
        _selectCourse(null);
      } else {
        _selectCourse(course);
      }
    }

    // Round icon. It changes color when the tile is selected.
    final Widget avatar = CircleAvatar(
      radius: 18,
      backgroundColor: selected ? colors.primary : colors.secondaryContainer,
      foregroundColor:
          selected ? colors.onPrimary : colors.onSecondaryContainer,
      child: Icon(
        course == null ? Icons.apps : Icons.menu_book_outlined,
        size: 20,
      ),
    );

    // Small rounded badge showing the assignment count.
    final Widget countBadge = Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text('$count', style: textTheme.labelLarge),
    );

    // GRID LAYOUT: icon and badge on top, code and name at the bottom.
    final Widget gridContent = InkWell(
      onTap: handleTap,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [avatar, countBadge],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  code,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (name.isNotEmpty)
                  Text(
                    name,
                    style: textTheme.bodySmall,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    // LIST LAYOUT: icon on the left, text in the middle, badge on the right.
    final Widget listContent = ListTile(
      onTap: handleTap,
      leading: avatar,
      title: Text(
        code,
        style: const TextStyle(fontWeight: FontWeight.bold),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: name.isEmpty
          ? null
          : Text(name, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: countBadge,
    );

    return Card(
      // Grid tiles are spaced by the grid, list tiles need a small gap.
      margin: grid ? EdgeInsets.zero : const EdgeInsets.symmetric(vertical: 4),
      elevation: 0,

      // Selected tiles get a colored background.
      color: colors.surfaceContainerLow,

      // Clip so the tap ripple stays inside the rounded corners.
      clipBehavior: Clip.antiAlias,

      // Rounded corners with a thin outline. The outline is thicker
      // and colored when the tile is selected.
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: selected ? colors.primary : colors.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: grid ? gridContent : listContent,
    );
  }

  // --------------------------------------------------
  // BUILD ACADEMICS SCREEN
  // --------------------------------------------------

  @override
  // Builds the courses and assignments screen, including its filters and view controls.
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final List<Assignment> visible = _getVisibleAssignments();
    final TextTheme textTheme = Theme.of(context).textTheme;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text(l10n.coursesAndAssignments, style: textTheme.headlineSmall),
        const SizedBox(height: 12),

        // Add actions remain available in either view.
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            OutlinedButton.icon(
              onPressed: widget.onAddCourse,
              icon: const Icon(Icons.add),
              label: Text(l10n.addCourse),
            ),
            FilledButton.icon(
              onPressed: widget.onAddAssignment,
              icon: const Icon(Icons.add_task),
              label: Text(l10n.addAssignment),
            ),

            // Opens the notes scanner on a new page.
            // Opens the notes library, where notes can be scanned and viewed.
            OutlinedButton.icon(
              onPressed: widget.onOpenNotes,
              icon: const Icon(Icons.description_outlined),
              label: Text(l10n.notes),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          '${l10n.courses} (${widget.courses.length})',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),

        // Switch how the courses are shown without changing any course data.
        Align(
          alignment: Alignment.centerLeft,
          child: SegmentedButton<bool>(
            segments: [
              ButtonSegment<bool>(
                value: false,
                label: Text(l10n.listView),
                icon: const Icon(Icons.view_list_outlined),
              ),
              ButtonSegment<bool>(
                value: true,
                label: Text(l10n.gridView),
                icon: const Icon(Icons.grid_view_outlined),
              ),
            ],
            selected: {_courseGridView},
            onSelectionChanged: (selection) {
              setState(() {
                _courseGridView = selection.first;
              });
            },
          ),
        ),
        const SizedBox(height: 8),

        // The same course filter applies to both the list and calendar.
        if (_courseGridView)
          // Grid: two tiles per row.
          // shrinkWrap and NeverScrollableScrollPhysics let the grid sit
          // inside the screen's ListView, so the whole page scrolls as one.
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,

            // Width divided by height of each tile. Lower = taller tiles.
            childAspectRatio: 1.2,
            children: [
              // null builds the "All courses" tile.
              _buildCourseTile(null, grid: true),
              for (final String course in widget.courses)
                _buildCourseTile(course, grid: true),
            ],
          )
        else
          // List: one tile per row.
          Column(
            children: [
              _buildCourseTile(null, grid: false),
              for (final String course in widget.courses)
                _buildCourseTile(course, grid: false),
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
                label: Text(l10n.editCourse),
              ),
              TextButton.icon(
                onPressed: () => widget.onDeleteCourse(_selectedCourse!),
                icon: const Icon(Icons.delete_outline),
                label: Text(l10n.deleteCourse),
              ),
            ],
          ),

        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.showCompletedAssignments),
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
            segments: [
              ButtonSegment<bool>(
                value: false,
                label: Text(l10n.listView),
                icon: const Icon(Icons.list_outlined),
              ),
              ButtonSegment<bool>(
                value: true,
                label: Text(l10n.calendar),
                icon: const Icon(Icons.calendar_month_outlined),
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
          Text(
            '${l10n.assignments} (${visible.length})',
            style: textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(l10n.noMatchingAssignments),
            ),
          for (final Assignment assignment in visible)
            _buildAssignmentCard(context, assignment),
        ],
      ],
    );
  }
}
