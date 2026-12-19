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

  /// No description provided for @actionSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get actionSkip;

  /// No description provided for @actionBack.
  ///
  /// In fr, this message translates to:
  /// **'Précédent'**
  String get actionBack;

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

  /// No description provided for @actionCreateAccount.
  ///
  /// In fr, this message translates to:
  /// **'Créer mon compte'**
  String get actionCreateAccount;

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

  /// No description provided for @navCreate.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get navCreate;

  /// No description provided for @signInDevButton.
  ///
  /// In fr, this message translates to:
  /// **'Connexion de test (dev)'**
  String get signInDevButton;

  /// No description provided for @splashTagline.
  ///
  /// In fr, this message translates to:
  /// **'Regarde. Découvre. Achète sur place.'**
  String get splashTagline;

  /// No description provided for @onboarding1Line1.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue sur'**
  String get onboarding1Line1;

  /// No description provided for @onboarding1Body.
  ///
  /// In fr, this message translates to:
  /// **'Découvre, achète et profite d\'une expérience shopping unique.'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Line1.
  ///
  /// In fr, this message translates to:
  /// **'Explore'**
  String get onboarding2Line1;

  /// No description provided for @onboarding2Prefix.
  ///
  /// In fr, this message translates to:
  /// **'les meilleures'**
  String get onboarding2Prefix;

  /// No description provided for @onboarding2Accent.
  ///
  /// In fr, this message translates to:
  /// **'boutiques'**
  String get onboarding2Accent;

  /// No description provided for @onboarding2Body.
  ///
  /// In fr, this message translates to:
  /// **'Trouve tes boutiques préférées près de chez toi et parcours leurs vitrines.'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Line1.
  ///
  /// In fr, this message translates to:
  /// **'Récupère ta commande'**
  String get onboarding3Line1;

  /// No description provided for @onboarding3Prefix.
  ///
  /// In fr, this message translates to:
  /// **'directement en'**
  String get onboarding3Prefix;

  /// No description provided for @onboarding3Accent.
  ///
  /// In fr, this message translates to:
  /// **'boutique'**
  String get onboarding3Accent;

  /// No description provided for @onboarding3Body.
  ///
  /// In fr, this message translates to:
  /// **'Tu inspectes l\'article sur place, puis tu confirmes la remise.'**
  String get onboarding3Body;

  /// No description provided for @onboarding4Line1.
  ///
  /// In fr, this message translates to:
  /// **'Paie en toute sécurité'**
  String get onboarding4Line1;

  /// No description provided for @onboarding4Prefix.
  ///
  /// In fr, this message translates to:
  /// **'avec'**
  String get onboarding4Prefix;

  /// No description provided for @onboarding4Body.
  ///
  /// In fr, this message translates to:
  /// **'Ton paiement est protégé jusqu\'à ta confirmation. Gagne aussi des récompenses sur tes achats éligibles.'**
  String get onboarding4Body;

  /// No description provided for @actionGoBack.
  ///
  /// In fr, this message translates to:
  /// **'Retour'**
  String get actionGoBack;

  /// No description provided for @actionShowPassword.
  ///
  /// In fr, this message translates to:
  /// **'Afficher le mot de passe'**
  String get actionShowPassword;

  /// No description provided for @actionHidePassword.
  ///
  /// In fr, this message translates to:
  /// **'Masquer le mot de passe'**
  String get actionHidePassword;

  /// No description provided for @commonComingSoon.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible.'**
  String get commonComingSoon;

  /// No description provided for @fieldEmailHint.
  ///
  /// In fr, this message translates to:
  /// **'Adresse e-mail'**
  String get fieldEmailHint;

  /// No description provided for @fieldPasswordHint.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get fieldPasswordHint;

  /// No description provided for @fieldFullNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fieldFullNameHint;

  /// No description provided for @fieldPasswordTooShort.
  ///
  /// In fr, this message translates to:
  /// **'8 caractères minimum.'**
  String get fieldPasswordTooShort;

  /// No description provided for @signInTitle.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour !'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour continuer'**
  String get signInSubtitle;

  /// No description provided for @authRememberMe.
  ///
  /// In fr, this message translates to:
  /// **'Se souvenir de moi'**
  String get authRememberMe;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get authForgotPasswordLink;

  /// No description provided for @authSignInSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authSignInSubmit;

  /// No description provided for @authOr.
  ///
  /// In fr, this message translates to:
  /// **'ou'**
  String get authOr;

  /// No description provided for @authContinueWithGoogle.
  ///
  /// In fr, this message translates to:
  /// **'Continuer avec Google'**
  String get authContinueWithGoogle;

  /// No description provided for @authNoAccountYet.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get authNoAccountYet;

  /// No description provided for @authSignUpLink.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get authSignUpLink;

  /// No description provided for @authHaveAccount.
  ///
  /// In fr, this message translates to:
  /// **'Déjà un compte ?'**
  String get authHaveAccount;

  /// No description provided for @authSignInLink.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get authSignInLink;

  /// No description provided for @signUpTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créez votre compte'**
  String get signUpTitle;

  /// No description provided for @signUpSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Rejoignez notre communauté !'**
  String get signUpSubtitle;

  /// No description provided for @authAcceptPrefix.
  ///
  /// In fr, this message translates to:
  /// **'J\'accepte les '**
  String get authAcceptPrefix;

  /// No description provided for @authTermsLink.
  ///
  /// In fr, this message translates to:
  /// **'conditions d\'utilisation'**
  String get authTermsLink;

  /// No description provided for @authAcceptMiddle.
  ///
  /// In fr, this message translates to:
  /// **' et la '**
  String get authAcceptMiddle;

  /// No description provided for @authPrivacyLink.
  ///
  /// In fr, this message translates to:
  /// **'politique de confidentialité'**
  String get authPrivacyLink;

  /// No description provided for @authTermsRequired.
  ///
  /// In fr, this message translates to:
  /// **'Vous devez accepter les conditions pour continuer.'**
  String get authTermsRequired;

  /// No description provided for @authSignUpSubmit.
  ///
  /// In fr, this message translates to:
  /// **'S\'inscrire'**
  String get authSignUpSubmit;

  /// No description provided for @forgotTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe oublié ?'**
  String get forgotTitle;

  /// No description provided for @forgotBody.
  ///
  /// In fr, this message translates to:
  /// **'Pas de souci ! Entrez votre adresse e-mail et nous vous enverrons un lien pour réinitialiser votre mot de passe.'**
  String get forgotBody;

  /// No description provided for @forgotSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer le lien'**
  String get forgotSend;

  /// No description provided for @forgotSentTitle.
  ///
  /// In fr, this message translates to:
  /// **'Lien envoyé'**
  String get forgotSentTitle;

  /// No description provided for @forgotSentBody.
  ///
  /// In fr, this message translates to:
  /// **'Si un compte existe pour cette adresse, un lien de réinitialisation vient d\'être envoyé. Pensez à vérifier vos spams.'**
  String get forgotSentBody;

  /// No description provided for @authBackToSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Retour à la connexion'**
  String get authBackToSignIn;

  /// No description provided for @authErrorInvalidCredentials.
  ///
  /// In fr, this message translates to:
  /// **'E-mail ou mot de passe incorrect.'**
  String get authErrorInvalidCredentials;

  /// No description provided for @authErrorEmailTaken.
  ///
  /// In fr, this message translates to:
  /// **'Un compte existe déjà avec cette adresse e-mail.'**
  String get authErrorEmailTaken;

  /// No description provided for @authErrorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Connexion impossible. Vérifiez votre réseau et réessayez.'**
  String get authErrorNetwork;

  /// No description provided for @authErrorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue. Réessayez.'**
  String get authErrorGeneric;

  /// No description provided for @actionExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explorer'**
  String get actionExplore;

  /// No description provided for @gateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour continuer'**
  String get gateTitle;

  /// No description provided for @gateBody.
  ///
  /// In fr, this message translates to:
  /// **'Pour aimer, commenter ou commander, il faut un compte PlayShop. Vous gardez l\'accès à tout le reste sans compte.'**
  String get gateBody;

  /// No description provided for @gateLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get gateLater;

  /// No description provided for @profileGuestTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour accéder à votre profil'**
  String get profileGuestTitle;

  /// No description provided for @profileGuestBody.
  ///
  /// In fr, this message translates to:
  /// **'Retrouvez vos publications, vos abonnés et vos boutiques au même endroit.'**
  String get profileGuestBody;

  /// No description provided for @profileEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get profileEdit;

  /// No description provided for @profilePosts.
  ///
  /// In fr, this message translates to:
  /// **'Publications'**
  String get profilePosts;

  /// No description provided for @profileFollowers.
  ///
  /// In fr, this message translates to:
  /// **'Abonnés'**
  String get profileFollowers;

  /// No description provided for @profileFollowing.
  ///
  /// In fr, this message translates to:
  /// **'Abonnements'**
  String get profileFollowing;

  /// No description provided for @profileTabAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get profileTabAbout;

  /// No description provided for @profileRoleClient.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get profileRoleClient;

  /// No description provided for @profileRoleCreator.
  ///
  /// In fr, this message translates to:
  /// **'Créateur'**
  String get profileRoleCreator;

  /// No description provided for @profileMyShops.
  ///
  /// In fr, this message translates to:
  /// **'Mes boutiques'**
  String get profileMyShops;

  /// No description provided for @profileEmptyPosts.
  ///
  /// In fr, this message translates to:
  /// **'Aucune publication pour l\'instant'**
  String get profileEmptyPosts;

  /// No description provided for @profileEmptyPostsCta.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get profileEmptyPostsCta;

  /// No description provided for @profileAboutBio.
  ///
  /// In fr, this message translates to:
  /// **'Biographie'**
  String get profileAboutBio;

  /// No description provided for @profileAboutCountry.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get profileAboutCountry;

  /// No description provided for @profileAboutMember.
  ///
  /// In fr, this message translates to:
  /// **'Membre depuis'**
  String get profileAboutMember;

  /// No description provided for @profileShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get profileShare;

  /// No description provided for @profileMore.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get profileMore;

  /// No description provided for @profileChangePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Changer la photo'**
  String get profileChangePhoto;

  /// No description provided for @profileSettings.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get profileSettings;

  /// No description provided for @profileAddName.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez votre nom'**
  String get profileAddName;

  /// No description provided for @profileAddBio.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez une bio'**
  String get profileAddBio;

  /// No description provided for @profileAboutEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Complétez votre profil pour vous présenter.'**
  String get profileAboutEmpty;

  /// No description provided for @profileAboutComplete.
  ///
  /// In fr, this message translates to:
  /// **'Compléter'**
  String get profileAboutComplete;

  /// No description provided for @editProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le profil'**
  String get editProfileTitle;

  /// No description provided for @editNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom public'**
  String get editNameLabel;

  /// No description provided for @editHandleLabel.
  ///
  /// In fr, this message translates to:
  /// **'Identifiant'**
  String get editHandleLabel;

  /// No description provided for @editBioLabel.
  ///
  /// In fr, this message translates to:
  /// **'Biographie'**
  String get editBioLabel;

  /// No description provided for @editCountryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get editCountryLabel;

  /// No description provided for @editSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get editSave;

  /// No description provided for @editChangeBanner.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get editChangeBanner;

  /// No description provided for @profileSaved.
  ///
  /// In fr, this message translates to:
  /// **'Profil mis à jour.'**
  String get profileSaved;

  /// No description provided for @fieldHandleInvalid.
  ///
  /// In fr, this message translates to:
  /// **'3 à 30 caractères : lettres, chiffres, point ou tiret bas.'**
  String get fieldHandleInvalid;

  /// No description provided for @actionContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get actionContinue;

  /// No description provided for @createShopTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer une boutique'**
  String get createShopTitle;

  /// No description provided for @createShopStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String createShopStep(int current, int total);

  /// No description provided for @createShopKindTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quel type de boutique ?'**
  String get createShopKindTitle;

  /// No description provided for @createShopKindBody.
  ///
  /// In fr, this message translates to:
  /// **'Choisissez le type de votre boutique pour commencer.'**
  String get createShopKindBody;

  /// No description provided for @createShopKindHint.
  ///
  /// In fr, this message translates to:
  /// **'Votre activité n\'est pas dans la liste ? Vous pourrez la décrire à l\'étape suivante.'**
  String get createShopKindHint;

  /// No description provided for @shopKindProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get shopKindProducts;

  /// No description provided for @shopKindProductsDesc.
  ///
  /// In fr, this message translates to:
  /// **'Vendez des articles physiques'**
  String get shopKindProductsDesc;

  /// No description provided for @shopKindServices.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get shopKindServices;

  /// No description provided for @shopKindServicesDesc.
  ///
  /// In fr, this message translates to:
  /// **'Proposez vos services'**
  String get shopKindServicesDesc;

  /// No description provided for @shopKindMixed.
  ///
  /// In fr, this message translates to:
  /// **'Mixte'**
  String get shopKindMixed;

  /// No description provided for @shopKindMixedDesc.
  ///
  /// In fr, this message translates to:
  /// **'Produits et services'**
  String get shopKindMixedDesc;

  /// No description provided for @createShopDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Présentez votre boutique'**
  String get createShopDetailsTitle;

  /// No description provided for @createShopDetailsBody.
  ///
  /// In fr, this message translates to:
  /// **'Ces informations seront visibles sur votre vitrine.'**
  String get createShopDetailsBody;

  /// No description provided for @shopNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la boutique'**
  String get shopNameHint;

  /// No description provided for @shopDescriptionHint.
  ///
  /// In fr, this message translates to:
  /// **'Décrivez votre activité en quelques mots'**
  String get shopDescriptionHint;

  /// No description provided for @shopCategoryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Activité'**
  String get shopCategoryTitle;

  /// No description provided for @shopCategoryFashion.
  ///
  /// In fr, this message translates to:
  /// **'Mode'**
  String get shopCategoryFashion;

  /// No description provided for @shopCategoryTech.
  ///
  /// In fr, this message translates to:
  /// **'Tech'**
  String get shopCategoryTech;

  /// No description provided for @shopCategoryBeauty.
  ///
  /// In fr, this message translates to:
  /// **'Beauté'**
  String get shopCategoryBeauty;

  /// No description provided for @shopCategoryHome.
  ///
  /// In fr, this message translates to:
  /// **'Maison'**
  String get shopCategoryHome;

  /// No description provided for @shopCategoryOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get shopCategoryOther;

  /// No description provided for @createShopPlaceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Où vous trouver ?'**
  String get createShopPlaceTitle;

  /// No description provided for @createShopPlaceBody.
  ///
  /// In fr, this message translates to:
  /// **'Vos clients pourront retirer leurs articles en boutique.'**
  String get createShopPlaceBody;

  /// No description provided for @shopCityHint.
  ///
  /// In fr, this message translates to:
  /// **'Ville'**
  String get shopCityHint;

  /// No description provided for @shopAreaHint.
  ///
  /// In fr, this message translates to:
  /// **'Quartier (facultatif)'**
  String get shopAreaHint;

  /// No description provided for @shopCountryHint.
  ///
  /// In fr, this message translates to:
  /// **'Pays'**
  String get shopCountryHint;

  /// No description provided for @createShopSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Créer ma boutique'**
  String get createShopSubmit;

  /// No description provided for @createShopDone.
  ///
  /// In fr, this message translates to:
  /// **'Boutique créée.'**
  String get createShopDone;

  /// No description provided for @shopNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette boutique n\'est pas disponible pour le moment. Elle est peut-être en cours de vérification.'**
  String get shopNotFound;

  /// No description provided for @shopVerified.
  ///
  /// In fr, this message translates to:
  /// **'Boutique vérifiée'**
  String get shopVerified;

  /// No description provided for @shopStatFollowers.
  ///
  /// In fr, this message translates to:
  /// **'Abonnés'**
  String get shopStatFollowers;

  /// No description provided for @shopStatOffers.
  ///
  /// In fr, this message translates to:
  /// **'Offres'**
  String get shopStatOffers;

  /// No description provided for @shopStatRating.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get shopStatRating;

  /// No description provided for @shopTabProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get shopTabProducts;

  /// No description provided for @shopTabServices.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get shopTabServices;

  /// No description provided for @shopTabReviews.
  ///
  /// In fr, this message translates to:
  /// **'Avis'**
  String get shopTabReviews;

  /// No description provided for @shopTabAbout.
  ///
  /// In fr, this message translates to:
  /// **'À propos'**
  String get shopTabAbout;

  /// No description provided for @shopEmptyProducts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit pour l\'instant.'**
  String get shopEmptyProducts;

  /// No description provided for @shopEmptyServices.
  ///
  /// In fr, this message translates to:
  /// **'Aucun service pour l\'instant.'**
  String get shopEmptyServices;

  /// No description provided for @shopEmptyReviews.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore d\'avis.'**
  String get shopEmptyReviews;

  /// No description provided for @shopAboutDescription.
  ///
  /// In fr, this message translates to:
  /// **'Description'**
  String get shopAboutDescription;

  /// No description provided for @shopAboutActivity.
  ///
  /// In fr, this message translates to:
  /// **'Activité'**
  String get shopAboutActivity;

  /// No description provided for @shopAboutLocation.
  ///
  /// In fr, this message translates to:
  /// **'Localisation'**
  String get shopAboutLocation;

  /// No description provided for @shopAboutSince.
  ///
  /// In fr, this message translates to:
  /// **'Sur PlayShop depuis'**
  String get shopAboutSince;

  /// No description provided for @feedSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get feedSearch;

  /// No description provided for @feedNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get feedNotifications;

  /// No description provided for @feedVisitorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Découvrez des produits incroyables !'**
  String get feedVisitorTitle;

  /// No description provided for @feedVisitorBody.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour profiter de toutes les fonctionnalités.'**
  String get feedVisitorBody;

  /// No description provided for @feedPopularTitle.
  ///
  /// In fr, this message translates to:
  /// **'Publications populaires'**
  String get feedPopularTitle;

  /// No description provided for @feedPopularEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Les publications populaires apparaîtront ici.'**
  String get feedPopularEmpty;

  /// No description provided for @feedComposerHint.
  ///
  /// In fr, this message translates to:
  /// **'Quoi de neuf ?'**
  String get feedComposerHint;

  /// No description provided for @feedComposerPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get feedComposerPhoto;

  /// No description provided for @feedComposerVideo.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo'**
  String get feedComposerVideo;

  /// No description provided for @feedComposerProduct.
  ///
  /// In fr, this message translates to:
  /// **'Produit'**
  String get feedComposerProduct;

  /// No description provided for @feedEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rien à voir pour l\'instant'**
  String get feedEmptyTitle;

  /// No description provided for @feedEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Les publications des boutiques et des créateurs que vous suivez apparaîtront ici.'**
  String get feedEmptyBody;

  /// No description provided for @feedErrorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger le fil'**
  String get feedErrorTitle;

  /// No description provided for @feedErrorBody.
  ///
  /// In fr, this message translates to:
  /// **'Réessaie dans un instant.'**
  String get feedErrorBody;

  /// No description provided for @postJustNow.
  ///
  /// In fr, this message translates to:
  /// **'à l\'instant'**
  String get postJustNow;

  /// No description provided for @postMinutesAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} min'**
  String postMinutesAgo(int count);

  /// No description provided for @postHoursAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} h'**
  String postHoursAgo(int count);

  /// No description provided for @postDaysAgo.
  ///
  /// In fr, this message translates to:
  /// **'il y a {count} j'**
  String postDaysAgo(int count);

  /// No description provided for @postMenu.
  ///
  /// In fr, this message translates to:
  /// **'Options de la publication'**
  String get postMenu;

  /// No description provided for @postDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get postDelete;

  /// No description provided for @postLike.
  ///
  /// In fr, this message translates to:
  /// **'J\'aime'**
  String get postLike;

  /// No description provided for @postComment.
  ///
  /// In fr, this message translates to:
  /// **'Commenter'**
  String get postComment;

  /// No description provided for @postShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get postShare;

  /// No description provided for @postImageSemantic.
  ///
  /// In fr, this message translates to:
  /// **'Photo de la publication'**
  String get postImageSemantic;

  /// No description provided for @createPostTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle publication'**
  String get createPostTitle;

  /// No description provided for @createPostHint.
  ///
  /// In fr, this message translates to:
  /// **'Quoi de neuf ?'**
  String get createPostHint;

  /// No description provided for @createPostSubmit.
  ///
  /// In fr, this message translates to:
  /// **'Publier'**
  String get createPostSubmit;

  /// No description provided for @createPostRemovePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get createPostRemovePhoto;

  /// No description provided for @createPostPublished.
  ///
  /// In fr, this message translates to:
  /// **'Publication ajoutée'**
  String get createPostPublished;

  /// No description provided for @createPostError.
  ///
  /// In fr, this message translates to:
  /// **'La publication a échoué. Réessaie.'**
  String get createPostError;

  /// No description provided for @createPostPhotoError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ajouter cette photo.'**
  String get createPostPhotoError;

  /// No description provided for @statusesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes statuts'**
  String get statusesTitle;

  /// No description provided for @statusesBannerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Passez au statut supérieur !'**
  String get statusesBannerTitle;

  /// No description provided for @statusesBannerBody.
  ///
  /// In fr, this message translates to:
  /// **'Crée du contenu, ouvre une boutique ou parraine tes amis pour débloquer de nouveaux avantages.'**
  String get statusesBannerBody;

  /// No description provided for @statusActive.
  ///
  /// In fr, this message translates to:
  /// **'Actif'**
  String get statusActive;

  /// No description provided for @statusSoon.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt'**
  String get statusSoon;

  /// No description provided for @statusCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get statusCreate;

  /// No description provided for @statusClientTitle.
  ///
  /// In fr, this message translates to:
  /// **'Client'**
  String get statusClientTitle;

  /// No description provided for @statusClientDesc.
  ///
  /// In fr, this message translates to:
  /// **'Achète, réserve et suis tes boutiques préférées.'**
  String get statusClientDesc;

  /// No description provided for @statusCreatorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créateur'**
  String get statusCreatorTitle;

  /// No description provided for @statusCreatorDesc.
  ///
  /// In fr, this message translates to:
  /// **'Publie des photos et des vidéos pour faire découvrir des produits.'**
  String get statusCreatorDesc;

  /// No description provided for @statusInfluencerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Influenceur'**
  String get statusInfluencerTitle;

  /// No description provided for @statusInfluencerDesc.
  ///
  /// In fr, this message translates to:
  /// **'Fais rayonner les boutiques auprès de ta communauté.'**
  String get statusInfluencerDesc;

  /// No description provided for @statusAmbassadorTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ambassadeur'**
  String get statusAmbassadorTitle;

  /// No description provided for @statusAmbassadorDesc.
  ///
  /// In fr, this message translates to:
  /// **'Parraine de nouveaux membres et gagne des récompenses.'**
  String get statusAmbassadorDesc;

  /// No description provided for @statusOwnerTitle.
  ///
  /// In fr, this message translates to:
  /// **'Propriétaire'**
  String get statusOwnerTitle;

  /// No description provided for @statusOwnerDesc.
  ///
  /// In fr, this message translates to:
  /// **'Ouvre ta boutique et vends tes produits ou services.'**
  String get statusOwnerDesc;

  /// No description provided for @discoverSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un produit ou un service'**
  String get discoverSearchHint;

  /// No description provided for @discoverClear.
  ///
  /// In fr, this message translates to:
  /// **'Effacer la recherche'**
  String get discoverClear;

  /// No description provided for @discoverAll.
  ///
  /// In fr, this message translates to:
  /// **'Toutes'**
  String get discoverAll;

  /// No description provided for @discoverShopsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Boutiques'**
  String get discoverShopsTitle;

  /// No description provided for @discoverEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune offre pour l\'instant'**
  String get discoverEmptyTitle;

  /// No description provided for @discoverEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Les produits et services apparaîtront ici dès qu\'ils seront publiés.'**
  String get discoverEmptyBody;

  /// No description provided for @discoverNoResultsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get discoverNoResultsTitle;

  /// No description provided for @discoverNoResultsBody.
  ///
  /// In fr, this message translates to:
  /// **'Essaie un autre mot ou une autre catégorie.'**
  String get discoverNoResultsBody;

  /// No description provided for @discoverCategories.
  ///
  /// In fr, this message translates to:
  /// **'Catégories'**
  String get discoverCategories;

  /// No description provided for @discoverOffersTitle.
  ///
  /// In fr, this message translates to:
  /// **'Offres'**
  String get discoverOffersTitle;

  /// No description provided for @offerKindProducts.
  ///
  /// In fr, this message translates to:
  /// **'Produits'**
  String get offerKindProducts;

  /// No description provided for @offerKindServices.
  ///
  /// In fr, this message translates to:
  /// **'Services'**
  String get offerKindServices;

  /// No description provided for @offerKindGastronomy.
  ///
  /// In fr, this message translates to:
  /// **'Gastronomie'**
  String get offerKindGastronomy;

  /// No description provided for @offerFieldRequired.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get offerFieldRequired;

  /// No description provided for @offerPriceInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entre un prix valide'**
  String get offerPriceInvalid;

  /// No description provided for @offerAddPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get offerAddPhoto;

  /// No description provided for @offerRemovePhoto.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get offerRemovePhoto;

  /// No description provided for @newOfferTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau produit'**
  String get newOfferTitle;

  /// No description provided for @newOfferNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get newOfferNameLabel;

  /// No description provided for @newOfferNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Robe wax'**
  String get newOfferNameHint;

  /// No description provided for @newOfferCategoryLabel.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get newOfferCategoryLabel;

  /// No description provided for @newOfferCategoryHint.
  ///
  /// In fr, this message translates to:
  /// **'Mode › Robes'**
  String get newOfferCategoryHint;

  /// No description provided for @newOfferPriceLabel.
  ///
  /// In fr, this message translates to:
  /// **'Prix (FCFA)'**
  String get newOfferPriceLabel;

  /// No description provided for @newOfferPriceHint.
  ///
  /// In fr, this message translates to:
  /// **'18 500'**
  String get newOfferPriceHint;

  /// No description provided for @newOfferSizesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Variantes (tailles, séparées par des virgules)'**
  String get newOfferSizesLabel;

  /// No description provided for @newOfferSizesHint.
  ///
  /// In fr, this message translates to:
  /// **'S, M, L, XL'**
  String get newOfferSizesHint;

  /// No description provided for @newOfferStockTitle.
  ///
  /// In fr, this message translates to:
  /// **'Suivre le stock'**
  String get newOfferStockTitle;

  /// No description provided for @newOfferStockHint.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif, mise à jour automatique'**
  String get newOfferStockHint;

  /// No description provided for @newOfferPhotosLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photos (1 min.)'**
  String get newOfferPhotosLabel;

  /// No description provided for @newOfferPhotoRequired.
  ///
  /// In fr, this message translates to:
  /// **'Ajoute au moins une photo.'**
  String get newOfferPhotoRequired;

  /// No description provided for @newOfferSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get newOfferSave;

  /// No description provided for @newOfferSaved.
  ///
  /// In fr, this message translates to:
  /// **'Produit enregistré'**
  String get newOfferSaved;

  /// No description provided for @newOfferError.
  ///
  /// In fr, this message translates to:
  /// **'L\'enregistrement a échoué. Réessaie.'**
  String get newOfferError;

  /// No description provided for @newOfferNoShopTitle.
  ///
  /// In fr, this message translates to:
  /// **'Crée d\'abord ta boutique'**
  String get newOfferNoShopTitle;

  /// No description provided for @newOfferNoShopBody.
  ///
  /// In fr, this message translates to:
  /// **'Un produit appartient à une boutique.'**
  String get newOfferNoShopBody;

  /// No description provided for @newOfferNoShopCta.
  ///
  /// In fr, this message translates to:
  /// **'Créer ma boutique'**
  String get newOfferNoShopCta;

  /// No description provided for @newOfferStorageFull.
  ///
  /// In fr, this message translates to:
  /// **'Espace de stockage plein. Utilise des photos plus légères ou supprime d\'anciennes publications.'**
  String get newOfferStorageFull;

  /// No description provided for @offerFavorite.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get offerFavorite;

  /// No description provided for @offerNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Offre introuvable'**
  String get offerNotFound;

  /// No description provided for @offerSizeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Taille'**
  String get offerSizeLabel;

  /// No description provided for @offerMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get offerMessage;

  /// No description provided for @offerBuy.
  ///
  /// In fr, this message translates to:
  /// **'Acheter · {price}'**
  String offerBuy(String price);

  /// No description provided for @offerReserve.
  ///
  /// In fr, this message translates to:
  /// **'Réserver · {price}'**
  String offerReserve(String price);

  /// No description provided for @offerOrder.
  ///
  /// In fr, this message translates to:
  /// **'Commander · {price}'**
  String offerOrder(String price);

  /// No description provided for @offerPickupTitle.
  ///
  /// In fr, this message translates to:
  /// **'Retrait en boutique'**
  String get offerPickupTitle;

  /// No description provided for @offerPickupBody.
  ///
  /// In fr, this message translates to:
  /// **'Tu inspectes l\'article sur place avant de confirmer. PlayShop ne gère aucune livraison.'**
  String get offerPickupBody;

  /// No description provided for @offerQuantityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Quantité'**
  String get offerQuantityLabel;

  /// No description provided for @offerQuantityLess.
  ///
  /// In fr, this message translates to:
  /// **'Diminuer la quantité'**
  String get offerQuantityLess;

  /// No description provided for @offerQuantityMore.
  ///
  /// In fr, this message translates to:
  /// **'Augmenter la quantité'**
  String get offerQuantityMore;

  /// No description provided for @catalogTitle.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue'**
  String get catalogTitle;

  /// No description provided for @catalogAdd.
  ///
  /// In fr, this message translates to:
  /// **'+ Ajouter'**
  String get catalogAdd;

  /// No description provided for @catalogOpenOffer.
  ///
  /// In fr, this message translates to:
  /// **'Voir la fiche'**
  String get catalogOpenOffer;

  /// No description provided for @catalogEmptyProducts.
  ///
  /// In fr, this message translates to:
  /// **'Aucun produit pour l\'instant'**
  String get catalogEmptyProducts;

  /// No description provided for @catalogEmptyServices.
  ///
  /// In fr, this message translates to:
  /// **'Aucun service pour l\'instant'**
  String get catalogEmptyServices;

  /// No description provided for @catalogEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Ce que tu ajoutes ici apparaît dans Découvrir.'**
  String get catalogEmptyBody;

  /// No description provided for @offerStatusAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible'**
  String get offerStatusAvailable;

  /// No description provided for @offerStatusOutOfStock.
  ///
  /// In fr, this message translates to:
  /// **'Rupture'**
  String get offerStatusOutOfStock;

  /// No description provided for @offerStatusArchived.
  ///
  /// In fr, this message translates to:
  /// **'Archivé'**
  String get offerStatusArchived;

  /// No description provided for @commonComingSoonBody.
  ///
  /// In fr, this message translates to:
  /// **'Cette fonctionnalité sera disponible très bientôt.'**
  String get commonComingSoonBody;

  /// No description provided for @commonGotIt.
  ///
  /// In fr, this message translates to:
  /// **'Compris'**
  String get commonGotIt;

  /// No description provided for @editHandleTaken.
  ///
  /// In fr, this message translates to:
  /// **'Cet identifiant est déjà pris'**
  String get editHandleTaken;

  /// No description provided for @feedOfferView.
  ///
  /// In fr, this message translates to:
  /// **'Voir le produit'**
  String get feedOfferView;

  /// No description provided for @feedOfferNoteProduct.
  ///
  /// In fr, this message translates to:
  /// **'Retrait en boutique'**
  String get feedOfferNoteProduct;

  /// No description provided for @feedOfferNoteService.
  ///
  /// In fr, this message translates to:
  /// **'Sur réservation'**
  String get feedOfferNoteService;

  /// No description provided for @feedOfferNoteGastronomy.
  ///
  /// In fr, this message translates to:
  /// **'Sur commande'**
  String get feedOfferNoteGastronomy;

  /// No description provided for @offerRelatedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autres articles de {shop}'**
  String offerRelatedTitle(String shop);

  /// No description provided for @feedOfferReserve.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get feedOfferReserve;

  /// No description provided for @settingsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Paramètres'**
  String get settingsTitle;

  /// No description provided for @settingsFeedLayoutTitle.
  ///
  /// In fr, this message translates to:
  /// **'Affichage du fil'**
  String get settingsFeedLayoutTitle;

  /// No description provided for @settingsFeedLayoutHelp.
  ///
  /// In fr, this message translates to:
  /// **'Choisis comment tu veux parcourir les publications et les offres.'**
  String get settingsFeedLayoutHelp;

  /// No description provided for @settingsFeedLayoutList.
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get settingsFeedLayoutList;

  /// No description provided for @settingsFeedLayoutListBody.
  ///
  /// In fr, this message translates to:
  /// **'Les publications une par une, avec leurs actions, comme sur un réseau social classique.'**
  String get settingsFeedLayoutListBody;

  /// No description provided for @settingsFeedLayoutImmersive.
  ///
  /// In fr, this message translates to:
  /// **'Immersif'**
  String get settingsFeedLayoutImmersive;

  /// No description provided for @settingsFeedLayoutImmersiveBody.
  ///
  /// In fr, this message translates to:
  /// **'Plein écran : glisse vers le haut pour passer au contenu suivant.'**
  String get settingsFeedLayoutImmersiveBody;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get settingsSectionAccount;

  /// No description provided for @settingsSectionPreferences.
  ///
  /// In fr, this message translates to:
  /// **'Préférences'**
  String get settingsSectionPreferences;

  /// No description provided for @settingsSectionPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité et sécurité'**
  String get settingsSectionPrivacy;

  /// No description provided for @settingsSectionHelp.
  ///
  /// In fr, this message translates to:
  /// **'Aide'**
  String get settingsSectionHelp;

  /// No description provided for @settingsEditProfile.
  ///
  /// In fr, this message translates to:
  /// **'Modifier mon profil'**
  String get settingsEditProfile;

  /// No description provided for @settingsStatuses.
  ///
  /// In fr, this message translates to:
  /// **'Mes statuts'**
  String get settingsStatuses;

  /// No description provided for @settingsLanguage.
  ///
  /// In fr, this message translates to:
  /// **'Langue'**
  String get settingsLanguage;

  /// No description provided for @settingsLanguageName.
  ///
  /// In fr, this message translates to:
  /// **'Français'**
  String get settingsLanguageName;

  /// No description provided for @settingsTheme.
  ///
  /// In fr, this message translates to:
  /// **'Thème'**
  String get settingsTheme;

  /// No description provided for @settingsNotifications.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// No description provided for @settingsPrivacy.
  ///
  /// In fr, this message translates to:
  /// **'Confidentialité'**
  String get settingsPrivacy;

  /// No description provided for @settingsSecurity.
  ///
  /// In fr, this message translates to:
  /// **'Sessions et sécurité'**
  String get settingsSecurity;

  /// No description provided for @settingsHelp.
  ///
  /// In fr, this message translates to:
  /// **'Centre d\'aide'**
  String get settingsHelp;

  /// No description provided for @settingsTerms.
  ///
  /// In fr, this message translates to:
  /// **'Conditions d\'utilisation'**
  String get settingsTerms;

  /// No description provided for @settingsCloseAccount.
  ///
  /// In fr, this message translates to:
  /// **'Fermer mon compte'**
  String get settingsCloseAccount;

  /// No description provided for @immersiveFollow.
  ///
  /// In fr, this message translates to:
  /// **'Suivre'**
  String get immersiveFollow;

  /// No description provided for @immersiveSave.
  ///
  /// In fr, this message translates to:
  /// **'Garder'**
  String get immersiveSave;

  /// No description provided for @immersiveWhy.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi cette publication ?'**
  String get immersiveWhy;

  /// No description provided for @immersiveWhyBody.
  ///
  /// In fr, this message translates to:
  /// **'Voir les raisons'**
  String get immersiveWhyBody;

  /// No description provided for @immersiveOptions.
  ///
  /// In fr, this message translates to:
  /// **'Options'**
  String get immersiveOptions;

  /// No description provided for @immersiveNotInterested.
  ///
  /// In fr, this message translates to:
  /// **'Pas intéressé'**
  String get immersiveNotInterested;

  /// No description provided for @immersiveNotInterestedBody.
  ///
  /// In fr, this message translates to:
  /// **'Voir moins de ce type'**
  String get immersiveNotInterestedBody;

  /// No description provided for @immersiveMuteAccount.
  ///
  /// In fr, this message translates to:
  /// **'Ne plus recommander ce compte'**
  String get immersiveMuteAccount;

  /// No description provided for @immersiveReport.
  ///
  /// In fr, this message translates to:
  /// **'Signaler la publication'**
  String get immersiveReport;

  /// No description provided for @immersiveReportBody.
  ///
  /// In fr, this message translates to:
  /// **'Contenu inapproprié ou trompeur'**
  String get immersiveReportBody;

  /// No description provided for @immersiveMore.
  ///
  /// In fr, this message translates to:
  /// **'Plus d\'options'**
  String get immersiveMore;

  /// No description provided for @offerDeleteConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette offre ?'**
  String get offerDeleteConfirm;

  /// No description provided for @offerDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Offre supprimée.'**
  String get offerDeleted;

  /// No description provided for @postDeleteConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette publication ?'**
  String get postDeleteConfirm;

  /// No description provided for @commentsTitle.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Commentaires} =1{1 commentaire} other{{count} commentaires}}'**
  String commentsTitle(int count);

  /// No description provided for @commentsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun commentaire pour l\'instant. Écris le premier !'**
  String get commentsEmpty;

  /// No description provided for @commentsHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un commentaire'**
  String get commentsHint;

  /// No description provided for @commentsSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get commentsSend;

  /// No description provided for @commentsDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon commentaire'**
  String get commentsDelete;

  /// No description provided for @commentsError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer le commentaire.'**
  String get commentsError;

  /// No description provided for @favoritesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes favoris'**
  String get favoritesTitle;

  /// No description provided for @favoritesPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Privés'**
  String get favoritesPrivate;

  /// No description provided for @favoritesEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien de gardé pour l\'instant. Touche « Garder » sur une offre ou une publication pour la retrouver ici.'**
  String get favoritesEmpty;

  /// No description provided for @favoriteAdded.
  ///
  /// In fr, this message translates to:
  /// **'Ajouté à tes favoris.'**
  String get favoriteAdded;

  /// No description provided for @favoriteRemoved.
  ///
  /// In fr, this message translates to:
  /// **'Retiré de tes favoris.'**
  String get favoriteRemoved;

  /// No description provided for @shareTitle.
  ///
  /// In fr, this message translates to:
  /// **'Partager'**
  String get shareTitle;

  /// No description provided for @shareLink.
  ///
  /// In fr, this message translates to:
  /// **'Lien'**
  String get shareLink;

  /// No description provided for @shareMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get shareMessage;

  /// No description provided for @shareOthers.
  ///
  /// In fr, this message translates to:
  /// **'Autres'**
  String get shareOthers;

  /// No description provided for @shareLinkCopied.
  ///
  /// In fr, this message translates to:
  /// **'Lien copié.'**
  String get shareLinkCopied;

  /// No description provided for @postNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Publication introuvable.'**
  String get postNotFound;

  /// No description provided for @shopCategoryRequired.
  ///
  /// In fr, this message translates to:
  /// **'Choisis l\'activité de ta boutique.'**
  String get shopCategoryRequired;

  /// No description provided for @shopCategoriesError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les activités.'**
  String get shopCategoriesError;

  /// No description provided for @shopCategoriesRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get shopCategoriesRetry;

  /// No description provided for @shopStatusDraft.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon : la création n\'est pas terminée.'**
  String get shopStatusDraft;

  /// No description provided for @shopStatusPending.
  ///
  /// In fr, this message translates to:
  /// **'Vérification en cours.'**
  String get shopStatusPending;

  /// No description provided for @shopStatusRestricted.
  ///
  /// In fr, this message translates to:
  /// **'Boutique restreinte.'**
  String get shopStatusRestricted;

  /// No description provided for @shopStatusSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Boutique suspendue.'**
  String get shopStatusSuspended;

  /// No description provided for @shopStatusClosed.
  ///
  /// In fr, this message translates to:
  /// **'Boutique fermée.'**
  String get shopStatusClosed;

  /// No description provided for @shopErrorLimit.
  ///
  /// In fr, this message translates to:
  /// **'Tu as atteint le nombre maximum de boutiques.'**
  String get shopErrorLimit;

  /// No description provided for @editShopTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la boutique'**
  String get editShopTitle;

  /// No description provided for @shopCoverLabel.
  ///
  /// In fr, this message translates to:
  /// **'Couverture'**
  String get shopCoverLabel;

  /// No description provided for @shopLogoLabel.
  ///
  /// In fr, this message translates to:
  /// **'Logo'**
  String get shopLogoLabel;

  /// No description provided for @shopImageChange.
  ///
  /// In fr, this message translates to:
  /// **'Changer'**
  String get shopImageChange;

  /// No description provided for @shopImageRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get shopImageRemove;

  /// No description provided for @shopSaved.
  ///
  /// In fr, this message translates to:
  /// **'Boutique mise à jour.'**
  String get shopSaved;

  /// No description provided for @shopErrorNotEditable.
  ///
  /// In fr, this message translates to:
  /// **'Cette boutique ne peut pas être modifiée pour le moment.'**
  String get shopErrorNotEditable;

  /// No description provided for @errorImageTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Image trop lourde (5 Mo maximum).'**
  String get errorImageTooLarge;

  /// No description provided for @errorImageInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Format d\'image non accepté.'**
  String get errorImageInvalid;

  /// No description provided for @offerStatusUnavailable.
  ///
  /// In fr, this message translates to:
  /// **'Indisponible'**
  String get offerStatusUnavailable;

  /// No description provided for @newOfferStockQuantityLabel.
  ///
  /// In fr, this message translates to:
  /// **'Quantité en stock'**
  String get newOfferStockQuantityLabel;

  /// No description provided for @offerStockInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Entre une quantité valide.'**
  String get offerStockInvalid;

  /// No description provided for @offerErrorKind.
  ///
  /// In fr, this message translates to:
  /// **'Ce type d\'offre n\'est pas permis pour ta boutique.'**
  String get offerErrorKind;

  /// No description provided for @offerErrorDerivedStatus.
  ///
  /// In fr, this message translates to:
  /// **'Cet état dépend du stock : modifie la quantité.'**
  String get offerErrorDerivedStatus;

  /// No description provided for @postDeleteError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de supprimer la publication.'**
  String get postDeleteError;

  /// No description provided for @profileFollow.
  ///
  /// In fr, this message translates to:
  /// **'S\'abonner'**
  String get profileFollow;

  /// No description provided for @profileNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Ce profil n\'existe pas.'**
  String get profileNotFound;

  /// No description provided for @profileEmptyPostsPublic.
  ///
  /// In fr, this message translates to:
  /// **'Aucune publication pour l\'instant.'**
  String get profileEmptyPostsPublic;

  /// No description provided for @editHandleChecking.
  ///
  /// In fr, this message translates to:
  /// **'Vérification…'**
  String get editHandleChecking;

  /// No description provided for @editHandleAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo disponible'**
  String get editHandleAvailable;

  /// No description provided for @editHandleReserved.
  ///
  /// In fr, this message translates to:
  /// **'Ce pseudo est réservé.'**
  String get editHandleReserved;

  /// No description provided for @editCountryPick.
  ///
  /// In fr, this message translates to:
  /// **'Choisis un pays dans la liste.'**
  String get editCountryPick;

  /// No description provided for @offerAnnounce.
  ///
  /// In fr, this message translates to:
  /// **'Annoncer dans le fil'**
  String get offerAnnounce;

  /// No description provided for @offerAnnounceHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez un mot (facultatif)'**
  String get offerAnnounceHint;

  /// No description provided for @offerAnnounceNote.
  ///
  /// In fr, this message translates to:
  /// **'Les autres la verront dès que votre boutique sera vérifiée.'**
  String get offerAnnounceNote;

  /// No description provided for @offerAnnouncePublish.
  ///
  /// In fr, this message translates to:
  /// **'Publier l\'annonce'**
  String get offerAnnouncePublish;

  /// No description provided for @offerAnnounced.
  ///
  /// In fr, this message translates to:
  /// **'Annonce publiée dans le fil'**
  String get offerAnnounced;

  /// No description provided for @createPostChooseTitle.
  ///
  /// In fr, this message translates to:
  /// **'Que veux-tu publier ?'**
  String get createPostChooseTitle;

  /// No description provided for @createPostDetailsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Détails'**
  String get createPostDetailsTitle;

  /// No description provided for @createPostKindVideo.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo'**
  String get createPostKindVideo;

  /// No description provided for @createPostKindPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get createPostKindPhoto;

  /// No description provided for @createPostKindCarousel.
  ///
  /// In fr, this message translates to:
  /// **'Carrousel'**
  String get createPostKindCarousel;

  /// No description provided for @createPostKindText.
  ///
  /// In fr, this message translates to:
  /// **'Texte'**
  String get createPostKindText;

  /// No description provided for @createPostChoose.
  ///
  /// In fr, this message translates to:
  /// **'Choisir'**
  String get createPostChoose;

  /// No description provided for @createPostDrafts.
  ///
  /// In fr, this message translates to:
  /// **'Brouillons'**
  String get createPostDrafts;

  /// No description provided for @createPostSoon.
  ///
  /// In fr, this message translates to:
  /// **'Bientôt disponible'**
  String get createPostSoon;

  /// No description provided for @createPostLinkedOffer.
  ///
  /// In fr, this message translates to:
  /// **'Offre liée'**
  String get createPostLinkedOffer;

  /// No description provided for @createPostLinkOffer.
  ///
  /// In fr, this message translates to:
  /// **'Lier une offre'**
  String get createPostLinkOffer;

  /// No description provided for @createPostNoOffer.
  ///
  /// In fr, this message translates to:
  /// **'Crée d\'abord une offre dans ta boutique.'**
  String get createPostNoOffer;

  /// No description provided for @createPostUnlinkOffer.
  ///
  /// In fr, this message translates to:
  /// **'Retirer l\'offre'**
  String get createPostUnlinkOffer;

  /// No description provided for @createPostVisibility.
  ///
  /// In fr, this message translates to:
  /// **'Visibilité : Publique'**
  String get createPostVisibility;

  /// No description provided for @createPostPartnership.
  ///
  /// In fr, this message translates to:
  /// **'Partenariat rémunéré'**
  String get createPostPartnership;

  /// No description provided for @createPostPartnershipSub.
  ///
  /// In fr, this message translates to:
  /// **'Affiche la mention sur la publication'**
  String get createPostPartnershipSub;

  /// No description provided for @createPostAddPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une photo'**
  String get createPostAddPhoto;

  /// No description provided for @createPostMaxPhotos.
  ///
  /// In fr, this message translates to:
  /// **'3 photos maximum'**
  String get createPostMaxPhotos;

  /// No description provided for @createPostVideoPick.
  ///
  /// In fr, this message translates to:
  /// **'Choisir une vidéo'**
  String get createPostVideoPick;

  /// No description provided for @createPostVideoMax.
  ///
  /// In fr, this message translates to:
  /// **'45 secondes maximum'**
  String get createPostVideoMax;

  /// No description provided for @createPostVideoTooLong.
  ///
  /// In fr, this message translates to:
  /// **'La vidéo dépasse 45 secondes.'**
  String get createPostVideoTooLong;

  /// No description provided for @createPostVideoTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'La vidéo est trop volumineuse.'**
  String get createPostVideoTooLarge;

  /// No description provided for @createPostVideoError.
  ///
  /// In fr, this message translates to:
  /// **'La vidéo n\'a pas pu être traitée. Essaie un autre fichier (MP4).'**
  String get createPostVideoError;

  /// No description provided for @createPostVideoTimeout.
  ///
  /// In fr, this message translates to:
  /// **'Le traitement de la vidéo est trop long. Réessaie dans un instant.'**
  String get createPostVideoTimeout;

  /// No description provided for @createPostVideoRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la vidéo'**
  String get createPostVideoRemove;

  /// No description provided for @createPostUploading.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours… une vidéo peut prendre un moment.'**
  String get createPostUploading;

  /// No description provided for @carouselPrevious.
  ///
  /// In fr, this message translates to:
  /// **'Photo précédente'**
  String get carouselPrevious;

  /// No description provided for @carouselNext.
  ///
  /// In fr, this message translates to:
  /// **'Photo suivante'**
  String get carouselNext;

  /// No description provided for @videoSoundOn.
  ///
  /// In fr, this message translates to:
  /// **'Activer le son'**
  String get videoSoundOn;

  /// No description provided for @videoSoundOff.
  ///
  /// In fr, this message translates to:
  /// **'Couper le son'**
  String get videoSoundOff;

  /// No description provided for @createPostTrimTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisis le passage à publier'**
  String get createPostTrimTitle;

  /// No description provided for @createPostTrimHint.
  ///
  /// In fr, this message translates to:
  /// **'Ta vidéo dépasse 45 s : garde-en 45 s au maximum.'**
  String get createPostTrimHint;

  /// No description provided for @studioAddSound.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un son'**
  String get studioAddSound;

  /// No description provided for @studioText.
  ///
  /// In fr, this message translates to:
  /// **'Texte'**
  String get studioText;

  /// No description provided for @studioVoice.
  ///
  /// In fr, this message translates to:
  /// **'Voix'**
  String get studioVoice;

  /// No description provided for @studioFilters.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get studioFilters;

  /// No description provided for @studioSpeed.
  ///
  /// In fr, this message translates to:
  /// **'Vitesse'**
  String get studioSpeed;

  /// No description provided for @studioNext.
  ///
  /// In fr, this message translates to:
  /// **'Suivant'**
  String get studioNext;

  /// No description provided for @studioSequences.
  ///
  /// In fr, this message translates to:
  /// **'séquence(s)'**
  String get studioSequences;

  /// No description provided for @studioSplit.
  ///
  /// In fr, this message translates to:
  /// **'Diviser ici'**
  String get studioSplit;

  /// No description provided for @studioDeleteClip.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la séquence'**
  String get studioDeleteClip;

  /// No description provided for @studioTextHint.
  ///
  /// In fr, this message translates to:
  /// **'Ton texte'**
  String get studioTextHint;

  /// No description provided for @studioTextOk.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get studioTextOk;

  /// No description provided for @studioTextDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get studioTextDelete;

  /// No description provided for @studioCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get studioCancel;

  /// No description provided for @studioEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get studioEdit;

  /// No description provided for @studioFilterNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun'**
  String get studioFilterNone;

  /// No description provided for @studioFilterMono.
  ///
  /// In fr, this message translates to:
  /// **'Noir et blanc'**
  String get studioFilterMono;

  /// No description provided for @studioFilterWarm.
  ///
  /// In fr, this message translates to:
  /// **'Chaud'**
  String get studioFilterWarm;

  /// No description provided for @studioFilterCool.
  ///
  /// In fr, this message translates to:
  /// **'Froid'**
  String get studioFilterCool;

  /// No description provided for @studioFilterVivid.
  ///
  /// In fr, this message translates to:
  /// **'Vif'**
  String get studioFilterVivid;

  /// No description provided for @createPostOffers.
  ///
  /// In fr, this message translates to:
  /// **'Mes offres'**
  String get createPostOffers;

  /// No description provided for @createPostOffersSub.
  ///
  /// In fr, this message translates to:
  /// **'Voir ou créer tes produits et services'**
  String get createPostOffersSub;

  /// No description provided for @profileMyCatalog.
  ///
  /// In fr, this message translates to:
  /// **'Mon catalogue'**
  String get profileMyCatalog;

  /// No description provided for @profileMyCatalogSub.
  ///
  /// In fr, this message translates to:
  /// **'Tes offres, en un clic'**
  String get profileMyCatalogSub;

  /// No description provided for @offerCategoryTitle.
  ///
  /// In fr, this message translates to:
  /// **'Catégorie'**
  String get offerCategoryTitle;

  /// No description provided for @offerSizesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Variantes : tailles'**
  String get offerSizesTitle;

  /// No description provided for @offerSizesClothes.
  ///
  /// In fr, this message translates to:
  /// **'Vêtements'**
  String get offerSizesClothes;

  /// No description provided for @offerSizesShoes.
  ///
  /// In fr, this message translates to:
  /// **'Chaussures'**
  String get offerSizesShoes;

  /// No description provided for @offerSizesOther.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get offerSizesOther;

  /// No description provided for @offerSizesOne.
  ///
  /// In fr, this message translates to:
  /// **'Taille unique'**
  String get offerSizesOne;

  /// No description provided for @offerSizesDone.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get offerSizesDone;

  /// No description provided for @offerSizesKidsShoes.
  ///
  /// In fr, this message translates to:
  /// **'Chaussures enfants'**
  String get offerSizesKidsShoes;

  /// No description provided for @offerSizesCustomTitle.
  ///
  /// In fr, this message translates to:
  /// **'Autre taille'**
  String get offerSizesCustomTitle;

  /// No description provided for @offerSizesCustomHint.
  ///
  /// In fr, this message translates to:
  /// **'Ex. 29'**
  String get offerSizesCustomHint;

  /// No description provided for @offerSizesAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get offerSizesAdd;

  /// No description provided for @offerSizesLimit.
  ///
  /// In fr, this message translates to:
  /// **'12 au maximum'**
  String get offerSizesLimit;

  /// No description provided for @newOfferPortionsLabel.
  ///
  /// In fr, this message translates to:
  /// **'Portions'**
  String get newOfferPortionsLabel;

  /// No description provided for @newOfferPortionsHint.
  ///
  /// In fr, this message translates to:
  /// **'Choisir les portions'**
  String get newOfferPortionsHint;

  /// No description provided for @offerPortionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Portions'**
  String get offerPortionsTitle;

  /// No description provided for @offerPortionSmall.
  ///
  /// In fr, this message translates to:
  /// **'Petite'**
  String get offerPortionSmall;

  /// No description provided for @offerPortionMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne'**
  String get offerPortionMedium;

  /// No description provided for @offerPortionLarge.
  ///
  /// In fr, this message translates to:
  /// **'Grande'**
  String get offerPortionLarge;

  /// No description provided for @offerPortionFamily.
  ///
  /// In fr, this message translates to:
  /// **'Familiale'**
  String get offerPortionFamily;

  /// No description provided for @offerServicePricing.
  ///
  /// In fr, this message translates to:
  /// **'Tarification'**
  String get offerServicePricing;

  /// No description provided for @offerServiceFixed.
  ///
  /// In fr, this message translates to:
  /// **'Prix fixe'**
  String get offerServiceFixed;

  /// No description provided for @offerServiceQuote.
  ///
  /// In fr, this message translates to:
  /// **'Sur devis'**
  String get offerServiceQuote;

  /// No description provided for @offerServiceDuration.
  ///
  /// In fr, this message translates to:
  /// **'Durée et capacité'**
  String get offerServiceDuration;

  /// No description provided for @offerServicePlace.
  ///
  /// In fr, this message translates to:
  /// **'Lieu : en boutique ou à domicile'**
  String get offerServicePlace;

  /// No description provided for @offerServiceCalendar.
  ///
  /// In fr, this message translates to:
  /// **'Calendrier'**
  String get offerServiceCalendar;

  /// No description provided for @soundSheetTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un son'**
  String get soundSheetTitle;

  /// No description provided for @soundNone.
  ///
  /// In fr, this message translates to:
  /// **'Sans son'**
  String get soundNone;

  /// No description provided for @soundImport.
  ///
  /// In fr, this message translates to:
  /// **'Importer un son'**
  String get soundImport;

  /// No description provided for @soundEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun son pour le moment. Importe le tien.'**
  String get soundEmpty;

  /// No description provided for @soundProcessing.
  ///
  /// In fr, this message translates to:
  /// **'Traitement en cours…'**
  String get soundProcessing;

  /// No description provided for @soundFailed.
  ///
  /// In fr, this message translates to:
  /// **'Le traitement a échoué'**
  String get soundFailed;

  /// No description provided for @soundPickFile.
  ///
  /// In fr, this message translates to:
  /// **'Choisir un fichier audio'**
  String get soundPickFile;

  /// No description provided for @soundTitle.
  ///
  /// In fr, this message translates to:
  /// **'Titre'**
  String get soundTitle;

  /// No description provided for @soundArtist.
  ///
  /// In fr, this message translates to:
  /// **'Artiste'**
  String get soundArtist;

  /// No description provided for @soundRights.
  ///
  /// In fr, this message translates to:
  /// **'Je confirme avoir les droits sur ce son (créé par moi, ou utilisation autorisée).'**
  String get soundRights;

  /// No description provided for @soundSend.
  ///
  /// In fr, this message translates to:
  /// **'Importer'**
  String get soundSend;

  /// No description provided for @soundErrorTooLarge.
  ///
  /// In fr, this message translates to:
  /// **'Ce fichier est trop volumineux.'**
  String get soundErrorTooLarge;

  /// No description provided for @soundErrorFormat.
  ///
  /// In fr, this message translates to:
  /// **'Ce format audio n\'est pas accepté.'**
  String get soundErrorFormat;

  /// No description provided for @soundErrorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'importer ce son. Réessaie.'**
  String get soundErrorGeneric;

  /// No description provided for @commentsLoadError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les commentaires.'**
  String get commentsLoadError;

  /// No description provided for @commentsRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commentsRetry;

  /// No description provided for @discoverFilters.
  ///
  /// In fr, this message translates to:
  /// **'Filtres'**
  String get discoverFilters;

  /// No description provided for @discoverPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix'**
  String get discoverPrice;

  /// No description provided for @discoverOnlyAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Disponible seulement'**
  String get discoverOnlyAvailable;

  /// No description provided for @discoverReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get discoverReset;

  /// No description provided for @discoverShowResults.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun résultat} =1{Voir 1 résultat} other{Voir {count} résultats}}'**
  String discoverShowResults(int count);

  /// No description provided for @discoverResultsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 résultat} other{{count} résultats}}'**
  String discoverResultsCount(int count);

  /// No description provided for @messagesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Messages'**
  String get messagesTitle;

  /// No description provided for @messagesSearchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher une conversation'**
  String get messagesSearchHint;

  /// No description provided for @messagesNew.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau message'**
  String get messagesNew;

  /// No description provided for @messagesEmptyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation'**
  String get messagesEmptyTitle;

  /// No description provided for @messagesEmptyBody.
  ///
  /// In fr, this message translates to:
  /// **'Écris à une boutique depuis une offre : la conversation apparaîtra ici.'**
  String get messagesEmptyBody;

  /// No description provided for @messagesNoResults.
  ///
  /// In fr, this message translates to:
  /// **'Aucune conversation ne correspond.'**
  String get messagesNoResults;

  /// No description provided for @messagesUnavailableTitle.
  ///
  /// In fr, this message translates to:
  /// **'Messagerie bientôt disponible'**
  String get messagesUnavailableTitle;

  /// No description provided for @messagesUnavailableBody.
  ///
  /// In fr, this message translates to:
  /// **'On y travaille : tu pourras bientôt discuter avec les boutiques et les autres membres.'**
  String get messagesUnavailableBody;

  /// No description provided for @messagesError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible de charger les messages.'**
  String get messagesError;

  /// No description provided for @messagesUnreadCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 message non lu} other{{count} messages non lus}}'**
  String messagesUnreadCount(int count);

  /// No description provided for @chatHint.
  ///
  /// In fr, this message translates to:
  /// **'Écris un message'**
  String get chatHint;

  /// No description provided for @chatSend.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer'**
  String get chatSend;

  /// No description provided for @chatAttach.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une pièce jointe'**
  String get chatAttach;

  /// No description provided for @chatEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Dis bonjour pour commencer la conversation.'**
  String get chatEmpty;

  /// No description provided for @chatFailed.
  ///
  /// In fr, this message translates to:
  /// **'Non envoyé. Touche pour réessayer.'**
  String get chatFailed;

  /// No description provided for @chatOfferView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get chatOfferView;

  /// No description provided for @chatOpenError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir la conversation.'**
  String get chatOpenError;

  /// No description provided for @chatStatusSending.
  ///
  /// In fr, this message translates to:
  /// **'Envoi en cours'**
  String get chatStatusSending;

  /// No description provided for @chatStatusSent.
  ///
  /// In fr, this message translates to:
  /// **'Envoyé'**
  String get chatStatusSent;

  /// No description provided for @chatStatusDelivered.
  ///
  /// In fr, this message translates to:
  /// **'Reçu'**
  String get chatStatusDelivered;

  /// No description provided for @chatStatusRead.
  ///
  /// In fr, this message translates to:
  /// **'Lu'**
  String get chatStatusRead;

  /// No description provided for @feedTabShops.
  ///
  /// In fr, this message translates to:
  /// **'Boutiques'**
  String get feedTabShops;

  /// No description provided for @feedTabForYou.
  ///
  /// In fr, this message translates to:
  /// **'Pour toi'**
  String get feedTabForYou;

  /// No description provided for @feedTabNearby.
  ///
  /// In fr, this message translates to:
  /// **'Près de moi'**
  String get feedTabNearby;

  /// No description provided for @shopActionFollow.
  ///
  /// In fr, this message translates to:
  /// **'Suivre'**
  String get shopActionFollow;

  /// No description provided for @shopActionMessage.
  ///
  /// In fr, this message translates to:
  /// **'Message'**
  String get shopActionMessage;

  /// No description provided for @messagesFilterAll.
  ///
  /// In fr, this message translates to:
  /// **'Tout'**
  String get messagesFilterAll;

  /// No description provided for @messagesFilterUnread.
  ///
  /// In fr, this message translates to:
  /// **'Non lus'**
  String get messagesFilterUnread;

  /// No description provided for @chatViewProfile.
  ///
  /// In fr, this message translates to:
  /// **'Voir le profil'**
  String get chatViewProfile;

  /// No description provided for @chatViewShop.
  ///
  /// In fr, this message translates to:
  /// **'Voir la boutique'**
  String get chatViewShop;

  /// No description provided for @settingsAccountHint.
  ///
  /// In fr, this message translates to:
  /// **'E-mail, téléphone, mot de passe'**
  String get settingsAccountHint;

  /// No description provided for @settingsPrivacyHint.
  ///
  /// In fr, this message translates to:
  /// **'Visibilité des J\'aime et favoris'**
  String get settingsPrivacyHint;

  /// No description provided for @settingsNotificationsHint.
  ///
  /// In fr, this message translates to:
  /// **'Fréquence et catégories'**
  String get settingsNotificationsHint;

  /// No description provided for @settingsSecurityHint.
  ///
  /// In fr, this message translates to:
  /// **'Sessions et appareils'**
  String get settingsSecurityHint;

  /// No description provided for @chatCall.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get chatCall;

  /// No description provided for @chatVideoCall.
  ///
  /// In fr, this message translates to:
  /// **'Appel vidéo'**
  String get chatVideoCall;

  /// No description provided for @permissionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Reste informé'**
  String get permissionsTitle;

  /// No description provided for @permissionsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Active ce que tu veux. Tu peux tout changer dans les paramètres.'**
  String get permissionsSubtitle;

  /// No description provided for @permissionsNotifTitle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get permissionsNotifTitle;

  /// No description provided for @permissionsNotifBody.
  ///
  /// In fr, this message translates to:
  /// **'Paiements, commandes, messages'**
  String get permissionsNotifBody;

  /// No description provided for @permissionsLocTitle.
  ///
  /// In fr, this message translates to:
  /// **'Localisation'**
  String get permissionsLocTitle;

  /// No description provided for @permissionsLocBody.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif. Pour les offres près de toi'**
  String get permissionsLocBody;

  /// No description provided for @permissionsContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get permissionsContinue;

  /// No description provided for @permissionsLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get permissionsLater;

  /// No description provided for @permissionsDenied.
  ///
  /// In fr, this message translates to:
  /// **'Autorisation refusée. Tu pourras l\'activer plus tard dans les réglages.'**
  String get permissionsDenied;

  /// No description provided for @permissionsOpenedSettings.
  ///
  /// In fr, this message translates to:
  /// **'Modifie l\'autorisation dans les réglages de ton appareil.'**
  String get permissionsOpenedSettings;

  /// No description provided for @permissionsUnsupported.
  ///
  /// In fr, this message translates to:
  /// **'Cette autorisation n\'est pas disponible ici.'**
  String get permissionsUnsupported;

  /// No description provided for @favoritesAllTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tous les favoris'**
  String get favoritesAllTitle;

  /// No description provided for @favoritesNewCollection.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle collection'**
  String get favoritesNewCollection;

  /// No description provided for @favoritesItemCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Vide} =1{1 élément} other{{count} éléments}}'**
  String favoritesItemCount(int count);

  /// No description provided for @collectionsFootnote.
  ///
  /// In fr, this message translates to:
  /// **'Une collection n\'est partagée que sur ton action explicite.'**
  String get collectionsFootnote;

  /// No description provided for @collectionsHint.
  ///
  /// In fr, this message translates to:
  /// **'Appuie longuement sur un favori pour le ranger dans une collection.'**
  String get collectionsHint;

  /// No description provided for @collectionsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Cette collection est vide. Appuie longuement sur un favori pour l\'y ajouter.'**
  String get collectionsEmpty;

  /// No description provided for @collectionsAddTo.
  ///
  /// In fr, this message translates to:
  /// **'Ranger dans une collection'**
  String get collectionsAddTo;

  /// No description provided for @collectionsNameHint.
  ///
  /// In fr, this message translates to:
  /// **'Nom de la collection'**
  String get collectionsNameHint;

  /// No description provided for @collectionsCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get collectionsCreate;

  /// No description provided for @collectionsCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get collectionsCancel;

  /// No description provided for @collectionsDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer la collection'**
  String get collectionsDelete;

  /// No description provided for @messagesSelectTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tes messages'**
  String get messagesSelectTitle;

  /// No description provided for @messagesSelectBody.
  ///
  /// In fr, this message translates to:
  /// **'Choisis une conversation pour la lire et répondre.'**
  String get messagesSelectBody;

  /// No description provided for @navToggleMenu.
  ///
  /// In fr, this message translates to:
  /// **'Menu'**
  String get navToggleMenu;

  /// No description provided for @chatCloseActions.
  ///
  /// In fr, this message translates to:
  /// **'Fermer les options'**
  String get chatCloseActions;

  /// No description provided for @chatActionPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get chatActionPhoto;

  /// No description provided for @chatActionCamera.
  ///
  /// In fr, this message translates to:
  /// **'Appareil photo'**
  String get chatActionCamera;

  /// No description provided for @chatActionProduct.
  ///
  /// In fr, this message translates to:
  /// **'Produit'**
  String get chatActionProduct;

  /// No description provided for @chatActionGift.
  ///
  /// In fr, this message translates to:
  /// **'Cadeau'**
  String get chatActionGift;

  /// No description provided for @feedShowCards.
  ///
  /// In fr, this message translates to:
  /// **'Cartes'**
  String get feedShowCards;

  /// No description provided for @editReset.
  ///
  /// In fr, this message translates to:
  /// **'Réinitialiser'**
  String get editReset;

  /// No description provided for @createShopLeaveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quitter la création ?'**
  String get createShopLeaveTitle;

  /// No description provided for @createShopLeaveBody.
  ///
  /// In fr, this message translates to:
  /// **'Ton brouillon peut être gardé : tu reprendras là où tu t\'es arrêté.'**
  String get createShopLeaveBody;

  /// No description provided for @createShopLeaveKeep.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer le brouillon'**
  String get createShopLeaveKeep;

  /// No description provided for @createShopLeaveStay.
  ///
  /// In fr, this message translates to:
  /// **'Continuer la création'**
  String get createShopLeaveStay;

  /// No description provided for @createShopLeaveDiscard.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le brouillon'**
  String get createShopLeaveDiscard;

  /// No description provided for @createShopResumed.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon repris là où tu t\'étais arrêté.'**
  String get createShopResumed;

  /// No description provided for @createShopRestart.
  ///
  /// In fr, this message translates to:
  /// **'Recommencer'**
  String get createShopRestart;

  /// No description provided for @interestsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Centres d\'intérêt'**
  String get interestsTitle;

  /// No description provided for @interestsSkip.
  ///
  /// In fr, this message translates to:
  /// **'Passer'**
  String get interestsSkip;

  /// No description provided for @interestsSaved.
  ///
  /// In fr, this message translates to:
  /// **'Centres d\'intérêt enregistrés'**
  String get interestsSaved;

  /// No description provided for @settingsInterestsHint.
  ///
  /// In fr, this message translates to:
  /// **'Personnalise ton fil et Découvrir'**
  String get settingsInterestsHint;

  /// No description provided for @interestsHeadline1.
  ///
  /// In fr, this message translates to:
  /// **'Tes univers,'**
  String get interestsHeadline1;

  /// No description provided for @interestsHeadline2.
  ///
  /// In fr, this message translates to:
  /// **'tes découvertes'**
  String get interestsHeadline2;

  /// No description provided for @interestsBody.
  ///
  /// In fr, this message translates to:
  /// **'Quels sont les sujets qui t\'intéressent ? Choisis au moins {count} univers pour personnaliser ton fil.'**
  String interestsBody(int count);

  /// No description provided for @interestsExplore.
  ///
  /// In fr, this message translates to:
  /// **'Explore les catégories'**
  String get interestsExplore;

  /// No description provided for @interestsSelectedTag.
  ///
  /// In fr, this message translates to:
  /// **'Sélectionné'**
  String get interestsSelectedTag;

  /// No description provided for @interestsPrefs.
  ///
  /// In fr, this message translates to:
  /// **'Tes préférences'**
  String get interestsPrefs;

  /// No description provided for @interestsSelectedCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucun sélectionné} =1{1 sélectionné} other{{count} sélectionnés}}'**
  String interestsSelectedCount(int count);

  /// No description provided for @interestsMinReached.
  ///
  /// In fr, this message translates to:
  /// **'Super ! Tu as atteint le minimum requis.'**
  String get interestsMinReached;

  /// No description provided for @interestsRemaining.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{Encore 1 à choisir} other{Encore {count} à choisir}}'**
  String interestsRemaining(int count);

  /// No description provided for @authHeroLead.
  ///
  /// In fr, this message translates to:
  /// **'Tout un'**
  String get authHeroLead;

  /// No description provided for @authHeroAccent.
  ///
  /// In fr, this message translates to:
  /// **'univers'**
  String get authHeroAccent;

  /// No description provided for @authHeroTail.
  ///
  /// In fr, this message translates to:
  /// **'à découvrir.'**
  String get authHeroTail;

  /// No description provided for @authHeroBuy.
  ///
  /// In fr, this message translates to:
  /// **'Achetez'**
  String get authHeroBuy;

  /// No description provided for @authHeroShare.
  ///
  /// In fr, this message translates to:
  /// **'Partagez'**
  String get authHeroShare;

  /// No description provided for @authHeroConnect.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous'**
  String get authHeroConnect;

  /// No description provided for @authTabSignIn.
  ///
  /// In fr, this message translates to:
  /// **'Connexion'**
  String get authTabSignIn;

  /// No description provided for @authTabSignUp.
  ///
  /// In fr, this message translates to:
  /// **'Inscription'**
  String get authTabSignUp;

  /// No description provided for @authHeroBody.
  ///
  /// In fr, this message translates to:
  /// **'Explore, partage et découvre des boutiques qui te'**
  String get authHeroBody;

  /// No description provided for @authHeroBodyAccent.
  ///
  /// In fr, this message translates to:
  /// **'ressemblent.'**
  String get authHeroBodyAccent;

  /// No description provided for @shopSubmitAction.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer pour vérification'**
  String get shopSubmitAction;

  /// No description provided for @shopSubmitDone.
  ///
  /// In fr, this message translates to:
  /// **'Boutique envoyée pour vérification.'**
  String get shopSubmitDone;

  /// No description provided for @shopSubmitError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'envoyer la boutique. Vérifie qu\'elle est complète.'**
  String get shopSubmitError;

  /// No description provided for @shopMissingTitle.
  ///
  /// In fr, this message translates to:
  /// **'À compléter avant l\'envoi (bouton Modifier) :'**
  String get shopMissingTitle;

  /// No description provided for @shopDeleteDraft.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le brouillon'**
  String get shopDeleteDraft;

  /// No description provided for @shopDeleteDraftConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ce brouillon de boutique ? Cette action est définitive.'**
  String get shopDeleteDraftConfirm;

  /// No description provided for @shopDeleteDraftDone.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon supprimé.'**
  String get shopDeleteDraftDone;

  /// No description provided for @securityLogoutAllTitle.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter de tous les appareils'**
  String get securityLogoutAllTitle;

  /// No description provided for @securityLogoutAllBody.
  ///
  /// In fr, this message translates to:
  /// **'Ferme ta session ici et sur tous les autres appareils où tu es connecté(e). Tu devras te reconnecter partout.'**
  String get securityLogoutAllBody;

  /// No description provided for @securityLogoutAllConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Tout déconnecter ?'**
  String get securityLogoutAllConfirm;

  /// No description provided for @securityLogoutAllAction.
  ///
  /// In fr, this message translates to:
  /// **'Tout déconnecter'**
  String get securityLogoutAllAction;

  /// No description provided for @chatOfferRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer le produit'**
  String get chatOfferRemove;

  /// No description provided for @messagesMarkUnread.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme non lu'**
  String get messagesMarkUnread;

  /// No description provided for @messagesMarkRead.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme lu'**
  String get messagesMarkRead;

  /// No description provided for @messagesActionError.
  ///
  /// In fr, this message translates to:
  /// **'Action impossible pour le moment. Réessaie.'**
  String get messagesActionError;

  /// No description provided for @chatImageLabel.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get chatImageLabel;

  /// No description provided for @chatImageRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer la photo'**
  String get chatImageRemove;

  /// No description provided for @chatImageLimit.
  ///
  /// In fr, this message translates to:
  /// **'4 photos maximum par message.'**
  String get chatImageLimit;

  /// No description provided for @offerNewBadge.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get offerNewBadge;

  /// No description provided for @favoriteAddLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get favoriteAddLabel;

  /// No description provided for @favoriteRemoveLabel.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get favoriteRemoveLabel;

  /// No description provided for @offerBuyVerb.
  ///
  /// In fr, this message translates to:
  /// **'Acheter'**
  String get offerBuyVerb;

  /// No description provided for @offerReserveVerb.
  ///
  /// In fr, this message translates to:
  /// **'Réserver'**
  String get offerReserveVerb;

  /// No description provided for @offerOrderVerb.
  ///
  /// In fr, this message translates to:
  /// **'Commander'**
  String get offerOrderVerb;

  /// No description provided for @offerPhotoCounter.
  ///
  /// In fr, this message translates to:
  /// **'Glisse · {current}/{total}'**
  String offerPhotoCounter(int current, int total);

  /// No description provided for @myShopsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mes boutiques'**
  String get myShopsTitle;

  /// No description provided for @myShopsKindLine.
  ///
  /// In fr, this message translates to:
  /// **'Boutique {kind}'**
  String myShopsKindLine(String kind);

  /// No description provided for @shopStateActive.
  ///
  /// In fr, this message translates to:
  /// **'Active'**
  String get shopStateActive;

  /// No description provided for @shopStateDraft.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get shopStateDraft;

  /// No description provided for @shopStatePending.
  ///
  /// In fr, this message translates to:
  /// **'En vérification'**
  String get shopStatePending;

  /// No description provided for @shopStateRestricted.
  ///
  /// In fr, this message translates to:
  /// **'Restreinte'**
  String get shopStateRestricted;

  /// No description provided for @shopStateSuspended.
  ///
  /// In fr, this message translates to:
  /// **'Suspendue'**
  String get shopStateSuspended;

  /// No description provided for @shopStateClosed.
  ///
  /// In fr, this message translates to:
  /// **'Fermée'**
  String get shopStateClosed;

  /// No description provided for @feedVisitorPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Connecte-toi pour aimer, acheter ou réserver.'**
  String get feedVisitorPrompt;

  /// No description provided for @feedVisitorCreate.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get feedVisitorCreate;

  /// No description provided for @createPostKindVideoHint.
  ///
  /// In fr, this message translates to:
  /// **'Courte ou longue'**
  String get createPostKindVideoHint;

  /// No description provided for @createPostKindPhotoHint.
  ///
  /// In fr, this message translates to:
  /// **'Une seule image'**
  String get createPostKindPhotoHint;

  /// No description provided for @createPostKindCarouselHint.
  ///
  /// In fr, this message translates to:
  /// **'Plusieurs photos'**
  String get createPostKindCarouselHint;

  /// No description provided for @createPostKindTextHint.
  ///
  /// In fr, this message translates to:
  /// **'Annonce ou conseil'**
  String get createPostKindTextHint;

  /// No description provided for @createPostDraftSave.
  ///
  /// In fr, this message translates to:
  /// **'Brouillon'**
  String get createPostDraftSave;

  /// No description provided for @studioCover.
  ///
  /// In fr, this message translates to:
  /// **'Couverture'**
  String get studioCover;

  /// No description provided for @studioSoundTool.
  ///
  /// In fr, this message translates to:
  /// **'Son'**
  String get studioSoundTool;

  /// No description provided for @soundSearch.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un son'**
  String get soundSearch;

  /// No description provided for @soundUseOriginal.
  ///
  /// In fr, this message translates to:
  /// **'Utiliser mon son original'**
  String get soundUseOriginal;

  /// No description provided for @createPostSound.
  ///
  /// In fr, this message translates to:
  /// **'Son'**
  String get createPostSound;

  /// No description provided for @createPostSoundHint.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un son à la publication'**
  String get createPostSoundHint;

  /// No description provided for @uploadSending.
  ///
  /// In fr, this message translates to:
  /// **'Publication en cours…'**
  String get uploadSending;

  /// No description provided for @uploadSendingHint.
  ///
  /// In fr, this message translates to:
  /// **'Envoi et traitement en cours'**
  String get uploadSendingHint;

  /// No description provided for @uploadWaiting.
  ///
  /// In fr, this message translates to:
  /// **'En attente'**
  String get uploadWaiting;

  /// No description provided for @uploadFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec de l’envoi'**
  String get uploadFailed;

  /// No description provided for @uploadDone.
  ///
  /// In fr, this message translates to:
  /// **'Publié !'**
  String get uploadDone;

  /// No description provided for @uploadDoneHint.
  ///
  /// In fr, this message translates to:
  /// **'Ta publication est en ligne'**
  String get uploadDoneHint;

  /// No description provided for @uploadCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get uploadCancel;

  /// No description provided for @uploadRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get uploadRetry;

  /// No description provided for @uploadView.
  ///
  /// In fr, this message translates to:
  /// **'Voir'**
  String get uploadView;

  /// No description provided for @uploadQueueTitle.
  ///
  /// In fr, this message translates to:
  /// **'Envois en cours'**
  String get uploadQueueTitle;

  /// No description provided for @uploadRetryFailed.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer les échecs'**
  String get uploadRetryFailed;

  /// No description provided for @uploadQueueNote.
  ///
  /// In fr, this message translates to:
  /// **'Les envois continuent en arrière-plan. Tu peux fermer cet écran.'**
  String get uploadQueueNote;

  /// No description provided for @uploadStatusSending.
  ///
  /// In fr, this message translates to:
  /// **'En cours'**
  String get uploadStatusSending;

  /// No description provided for @uploadStatusFailed.
  ///
  /// In fr, this message translates to:
  /// **'Échec'**
  String get uploadStatusFailed;

  /// No description provided for @uploadStatusDone.
  ///
  /// In fr, this message translates to:
  /// **'Publié'**
  String get uploadStatusDone;

  /// No description provided for @uploadKindVideo.
  ///
  /// In fr, this message translates to:
  /// **'Vidéo'**
  String get uploadKindVideo;

  /// No description provided for @uploadKindPhoto.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get uploadKindPhoto;

  /// No description provided for @uploadKindText.
  ///
  /// In fr, this message translates to:
  /// **'Texte'**
  String get uploadKindText;

  /// No description provided for @uploadKindCarousel.
  ///
  /// In fr, this message translates to:
  /// **'Carrousel · {count} photos'**
  String uploadKindCarousel(int count);

  /// No description provided for @uploadProcessing.
  ///
  /// In fr, this message translates to:
  /// **'Traitement sur le serveur…'**
  String get uploadProcessing;

  /// No description provided for @uploadSendingPct.
  ///
  /// In fr, this message translates to:
  /// **'Envoi · {pct} %'**
  String uploadSendingPct(int pct);

  /// No description provided for @createPostLinkOfferHint.
  ///
  /// In fr, this message translates to:
  /// **'Facultatif'**
  String get createPostLinkOfferHint;

  /// No description provided for @createPostLinkedPrice.
  ///
  /// In fr, this message translates to:
  /// **'Prix repris du catalogue'**
  String get createPostLinkedPrice;

  /// No description provided for @createPostLinkNote.
  ///
  /// In fr, this message translates to:
  /// **'Le prix et la disponibilité viennent toujours du catalogue.'**
  String get createPostLinkNote;

  /// No description provided for @createPostLinkConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Lier cette offre'**
  String get createPostLinkConfirm;

  /// No description provided for @feedNewBadge.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau'**
  String get feedNewBadge;

  /// No description provided for @uploadKindOffer.
  ///
  /// In fr, this message translates to:
  /// **'Offre'**
  String get uploadKindOffer;

  /// No description provided for @createPostTextHint.
  ///
  /// In fr, this message translates to:
  /// **'Écris ton message…'**
  String get createPostTextHint;

  /// No description provided for @createPostBackground.
  ///
  /// In fr, this message translates to:
  /// **'Fond'**
  String get createPostBackground;

  /// No description provided for @photoTitle.
  ///
  /// In fr, this message translates to:
  /// **'Photo'**
  String get photoTitle;

  /// No description provided for @photoReset.
  ///
  /// In fr, this message translates to:
  /// **'Rétablir'**
  String get photoReset;

  /// No description provided for @photoDone.
  ///
  /// In fr, this message translates to:
  /// **'Terminé'**
  String get photoDone;

  /// No description provided for @photoRatioOriginal.
  ///
  /// In fr, this message translates to:
  /// **'Original'**
  String get photoRatioOriginal;

  /// No description provided for @photoFilterBright.
  ///
  /// In fr, this message translates to:
  /// **'Éclat'**
  String get photoFilterBright;

  /// No description provided for @photoFilterWarm.
  ///
  /// In fr, this message translates to:
  /// **'Chaud'**
  String get photoFilterWarm;

  /// No description provided for @photoFilterCool.
  ///
  /// In fr, this message translates to:
  /// **'Frais'**
  String get photoFilterCool;

  /// No description provided for @photoFilterMatte.
  ///
  /// In fr, this message translates to:
  /// **'Mat'**
  String get photoFilterMatte;

  /// No description provided for @photoFilterMono.
  ///
  /// In fr, this message translates to:
  /// **'N&B'**
  String get photoFilterMono;

  /// No description provided for @photoToolCrop.
  ///
  /// In fr, this message translates to:
  /// **'Recadrer'**
  String get photoToolCrop;

  /// No description provided for @photoToolFilter.
  ///
  /// In fr, this message translates to:
  /// **'Filtre'**
  String get photoToolFilter;

  /// No description provided for @photoToolAdjust.
  ///
  /// In fr, this message translates to:
  /// **'Ajuster'**
  String get photoToolAdjust;

  /// No description provided for @photoToolText.
  ///
  /// In fr, this message translates to:
  /// **'Texte'**
  String get photoToolText;

  /// No description provided for @photoToolEffects.
  ///
  /// In fr, this message translates to:
  /// **'Effets'**
  String get photoToolEffects;

  /// No description provided for @carouselTitle.
  ///
  /// In fr, this message translates to:
  /// **'Carrousel'**
  String get carouselTitle;

  /// No description provided for @carouselReorderHint.
  ///
  /// In fr, this message translates to:
  /// **'Maintiens et glisse pour changer l’ordre'**
  String get carouselReorderHint;

  /// No description provided for @carouselRemove.
  ///
  /// In fr, this message translates to:
  /// **'Retirer'**
  String get carouselRemove;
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
