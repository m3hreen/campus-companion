// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Campus Compagnon';

  @override
  String get home => 'Accueil';

  @override
  String get academics => 'Études';

  @override
  String get study => 'Révision';

  @override
  String get insights => 'Statistiques';

  @override
  String get campusMap => 'Carte du campus';

  @override
  String get map => 'Carte';

  @override
  String get settings => 'Paramètres';

  @override
  String get planCampusDay => 'Planifiez votre journée sur le campus';

  @override
  String get appLanguage => 'Langue de l’application';

  @override
  String get retry => 'Réessayer';

  @override
  String get welcomeBack => 'Bon retour !';

  @override
  String get welcomeTagline =>
      'Un peu d\'organisation. Plus de place pour apprendre.';

  @override
  String get welcomeDescription =>
      'Organisez vos cours, concentrez-vous sur vos études et suivez vos progrès au même endroit.';

  @override
  String get stayOnTop => 'Respectez vos échéances';

  @override
  String get studyAtYourPace => 'Étudiez à votre rythme';

  @override
  String get celebrateProgress => 'Célébrez vos progrès';

  @override
  String get begin => 'Commencer';

  @override
  String get appearance => 'Apparence';

  @override
  String get darkMode => 'Mode sombre';

  @override
  String get darkModeDescription => 'Modifiez l\'apparence de tous les écrans.';

  @override
  String get notifications => 'Notifications';

  @override
  String get assignmentReminders => 'Rappels de devoirs';

  @override
  String get language => 'Langue';

  @override
  String get languageDescription =>
      'Choisissez la langue de votre application.';

  @override
  String get english => 'Anglais';

  @override
  String get french => 'Français';

  @override
  String get savedOnDevice => 'Enregistré sur cet appareil';

  @override
  String get addAssignment => 'Ajouter un devoir';

  @override
  String get editAssignment => 'Modifier le devoir';

  @override
  String get assignmentTitle => 'Titre du devoir';

  @override
  String get enterAssignmentTitle => 'Saisissez un titre de devoir';

  @override
  String get course => 'Cours';

  @override
  String get chooseCourse => 'Choisissez un cours';

  @override
  String get priority => 'Priorité';

  @override
  String get low => 'Faible';

  @override
  String get medium => 'Moyenne';

  @override
  String get high => 'Élevée';

  @override
  String get descriptionOptional => 'Description (facultatif)';

  @override
  String due(String date) {
    return 'À remettre : $date';
  }

  @override
  String get cancel => 'Annuler';

  @override
  String get save => 'Enregistrer';

  @override
  String get homeSubtitle => 'Voici votre aperçu du campus pour aujourd\'hui.';

  @override
  String get quickActions => 'Actions rapides';

  @override
  String get startStudying => 'Commencer à étudier';

  @override
  String get assignmentProgress => 'Progression des devoirs';

  @override
  String get viewAll => 'Voir tout';

  @override
  String get upcomingAssignments => 'Devoirs à venir';

  @override
  String get noUpcomingAssignments =>
      'Aucun devoir à venir. Vous êtes à jour !';

  @override
  String get localWeather => 'Météo locale';

  @override
  String get completedAssignments => 'Devoirs terminés';

  @override
  String percentCompleted(int percent) {
    return '$percent % terminé';
  }
