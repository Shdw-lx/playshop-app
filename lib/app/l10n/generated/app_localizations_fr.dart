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
  String get actionSignIn => 'Se connecter';

  @override
  String get actionSignOut => 'Se déconnecter';

  @override
  String get signInDevButton => 'Connexion de test (dev)';

  @override
  String get navCreate => 'Publier';

  @override
  String get splashTagline => 'Regarde. Découvre. Achète sur place.';

  @override
  String get actionSkip => 'Passer';

  @override
  String get actionNext => 'Suivant';

  @override
  String get actionStart => 'Commencer';

  @override
  String get actionSee => 'Voir';

  @override
  String get onboarding1Title => 'Regarde, et trouve ce qui te plaît';

  @override
  String get onboarding1Body =>
      'Un fil de vidéos et de photos de boutiques près de chez toi. Aucun compte requis pour explorer.';

  @override
  String get onboarding1OfferTitle => 'Robe wax, taille M';

  @override
  String get onboarding1OfferCaption => 'Retrait en boutique';

  @override
  String get onboarding2Title => 'Une offre vue, une offre vraie';

  @override
  String get onboarding2Body =>
      'Le prix affiché est celui de la boutique. Tu paies via PlayShop, tu inspectes sur place, puis tu confirmes.';

  @override
  String get onboarding2OfferTitle => 'Casque audio';

  @override
  String get onboarding2OfferCaption => 'Inspection sur place';

  @override
  String get onboarding3Title => 'Ouvre ta boutique, garde ton compte';

  @override
  String get onboarding3Body =>
      'Produits, services ou les deux. Un seul compte pour acheter, publier et vendre.';

  @override
  String get onboarding3OfferTitle => 'Massage relaxant';

  @override
  String get onboarding3OfferCaption => 'Sur réservation';
}
