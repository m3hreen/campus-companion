import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/assignment.dart';

// Displays a monthly calendar with deadline markers and assignments for the selected date.
class AssignmentCalendar extends StatefulWidget {
  const AssignmentCalendar({
    super.key,
    required this.assignments,
    required this.onToggle,
  });

  // Assignments currently available after the parent's filters are applied.
  final List<Assignment> assignments;

  // Lets the parent handle completion changes and related updates.
  final ValueChanged<Assignment> onToggle;

  @override
  State<AssignmentCalendar> createState() => _AssignmentCalendarState();
}

class _AssignmentCalendarState extends State<AssignmentCalendar> {
  // Track the date selected by the user and the month currently displayed.
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  DateTime _focusedDate = DateUtils.dateOnly(DateTime.now());

  // Return assignments due on a specific day, sorted by their due time.
  // Ignore the time portion when matching assignments to calendar days.
  List<Assignment> _assignmentsForDay(DateTime day) {
    final List<Assignment> assignments = widget.assignments.where((assignment) {
      return isSameDay(assignment.dueDate, day);
    }).toList();

    // Display assignments with earlier due times first.
    assignments.sort(
      (first, second) => first.dueDate.compareTo(second.dueDate),
    );

    return assignments;
  }

  // Update the selected date and move the calendar to its month.
  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
      _focusedDate = _selectedDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Retrieve the current date and theme information used throughout the screen.
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final MaterialLocalizations labels = MaterialLocalizations.of(context);

    // Set the default calendar range to five years before and after the current year.
    DateTime firstDate = DateTime(today.year - 5, 1, 1);
    DateTime lastDate = DateTime(today.year + 5, 12, 31);

    // Store the number of assignments due on each date.
    final Map<DateTime, int> deadlineCounts = {};

    // Count deadlines for each day and expand the calendar range if needed.
    for (final Assignment assignment in widget.assignments) {
      final DateTime day = DateUtils.dateOnly(assignment.dueDate);

      deadlineCounts[day] = (deadlineCounts[day] ?? 0) + 1;

      // Make sure assignments outside the default range can still be displayed.
      if (day.isBefore(firstDate)) firstDate = day;
      if (day.isAfter(lastDate)) lastDate = day;
    }

    // Preserve selected and browsed dates when assignment filters change.
    for (final DateTime date in [_selectedDate, _focusedDate]) {
      if (date.isBefore(firstDate)) firstDate = date;
      if (date.isAfter(lastDate)) lastDate = date;
    }

    // Sort the dates containing deadlines for the quick-selection chips.
    final List<DateTime> deadlineDates = deadlineCounts.keys.toList()..sort();

    // Retrieve the assignments due on the currently selected date.
    final List<Assignment> selectedAssignments = _assignmentsForDay(
      _selectedDate,
    );

    // Scale calendar cells to give larger system text more room.
    final double rowHeight = MediaQuery.textScalerOf(context).scale(52);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Calendar heading and instructions.
        Text('Deadline calendar', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          'Choose a date to see its assignments. '
          'Course and completed-assignment filters also apply here.',
        ),
        const SizedBox(height: 12),

