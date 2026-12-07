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
  String get home => 'Home';

  @override
  String get academics => 'Academics';

  @override
  String get study => 'Study';

  @override
  String get insights => 'Insights';

  @override
  String get campusMap => 'Campus Map';

  @override
  String get map => 'Map';

  @override
  String get settings => 'Settings';

  @override
  String get planCampusDay => 'Plan your campus day';

  @override
  String get appLanguage => 'App Language';

  @override
  String get retry => 'Retry';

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
<<<<<<< HEAD

  @override
  String get updatingReminders => 'Updating reminders…';

  @override
  String get remindersDescription =>
      'Receive Android notifications at assignment deadlines. Android may delay delivery.';

  @override
  String get remindersPermissionDescription =>
      'Enabling reminders asks for notification permission. Completed assignments do not receive deadline reminders.';

  @override
  String get savedDataDescription =>
      'Your courses, assignments, saved study sessions, daily goal, language and dark mode preference remain available after restarting the app.';

  @override
  String get dailyStudyGoal => 'Daily Study Goal';

  @override
  String get minutes => 'minutes';

  @override
  String get dailyGoalReached => 'Daily goal reached!';

  @override
  String get dailyGoalDescription =>
      'Every saved study session counts toward your goal.';

  @override
  String get feelsLike => 'Feels like';

  @override
  String get windSpeed => 'Wind speed';

  @override
  String get weatherData => 'Weather data: Open-Meteo';

  @override
  String get weatherDescription =>
      'Get live weather based on your current location.';

  @override
  String get weatherPrivacy =>
      'Your location is sent to Open-Meteo to retrieve local weather.';

  @override
  String get useMyLocation => 'Use My Location';

  @override
  String get refreshWeather => 'Refresh Weather';

  @override
  String get currentLocation => 'Current location';

  @override
  String get clearSky => 'Clear sky';

  @override
  String get mainlyClear => 'Mainly clear';

  @override
  String get partlyCloudy => 'Partly cloudy';

  @override
  String get overcast => 'Overcast';

  @override
  String get foggy => 'Foggy';

  @override
  String get drizzle => 'Drizzle';

  @override
  String get rainy => 'Rainy';

  @override
  String get snowy => 'Snowy';

  @override
  String get rainShowers => 'Rain showers';

  @override
  String get snowShowers => 'Snow showers';

  @override
  String get thunderstorm => 'Thunderstorm';

  @override
  String get unknownWeather => 'Unknown weather';

  @override
  String get enableLocationServices => 'Please enable location services.';

  @override
  String get locationDenied => 'Location permission was denied.';

  @override
  String get allowLocationAccess =>
      'Please allow location access in your app settings.';

  @override
  String get weatherFailed => 'Failed to retrieve weather.';

  @override
  String get weatherUnavailable =>
      'Unable to retrieve local weather. Please try again.';

  @override
  String get coursesAndAssignments => 'Courses & assignments';

  @override
  String get addCourse => 'Add Course';

  @override
  String get notes => 'Notes';

  @override
  String get courses => 'Courses';

  @override
  String get assignments => 'Assignments';

  @override
  String get listView => 'List';

  @override
  String get gridView => 'Grid';

  @override
  String get calendar => 'Calendar';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get editCourse => 'Edit course';

  @override
  String get deleteCourse => 'Delete course';

  @override
  String get showCompletedAssignments => 'Show completed assignments';

  @override
  String get noMatchingAssignments => 'No assignments match this view.';

  @override
  String get allCourses => 'All courses';

  @override
  String get showEveryAssignment => 'Show every assignment';

  @override
  String get atTime => 'at';

  @override
  String get editDailyGoal => 'Edit daily goal';

  @override
  String get studyCourse => 'Study course';

  @override
  String get timer => 'Timer';

  @override
  String get stopwatch => 'Stopwatch';

  @override
  String get sessionLength => 'Session length';

  @override
  String get start => 'Start';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Resume';

  @override
  String get saveSession => 'Save session';

  @override
  String get reset => 'Reset';

  @override
  String get readyToStudy => 'Ready to study';

  @override
  String get paused => 'Paused';

  @override
  String get studying => 'Studying';

  @override
  String get stopwatchRunning => 'Stopwatch running';

  @override
  String get sessionComplete => 'Complete — save your session';

  @override
  String get chooseCourseToContinue => 'Choose a course to continue or save';

  @override
  String get sessionHistory => 'Session history';

  @override
  String get noSavedSessions => 'No saved sessions yet.';

  @override
  String get resetStopwatch => 'Reset stopwatch?';

  @override
  String get resetTimer => 'Reset timer?';

  @override
  String get discardStudyTime => 'Unsaved study time will be discarded.';

  @override
  String get minutesPerDay => 'Minutes per day (1–1440)';

  @override
  String get invalidGoal => 'Enter a whole number from 1 to 1440';

  @override
  String get studyAlert =>
      'An Android completion alert is scheduled. Delivery may be delayed by Android.';

  @override
  String get studyInstructions =>
      'Save records elapsed time, including partial sessions. Switching tabs keeps the timer running. Saved sessions and goals remain after restarting. Unsaved timer progress is not restored after closing the app. Starting a countdown may ask for notification permission.';

  @override
  String get yourProgress => 'Your progress';

  @override
  String get progressDescription =>
      'Calculated from your current assignments and saved study sessions.';

  @override
  String get studyTimeByCourse => 'Study time by course';

  @override
  String get studyTrends => 'Study trends';

  @override
  String get dailyStudyActivity => 'Daily study activity';

  @override
  String get weeklyStudyDescription =>
      'Saved study minutes over the last 7 days.';

  @override
  String get noWeeklyStudy => 'No saved study time in the last 7 days.';

  @override
  String get totalStudyTime => 'Total study time';

  @override
  String get lastSevenDays => 'Last 7 days';

  @override
  String get savedSessions => 'Saved sessions';

  @override
  String get noAssignments => 'No assignments yet. Add one in Academics.';

  @override
  String get remaining => 'remaining';

  @override
  String get overdue => 'overdue';

  @override
  String get completed => 'completed';

  @override
  String get outOf => 'of';

  @override
  String get courseBreakdown =>
      'Save a study session to see your course breakdown.';

  @override
  String get insightsDescription =>
      'Only saved sessions count. Each session counts toward the day it finished. Saved sessions remain available after restarting.';

  @override
  String get assignmentProgressChart => 'Assignment progress';

  @override
  String get assignmentsTotal => 'assignments total';

  @override
  String get weeklyTotal => 'Weekly total';

  @override
  String get dailyAverage => 'Daily average';

  @override
  String get minutesStudied => 'Minutes studied';

  @override
  String get week => 'Week';

  @override
  String get month => 'Month';

  @override
  String get trendDescription =>
      'Track how your study activity changes over time.';

  @override
  String get studyDurationMinutes => 'Study duration in minutes';

  @override
  String get campusDirectory => 'Campus Directory';

  @override
  String get directoryDescription =>
      'Find buildings, study spaces, food and services.';

  @override
  String get viewCampusMap => 'View Campus Map';

  @override
  String get searchLocations => 'Search campus locations...';

  @override
  String get favoritesOnly => 'Favorites only';

  @override
  String get removeFavourite => 'Remove favourite';

  @override
  String get saveFavourite => 'Save favourite';

  @override
  String get noLocations => 'No locations found.';

  @override
  String get directoryFooter => 'Campus directory • Interactive campus map';

  @override
  String get allCategories => 'All';

  @override
  String get studySpaces => 'Study';

  @override
  String get food => 'Food';

  @override
  String get buildings => 'Buildings';

  @override
  String get services => 'Services';

  @override
  String get description => 'Description';

  @override
  String get address => 'Address';

  @override
  String get viewOnCampusMap => 'View on Campus Map';

  @override
  String get showAllLocations => 'Show all locations';
=======
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
}
