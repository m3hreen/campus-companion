import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Campus Companion'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @academics.
  ///
  /// In en, this message translates to:
  /// **'Academics'**
  String get academics;

  /// No description provided for @study.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get study;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @campusMap.
  ///
  /// In en, this message translates to:
  /// **'Campus Map'**
  String get campusMap;

  /// No description provided for @map.
  ///
  /// In en, this message translates to:
  /// **'Map'**
  String get map;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @planCampusDay.
  ///
  /// In en, this message translates to:
  /// **'Plan your campus day'**
  String get planCampusDay;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @welcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back!'**
  String get welcomeBack;

  /// No description provided for @welcomeTagline.
  ///
  /// In en, this message translates to:
  /// **'A little structure. More room to learn.'**
  String get welcomeTagline;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Organize your courses, focus on your studies, and see your progress in one place.'**
  String get welcomeDescription;

  /// No description provided for @stayOnTop.
  ///
  /// In en, this message translates to:
  /// **'Stay on top of deadlines'**
  String get stayOnTop;

  /// No description provided for @studyAtYourPace.
  ///
  /// In en, this message translates to:
  /// **'Study at your own pace'**
  String get studyAtYourPace;

  /// No description provided for @celebrateProgress.
  ///
  /// In en, this message translates to:
  /// **'Celebrate your progress'**
  String get celebrateProgress;

  /// No description provided for @begin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get begin;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark mode'**
  String get darkMode;

  /// No description provided for @darkModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Change the appearance of every screen.'**
  String get darkModeDescription;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @assignmentReminders.
  ///
  /// In en, this message translates to:
  /// **'Assignment reminders'**
  String get assignmentReminders;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose your preferred app language.'**
  String get languageDescription;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @savedOnDevice.
  ///
  /// In en, this message translates to:
  /// **'Saved on this device'**
  String get savedOnDevice;

  /// No description provided for @addAssignment.
  ///
  /// In en, this message translates to:
  /// **'Add Assignment'**
  String get addAssignment;

  /// No description provided for @editAssignment.
  ///
  /// In en, this message translates to:
  /// **'Edit Assignment'**
  String get editAssignment;

  /// No description provided for @assignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Assignment title'**
  String get assignmentTitle;

  /// No description provided for @enterAssignmentTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter an assignment title'**
  String get enterAssignmentTitle;

  /// No description provided for @course.
  ///
  /// In en, this message translates to:
  /// **'Course'**
  String get course;

  /// No description provided for @chooseCourse.
  ///
  /// In en, this message translates to:
  /// **'Choose a course'**
  String get chooseCourse;

  /// No description provided for @priority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priority;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @descriptionOptional.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptional;

  /// No description provided for @due.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String due(String date);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @homeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Here is your campus overview for today.'**
  String get homeSubtitle;

  /// No description provided for @quickActions.
  ///
  /// In en, this message translates to:
  /// **'Quick Actions'**
  String get quickActions;

  /// No description provided for @startStudying.
  ///
  /// In en, this message translates to:
  /// **'Start Studying'**
  String get startStudying;

  /// No description provided for @assignmentProgress.
  ///
  /// In en, this message translates to:
  /// **'Assignment Progress'**
  String get assignmentProgress;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @upcomingAssignments.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Assignments'**
  String get upcomingAssignments;

  /// No description provided for @noUpcomingAssignments.
  ///
  /// In en, this message translates to:
  /// **'No upcoming assignments. You are all caught up!'**
  String get noUpcomingAssignments;

  /// No description provided for @localWeather.
  ///
  /// In en, this message translates to:
  /// **'Local Weather'**
  String get localWeather;

  /// No description provided for @completedAssignments.
  ///
  /// In en, this message translates to:
  /// **'Completed assignments'**
  String get completedAssignments;

  /// No description provided for @percentCompleted.
  ///
  /// In en, this message translates to:
  /// **'{percent}% completed'**
  String percentCompleted(int percent);
