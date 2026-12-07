import 'dart:async';

import 'package:flutter/material.dart';

import '../models/study_session.dart';
import '../services/notification_service.dart';
import '../utils/app_feedback.dart';
import '../widgets/daily_goal_card.dart';

// Times study sessions and reports saved sessions and goals to MainScreen.
class StudyScreen extends StatefulWidget {
  // Creates the study screen with the user's courses, sessions and daily goal settings.
  const StudyScreen({
    super.key,
    required this.courses,
    required this.sessions,
    required this.goalMinutes,
    required this.studiedSeconds,
    required this.onSaveSession,
    required this.onGoalChanged,
  });

  final List<String> courses;
  final List<StudySession> sessions;
  final int goalMinutes;
  final int studiedSeconds;

  final ValueChanged<StudySession> onSaveSession;
  final ValueChanged<int> onGoalChanged;

  // Creates the state object responsible for managing the study screen.
  @override
  State<StudyScreen> createState() => _StudyScreenState();
}

class _StudyScreenState extends State<StudyScreen> with WidgetsBindingObserver {
  // --------------------------------------------------
  // TIMER STATE
  // --------------------------------------------------

  static const List<int> _sessionLengths = [1, 5, 15, 25, 45, 60];

  final Stopwatch _watch = Stopwatch();
  final NotificationService _notifications = NotificationService.instance;

  Timer? _ticker;

  String? _course;
  int _minutes = 25;

  bool _finished = false;
  bool _stopwatchMode = false;
  bool _busy = false;
  bool _permissionAsked = false;
  bool _completionAlertScheduled = false;

  // Returns the total elapsed study time in seconds.
  int get _elapsed => _watch.elapsed.inSeconds;

  // Calculates the remaining countdown time in seconds.
  int get _remaining {
    final int targetSeconds = _minutes * 60;
    return (targetSeconds - _elapsed).clamp(0, targetSeconds).toInt();
  }

  // A paused session still counts as started.
  bool get _hasSession => _watch.isRunning || _watch.elapsedMicroseconds > 0;

  // Formats the elapsed or remaining time for display.
  String get _displayTime {
    final int seconds = _stopwatchMode ? _elapsed : _remaining;
    final String minutesText = (seconds ~/ 60).toString().padLeft(2, '0');
    final String secondsText = (seconds % 60).toString().padLeft(2, '0');

    return '$minutesText:$secondsText';
  }

  // Determines the status message displayed for the current study session.
  String get _statusText {
    if (_course == null && _hasSession) {
      return 'Choose a course to continue or save';
    }

    if (_finished) return 'Complete — save your session';

    if (_watch.isRunning) {
      return _stopwatchMode ? 'Stopwatch running' : 'Studying';
    }

    return _hasSession ? 'Paused' : 'Ready to study';
  }

  // --------------------------------------------------
  // LIFECYCLE
  // --------------------------------------------------