<<<<<<< HEAD

  @override
  String get updatingReminders => 'Mise à jour des rappels…';

  @override
  String get remindersDescription =>
      'Recevez des notifications Android aux échéances des devoirs. Android peut retarder leur livraison.';

  @override
  String get remindersPermissionDescription =>
      'L’activation des rappels nécessite l’autorisation d’envoyer des notifications. Les devoirs terminés ne font pas l’objet de rappels.';

  @override
  String get savedDataDescription =>
      'Vos cours, devoirs, séances d’étude, objectifs quotidiens, préférences de langue et de thème sont conservés après le redémarrage de l’application.';

  @override
  String get dailyStudyGoal => 'Objectif quotidien d’étude';

  @override
  String get minutes => 'minutes';

  @override
  String get dailyGoalReached => 'Objectif quotidien atteint !';

  @override
  String get dailyGoalDescription =>
      'Chaque séance d’étude enregistrée compte pour votre objectif.';

  @override
  String get feelsLike => 'Température ressentie';

  @override
  String get windSpeed => 'Vitesse du vent';

  @override
  String get weatherData => 'Données météo : Open-Meteo';

  @override
  String get weatherDescription =>
      'Obtenez la météo en direct selon votre position actuelle.';

  @override
  String get weatherPrivacy =>
      'Votre position est envoyée à Open-Meteo pour obtenir la météo locale.';

  @override
  String get useMyLocation => 'Utiliser ma position';

  @override
  String get refreshWeather => 'Actualiser la météo';

  @override
  String get currentLocation => 'Position actuelle';

  @override
  String get clearSky => 'Ciel dégagé';

  @override
  String get mainlyClear => 'Généralement dégagé';

  @override
  String get partlyCloudy => 'Partiellement nuageux';

  @override
  String get overcast => 'Couvert';

  @override
  String get foggy => 'Brouillard';

  @override
  String get drizzle => 'Bruine';

  @override
  String get rainy => 'Pluie';

  @override
  String get snowy => 'Neige';

  @override
  String get rainShowers => 'Averses de pluie';

  @override
  String get snowShowers => 'Averses de neige';

  @override
  String get thunderstorm => 'Orage';

  @override
  String get unknownWeather => 'Météo inconnue';

  @override
  String get enableLocationServices =>
      'Veuillez activer les services de localisation.';

  @override
  String get locationDenied => 'L’autorisation de localisation a été refusée.';

  @override
  String get allowLocationAccess =>
      'Veuillez autoriser la localisation dans les paramètres de l’application.';

  @override
  String get weatherFailed => 'Impossible de récupérer la météo.';

  @override
  String get weatherUnavailable =>
      'Impossible de récupérer la météo locale. Veuillez réessayer.';

  @override
  String get coursesAndAssignments => 'Cours et travaux';

  @override
  String get addCourse => 'Ajouter un cours';

  @override
  String get notes => 'Les notes';

  @override
  String get courses => 'Cours';

  @override
  String get assignments => 'Travaux';

  @override
  String get listView => 'Liste';

  @override
  String get gridView => 'Grille';

  @override
  String get calendar => 'Calendrier';

  @override
  String get edit => 'Modifier';

  @override
  String get delete => 'Supprimer';

  @override
  String get editCourse => 'Modifier le cours';

  @override
  String get deleteCourse => 'Supprimer le cours';

  @override
  String get showCompletedAssignments => 'Afficher les travaux terminés';

  @override
  String get noMatchingAssignments =>
      'Aucun travail ne correspond à cette vue.';

  @override
  String get allCourses => 'Tous les cours';

  @override
  String get showEveryAssignment => 'Afficher tous les travaux';

  @override
  String get atTime => 'à';

  @override
  String get editDailyGoal => 'Modifier l’objectif quotidien';

  @override
  String get studyCourse => 'Cours à étudier';

  @override
  String get timer => 'Minuteur';

  @override
  String get stopwatch => 'Chronomètre';

  @override
  String get sessionLength => 'Durée de la séance';

  @override
  String get start => 'Démarrer';

  @override
  String get pause => 'Pause';

  @override
  String get resume => 'Reprendre';

  @override
  String get saveSession => 'Enregistrer la séance';

  @override
  String get reset => 'Réinitialiser';

  @override
  String get readyToStudy => 'Prêt à étudier';

  @override
  String get paused => 'En pause';

  @override
  String get studying => 'Étude en cours';

  @override
  String get stopwatchRunning => 'Chronomètre en cours';

  @override
  String get sessionComplete => 'Terminé — enregistrez votre séance';

  @override
  String get chooseCourseToContinue =>
      'Choisissez un cours pour continuer ou enregistrer';

  @override
  String get sessionHistory => 'Historique des séances';

  @override
  String get noSavedSessions => 'Aucune séance enregistrée.';

  @override
  String get resetStopwatch => 'Réinitialiser le chronomètre ?';

  @override
  String get resetTimer => 'Réinitialiser le minuteur ?';

  @override
  String get discardStudyTime => 'Le temps d’étude non enregistré sera perdu.';

  @override
  String get minutesPerDay => 'Minutes par jour (1–1440)';

  @override
  String get invalidGoal => 'Entrez un nombre entier de 1 à 1440';

  @override
  String get studyAlert =>
      'Une alerte de fin est programmée sur Android. Sa livraison peut être retardée.';

  @override
  String get studyInstructions =>
      'L’enregistrement conserve le temps écoulé, y compris les séances partielles. Le minuteur continue lorsque vous changez d’onglet. Les séances et objectifs enregistrés sont conservés après le redémarrage. Le temps non enregistré est perdu à la fermeture. Le démarrage du minuteur peut demander l’autorisation de notification.';

  @override
  String get yourProgress => 'Votre progression';

  @override
  String get progressDescription =>
      'Calculée à partir de vos travaux et séances d’étude enregistrées.';

  @override
  String get studyTimeByCourse => 'Temps d’étude par cours';

  @override
  String get studyTrends => 'Tendances d’étude';

  @override
  String get dailyStudyActivity => 'Activité d’étude quotidienne';

  @override
  String get weeklyStudyDescription =>
      'Minutes d’étude enregistrées au cours des 7 derniers jours.';

  @override
  String get noWeeklyStudy =>
      'Aucun temps d’étude enregistré au cours des 7 derniers jours.';

  @override
  String get totalStudyTime => 'Temps total d’étude';

  @override
  String get lastSevenDays => '7 derniers jours';

  @override
  String get savedSessions => 'Séances enregistrées';

  @override
  String get noAssignments =>
      'Aucun travail. Ajoutez-en un dans la section Études.';

  @override
  String get remaining => 'restants';

  @override
  String get overdue => 'en retard';

  @override
  String get completed => 'terminés';

  @override
  String get outOf => 'sur';

  @override
  String get courseBreakdown =>
      'Enregistrez une séance pour voir la répartition par cours.';

  @override
  String get insightsDescription =>
      'Seules les séances enregistrées sont comptabilisées. Chaque séance compte pour le jour où elle a été terminée. Les séances restent disponibles après le redémarrage.';

  @override
  String get assignmentProgressChart => 'Progression des travaux';

  @override
  String get assignmentsTotal => 'travaux au total';

  @override
  String get weeklyTotal => 'Total hebdomadaire';

  @override
  String get dailyAverage => 'Moyenne quotidienne';

  @override
  String get minutesStudied => 'Minutes d’étude';

  @override
  String get week => 'Semaine';

  @override
  String get month => 'Mois';

  @override
  String get trendDescription =>
      'Suivez l’évolution de votre activité d’étude au fil du temps.';

  @override
  String get studyDurationMinutes => 'Durée d’étude en minutes';

  @override
  String get campusDirectory => 'Répertoire du campus';

  @override
  String get directoryDescription =>
      'Trouvez des bâtiments, des espaces d’étude, des restaurants et des services.';

  @override
  String get viewCampusMap => 'Voir la carte du campus';

  @override
  String get searchLocations => 'Rechercher des lieux sur le campus...';

  @override
  String get favoritesOnly => 'Favoris uniquement';

  @override
  String get removeFavourite => 'Retirer des favoris';

  @override
  String get saveFavourite => 'Ajouter aux favoris';

  @override
  String get noLocations => 'Aucun lieu trouvé.';

  @override
  String get directoryFooter => 'Répertoire du campus • Carte interactive';

  @override
  String get allCategories => 'Tous';

  @override
  String get studySpaces => 'Étude';

  @override
  String get food => 'Restauration';

  @override
  String get buildings => 'Bâtiments';

  @override
  String get services => 'Services';

  @override
  String get description => 'Description';

  @override
  String get address => 'Adresse';

  @override
  String get viewOnCampusMap => 'Voir sur la carte du campus';

  @override
  String get showAllLocations => 'Afficher tous les lieux';
=======
>>>>>>> 250505917ead3b31cb8f5788713013ec50930ece
}
