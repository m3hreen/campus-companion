<div align="center">

# 🎓 Campus Companion

**Plan your coursework. Track your study time. Explore your campus.**

A Flutter app that brings academic planning, study tracking and campus information together.

![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=flat-square&logo=android&logoColor=white)

**CSCI 3101U · Ontario Tech University**  
Final submission · December 6, 2026

[Features](#features) · [Getting started](#getting-started) · [Notifications](#notifications) · [Testing](#testing) · [Team](#team)

</div>

---

## Overview

Campus Companion helps students manage assignments, build study habits and find campus information in one place. Academic data and preferences are saved locally, while weather and interactive maps provide live information.

The Flutter project is located in **`code/`**.

## Features

| Feature | What you can do |
| --- | --- |
| 🏠 **Dashboard** | View your daily study goal, assignment progress and quick actions. |
| 📚 **Academics** | Add, edit, delete and complete assignments with deadlines, priorities and descriptions. Manage courses with rename, delete and Undo actions. |
| 🗓️ **Deadline calendar** | Find deadlines using calendar markers, select a date and filter assignments by course or completion status. Switch between list, grid and calendar views. |
| ⏱️ **Study tracking** | Use countdown or stopwatch mode, pause or reset sessions, save study time and adjust your daily goal. |
| 📊 **Insights** | Review assignment completion, overdue work, study totals, course breakdowns and activity trends. |
| 📍 **Campus directory & map** | Search campus locations, filter categories, save favourites and explore an interactive OpenStreetMap map. |
| 📝 **Course notes scanner** | Capture one or more pages with the live camera, save them as a PDF linked to a course, and browse your notes. Search by title, course or scanned text, open and share the PDF, and delete notes. Optional text reading works best on printed notes. |
| 🌤️ **Local weather** | Request weather for your device’s location, including temperature, conditions, feels-like temperature and wind speed. |
| 🔔 **Notifications** | Receive advance assignment reminders and countdown completion alerts on Android. |
| 🌙 **Preferences & storage** | Switch between light and dark themes and retain academic data, goals, reminder preferences and favourites after restarting. |

## Getting started

### Requirements

- Flutter with a Dart SDK compatible with `^3.13.3`
- Android Studio and the Android SDK
- An Android emulator or connected device with USB debugging enabled
- Internet access for weather, reverse geocoding and map tiles
- A camera for the notes scanner: a real Android device, or an emulator with its camera set to a webcam (see [Notes scanning](#notes-scanning))

### Run the app

From the repository root:

```bash
cd code
flutter pub get
flutter devices
flutter run -d <android-device-id>
```

Replace `<android-device-id>` with an Android device ID shown by `flutter devices`.

> No account, test login or API key is required. Install dependencies using the committed `pubspec.yaml` and `pubspec.lock`; there is no need to add packages individually.

### Load weather

1. Open **Home**.
2. Tap **Use My Location**.
3. Allow location access.
4. Use **Refresh Weather** to request updated conditions.

If place-name lookup fails, the card uses coordinates as its location label.

For an emulator, set a location through **Extended Controls → Location**. Example campus coordinates:

| Latitude | Longitude |
| --- | --- |
| `43.9455` | `-78.8966` |

## Notifications

### Assignment reminders

Enable **Assignment reminders** in Settings and allow Android notifications.

| Reminder | Time before the deadline |
| --- | --- |
| 1 | 24 hours |
| 2 | 12 hours |
| 3 | 5 hours |
| 4 | 1 hour |
| 5 | 30 minutes |
| 6 | 10 minutes |

- Reminder times that have already passed are skipped.
- Completing or deleting an assignment cancels its reminders.
- Editing an assignment rebuilds its reminder schedule.
- The bell offers an immediate assignment reminder.
- Tapping an assignment notification opens its details, including when launching a closed app.
- There is no additional alert exactly at the deadline.

### Study completion alerts

Starting a countdown with notification permission schedules a completion alert.

Pausing, resetting or saving cancels the alert; resuming schedules it again. The alert opens the app but does not automatically select the Study tab.

Assignment reminders and study alerts have separate cancellation behavior.

> Android uses inexact alarms, so notification delivery may be delayed.

### Quick notification checks

**Study alert:** Start a one-minute countdown and leave the app in the background.

**Assignment reminder:** Create an incomplete assignment due approximately 12 minutes ahead. Wait for its 10-minute-before reminder without pressing the bell.

## Notes scanning

Open **Academics → Notes** to see your scanned notes, then tap **Scan** to add one.

### Use it

1. Tap **Scan**. A live camera preview opens.
2. Tap **Capture** for each page, or use the gallery button to add an existing photo.
3. Tap **Done** to review the pages. Move pages earlier or later, remove any you do not want, or choose **Add more pages**.
4. Enter a title and choose a course.
5. Optionally turn on **Also read the text** so the note can be searched. This works best on printed text.
6. Tap **Save note**. The pages are saved as one PDF linked to the course.

In the notes library you can search, filter by course, switch between list and grid views, open a note to view, share or print the PDF, and delete notes. Renaming a course also updates its notes.

### Camera setup

The scanner needs a camera, so test it on a real Android device or an emulator that uses your computer's webcam.

**Emulator with a webcam:**

1. In Android Studio, open **Device Manager** and edit your emulator.
2. Choose **Show Advanced Settings**.
3. Set **Camera Front** (and Back, if needed) to **Webcam0**.
4. Save, then use **Cold Boot Now** from the emulator's menu.
5. If the preview is black, allow camera access for Android Studio or the emulator in your operating system's privacy settings.

## Testing

Run these commands from `code/`:

```bash
flutter analyze
flutter test
flutter build apk --debug
```

The generated APK is located at:

```text
code/build/app/outputs/flutter-apk/app-debug.apk
```

### Recorded verification

All four team members tested the app together.

| Check | Result |
| --- | --- |
| Static analysis | No issues found after the final cleanup. |
| Widget tests | Both tests passed after the final cleanup. |
| Android debug build | APK built successfully before the final cleanup. |
| Assignment notifications | Immediate and advance reminders checked, including navigation from a closed app. |
| Study timer | Countdown completion notification checked on Android. |
| Calendar | Deadline markers, date selection and filters checked. |
| Persistence | Saved academic data and theme checked after restarting. |
| Maps, weather, grids and charts | Latest changes received a shared manual smoke check. |

The widget tests cover opening the dashboard and preserving an Undo action during timer feedback. Android notification delivery and other platform behavior require manual device testing.

## Project structure

Paths below are relative to `code/`.

| Path | Purpose |
| --- | --- |
| `lib/app.dart` | App theme, welcome flow and notification launch routing. |
| `lib/screens/main_screen.dart` | Shared academic state, ordered saves and reminder synchronization. |
| `lib/screens/` | Home, Academics, Study, Insights, Settings, directory, map, notes library and notes scanner screens. |
| `lib/dialogs/` | Validated course and assignment forms with date/time pickers. |
| `lib/models/` | Assignment, study session, campus location and scanned note models. |
| `lib/services/` | Notifications, geolocation and weather HTTP requests. |
| `lib/widgets/` | Calendar, weather, cards and charts. |
| `test/widget_test.dart` | Widget tests with platform mocks. |

## Dependencies & services

| Purpose | Packages or service |
| --- | --- |
| App framework | Flutter and Dart |
| Local storage | `shared_preferences` |
| Notifications | `flutter_local_notifications`, `timezone` |
| Calendar | `table_calendar` |
| Charts | `fl_chart` |
| Maps | `flutter_map`, `latlong2`, OpenStreetMap |
| Location | `geolocator`, `geocoding` |
| Networking & links | `http`, `url_launcher` |
| Weather | Open-Meteo |
| Camera & photos | `camera`, `image_picker` |
| Text recognition | `google_mlkit_text_recognition`|
| PDF creation & viewing | `pdf`, `printing` |
| File storage | `path_provider` |

See [`pubspec.yaml`](code/pubspec.yaml) and [`pubspec.lock`](code/pubspec.lock) for dependency constraints and resolved versions.

- [Open-Meteo weather service](https://open-meteo.com/)
- [OpenStreetMap contributors and attribution](https://www.openstreetmap.org/copyright)

## Known limitations

- Data is stored on one device. There is no account or cloud synchronization.
- Uninstalling the app or clearing its data removes saved information.
- Unsaved study sessions do not survive process termination.
- Historical study sessions retain their recorded course names after course changes.
- Notifications are implemented for Android and depend on permissions and Android scheduling behavior.
- Weather and map tiles require internet access. Location-based weather also requires location permission.
- All six reminder lead times and every permission or offline scenario have not been exhaustively tested.
- Multilingual support is not included in this version.
- The notes scanner is set up for Android only. It has not been configured or tested on iOS.
- Scanned PDFs are stored in the app's private storage on one device. They are removed if the app is uninstalled or its data is cleared. Use the share option in the PDF viewer to keep a copy elsewhere.
- Deleting a course does not delete its scanned notes. They remain under **All courses**.
- Notes pages cannot be reordered after saving.

## Team

| Member | Student ID |
| --- | --- |
| Malasa Khan | 100926569 |
| Mehreen Morshed | 100915416 |
| Muskan Morshed | 100911166 |
| Shimza Warraich | 100920100 |

## AI acknowledgement

ChatGPT assisted with Flutter organization, implementation and debugging, comments, persistence, notifications, calendar behavior, tests and documentation. Students integrated and tested the resulting work.

Representative prompts, with spelling normalized:

- “Give me the whole file.”
- “On the calendar, should days with an assignment due show a red dot?”
- “What is the best way to separate main.dart into different files for a Flutter app?”
- “How do I implement persistent favourites?”
- “Let's get started on the final report and README.”