  // Initializes the screen and registers it as an app lifecycle observer.
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  // Refreshes the timer when the app returns to the foreground.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Refresh immediately after returning from the background.
    if (state == AppLifecycleState.resumed && mounted) {
      _refreshClock();
    }
  }

  // Checks whether updated course information invalidates the selected course.
  @override
  void didUpdateWidget(covariant StudyScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    // A renamed or deleted course must not leave an invalid dropdown value.
    if (_course != null && !widget.courses.contains(_course)) {
      _course = null;
      _watch.stop();
      _ticker?.cancel();
      _completionAlertScheduled = false;

      // Keep elapsed time. The user can select another course and save it.
      unawaited(_cancelCompletionAlert());
    }
  }

  // Removes lifecycle observation and stops the timer when the screen is disposed.
  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    _watch.stop();

    // Do not cancel the Android alarm here:
    // it can still alert if the app is closed before the countdown ends.
    super.dispose();
  }

  // --------------------------------------------------
  // COUNTDOWN DISPLAY AND COMPLETION
  // --------------------------------------------------

  // Starts the periodic timer used to refresh the displayed clock.
  void _startTicker() {
    _ticker?.cancel();

    _ticker = Timer.periodic(
      const Duration(milliseconds: 250),
      (_) => _refreshClock(),
    );
  }

  // Updates the displayed time and handles countdown completion.
  void _refreshClock() {
    if (!mounted) return;

    if (!_stopwatchMode && !_finished && _watch.isRunning && _remaining == 0) {
      _watch.stop();
      _ticker?.cancel();

      setState(() {
        _finished = true;
      });

      // Android already owns the scheduled notification.
      // Keep the snackbar as useful feedback while the app is visible.
      showAppFeedback(context, 'Timer complete! Save your study session.');
      return;
    }

    setState(() {});
  }

  // --------------------------------------------------
  // START AND RESUME
  // --------------------------------------------------

  // Starts or resumes the study timer and schedules a completion notification when permitted.
  Future<void> _start() async {
    if (_busy || _finished) return;

    final String? course = _course;

    if (course == null) {
      showAppFeedback(context, 'Choose a course first');
      return;
    }

    setState(() {
      _busy = true;
    });

    try {
      bool canNotify = false;

      // Ask only when starting a countdown, not when opening the screen.
      if (!_stopwatchMode && _notifications.isSupported) {
        try {
          canNotify = await _notifications.notificationsAllowed();

          if (!canNotify && !_permissionAsked) {
            _permissionAsked = true;
            canNotify = await _notifications.requestPermission();
          }
        } catch (_) {
          if (mounted) {
            showAppFeedback(
              context,
              'Could not check notification permission. '
              'The timer can still run.',
            );
          }
        }
      }

      // The course could have changed while permission was being requested.
      if (!mounted || _course != course) return;

      _watch.start();
      _startTicker();

      setState(() {
        _completionAlertScheduled = false;
      });

      if (!_stopwatchMode && canNotify) {
        try {
          // Use remaining microseconds so pausing and resuming do not
          // restart the full duration or repeatedly round the finish time.
          final int targetMicroseconds = Duration(minutes: _minutes)
              .inMicroseconds;

          final int remainingMicroseconds =
              (targetMicroseconds - _watch.elapsedMicroseconds)
                  .clamp(0, targetMicroseconds)
                  .toInt();

          final bool scheduled = await _notifications.scheduleStudyCompletion(
            course: course,
            finishAt: DateTime.now().add(
              Duration(microseconds: remainingMicroseconds),
            ),
          );

          if (!mounted) return;

          // A course rename/delete may have paused the timer meanwhile.
          if (_course != course || (!_watch.isRunning && !_finished)) {
            await _cancelCompletionAlert();
            return;
          }

          setState(() {
            _completionAlertScheduled = scheduled;
          });
        } catch (_) {
          if (mounted) {
            showAppFeedback(
              context,
              'Timer started, but its completion alert could not be scheduled.',
            );
          }
        }
      } else if (!_stopwatchMode && _notifications.isSupported) {
        showAppFeedback(
          context,
          'Timer started without a notification. '
          'Allow notifications in Android app settings to enable alerts.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // PAUSE AND CANCEL ALERTS
  // --------------------------------------------------

  // Cancels the currently scheduled study completion notification.
  Future<void> _cancelCompletionAlert() async {
    try {
      await _notifications.cancelStudyCompletion();
    } catch (_) {
      if (!mounted) return;

      showAppFeedback(
        context,
        'Could not cancel the timer alert. '
        'An earlier completion notification may still appear.',
      );
    }
  }

  // Pauses the timer and cancels its scheduled completion notification.
  Future<void> _pause() async {
    if (_busy) return;

    _watch.stop();
    _ticker?.cancel();

    setState(() {
      _busy = true;
      _completionAlertScheduled = false;
    });

    try {
      await _cancelCompletionAlert();
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // Clears the current timer after cancelling its completion notification.
  // Clear elapsed time only after cancelling the previous countdown alert.
  Future<void> _clear() async {
    _ticker?.cancel();
    _watch.stop();

    await _cancelCompletionAlert();

    if (!mounted) return;

    _watch.reset();

    setState(() {
      _finished = false;
      _permissionAsked = false;
      _completionAlertScheduled = false;
    });
  }

  // --------------------------------------------------
  // RESET AND SAVE
  // --------------------------------------------------

  // Confirms whether the user wants to discard the current study session.
  Future<void> _reset() async {
    if (_busy || !_hasSession) return;

    setState(() {
      _busy = true;
    });

    try {
      final bool? discard = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(_stopwatchMode ? 'Reset stopwatch?' : 'Reset timer?'),
          content: const Text('Unsaved study time will be discarded.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Reset'),
            ),
          ],
        ),
      );

      if (!mounted || discard != true) return;

      await _clear();

      if (!mounted) return;
      showAppFeedback(context, 'Session reset');
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // Saves the elapsed study time as a session and sends it to MainScreen.
  Future<void> _save() async {
    if (_busy) return;

    final String? course = _course;

    // A delayed background refresh must not overcount countdown study time.
    final int seconds = _stopwatchMode
        ? _elapsed
        : _elapsed.clamp(0, _minutes * 60).toInt();

    if (course == null || seconds < 1) return;

    final StudySession session = StudySession(
      course: course,
      seconds: seconds,
      completedAt: DateTime.now(),
    );

    setState(() {
      _busy = true;
    });

    try {
      await _clear();

      if (!mounted) return;

      // Clearing before the callback prevents saving the same session twice.
      widget.onSaveSession(session);
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
        });
      }
    }
  }

  // --------------------------------------------------
  // DAILY GOAL
  // --------------------------------------------------

  // Opens a dialog for editing and validating the daily study goal.
  Future<void> _editGoal() async {
    final TextEditingController controller = TextEditingController(
      text: '${widget.goalMinutes}',
    );
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    final int? goal = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Daily study goal'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Minutes per day (1–1440)',
            ),
            validator: (value) {
              final int? minutes = int.tryParse((value ?? '').trim());

              if (minutes == null || minutes < 1 || minutes > 1440) {
                return 'Enter a whole number from 1 to 1440';
              }

              return null;
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (!formKey.currentState!.validate()) return;

              Navigator.pop(dialogContext, int.parse(controller.text.trim()));
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    // Allow the dialog's closing animation to finish before disposal.
    await Future<void>.delayed(const Duration(milliseconds: 300));
    controller.dispose();

    if (!mounted || goal == null) return;
    widget.onGoalChanged(goal);
  }

  // --------------------------------------------------
  // BUILD STUDY SCREEN
  // --------------------------------------------------

  // Builds the study screen, including the daily goal, timer and session history.
  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        DailyGoalCard(
          studiedSeconds: widget.studiedSeconds,
          goalMinutes: widget.goalMinutes,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: TextButton.icon(
            onPressed: _editGoal,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit daily goal'),
          ),
        ),
        DropdownButtonFormField<String>(
          initialValue: widget.courses.contains(_course) ? _course : null,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Study course'),
          items: [
            for (final String course in widget.courses)
              DropdownMenuItem<String>(
                value: course,
                child: Text(course, overflow: TextOverflow.ellipsis),
              ),
          ],

          // Keep the course fixed during a session.
          // If it was removed or renamed, allow selecting a replacement.
          onChanged: _busy || (_hasSession && _course != null)
              ? null
              : (value) {
                  setState(() {
                    _course = value;
                  });
                },
        ),
        const SizedBox(height: 16),
        _buildModePicker(),
        const SizedBox(height: 16),
        if (!_stopwatchMode) _buildLengthPicker(),
        const SizedBox(height: 24),
        Center(
          child: Text(
            _displayTime,
            style: Theme.of(context).textTheme.displayLarge,
          ),
        ),
        Center(child: Text(_statusText)),
        if (!_stopwatchMode && _completionAlertScheduled) ...[
          const SizedBox(height: 8),
          const Text(
            'An Android completion alert is scheduled. '
            'Delivery may be delayed by Android.',
            textAlign: TextAlign.center,
          ),
        ],
        const SizedBox(height: 16),
        _buildTimerButtons(),
        const SizedBox(height: 12),
        const Text(
          'Save records elapsed time, including partial sessions. '
          'Switching tabs keeps the timer running. '
          'Saved sessions and goals remain after restarting. '
          'Unsaved timer progress is not restored after closing the app. '
          'Starting a countdown may ask for notification permission.',
        ),
        const SizedBox(height: 24),
        Text('Session history', style: Theme.of(context).textTheme.titleLarge),
        if (widget.sessions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('No saved sessions yet.'),
          ),

        // Show the newest saved session first.
        for (final StudySession session in widget.sessions.reversed)
          _buildSessionCard(session),
      ],
    );
  }

  // Builds the segmented control for switching between timer and stopwatch modes.
  Widget _buildModePicker() {
    return SegmentedButton<bool>(
      segments: const [
        ButtonSegment<bool>(
          value: false,
          label: Text('Timer'),
          icon: Icon(Icons.timer_outlined),
        ),
        ButtonSegment<bool>(
          value: true,
          label: Text('Stopwatch'),
          icon: Icon(Icons.timer),
        ),
      ],
      selected: {_stopwatchMode},
      onSelectionChanged: _busy || _hasSession
          ? null
          : (selection) {
              setState(() {
                _stopwatchMode = selection.first;
                _finished = false;
              });
            },
    );
  }

  // Builds the dropdown for selecting a countdown session length.
  Widget _buildLengthPicker() {
    return DropdownButtonFormField<int>(
      initialValue: _minutes,
      decoration: const InputDecoration(labelText: 'Session length'),
      items: [
        for (final int minutes in _sessionLengths)
          DropdownMenuItem<int>(
            value: minutes,
            child: Text('$minutes minutes'),
          ),
      ],
      onChanged: _busy || _hasSession
          ? null
          : (value) {
              setState(() {
                _minutes = value ?? 25;
              });
            },
    );
  }

  // Builds the start, pause, resume, save and reset buttons.
  Widget _buildTimerButtons() {
    final bool isRunning = _watch.isRunning;
    final String startLabel = isRunning
        ? 'Pause'
        : (_hasSession ? 'Resume' : 'Start');

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: _busy || _finished ? null : (isRunning ? _pause : _start),
          icon: Icon(isRunning ? Icons.pause : Icons.play_arrow),
          label: Text(startLabel),
        ),
        OutlinedButton(
          onPressed: !_busy && _elapsed > 0 && _course != null ? _save : null,
          child: const Text('Save session'),
        ),
        TextButton(
          onPressed: !_busy && _hasSession ? _reset : null,
          child: const Text('Reset'),
        ),
      ],
    );
  }

  // Builds a card displaying the details of a saved study session.
  Widget _buildSessionCard(StudySession session) {
    final DateTime date = session.completedAt;
    final int minutes = session.seconds ~/ 60;
    final int seconds = session.seconds % 60;

    return Card(
      child: ListTile(
        leading: const Icon(Icons.history),
        title: Text(session.course),
        subtitle: Text(
          '${date.day}/${date.month}/${date.year} '
          '• $minutes min $seconds sec',
        ),
      ),
    );
  }
}