<<<<<<< HEAD

  /// No description provided for @updatingReminders.
  ///
  /// In en, this message translates to:
  /// **'Updating reminders…'**
  String get updatingReminders;

  /// No description provided for @remindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive Android notifications at assignment deadlines. Android may delay delivery.'**
  String get remindersDescription;

  /// No description provided for @remindersPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Enabling reminders asks for notification permission. Completed assignments do not receive deadline reminders.'**
  String get remindersPermissionDescription;

  /// No description provided for @savedDataDescription.
  ///
  /// In en, this message translates to:
  /// **'Your courses, assignments, saved study sessions, daily goal, language and dark mode preference remain available after restarting the app.'**
  String get savedDataDescription;

  /// No description provided for @dailyStudyGoal.
  ///
  /// In en, this message translates to:
  /// **'Daily Study Goal'**
  String get dailyStudyGoal;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @dailyGoalReached.
  ///
  /// In en, this message translates to:
  /// **'Daily goal reached!'**
  String get dailyGoalReached;

  /// No description provided for @dailyGoalDescription.
  ///
  /// In en, this message translates to:
  /// **'Every saved study session counts toward your goal.'**
  String get dailyGoalDescription;

  /// No description provided for @feelsLike.
  ///
  /// In en, this message translates to:
  /// **'Feels like'**
  String get feelsLike;

  /// No description provided for @windSpeed.
  ///
  /// In en, this message translates to:
  /// **'Wind speed'**
  String get windSpeed;

  /// No description provided for @weatherData.
  ///
  /// In en, this message translates to:
  /// **'Weather data: Open-Meteo'**
  String get weatherData;

  /// No description provided for @weatherDescription.
  ///
  /// In en, this message translates to:
  /// **'Get live weather based on your current location.'**
  String get weatherDescription;

  /// No description provided for @weatherPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your location is sent to Open-Meteo to retrieve local weather.'**
  String get weatherPrivacy;

  /// No description provided for @useMyLocation.
  ///
  /// In en, this message translates to:
  /// **'Use My Location'**
  String get useMyLocation;

  /// No description provided for @refreshWeather.
  ///
  /// In en, this message translates to:
  /// **'Refresh Weather'**
  String get refreshWeather;

  /// No description provided for @currentLocation.
  ///
  /// In en, this message translates to:
  /// **'Current location'**
  String get currentLocation;

  /// No description provided for @clearSky.
  ///
  /// In en, this message translates to:
  /// **'Clear sky'**
  String get clearSky;

  /// No description provided for @mainlyClear.
  ///
  /// In en, this message translates to:
  /// **'Mainly clear'**
  String get mainlyClear;

  /// No description provided for @partlyCloudy.
  ///
  /// In en, this message translates to:
  /// **'Partly cloudy'**
  String get partlyCloudy;

  /// No description provided for @overcast.
  ///
  /// In en, this message translates to:
  /// **'Overcast'**
  String get overcast;

  /// No description provided for @foggy.
  ///
  /// In en, this message translates to:
  /// **'Foggy'**
  String get foggy;

  /// No description provided for @drizzle.
  ///
  /// In en, this message translates to:
  /// **'Drizzle'**
  String get drizzle;

  /// No description provided for @rainy.
  ///
  /// In en, this message translates to:
  /// **'Rainy'**
  String get rainy;

  /// No description provided for @snowy.
  ///
  /// In en, this message translates to:
  /// **'Snowy'**
  String get snowy;

  /// No description provided for @rainShowers.
  ///
  /// In en, this message translates to:
  /// **'Rain showers'**
  String get rainShowers;

  /// No description provided for @snowShowers.
  ///
  /// In en, this message translates to:
  /// **'Snow showers'**
  String get snowShowers;

  /// No description provided for @thunderstorm.
  ///
  /// In en, this message translates to:
  /// **'Thunderstorm'**
  String get thunderstorm;

  /// No description provided for @unknownWeather.
  ///
  /// In en, this message translates to:
  /// **'Unknown weather'**
  String get unknownWeather;

  /// No description provided for @enableLocationServices.
  ///
  /// In en, this message translates to:
  /// **'Please enable location services.'**
  String get enableLocationServices;

  /// No description provided for @locationDenied.
  ///
  /// In en, this message translates to:
  /// **'Location permission was denied.'**
  String get locationDenied;

  /// No description provided for @allowLocationAccess.
  ///
  /// In en, this message translates to:
  /// **'Please allow location access in your app settings.'**
  String get allowLocationAccess;

  /// No description provided for @weatherFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to retrieve weather.'**
  String get weatherFailed;

  /// No description provided for @weatherUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Unable to retrieve local weather. Please try again.'**
  String get weatherUnavailable;

  /// No description provided for @coursesAndAssignments.
  ///
  /// In en, this message translates to:
  /// **'Courses & assignments'**
  String get coursesAndAssignments;

  /// No description provided for @addCourse.
  ///
  /// In en, this message translates to:
  /// **'Add Course'**
  String get addCourse;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notes;

  /// No description provided for @courses.
  ///
  /// In en, this message translates to:
  /// **'Courses'**
  String get courses;

  /// No description provided for @assignments.
  ///
  /// In en, this message translates to:
  /// **'Assignments'**
  String get assignments;

  /// No description provided for @listView.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get listView;

  /// No description provided for @gridView.
  ///
  /// In en, this message translates to:
  /// **'Grid'**
  String get gridView;

  /// No description provided for @calendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendar;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @editCourse.
  ///
  /// In en, this message translates to:
  /// **'Edit course'**
  String get editCourse;

  /// No description provided for @deleteCourse.
  ///
  /// In en, this message translates to:
  /// **'Delete course'**
  String get deleteCourse;

  /// No description provided for @showCompletedAssignments.
  ///
  /// In en, this message translates to:
  /// **'Show completed assignments'**
  String get showCompletedAssignments;

  /// No description provided for @noMatchingAssignments.
  ///
  /// In en, this message translates to:
  /// **'No assignments match this view.'**
  String get noMatchingAssignments;

  /// No description provided for @allCourses.
  ///
  /// In en, this message translates to:
  /// **'All courses'**
  String get allCourses;

  /// No description provided for @showEveryAssignment.
  ///
  /// In en, this message translates to:
  /// **'Show every assignment'**
  String get showEveryAssignment;

  /// No description provided for @atTime.
  ///
  /// In en, this message translates to:
  /// **'at'**
  String get atTime;

  /// No description provided for @editDailyGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit daily goal'**
  String get editDailyGoal;

  /// No description provided for @studyCourse.
  ///
  /// In en, this message translates to:
  /// **'Study course'**
  String get studyCourse;

  /// No description provided for @timer.
  ///
  /// In en, this message translates to:
  /// **'Timer'**
  String get timer;

  /// No description provided for @stopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get stopwatch;

  /// No description provided for @sessionLength.
  ///
  /// In en, this message translates to:
  /// **'Session length'**
  String get sessionLength;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// No description provided for @saveSession.
  ///
  /// In en, this message translates to:
  /// **'Save session'**
  String get saveSession;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @readyToStudy.
  ///
  /// In en, this message translates to:
  /// **'Ready to study'**
  String get readyToStudy;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @studying.
  ///
  /// In en, this message translates to:
  /// **'Studying'**
  String get studying;

  /// No description provided for @stopwatchRunning.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch running'**
  String get stopwatchRunning;

  /// No description provided for @sessionComplete.
  ///
  /// In en, this message translates to:
  /// **'Complete — save your session'**
  String get sessionComplete;

  /// No description provided for @chooseCourseToContinue.
  ///
  /// In en, this message translates to:
  /// **'Choose a course to continue or save'**
  String get chooseCourseToContinue;

  /// No description provided for @sessionHistory.
  ///
  /// In en, this message translates to:
  /// **'Session history'**
  String get sessionHistory;

  /// No description provided for @noSavedSessions.
  ///
  /// In en, this message translates to:
  /// **'No saved sessions yet.'**
  String get noSavedSessions;

  /// No description provided for @resetStopwatch.
  ///
  /// In en, this message translates to:
  /// **'Reset stopwatch?'**
  String get resetStopwatch;

  /// No description provided for @resetTimer.
  ///
  /// In en, this message translates to:
  /// **'Reset timer?'**
  String get resetTimer;

  /// No description provided for @discardStudyTime.
  ///
  /// In en, this message translates to:
  /// **'Unsaved study time will be discarded.'**
  String get discardStudyTime;

  /// No description provided for @minutesPerDay.
  ///
  /// In en, this message translates to:
  /// **'Minutes per day (1–1440)'**
  String get minutesPerDay;

  /// No description provided for @invalidGoal.
  ///
  /// In en, this message translates to:
  /// **'Enter a whole number from 1 to 1440'**
  String get invalidGoal;

  /// No description provided for @studyAlert.
  ///
  /// In en, this message translates to:
  /// **'An Android completion alert is scheduled. Delivery may be delayed by Android.'**
  String get studyAlert;

  /// No description provided for @studyInstructions.
  ///
  /// In en, this message translates to:
  /// **'Save records elapsed time, including partial sessions. Switching tabs keeps the timer running. Saved sessions and goals remain after restarting. Unsaved timer progress is not restored after closing the app. Starting a countdown may ask for notification permission.'**
  String get studyInstructions;

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your progress'**
  String get yourProgress;

  /// No description provided for @progressDescription.
  ///
  /// In en, this message translates to:
  /// **'Calculated from your current assignments and saved study sessions.'**
  String get progressDescription;

  /// No description provided for @studyTimeByCourse.
  ///
  /// In en, this message translates to:
  /// **'Study time by course'**
  String get studyTimeByCourse;

  /// No description provided for @studyTrends.
  ///
  /// In en, this message translates to:
  /// **'Study trends'**
  String get studyTrends;

  /// No description provided for @dailyStudyActivity.
  ///
  /// In en, this message translates to:
  /// **'Daily study activity'**
  String get dailyStudyActivity;

  /// No description provided for @weeklyStudyDescription.
  ///
  /// In en, this message translates to:
  /// **'Saved study minutes over the last 7 days.'**
  String get weeklyStudyDescription;

  /// No description provided for @noWeeklyStudy.
  ///
  /// In en, this message translates to:
  /// **'No saved study time in the last 7 days.'**
  String get noWeeklyStudy;

  /// No description provided for @totalStudyTime.
  ///
  /// In en, this message translates to:
  /// **'Total study time'**
  String get totalStudyTime;

  /// No description provided for @lastSevenDays.
  ///
  /// In en, this message translates to:
  /// **'Last 7 days'**
  String get lastSevenDays;

  /// No description provided for @savedSessions.
  ///
  /// In en, this message translates to:
  /// **'Saved sessions'**
  String get savedSessions;

  /// No description provided for @noAssignments.
  ///
  /// In en, this message translates to:
  /// **'No assignments yet. Add one in Academics.'**
  String get noAssignments;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'remaining'**
  String get remaining;

  /// No description provided for @overdue.
  ///
  /// In en, this message translates to:
  /// **'overdue'**
  String get overdue;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'completed'**
  String get completed;

  /// No description provided for @outOf.
  ///
  /// In en, this message translates to:
  /// **'of'**
  String get outOf;

  /// No description provided for @courseBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Save a study session to see your course breakdown.'**
  String get courseBreakdown;

  /// No description provided for @insightsDescription.
  ///
  /// In en, this message translates to:
  /// **'Only saved sessions count. Each session counts toward the day it finished. Saved sessions remain available after restarting.'**
  String get insightsDescription;

  /// No description provided for @assignmentProgressChart.
  ///
  /// In en, this message translates to:
  /// **'Assignment progress'**
  String get assignmentProgressChart;

  /// No description provided for @assignmentsTotal.
  ///
  /// In en, this message translates to:
  /// **'assignments total'**
  String get assignmentsTotal;

  /// No description provided for @weeklyTotal.
  ///
  /// In en, this message translates to:
  /// **'Weekly total'**
  String get weeklyTotal;

  /// No description provided for @dailyAverage.
  ///
  /// In en, this message translates to:
  /// **'Daily average'**
  String get dailyAverage;

  /// No description provided for @minutesStudied.
  ///
  /// In en, this message translates to:
  /// **'Minutes studied'**
  String get minutesStudied;

  /// No description provided for @week.
  ///
  /// In en, this message translates to:
  /// **'Week'**
  String get week;

  /// No description provided for @month.
  ///
  /// In en, this message translates to:
  /// **'Month'**
  String get month;

  /// No description provided for @trendDescription.
  ///
  /// In en, this message translates to:
  /// **'Track how your study activity changes over time.'**
  String get trendDescription;

  /// No description provided for @studyDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Study duration in minutes'**
  String get studyDurationMinutes;

  /// No description provided for @campusDirectory.
  ///
  /// In en, this message translates to:
  /// **'Campus Directory'**
  String get campusDirectory;

  /// No description provided for @directoryDescription.
  ///
  /// In en, this message translates to:
  /// **'Find buildings, study spaces, food and services.'**
  String get directoryDescription;

  /// No description provided for @viewCampusMap.
  ///
  /// In en, this message translates to:
  /// **'View Campus Map'**
  String get viewCampusMap;

  /// No description provided for @searchLocations.
  ///
  /// In en, this message translates to:
  /// **'Search campus locations...'**
  String get searchLocations;

  /// No description provided for @favoritesOnly.
  ///
  /// In en, this message translates to:
  /// **'Favorites only'**
  String get favoritesOnly;

  /// No description provided for @removeFavourite.
  ///
  /// In en, this message translates to:
  /// **'Remove favourite'**
  String get removeFavourite;

  /// No description provided for @saveFavourite.
  ///
  /// In en, this message translates to:
  /// **'Save favourite'**
  String get saveFavourite;

  /// No description provided for @noLocations.
  ///
  /// In en, this message translates to:
  /// **'No locations found.'**
  String get noLocations;

  /// No description provided for @directoryFooter.
  ///
  /// In en, this message translates to:
  /// **'Campus directory • Interactive campus map'**
  String get directoryFooter;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @studySpaces.
  ///
  /// In en, this message translates to:
  /// **'Study'**
  String get studySpaces;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @buildings.
  ///
  /// In en, this message translates to:
  /// **'Buildings'**
  String get buildings;

  /// No description provided for @services.
  ///
  /// In en, this message translates to:
  /// **'Services'**
  String get services;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// No description provided for @viewOnCampusMap.
  ///
  /// In en, this message translates to:
  /// **'View on Campus Map'**
  String get viewOnCampusMap;

  /// No description provided for @showAllLocations.
  ///
  /// In en, this message translates to:
  /// **'Show all locations'**
  String get showAllLocations;
=======
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
