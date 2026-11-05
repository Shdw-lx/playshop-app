// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appName => 'PlayShop';

  @override
  String get actionRetry => 'Réessayer';

  @override
  String get actionSignIn => 'Se connecter';

  @override
  String get actionSignOut => 'Se déconnecter';

  @override
  String get actionSkip => 'Passer';

  @override
  String get actionBack => 'Précédent';

  @override
  String get actionNext => 'Suivant';

  @override
  String get actionStart => 'Commencer';

  @override
  String get actionCreateAccount => 'Créer mon compte';

  @override
  String get stateLoading => 'Chargement…';

  @override
  String get stateEmptyTitle => 'Rien à afficher pour le moment';

  @override
  String get stateUnavailableTitle => 'Indisponible pour le moment';

  @override
  String get errorNetwork =>
      'Connexion impossible. Vérifiez votre réseau et réessayez.';

  @override
  String get errorTimeout =>
      'Le serveur met trop de temps à répondre. Réessayez.';

  @override
  String get errorUnauthorized => 'Votre session a expiré. Reconnectez-vous.';

  @override
  String get errorForbidden =>
      'Vous n\'avez pas l\'autorisation d\'effectuer cette action.';

  @override
  String get errorNotFound => 'Contenu introuvable.';

  @override
  String get errorConflict =>
      'Cette action n\'est plus possible (la situation a changé). Actualisez et réessayez.';

  @override
  String get errorValidation =>
      'Certaines informations sont invalides. Vérifiez les champs signalés.';

  @override
  String get errorRateLimited =>
      'Trop de tentatives. Patientez un instant avant de réessayer.';

  @override
  String get errorServer =>
      'Un problème est survenu de notre côté. Réessayez plus tard.';

  @override
  String get errorUnknown => 'Une erreur est survenue.';

  @override
  String get fieldRequired => 'Ce champ est obligatoire.';

  @override
  String get fieldInvalidEmail => 'Adresse e-mail invalide.';

  @override
  String get fieldInvalidPhone => 'Numéro de téléphone invalide.';

  @override
  String get navHome => 'Accueil';

  @override
  String get navDiscover => 'Découvrir';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profil';

  @override
  String get navCreate => 'Publier';

  @override
  String get signInDevButton => 'Connexion de test (dev)';

  @override
  String get splashTagline => 'Regarde. Découvre. Achète sur place.';

  @override
  String get onboarding1Line1 => 'Bienvenue sur';

  @override
  String get onboarding1Body =>
      'Découvre, achète et profite d\'une expérience shopping unique.';

  @override
  String get onboarding2Line1 => 'Explore';

  @override
  String get onboarding2Prefix => 'les meilleures';

  @override
  String get onboarding2Accent => 'boutiques';

  @override
  String get onboarding2Body =>
      'Trouve tes boutiques préférées près de chez toi et parcours leurs vitrines.';

  @override
  String get onboarding3Line1 => 'Récupère ta commande';

  @override
  String get onboarding3Prefix => 'directement en';

  @override
  String get onboarding3Accent => 'boutique';

  @override
  String get onboarding3Body =>
      'Tu inspectes l\'article sur place, puis tu confirmes la remise.';

  @override
  String get onboarding4Line1 => 'Paie en toute sécurité';

  @override
  String get onboarding4Prefix => 'avec';

  @override
  String get onboarding4Body =>
      'Ton paiement est protégé jusqu\'à ta confirmation. Gagne aussi des récompenses sur tes achats éligibles.';
}
