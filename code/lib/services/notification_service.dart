import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../models/assignment.dart';

// Owns notification setup, permission requests and assignment reminders.
class NotificationService {
  // Creates a private instance so the service can only be accessed through its singleton.
  NotificationService._();

  // for the reminders
  static const List<Duration> _reminderTimes = [
    Duration(hours: 24),
    Duration(hours: 12),
    Duration(hours: 5),
    Duration(hours: 1),
    Duration(minutes: 30),
    Duration(minutes: 10),
  ];

  static const List<String> _reminderLabels = [
    '24 hours',
    '12 hours',
    '5 hours',
    '1 hour',
    '30 minutes',
    '10 minutes',
  ];

  // Generates a unique notification ID for each assignment reminder.
  int _notificationId(int assignmentId, int reminderIndex) {
    // Reserve eight slots: six advance reminders and one immediate reminder.
    RangeError.checkValueInInterval(reminderIndex, 0, 7);

    // Keep the result within Android's signed 32-bit notification ID range.
    return (assignmentId.hashCode & 0x0FFFFFFF) * 8 + reminderIndex;
  }

  static final NotificationService instance = NotificationService._();
  // Assignment notification IDs are non-negative.
  // Reserve a separate ID for the single active study countdown.
  static const int _studyTimerId = -1;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  Future<void>? _initialization;

  // MainScreen will provide the action for opening an assignment.
  void Function(int assignmentId)? onAssignmentTapped;

  // Checks whether notifications are supported on the current platform.
  // Notifications are supported on Android and iOS.
  bool get isSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  // --------------------------------------------------
  // INITIALIZE WITHOUT ASKING FOR PERMISSION
  // --------------------------------------------------

  // Initializes the notification plugin if it has not already been initialized.
  Future<void> initialize() async {
    if (!isSupported) return;

    final Future<void> initialization = _initialization ??= _initializePlugin();

    try {
      await initialization;
    } catch (_) {
      // Allow a later retry if initialization fails.
      _initialization = null;
      rethrow;
    }
  }

