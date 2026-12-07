// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Campus Companion';

  @override
  String get welcomeBack => 'Welcome back!';

  @override
  String get welcomeTagline => 'A little structure. More room to learn.';

  @override
  String get welcomeDescription =>
      'Organize your courses, focus on your studies, and see your progress in one place.';

  @override
  String get stayOnTop => 'Stay on top of deadlines';

  @override
  String get studyAtYourPace => 'Study at your own pace';

  @override
  String get celebrateProgress => 'Celebrate your progress';

  @override
  String get begin => 'Begin';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get darkModeDescription => 'Change the appearance of every screen.';

  @override
  String get notifications => 'Notifications';

  @override
  String get assignmentReminders => 'Assignment reminders';

  @override
  String get language => 'Language';

  @override
  String get languageDescription => 'Choose your preferred app language.';

  @override
  String get english => 'English';

  @override
  String get french => 'Français';

  @override
  String get savedOnDevice => 'Saved on this device';

  @override
  String get addAssignment => 'Add Assignment';

  @override
  String get editAssignment => 'Edit Assignment';

  @override
  String get assignmentTitle => 'Assignment title';

  @override
  String get enterAssignmentTitle => 'Enter an assignment title';

  @override
  String get course => 'Course';

  @override
  String get chooseCourse => 'Choose a course';

  @override
  String get priority => 'Priority';

  @override
  String get low => 'Low';

  @override
  String get medium => 'Medium';

  @override
  String get high => 'High';

  @override
  String get descriptionOptional => 'Description (optional)';

  @override
  String due(String date) {
    return 'Due: $date';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get homeSubtitle => 'Here is your campus overview for today.';

  @override
  String get quickActions => 'Quick Actions';

  @override
  String get startStudying => 'Start Studying';

  @override
  String get assignmentProgress => 'Assignment Progress';

  @override
  String get viewAll => 'View all';

  @override
  String get upcomingAssignments => 'Upcoming Assignments';

  @override
  String get noUpcomingAssignments =>
      'No upcoming assignments. You are all caught up!';

  @override
  String get localWeather => 'Local Weather';

  @override
  String get completedAssignments => 'Completed assignments';

  @override
  String percentCompleted(int percent) {
    return '$percent% completed';
  }
}