        // Display the monthly calendar inside a card.
        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TableCalendar<Assignment>(
              // Set the available date range and the currently displayed month.
              firstDay: firstDate,
              lastDay: lastDate,
              focusedDay: _focusedDate,
              currentDay: today,

              // Keep the calendar in monthly view without allowing format changes.
              calendarFormat: CalendarFormat.month,
              availableCalendarFormats: const {CalendarFormat.month: 'Month'},
              startingDayOfWeek: StartingDayOfWeek.sunday,

              // Adjust calendar dimensions based on the user's text settings.
              rowHeight: rowHeight,
              daysOfWeekHeight: MediaQuery.textScalerOf(context).scale(24),

              // Customize the calendar's month heading and navigation arrows.
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: textTheme.titleMedium ?? const TextStyle(),
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  color: colors.onSurface,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  color: colors.onSurface,
                ),
              ),

              // Apply theme colours to weekday and weekend labels.
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(color: colors.onSurfaceVariant),
                weekendStyle: TextStyle(color: colors.onSurfaceVariant),
              ),

              // Style regular, selected and current-day calendar cells.
              calendarStyle: CalendarStyle(
                outsideDaysVisible: false,
                defaultTextStyle: TextStyle(color: colors.onSurface),
                weekendTextStyle: TextStyle(color: colors.onSurface),
                selectedDecoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: TextStyle(color: colors.onPrimary),
                todayDecoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  shape: BoxShape.circle,
                ),
                todayTextStyle: TextStyle(color: colors.onSecondaryContainer),
              ),

              // Highlight the date currently selected by the user.
              selectedDayPredicate: (day) {
                return isSameDay(day, _selectedDate);
              },

              // Events determine which dates receive deadline dots.
              eventLoader: _assignmentsForDay,

              // Update both the selected date and the calendar's focused date.
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDate = DateUtils.dateOnly(selectedDay);
                  _focusedDate = DateUtils.dateOnly(focusedDay);
                });
              },

              // Retain the browsed month when the parent rebuilds.
              onPageChanged: (focusedDay) {
                _focusedDate = DateUtils.dateOnly(focusedDay);
              },

              // Customize the small markers displayed beneath dates with deadlines.
              calendarBuilders: CalendarBuilders<Assignment>(
                markerBuilder: (context, day, assignments) {
                  // Do not display a marker when the date has no assignments.
                  if (assignments.isEmpty) return null;

                  // One dot marks a date with one or more deadlines.
                  // The selected-date heading provides the exact count.
                  return Positioned(
                    bottom: 3,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Semantics(
                        label: '${assignments.length} assignment deadlines',
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: Colors.red.shade700,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.surface,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Explain the marker so colour is not its only meaning.
        Row(
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: Colors.red.shade700,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Red dot: assignments due on this date'),
            ),
          ],
        ),

        // Provide a shortcut for returning to the current date.
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: () => _selectDate(today),
            icon: const Icon(Icons.today),
            label: const Text('Today'),
          ),
        ),

        // Keep quick selection for dates outside the visible month.
        if (deadlineDates.isNotEmpty) ...[
          Text('Dates with deadlines', style: textTheme.titleMedium),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                // Create a selectable chip for every date containing deadlines.
                for (final DateTime date in deadlineDates)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      // Show the formatted date and the number of deadlines.
                      label: Text(
                        '${labels.formatMediumDate(date)} '
                        '(${deadlineCounts[date]})',
                      ),
                      selected: isSameDay(date, _selectedDate),
                      onSelected: (_) => _selectDate(date),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],

        // Show the selected date and the number of matching assignments.
        Text(
          '${labels.formatMediumDate(_selectedDate)} — '
          '${selectedAssignments.length} '
          '${selectedAssignments.length == 1 ? 'assignment' : 'assignments'}',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),

        // Display a message when no assignments match the selected date.
        if (selectedAssignments.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('No assignments match this date and your filters.'),
          ),

        // Parent callbacks preserve shared storage, notifications and Undo.
        // Display each assignment due on the selected date.
        for (final Assignment assignment in selectedAssignments)
          Card(
            child: CheckboxListTile(
              // Reflect whether the assignment has already been completed.
              value: assignment.isCompleted,

              // Notify the parent when the completion checkbox is changed.
              onChanged: (_) => widget.onToggle(assignment),

              // Strike through the title of completed assignments.
              title: Text(
                assignment.title,
                style: TextStyle(
                  decoration: assignment.isCompleted
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),

              // Show the course, due time and priority below the assignment title.
              subtitle: Text(
                '${assignment.course}\n'
                'Due ${TimeOfDay.fromDateTime(assignment.dueDate).format(context)}'
                ' • ${assignment.priority} priority',
              ),
              isThreeLine: true,
            ),
          ),
      ],
    );
  }
}
