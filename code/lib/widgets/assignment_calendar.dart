import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

import '../models/assignment.dart';

// Displays deadline markers and assignments for the selected date.
class AssignmentCalendar extends StatefulWidget {
  const AssignmentCalendar({
    super.key,
    required this.assignments,
    required this.onToggle,
  });

  final List<Assignment> assignments;
  final ValueChanged<Assignment> onToggle;

  @override
  State<AssignmentCalendar> createState() => _AssignmentCalendarState();
}

class _AssignmentCalendarState extends State<AssignmentCalendar> {
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  DateTime _focusedDate = DateUtils.dateOnly(DateTime.now());

  // Ignore the time portion when matching assignments to calendar days.
  List<Assignment> _assignmentsForDay(DateTime day) {
    final List<Assignment> assignments = widget.assignments.where((assignment) {
      return isSameDay(assignment.dueDate, day);
    }).toList();

    assignments.sort(
      (first, second) => first.dueDate.compareTo(second.dueDate),
    );

    return assignments;
  }

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDate = DateUtils.dateOnly(date);
      _focusedDate = _selectedDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final TextTheme textTheme = theme.textTheme;
    final MaterialLocalizations labels = MaterialLocalizations.of(context);

    DateTime firstDate = DateTime(today.year - 5, 1, 1);
    DateTime lastDate = DateTime(today.year + 5, 12, 31);

    final Map<DateTime, int> deadlineCounts = {};

    for (final Assignment assignment in widget.assignments) {
      final DateTime day = DateUtils.dateOnly(assignment.dueDate);

      deadlineCounts[day] = (deadlineCounts[day] ?? 0) + 1;

      if (day.isBefore(firstDate)) firstDate = day;
      if (day.isAfter(lastDate)) lastDate = day;
    }

    // Preserve selected and browsed dates when assignment filters change.
    for (final DateTime date in [_selectedDate, _focusedDate]) {
      if (date.isBefore(firstDate)) firstDate = date;
      if (date.isAfter(lastDate)) lastDate = date;
    }

    final List<DateTime> deadlineDates = deadlineCounts.keys.toList()..sort();

    final List<Assignment> selectedAssignments = _assignmentsForDay(
      _selectedDate,
    );

    // Scale calendar cells to give larger system text more room.
    final double rowHeight = MediaQuery.textScalerOf(context).scale(52);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Deadline calendar', style: textTheme.titleLarge),
        const SizedBox(height: 8),
        const Text(
          'Choose a date to see its assignments. '
          'Course and completed-assignment filters also apply here.',
        ),
        const SizedBox(height: 12),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: TableCalendar<Assignment>(
              firstDay: firstDate,
              lastDay: lastDate,
              focusedDay: _focusedDate,
              currentDay: today,
              calendarFormat: CalendarFormat.month,
              availableCalendarFormats: const {CalendarFormat.month: 'Month'},
              startingDayOfWeek: StartingDayOfWeek.sunday,
              rowHeight: rowHeight,
              daysOfWeekHeight: MediaQuery.textScalerOf(context).scale(24),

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

              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(color: colors.onSurfaceVariant),
                weekendStyle: TextStyle(color: colors.onSurfaceVariant),
              ),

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

              selectedDayPredicate: (day) {
                return isSameDay(day, _selectedDate);
              },

              // Events determine which dates receive deadline dots.
              eventLoader: _assignmentsForDay,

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

              calendarBuilders: CalendarBuilders<Assignment>(
                markerBuilder: (context, day, assignments) {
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
                for (final DateTime date in deadlineDates)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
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

        Text(
          '${labels.formatMediumDate(_selectedDate)} — '
          '${selectedAssignments.length} '
          '${selectedAssignments.length == 1 ? 'assignment' : 'assignments'}',
          style: textTheme.titleMedium,
        ),
        const SizedBox(height: 8),

        if (selectedAssignments.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('No assignments match this date and your filters.'),
          ),

        // Parent callbacks preserve shared storage, notifications and Undo.
        for (final Assignment assignment in selectedAssignments)
          Card(
            child: CheckboxListTile(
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