  // Sets up time zones and initializes the notification plugin.
  Future<void> _initializePlugin() async {
    tz_data.initializeTimeZones();

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestSoundPermission: false,
          requestBadgePermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: _onTap,
    );
  }

  // --------------------------------------------------
  // CHECK AND REQUEST PERMISSION
  // --------------------------------------------------

  // Checks whether the user has allowed notifications on the current platform.
  Future<bool> notificationsAllowed() async {
    if (!isSupported) return false;

    await initialize();

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final permissions = await ios?.checkPermissions();
      return permissions?.isEnabled ?? false;
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return await android?.areNotificationsEnabled() ?? false;
  }

  // Requests notification permission after the user chooses to enable reminders.
  // Call after the user chooses to enable reminders.
  Future<bool> requestPermission() async {
    if (!isSupported) return false;

    await initialize();

    if (defaultTargetPlatform == TargetPlatform.iOS) {
      final ios = _plugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();

      return await ios?.requestPermissions(
            alert: true,
            badge: true,
            sound: true,
          ) ??
          false;
    }

    final android = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();

    return await android?.requestNotificationsPermission() ?? false;
  }

  // --------------------------------------------------
  // NOTIFICATION APPEARANCE
  // --------------------------------------------------

  static const NotificationDetails _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'assignment_reminders',
      'Assignment reminders',
      channelDescription: 'Reminders for your assignment deadlines',
      importance: Importance.max,
      priority: Priority.high,
    ),
  );

  // --------------------------------------------------
  // SHOW AN ASSIGNMENT REMINDER NOW
  // --------------------------------------------------

  // Displays an immediate notification for an unfinished assignment.
  // Like the bell button in the class example.
  // Permission is handled by the calling screen.
  Future<void> showAssignment(Assignment assignment) async {
    if (!isSupported || assignment.isCompleted) return;
    if (!await notificationsAllowed()) return;

    await _plugin.show(
      id: _notificationId(
        assignment.id,
        _reminderTimes.length,
      ), // gives the immediate notification its own id
      title: assignment.title,
      body: '${assignment.course}. Tap to view the assignment.',
      notificationDetails: _details,
      payload: '${assignment.id}',
    );
  }

  // --------------------------------------------------
  // SCHEDULE A DEADLINE REMINDER
  // --------------------------------------------------

  // Schedules upcoming deadline reminders for an unfinished assignment.
  Future<void> scheduleAssignment(Assignment assignment) async {
    if (!isSupported) return;

    await initialize();

    // Remove the old reminder before replacing it.
    await cancelAssignment(assignment.id);

    if (assignment.isCompleted || !assignment.dueDate.isAfter(DateTime.now())) {
      return;
    }

    if (!await notificationsAllowed()) return;
    final DateTime now = DateTime.now();
    // Schedule all six reminders.
    for (int i = 0; i < _reminderTimes.length; i++) {
      final Duration reminderTime = _reminderTimes[i];

      final DateTime notificationTime = assignment.dueDate.subtract(
        reminderTime,
      );

      // Skip reminders whose scheduled time has already passed.
      if (!notificationTime.isAfter(now)) continue;

      await _plugin.zonedSchedule(
        id: _notificationId(assignment.id, i),
        title: 'Assignment deadline approaching!',
        body:
            '${assignment.title} for ${assignment.course} '
            'is due in ${_reminderLabels[i]}.',

        // Preserve the exact instant chosen in the date and time pickers.
        scheduledDate: tz.TZDateTime.from(notificationTime, tz.local),
        notificationDetails: _details,
        payload: '${assignment.id}',
        androidScheduleMode:
            // Avoid requesting special exact-alarm access.
            // Android may delay delivery to manage battery usage.
            AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
  }

  // --------------------------------------------------
  // CANCEL REMINDERS
  // --------------------------------------------------

  // Cancels all scheduled reminders associated with a specific assignment.
  // Used when an assignment is completed or deleted.
  Future<void> cancelAssignment(int assignmentId) async {
    if (!isSupported) return;

    await initialize();

    // Cancel all six reminders.
    for (int i = 0; i <= _reminderTimes.length; i++) {
      await _plugin.cancel(id: _notificationId(assignmentId, i));
    }
  }

  // Cancels assignment reminders without cancelling the study countdown.
  Future<void> cancelAll() async {
    if (!isSupported) return;

    await initialize();

    final Set<int> assignmentNotificationIds = {};

    // Find scheduled assignment reminders by their numeric assignment payload.
    final pending = await _plugin.pendingNotificationRequests();

    for (final notification in pending) {
      if (int.tryParse(notification.payload ?? '') != null) {
        assignmentNotificationIds.add(notification.id);
      }
    }

    // Also remove assignment notifications already visible in the shade.
    final active = await _plugin.getActiveNotifications();

    for (final notification in active) {
      final int? id = notification.id;

      if (id != null && int.tryParse(notification.payload ?? '') != null) {
        assignmentNotificationIds.add(id);
      }
    }

    for (final int id in assignmentNotificationIds) {
      await _plugin.cancel(id: id);
    }
  }

  // --------------------------------------------------
  // STUDY COUNTDOWN NOTIFICATIONS
  // --------------------------------------------------

  // Schedules a notification to appear when a study countdown finishes.
  Future<bool> scheduleStudyCompletion({
    required String course,
    required DateTime finishAt,
  }) async {
    if (!isSupported) return false;

    await initialize();

    // Replace any reminder from a previous countdown.
    await _plugin.cancel(id: _studyTimerId);

    if (!finishAt.isAfter(DateTime.now())) return false;
    if (!await notificationsAllowed()) return false;

    await _plugin.zonedSchedule(
      id: _studyTimerId,
      title: 'Study timer complete!',
      body: '$course — open Campus Companion to save your study session.',
      scheduledDate: tz.TZDateTime.from(finishAt, tz.UTC),
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'study_timer',
          'Study timer',
          channelDescription: 'Completion alerts for study countdowns',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      payload: 'study_timer',

      // This option controls Android scheduling.
      // Inexact alarms may arrive after the requested finish time.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );

    return true;
  }

  // Cancels the study countdown completion notification.
  // Pause, reset and saving a partial session cancel its countdown alert.
  Future<void> cancelStudyCompletion() async {
    if (!isSupported) return;

    await initialize();
    await _plugin.cancel(id: _studyTimerId);
  }

  // --------------------------------------------------
  // HANDLE NOTIFICATION TAPS
  // --------------------------------------------------

  // Handles a notification tap and opens the associated assignment.
  void _onTap(NotificationResponse response) {
    final int? assignmentId = int.tryParse(response.payload ?? '');

    if (assignmentId == null) return;

    onAssignmentTapped?.call(assignmentId);
  }

  // Retrieves the assignment ID if a notification launched the closed app.
  // A notification that launches a closed app is checked separately.
  Future<int?> getLaunchAssignmentId() async {
    if (!isSupported) return null;

    await initialize();

    final NotificationAppLaunchDetails? details = await _plugin
        .getNotificationAppLaunchDetails();

    if (details?.didNotificationLaunchApp != true) return null;

    return int.tryParse(details?.notificationResponse?.payload ?? '');
  }
}