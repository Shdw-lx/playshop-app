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
/// import 'generated/app_localizations.dart';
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

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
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

  /// No description provided for @appName.
  ///
  /// In fr, this message translates to:
  /// **'PlayShop'**
  String get appName;

  /// No description provided for @actionRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get actionRetry;

  /// No description provided for @stateLoading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get stateLoading;

  /// No description provided for @stateEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien à afficher pour le moment'**
  String get stateEmptyTitle;

  /// No description provided for @stateUnavailableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Indisponible pour le moment'**
  String get stateUnavailableTitle;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez votre réseau et réessayez.'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Le serveur met trop de temps à répondre. Réessayez.'**
  String get errorTimeout;

  /// No description provided for @errorUnauthorized.
  ///
  /// In fr, this message translates to:
  /// **'Votre session a expiré. Reconnectez-vous.'**
  String get errorUnauthorized;

  /// No description provided for @errorForbidden.
  ///
  /// In fr, this message translates to:
  /// **'Vous n\'avez pas l\'autorisation d\'effectuer cette action.'**
  String get errorForbidden;

  /// No description provided for @errorNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Contenu introuvable.'**
  String get errorNotFound;

  /// No description provided for @errorConflict.
  ///
  /// In fr, this message translates to:
  /// **'Cette action n\'est plus possible (la situation a changé). Actualisez et réessayez.'**
  String get errorConflict;

  /// No description provided for @errorValidation.
  ///
  /// In fr, this message translates to:
  /// **'Certaines informations sont invalides. Vérifiez les champs signalés.'**
  String get errorValidation;

  /// No description provided for @errorRateLimited.
  ///
  /// In fr, this message translates to:
  /// **'Trop de tentatives. Patientez un instant avant de réessayer.'**
  String get errorRateLimited;

  /// No description provided for @errorServer.
  ///
  /// In fr, this message translates to:
  /// **'Un problème est survenu de notre côté. Réessayez plus tard.'**
  String get errorServer;

  /// No description provided for @errorUnknown.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue.'**
  String get errorUnknown;

  /// No description provided for @fieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ce champ est obligatoire.'**
  String get fieldRequired;

  /// No description provided for @fieldInvalidEmail.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail invalide.'**
  String get fieldInvalidEmail;

  /// No description provided for @fieldInvalidPhone.
  ///
  /// In fr, this message translates to:
  /// **'Numéro de téléphone invalide.'**
  String get fieldInvalidPhone;

  /// No description provided for @navHome.
  ///
  /// In fr, this message translates to:
  /// **'Accueil'**
  String get navHome;

  /// No description provided for @navDiscover.
  ///
  /// In fr, this message translates to:
  /// **'Découvrir'**
  String get navDiscover;

  /// No description provided for @navMessages.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get navMessages;

  /// No description provided for @navProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get navProfile;

  /// No description provided for @actionSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get actionSignIn;

  /// No description provided for @actionSignOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get actionSignOut;

  /// No description provided for @signInDevButton.
  ///
  /// In fr, this message translates to:
  /// **'Connexion de test (dev)'**
  String get signInDevButton;

  /// No description provided for @navCreate.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get navCreate;

  /// No description provided for @splashTagline.
  ///
  /// In fr, this message translates to:
  /// **'Regarde. Découvre. Achète sur place.'**
  String get splashTagline;

  /// No description provided for @actionSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get actionSkip;

  /// No description provided for @actionNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get actionNext;

  /// No description provided for @actionStart.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get actionStart;

  /// No description provided for @actionSee.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get actionSee;

  /// No description provided for @onboarding1Title.
  ///
  /// In fr, this message translates to:
  /// **'Regarde, et trouve ce qui te plaît'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In fr, this message translates to:
  /// **'Un fil de vidéos et de photos de boutiques près de chez toi. Aucun compte requis pour explorer.'**
  String get onboarding1Body;

  /// No description provided for @onboarding1OfferTitle.
  ///
  /// In fr, this message translates to:
  /// **'Robe wax, taille M'**
  String get onboarding1OfferTitle;

  /// No description provided for @onboarding1OfferCaption.
  ///
  /// In fr, this message translates to:
  /// **'Retrait en boutique'**
  String get onboarding1OfferCaption;

  /// No description provided for @onboarding2Title.
  ///
  /// In fr, this message translates to:
  /// **'Une offre vue, une offre vraie'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In fr, this message translates to:
  /// **'Le prix affiché est celui de la boutique. Tu paies via PlayShop, tu inspectes sur place, puis tu confirmes.'**
  String get onboarding2Body;

  /// No description provided for @onboarding2OfferTitle.
  ///
  /// In fr, this message translates to:
  /// **'Casque audio'**
  String get onboarding2OfferTitle;

  /// No description provided for @onboarding2OfferCaption.
  ///
  /// In fr, this message translates to:
  /// **'Inspection sur place'**
  String get onboarding2OfferCaption;

  /// No description provided for @onboarding3Title.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre ta boutique, garde ton compte'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In fr, this message translates to:
  /// **'Produits, services ou les deux. Un seul compte pour acheter, publier et vendre.'**
  String get onboarding3Body;

  /// No description provided for @onboarding3OfferTitle.
  ///
  /// In fr, this message translates to:
  /// **'Massage relaxant'**
  String get onboarding3OfferTitle;

  /// No description provided for @onboarding3OfferCaption.
  ///
  /// In fr, this message translates to:
  /// **'Sur réservation'**
  String get onboarding3OfferCaption;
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
