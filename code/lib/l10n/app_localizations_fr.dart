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
}
