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

  @override
  String get actionGoBack => 'Retour';

  @override
  String get actionShowPassword => 'Afficher le mot de passe';

  @override
  String get actionHidePassword => 'Masquer le mot de passe';

  @override
  String get commonComingSoon => 'Bientôt disponible.';

  @override
  String get fieldEmailHint => 'Adresse e-mail';

  @override
  String get fieldPasswordHint => 'Mot de passe';

  @override
  String get fieldFullNameHint => 'Nom complet';

  @override
  String get fieldPasswordTooShort => '8 caractères minimum.';

  @override
  String get signInTitle => 'Bon retour !';

  @override
  String get signInSubtitle => 'Connectez-vous pour continuer';

  @override
  String get authRememberMe => 'Se souvenir de moi';

  @override
  String get authForgotPasswordLink => 'Mot de passe oublié ?';

  @override
  String get authSignInSubmit => 'Se connecter';

  @override
  String get authOr => 'ou';

  @override
  String get authContinueWithGoogle => 'Continuer avec Google';

  @override
  String get authNoAccountYet => 'Pas encore de compte ?';

  @override
  String get authSignUpLink => 'S\'inscrire';

  @override
  String get authHaveAccount => 'Déjà un compte ?';

  @override
  String get authSignInLink => 'Se connecter';

  @override
  String get signUpTitle => 'Créez votre compte';

  @override
  String get signUpSubtitle => 'Rejoignez notre communauté !';

  @override
  String get authAcceptPrefix => 'J\'accepte les ';

  @override
  String get authTermsLink => 'conditions d\'utilisation';

  @override
  String get authAcceptMiddle => ' et la ';

  @override
  String get authPrivacyLink => 'politique de confidentialité';

  @override
  String get authTermsRequired =>
      'Vous devez accepter les conditions pour continuer.';

  @override
  String get authSignUpSubmit => 'S\'inscrire';

  @override
  String get forgotTitle => 'Mot de passe oublié ?';

  @override
  String get forgotBody =>
      'Pas de souci ! Entrez votre adresse e-mail et nous vous enverrons un lien pour réinitialiser votre mot de passe.';

  @override
  String get forgotSend => 'Envoyer le lien';

  @override
  String get forgotSentTitle => 'Lien envoyé';

  @override
  String get forgotSentBody =>
      'Si un compte existe pour cette adresse, un lien de réinitialisation vient d\'être envoyé. Pensez à vérifier vos spams.';

  @override
  String get authBackToSignIn => 'Retour à la connexion';

  @override
  String get authErrorInvalidCredentials => 'E-mail ou mot de passe incorrect.';

  @override
  String get authErrorEmailTaken =>
      'Un compte existe déjà avec cette adresse e-mail.';

  @override
  String get authErrorNetwork =>
      'Connexion impossible. Vérifiez votre réseau et réessayez.';

  @override
  String get authErrorGeneric => 'Une erreur est survenue. Réessayez.';

  @override
  String get actionExplore => 'Explorer';

  @override
  String get gateTitle => 'Connectez-vous pour continuer';

  @override
  String get gateBody =>
      'Pour aimer, commenter ou commander, il faut un compte PlayShop. Vous gardez l\'accès à tout le reste sans compte.';

  @override
  String get gateLater => 'Plus tard';

  @override
  String get profileGuestTitle => 'Connectez-vous pour accéder à votre profil';

  @override
  String get profileGuestBody =>
      'Retrouvez vos publications, vos abonnés et vos boutiques au même endroit.';

  @override
  String get profileEdit => 'Modifier le profil';

  @override
  String get profilePosts => 'Publications';

  @override
  String get profileFollowers => 'Abonnés';

  @override
  String get profileFollowing => 'Abonnements';

  @override
  String get profileTabAbout => 'À propos';

  @override
  String get profileRoleClient => 'Client';

  @override
  String get profileRoleCreator => 'Créateur';

  @override
  String get profileMyShops => 'Mes boutiques';

  @override
  String get profileEmptyPosts => 'Aucune publication pour l\'instant';

  @override
  String get profileEmptyPostsCta => 'Publier';

  @override
  String get profileAboutBio => 'Biographie';

  @override
  String get profileAboutCountry => 'Pays';

  @override
  String get profileAboutMember => 'Membre depuis';

  @override
  String get profileShare => 'Partager';

  @override
  String get profileMore => 'Plus d\'options';

  @override
  String get profileChangePhoto => 'Changer la photo';

  @override
  String get profileSettings => 'Paramètres';

  @override
  String get profileAddName => 'Ajoutez votre nom';

  @override
  String get profileAddBio => 'Ajoutez une bio';

  @override
  String get profileAboutEmpty => 'Complétez votre profil pour vous présenter.';

  @override
  String get profileAboutComplete => 'Compléter';

  @override
  String get editProfileTitle => 'Modifier le profil';

  @override
  String get editNameLabel => 'Nom public';

  @override
  String get editHandleLabel => 'Identifiant';

  @override
  String get editBioLabel => 'Biographie';

  @override
  String get editCountryLabel => 'Pays';

  @override
  String get editSave => 'Enregistrer';

  @override
  String get editChangeBanner => 'Changer';

  @override
  String get profileSaved => 'Profil mis à jour.';

  @override
  String get fieldHandleInvalid =>
      '3 à 30 caractères : lettres, chiffres, point ou tiret bas.';

  @override
  String get actionContinue => 'Continuer';

  @override
  String get createShopTitle => 'Créer une boutique';

  @override
  String createShopStep(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get createShopKindTitle => 'Quel type de boutique ?';

  @override
  String get createShopKindBody =>
      'Choisissez le type de votre boutique pour commencer.';

  @override
  String get createShopKindHint =>
      'Votre activité n\'est pas dans la liste ? Vous pourrez la décrire à l\'étape suivante.';

  @override
  String get shopKindProducts => 'Produits';

  @override
  String get shopKindProductsDesc => 'Vendez des articles physiques';

  @override
  String get shopKindServices => 'Services';

  @override
  String get shopKindServicesDesc => 'Proposez vos services';

  @override
  String get shopKindMixed => 'Mixte';

  @override
  String get shopKindMixedDesc => 'Produits et services';

  @override
  String get createShopDetailsTitle => 'Présentez votre boutique';

  @override
  String get createShopDetailsBody =>
      'Ces informations seront visibles sur votre vitrine.';

  @override
  String get shopNameHint => 'Nom de la boutique';

  @override
  String get shopDescriptionHint => 'Décrivez votre activité en quelques mots';

  @override
  String get shopCategoryTitle => 'Activité';

  @override
  String get shopCategoryFashion => 'Mode';

  @override
  String get shopCategoryTech => 'Tech';

  @override
  String get shopCategoryBeauty => 'Beauté';

  @override
  String get shopCategoryHome => 'Maison';

  @override
  String get shopCategoryOther => 'Autre';

  @override
  String get createShopPlaceTitle => 'Où vous trouver ?';

  @override
  String get createShopPlaceBody =>
      'Vos clients pourront retirer leurs articles en boutique.';

  @override
  String get shopCityHint => 'Ville';

  @override
  String get shopAreaHint => 'Quartier (facultatif)';

  @override
  String get shopCountryHint => 'Pays';

  @override
  String get createShopSubmit => 'Créer ma boutique';

  @override
  String get createShopDone => 'Boutique créée.';

  @override
  String get shopNotFound =>
      'Cette boutique n\'est pas disponible pour le moment. Elle est peut-être en cours de vérification.';

  @override
  String get shopVerified => 'Boutique vérifiée';

  @override
  String get shopStatFollowers => 'Abonnés';

  @override
  String get shopStatOffers => 'Offres';

  @override
  String get shopStatRating => 'Note';

  @override
  String get shopTabProducts => 'Produits';

  @override
  String get shopTabServices => 'Services';

  @override
  String get shopTabReviews => 'Avis';

  @override
  String get shopTabAbout => 'À propos';

  @override
  String get shopEmptyProducts => 'Aucun produit pour l\'instant.';

  @override
  String get shopEmptyServices => 'Aucun service pour l\'instant.';

  @override
  String get shopEmptyReviews => 'Pas encore d\'avis.';

  @override
  String get shopAboutDescription => 'Description';

  @override
  String get shopAboutActivity => 'Activité';

  @override
  String get shopAboutLocation => 'Localisation';

  @override
  String get shopAboutSince => 'Sur PlayShop depuis';

  @override
  String get feedSearch => 'Rechercher';

  @override
  String get feedNotifications => 'Notifications';

  @override
  String get feedVisitorTitle => 'Découvrez des produits incroyables !';

  @override
  String get feedVisitorBody =>
      'Connectez-vous pour profiter de toutes les fonctionnalités.';

  @override
  String get feedPopularTitle => 'Publications populaires';

  @override
  String get feedPopularEmpty =>
      'Les publications populaires apparaîtront ici.';

  @override
  String get feedComposerHint => 'Quoi de neuf ?';

  @override
  String get feedComposerPhoto => 'Photo';

  @override
  String get feedComposerVideo => 'Vidéo';

  @override
  String get feedComposerProduct => 'Produit';

  @override
  String get feedEmptyTitle => 'Rien à voir pour l\'instant';

  @override
  String get feedEmptyBody =>
      'Les publications des boutiques et des créateurs que vous suivez apparaîtront ici.';

  @override
  String get feedErrorTitle => 'Impossible de charger le fil';

  @override
  String get feedErrorBody => 'Réessaie dans un instant.';

  @override
  String get postJustNow => 'à l\'instant';

  @override
  String postMinutesAgo(int count) {
    return 'il y a $count min';
  }

  @override
  String postHoursAgo(int count) {
    return 'il y a $count h';
  }

  @override
  String postDaysAgo(int count) {
    return 'il y a $count j';
  }

  @override
  String get postMenu => 'Options de la publication';

  @override
  String get postDelete => 'Supprimer';

  @override
  String get postLike => 'J\'aime';

  @override
  String get postComment => 'Commenter';

  @override
  String get postShare => 'Partager';

  @override
  String get postImageSemantic => 'Photo de la publication';

  @override
  String get createPostTitle => 'Nouvelle publication';

  @override
  String get createPostHint => 'Quoi de neuf ?';

  @override
  String get createPostSubmit => 'Publier';

  @override
  String get createPostRemovePhoto => 'Retirer la photo';

  @override
  String get createPostPublished => 'Publication ajoutée';

  @override
  String get createPostError => 'La publication a échoué. Réessaie.';

  @override
  String get createPostPhotoError => 'Impossible d\'ajouter cette photo.';

  @override
  String get statusesTitle => 'Mes statuts';

  @override
  String get statusesBannerTitle => 'Passez au statut supérieur !';

  @override
  String get statusesBannerBody =>
      'Crée du contenu, ouvre une boutique ou parraine tes amis pour débloquer de nouveaux avantages.';

  @override
  String get statusActive => 'Actif';

  @override
  String get statusSoon => 'Bientôt';

  @override
  String get statusCreate => 'Créer';

  @override
  String get statusClientTitle => 'Client';

  @override
  String get statusClientDesc =>
      'Achète, réserve et suis tes boutiques préférées.';

  @override
  String get statusCreatorTitle => 'Créateur';

  @override
  String get statusCreatorDesc =>
      'Publie des photos et des vidéos pour faire découvrir des produits.';

  @override
  String get statusInfluencerTitle => 'Influenceur';

  @override
  String get statusInfluencerDesc =>
      'Fais rayonner les boutiques auprès de ta communauté.';

  @override
  String get statusAmbassadorTitle => 'Ambassadeur';

  @override
  String get statusAmbassadorDesc =>
      'Parraine de nouveaux membres et gagne des récompenses.';

  @override
  String get statusOwnerTitle => 'Propriétaire';

  @override
  String get statusOwnerDesc =>
      'Ouvre ta boutique et vends tes produits ou services.';

  @override
  String get discoverSearchHint => 'Rechercher un produit ou un service';

  @override
  String get discoverClear => 'Effacer la recherche';

  @override
  String get discoverAll => 'Toutes';

  @override
  String get discoverShopsTitle => 'Boutiques';

  @override
  String get discoverEmptyTitle => 'Aucune offre pour l\'instant';

  @override
  String get discoverEmptyBody =>
      'Les produits et services apparaîtront ici dès qu\'ils seront publiés.';

  @override
  String get discoverNoResultsTitle => 'Aucun résultat';

  @override
  String get discoverNoResultsBody =>
      'Essaie un autre mot ou une autre catégorie.';

  @override
  String get discoverCategories => 'Catégories';

  @override
  String get discoverOffersTitle => 'Offres';

  @override
  String get offerKindProducts => 'Produits';

  @override
  String get offerKindServices => 'Services';

  @override
  String get offerKindGastronomy => 'Gastronomie';

  @override
  String get offerFieldRequired => 'Champ obligatoire';

  @override
  String get offerPriceInvalid => 'Entre un prix valide';

  @override
  String get offerAddPhoto => 'Ajouter une photo';

  @override
  String get offerRemovePhoto => 'Retirer la photo';

  @override
  String get newOfferTitle => 'Nouveau produit';

  @override
  String get newOfferNameLabel => 'Nom';

  @override
  String get newOfferNameHint => 'Robe wax';

  @override
  String get newOfferCategoryLabel => 'Catégorie';

  @override
  String get newOfferCategoryHint => 'Mode › Robes';

  @override
  String get newOfferPriceLabel => 'Prix (FCFA)';

  @override
  String get newOfferPriceHint => '18 500';

  @override
  String get newOfferSizesLabel =>
      'Variantes (tailles, séparées par des virgules)';

  @override
  String get newOfferSizesHint => 'S, M, L, XL';

  @override
  String get newOfferStockTitle => 'Suivre le stock';

  @override
  String get newOfferStockHint => 'Facultatif, mise à jour automatique';

  @override
  String get newOfferPhotosLabel => 'Photos (1 min.)';

  @override
  String get newOfferPhotoRequired => 'Ajoute au moins une photo.';

  @override
  String get newOfferSave => 'Enregistrer';

  @override
  String get newOfferSaved => 'Produit enregistré';

  @override
  String get newOfferError => 'L\'enregistrement a échoué. Réessaie.';

  @override
  String get newOfferNoShopTitle => 'Crée d\'abord ta boutique';

  @override
  String get newOfferNoShopBody => 'Un produit appartient à une boutique.';

  @override
  String get newOfferNoShopCta => 'Créer ma boutique';

  @override
  String get newOfferStorageFull =>
      'Espace de stockage plein. Utilise des photos plus légères ou supprime d\'anciennes publications.';

  @override
  String get offerFavorite => 'Ajouter aux favoris';

  @override
  String get offerNotFound => 'Offre introuvable';

  @override
  String get offerSizeLabel => 'Taille';

  @override
  String get offerMessage => 'Message';

  @override
  String offerBuy(String price) {
    return 'Acheter · $price';
  }

  @override
  String offerReserve(String price) {
    return 'Réserver · $price';
  }

  @override
  String offerOrder(String price) {
    return 'Commander · $price';
  }

  @override
  String get offerPickupTitle => 'Retrait en boutique';

  @override
  String get offerPickupBody =>
      'Tu inspectes l\'article sur place avant de confirmer. PlayShop ne gère aucune livraison.';

  @override
  String get offerQuantityLabel => 'Quantité';

  @override
  String get offerQuantityLess => 'Diminuer la quantité';

  @override
  String get offerQuantityMore => 'Augmenter la quantité';

  @override
  String get catalogTitle => 'Catalogue';

  @override
  String get catalogAdd => '+ Ajouter';

  @override
  String get catalogOpenOffer => 'Voir la fiche';

  @override
  String get catalogEmptyProducts => 'Aucun produit pour l\'instant';

  @override
  String get catalogEmptyServices => 'Aucun service pour l\'instant';

  @override
  String get catalogEmptyBody =>
      'Ce que tu ajoutes ici apparaît dans Découvrir.';

  @override
  String get offerStatusAvailable => 'Disponible';

  @override
  String get offerStatusOutOfStock => 'Rupture';

  @override
  String get offerStatusArchived => 'Archivé';

  @override
  String get commonComingSoonBody =>
      'Cette fonctionnalité sera disponible très bientôt.';

  @override
  String get commonGotIt => 'Compris';

  @override
  String get editHandleTaken => 'Cet identifiant est déjà pris';

  @override
  String get feedOfferView => 'Voir le produit';

  @override
  String get feedOfferNoteProduct => 'Retrait en boutique';

  @override
  String get feedOfferNoteService => 'Sur réservation';

  @override
  String get feedOfferNoteGastronomy => 'Sur commande';

  @override
  String offerRelatedTitle(String shop) {
    return 'Autres articles de $shop';
  }

  @override
  String get feedOfferReserve => 'Réserver';

  @override
  String get settingsTitle => 'Paramètres';

  @override
  String get settingsFeedLayoutTitle => 'Affichage du fil';

  @override
  String get settingsFeedLayoutHelp =>
      'Choisis comment tu veux parcourir les publications et les offres.';

  @override
  String get settingsFeedLayoutList => 'Liste';

  @override
  String get settingsFeedLayoutListBody =>
      'Les publications une par une, avec leurs actions, comme sur un réseau social classique.';

  @override
  String get settingsFeedLayoutImmersive => 'Immersif';

  @override
  String get settingsFeedLayoutImmersiveBody =>
      'Plein écran : glisse vers le haut pour passer au contenu suivant.';

  @override
  String get settingsSectionAccount => 'Compte';

  @override
  String get settingsSectionPreferences => 'Préférences';

  @override
  String get settingsSectionPrivacy => 'Confidentialité et sécurité';

  @override
  String get settingsSectionHelp => 'Aide';

  @override
  String get settingsEditProfile => 'Modifier mon profil';

  @override
  String get settingsStatuses => 'Mes statuts';

  @override
  String get settingsLanguage => 'Langue';

  @override
  String get settingsLanguageName => 'Français';

  @override
  String get settingsTheme => 'Thème';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get settingsPrivacy => 'Confidentialité';

  @override
  String get settingsSecurity => 'Sessions et sécurité';

  @override
  String get settingsHelp => 'Centre d\'aide';

  @override
  String get settingsTerms => 'Conditions d\'utilisation';

  @override
  String get settingsCloseAccount => 'Fermer mon compte';

  @override
  String get immersiveFollow => 'Suivre';

  @override
  String get immersiveSave => 'Garder';

  @override
  String get immersiveWhy => 'Pourquoi cette publication ?';

  @override
  String get immersiveWhyBody => 'Voir les raisons';

  @override
  String get immersiveOptions => 'Options';

  @override
  String get immersiveNotInterested => 'Pas intéressé';

  @override
  String get immersiveNotInterestedBody => 'Voir moins de ce type';

  @override
  String get immersiveMuteAccount => 'Ne plus recommander ce compte';

  @override
  String get immersiveReport => 'Signaler la publication';

  @override
  String get immersiveReportBody => 'Contenu inapproprié ou trompeur';

  @override
  String get immersiveMore => 'Plus d\'options';

  @override
  String get offerDeleteConfirm => 'Supprimer cette offre ?';

  @override
  String get offerDeleted => 'Offre supprimée.';

  @override
  String get postDeleteConfirm => 'Supprimer cette publication ?';

  @override
  String commentsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count commentaires',
      one: '1 commentaire',
      zero: 'Commentaires',
    );
    return '$_temp0';
  }

  @override
  String get commentsEmpty =>
      'Aucun commentaire pour l\'instant. Écris le premier !';

  @override
  String get commentsHint => 'Ajouter un commentaire';

  @override
  String get commentsSend => 'Envoyer';

  @override
  String get commentsDelete => 'Supprimer mon commentaire';

  @override
  String get commentsError => 'Impossible d\'envoyer le commentaire.';

  @override
  String get favoritesTitle => 'Mes favoris';

  @override
  String get favoritesPrivate => 'Privés';

  @override
  String get favoritesEmpty =>
      'Rien de gardé pour l\'instant. Touche « Garder » sur une offre ou une publication pour la retrouver ici.';

  @override
  String get favoriteAdded => 'Ajouté à tes favoris.';

  @override
  String get favoriteRemoved => 'Retiré de tes favoris.';

  @override
  String get shareTitle => 'Partager';

  @override
  String get shareLink => 'Lien';

  @override
  String get shareMessage => 'Message';

  @override
  String get shareOthers => 'Autres';

  @override
  String get shareLinkCopied => 'Lien copié.';

  @override
  String get postNotFound => 'Publication introuvable.';

  @override
  String get shopCategoryRequired => 'Choisis l\'activité de ta boutique.';

  @override
  String get shopCategoriesError => 'Impossible de charger les activités.';

  @override
  String get shopCategoriesRetry => 'Réessayer';

  @override
  String get shopStatusDraft => 'Brouillon : la création n\'est pas terminée.';

  @override
  String get shopStatusPending => 'Vérification en cours.';

  @override
  String get shopStatusRestricted => 'Boutique restreinte.';

  @override
  String get shopStatusSuspended => 'Boutique suspendue.';

  @override
  String get shopStatusClosed => 'Boutique fermée.';

  @override
  String get shopErrorLimit => 'Tu as atteint le nombre maximum de boutiques.';

  @override
  String get editShopTitle => 'Modifier la boutique';

  @override
  String get shopCoverLabel => 'Couverture';

  @override
  String get shopLogoLabel => 'Logo';

  @override
  String get shopImageChange => 'Changer';

  @override
  String get shopImageRemove => 'Retirer';

  @override
  String get shopSaved => 'Boutique mise à jour.';

  @override
  String get shopErrorNotEditable =>
      'Cette boutique ne peut pas être modifiée pour le moment.';

  @override
  String get errorImageTooLarge => 'Image trop lourde (5 Mo maximum).';

  @override
  String get errorImageInvalid => 'Format d\'image non accepté.';

  @override
  String get offerStatusUnavailable => 'Indisponible';

  @override
  String get newOfferStockQuantityLabel => 'Quantité en stock';

  @override
  String get offerStockInvalid => 'Entre une quantité valide.';

  @override
  String get offerErrorKind =>
      'Ce type d\'offre n\'est pas permis pour ta boutique.';

  @override
  String get offerErrorDerivedStatus =>
      'Cet état dépend du stock : modifie la quantité.';

  @override
  String get postDeleteError => 'Impossible de supprimer la publication.';

  @override
  String get profileFollow => 'S\'abonner';

  @override
  String get profileNotFound => 'Ce profil n\'existe pas.';

  @override
  String get profileEmptyPostsPublic => 'Aucune publication pour l\'instant.';

  @override
  String get editHandleChecking => 'Vérification…';

  @override
  String get editHandleAvailable => 'Pseudo disponible';

  @override
  String get editHandleReserved => 'Ce pseudo est réservé.';

  @override
  String get editCountryPick => 'Choisis un pays dans la liste.';

  @override
  String get offerAnnounce => 'Annoncer dans le fil';

  @override
  String get offerAnnounceHint => 'Ajoutez un mot (facultatif)';

  @override
  String get offerAnnounceNote =>
      'Les autres la verront dès que votre boutique sera vérifiée.';

  @override
  String get offerAnnouncePublish => 'Publier l\'annonce';

  @override
  String get offerAnnounced => 'Annonce publiée dans le fil';

  @override
  String get createPostChooseTitle => 'Que veux-tu publier ?';

  @override
  String get createPostDetailsTitle => 'Détails';

  @override
  String get createPostKindVideo => 'Vidéo';

  @override
  String get createPostKindPhoto => 'Photo';

  @override
  String get createPostKindCarousel => 'Carrousel';

  @override
  String get createPostKindText => 'Texte';

  @override
  String get createPostChoose => 'Choisir';

  @override
  String get createPostDrafts => 'Brouillons';

  @override
  String get createPostSoon => 'Bientôt disponible';

  @override
  String get createPostLinkedOffer => 'Offre liée';

  @override
  String get createPostLinkOffer => 'Lier une offre';

  @override
  String get createPostNoOffer => 'Crée d\'abord une offre dans ta boutique.';

  @override
  String get createPostUnlinkOffer => 'Retirer l\'offre';

  @override
  String get createPostVisibility => 'Visibilité : Publique';

  @override
  String get createPostPartnership => 'Partenariat rémunéré';

  @override
  String get createPostPartnershipSub =>
      'Affiche la mention sur la publication';

  @override
  String get createPostAddPhoto => 'Ajouter une photo';

  @override
  String get createPostMaxPhotos => '3 photos maximum';

  @override
  String get createPostVideoPick => 'Choisir une vidéo';

  @override
  String get createPostVideoMax => '45 secondes maximum';

  @override
  String get createPostVideoTooLong => 'La vidéo dépasse 45 secondes.';

  @override
  String get createPostVideoTooLarge => 'La vidéo est trop volumineuse.';

  @override
  String get createPostVideoError =>
      'La vidéo n\'a pas pu être traitée. Essaie un autre fichier (MP4).';

  @override
  String get createPostVideoTimeout =>
      'Le traitement de la vidéo est trop long. Réessaie dans un instant.';

  @override
  String get createPostVideoRemove => 'Retirer la vidéo';

  @override
  String get createPostUploading =>
      'Envoi en cours… une vidéo peut prendre un moment.';

  @override
  String get carouselPrevious => 'Photo précédente';

  @override
  String get carouselNext => 'Photo suivante';

  @override
  String get videoSoundOn => 'Activer le son';

  @override
  String get videoSoundOff => 'Couper le son';

  @override
  String get createPostTrimTitle => 'Choisis le passage à publier';

  @override
  String get createPostTrimHint =>
      'Ta vidéo dépasse 45 s : garde-en 45 s au maximum.';

  @override
  String get studioAddSound => 'Ajouter un son';

  @override
  String get studioText => 'Texte';

  @override
  String get studioVoice => 'Voix';

  @override
  String get studioFilters => 'Filtres';

  @override
  String get studioSpeed => 'Vitesse';

  @override
  String get studioNext => 'Suivant';

  @override
  String get studioSequences => 'séquence(s)';

  @override
  String get studioSplit => 'Diviser ici';

  @override
  String get studioDeleteClip => 'Supprimer la séquence';

  @override
  String get studioTextHint => 'Ton texte';

  @override
  String get studioTextOk => 'OK';

  @override
  String get studioTextDelete => 'Supprimer';

  @override
  String get studioCancel => 'Annuler';

  @override
  String get studioEdit => 'Modifier';

  @override
  String get studioFilterNone => 'Aucun';

  @override
  String get studioFilterMono => 'Noir et blanc';

  @override
  String get studioFilterWarm => 'Chaud';

  @override
  String get studioFilterCool => 'Froid';

  @override
  String get studioFilterVivid => 'Vif';

  @override
  String get createPostOffers => 'Mes offres';

  @override
  String get createPostOffersSub => 'Voir ou créer tes produits et services';

  @override
  String get profileMyCatalog => 'Mon catalogue';

  @override
  String get profileMyCatalogSub => 'Tes offres, en un clic';

  @override
  String get offerCategoryTitle => 'Catégorie';

  @override
  String get offerSizesTitle => 'Variantes : tailles';

  @override
  String get offerSizesClothes => 'Vêtements';

  @override
  String get offerSizesShoes => 'Chaussures';

  @override
  String get offerSizesOther => 'Autre';

  @override
  String get offerSizesOne => 'Taille unique';

  @override
  String get offerSizesDone => 'Valider';

  @override
  String get offerSizesKidsShoes => 'Chaussures enfants';

  @override
  String get offerSizesCustomTitle => 'Autre taille';

  @override
  String get offerSizesCustomHint => 'Ex. 29';

  @override
  String get offerSizesAdd => 'Ajouter';

  @override
  String get offerSizesLimit => '12 au maximum';

  @override
  String get newOfferPortionsLabel => 'Portions';

  @override
  String get newOfferPortionsHint => 'Choisir les portions';

  @override
  String get offerPortionsTitle => 'Portions';

  @override
  String get offerPortionSmall => 'Petite';

  @override
  String get offerPortionMedium => 'Moyenne';

  @override
  String get offerPortionLarge => 'Grande';

  @override
  String get offerPortionFamily => 'Familiale';

  @override
  String get offerServicePricing => 'Tarification';

  @override
  String get offerServiceFixed => 'Prix fixe';

  @override
  String get offerServiceQuote => 'Sur devis';

  @override
  String get offerServiceDuration => 'Durée et capacité';

  @override
  String get offerServicePlace => 'Lieu : en boutique ou à domicile';

  @override
  String get offerServiceCalendar => 'Calendrier';

  @override
  String get soundSheetTitle => 'Ajouter un son';

  @override
  String get soundNone => 'Sans son';

  @override
  String get soundImport => 'Importer un son';

  @override
  String get soundEmpty => 'Aucun son pour le moment. Importe le tien.';

  @override
  String get soundProcessing => 'Traitement en cours…';

  @override
  String get soundFailed => 'Le traitement a échoué';

  @override
  String get soundPickFile => 'Choisir un fichier audio';

  @override
  String get soundTitle => 'Titre';

  @override
  String get soundArtist => 'Artiste';

  @override
  String get soundRights =>
      'Je confirme avoir les droits sur ce son (créé par moi, ou utilisation autorisée).';

  @override
  String get soundSend => 'Importer';

  @override
  String get soundErrorTooLarge => 'Ce fichier est trop volumineux.';

  @override
  String get soundErrorFormat => 'Ce format audio n\'est pas accepté.';

  @override
  String get soundErrorGeneric => 'Impossible d\'importer ce son. Réessaie.';

  @override
  String get commentsLoadError => 'Impossible de charger les commentaires.';

  @override
  String get commentsRetry => 'Réessayer';

  @override
  String get discoverFilters => 'Filtres';

  @override
  String get discoverPrice => 'Prix';

  @override
  String get discoverOnlyAvailable => 'Disponible seulement';

  @override
  String get discoverReset => 'Réinitialiser';

  @override
  String discoverShowResults(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Voir $count résultats',
      one: 'Voir 1 résultat',
      zero: 'Aucun résultat',
    );
    return '$_temp0';
  }

  @override
  String discoverResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count résultats',
      one: '1 résultat',
    );
    return '$_temp0';
  }

  @override
  String get messagesTitle => 'Messages';

  @override
  String get messagesSearchHint => 'Rechercher une conversation';

  @override
  String get messagesNew => 'Nouveau message';

  @override
  String get messagesEmptyTitle => 'Aucune conversation';

  @override
  String get messagesEmptyBody =>
      'Écris à une boutique depuis une offre : la conversation apparaîtra ici.';

  @override
  String get messagesNoResults => 'Aucune conversation ne correspond.';

  @override
  String get messagesUnavailableTitle => 'Messagerie bientôt disponible';

  @override
  String get messagesUnavailableBody =>
      'On y travaille : tu pourras bientôt discuter avec les boutiques et les autres membres.';

  @override
  String get messagesError => 'Impossible de charger les messages.';

  @override
  String messagesUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages non lus',
      one: '1 message non lu',
    );
    return '$_temp0';
  }

  @override
  String get chatHint => 'Écris un message';

  @override
  String get chatSend => 'Envoyer';

  @override
  String get chatAttach => 'Ajouter une pièce jointe';

  @override
  String get chatEmpty => 'Dis bonjour pour commencer la conversation.';

  @override
  String get chatFailed => 'Non envoyé. Touche pour réessayer.';

  @override
  String get chatOfferView => 'Voir';

  @override
  String get chatOpenError => 'Impossible d\'ouvrir la conversation.';

  @override
  String get chatStatusSending => 'Envoi en cours';

  @override
  String get chatStatusSent => 'Envoyé';

  @override
  String get chatStatusDelivered => 'Reçu';

  @override
  String get chatStatusRead => 'Lu';

  @override
  String get feedTabShops => 'Boutiques';

  @override
  String get feedTabForYou => 'Pour toi';

  @override
  String get feedTabNearby => 'Près de moi';

  @override
  String get shopActionFollow => 'Suivre';

  @override
  String get shopActionMessage => 'Message';

  @override
  String get messagesFilterAll => 'Tout';

  @override
  String get messagesFilterUnread => 'Non lus';

  @override
  String get chatViewProfile => 'Voir le profil';

  @override
  String get chatViewShop => 'Voir la boutique';

  @override
  String get settingsAccountHint => 'E-mail, téléphone, mot de passe';

  @override
  String get settingsPrivacyHint => 'Visibilité des J\'aime et favoris';

  @override
  String get settingsNotificationsHint => 'Fréquence et catégories';

  @override
  String get settingsSecurityHint => 'Sessions et appareils';

  @override
  String get chatCall => 'Appeler';

  @override
  String get chatVideoCall => 'Appel vidéo';

  @override
  String get permissionsTitle => 'Reste informé';

  @override
  String get permissionsSubtitle =>
      'Active ce que tu veux. Tu peux tout changer dans les paramètres.';

  @override
  String get permissionsNotifTitle => 'Notifications';

  @override
  String get permissionsNotifBody => 'Paiements, commandes, messages';

  @override
  String get permissionsLocTitle => 'Localisation';

  @override
  String get permissionsLocBody => 'Facultatif. Pour les offres près de toi';

  @override
  String get permissionsContinue => 'Continuer';

  @override
  String get permissionsLater => 'Plus tard';

  @override
  String get permissionsDenied =>
      'Autorisation refusée. Tu pourras l\'activer plus tard dans les réglages.';

  @override
  String get permissionsOpenedSettings =>
      'Modifie l\'autorisation dans les réglages de ton appareil.';

  @override
  String get permissionsUnsupported =>
      'Cette autorisation n\'est pas disponible ici.';

  @override
  String get favoritesAllTitle => 'Tous les favoris';

  @override
  String get favoritesNewCollection => 'Nouvelle collection';

  @override
  String favoritesItemCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count éléments',
      one: '1 élément',
      zero: 'Vide',
    );
    return '$_temp0';
  }

  @override
  String get collectionsFootnote =>
      'Une collection n\'est partagée que sur ton action explicite.';

  @override
  String get collectionsHint =>
      'Appuie longuement sur un favori pour le ranger dans une collection.';

  @override
  String get collectionsEmpty =>
      'Cette collection est vide. Appuie longuement sur un favori pour l\'y ajouter.';

  @override
  String get collectionsAddTo => 'Ranger dans une collection';

  @override
  String get collectionsNameHint => 'Nom de la collection';

  @override
  String get collectionsCreate => 'Créer';

  @override
  String get collectionsCancel => 'Annuler';

  @override
  String get collectionsDelete => 'Supprimer la collection';

  @override
  String get messagesSelectTitle => 'Tes messages';

  @override
  String get messagesSelectBody =>
      'Choisis une conversation pour la lire et répondre.';

  @override
  String get navToggleMenu => 'Menu';

  @override
  String get chatCloseActions => 'Fermer les options';

  @override
  String get chatActionPhoto => 'Photo';

  @override
  String get chatActionCamera => 'Appareil photo';

  @override
  String get chatActionProduct => 'Produit';

  @override
  String get chatActionGift => 'Cadeau';

  @override
  String get feedShowCards => 'Cartes';

  @override
  String get editReset => 'Réinitialiser';

  @override
  String get createShopLeaveTitle => 'Quitter la création ?';

  @override
  String get createShopLeaveBody =>
      'Ton brouillon peut être gardé : tu reprendras là où tu t\'es arrêté.';

  @override
  String get createShopLeaveKeep => 'Enregistrer le brouillon';

  @override
  String get createShopLeaveStay => 'Continuer la création';

  @override
  String get createShopLeaveDiscard => 'Supprimer le brouillon';

  @override
  String get createShopResumed => 'Brouillon repris là où tu t\'étais arrêté.';

  @override
  String get createShopRestart => 'Recommencer';

  @override
  String get interestsTitle => 'Centres d\'intérêt';

  @override
  String get interestsSkip => 'Passer';

  @override
  String get interestsSaved => 'Centres d\'intérêt enregistrés';

  @override
  String get settingsInterestsHint => 'Personnalise ton fil et Découvrir';

  @override
  String get interestsHeadline1 => 'Tes univers,';

  @override
  String get interestsHeadline2 => 'tes découvertes';

  @override
  String interestsBody(int count) {
    return 'Quels sont les sujets qui t\'intéressent ? Choisis au moins $count univers pour personnaliser ton fil.';
  }

  @override
  String get interestsExplore => 'Explore les catégories';

  @override
  String get interestsSelectedTag => 'Sélectionné';

  @override
  String get interestsPrefs => 'Tes préférences';

  @override
  String interestsSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sélectionnés',
      one: '1 sélectionné',
      zero: 'Aucun sélectionné',
    );
    return '$_temp0';
  }

  @override
  String get interestsMinReached => 'Super ! Tu as atteint le minimum requis.';

  @override
  String interestsRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Encore $count à choisir',
      one: 'Encore 1 à choisir',
    );
    return '$_temp0';
  }

  @override
  String get authHeroLead => 'Tout un';

  @override
  String get authHeroAccent => 'univers';

  @override
  String get authHeroTail => 'à découvrir.';

  @override
  String get authHeroBuy => 'Achetez';

  @override
  String get authHeroShare => 'Partagez';

  @override
  String get authHeroConnect => 'Connectez-vous';

  @override
  String get authTabSignIn => 'Connexion';

  @override
  String get authTabSignUp => 'Inscription';

  @override
  String get authHeroBody =>
      'Explore, partage et découvre des boutiques qui te';

  @override
  String get authHeroBodyAccent => 'ressemblent.';

  @override
  String get shopSubmitAction => 'Envoyer pour vérification';

  @override
  String get shopSubmitDone => 'Boutique envoyée pour vérification.';

  @override
  String get shopSubmitError =>
      'Impossible d\'envoyer la boutique. Vérifie qu\'elle est complète.';

  @override
  String get shopMissingTitle =>
      'À compléter avant l\'envoi (bouton Modifier) :';

  @override
  String get shopDeleteDraft => 'Supprimer le brouillon';

  @override
  String get shopDeleteDraftConfirm =>
      'Supprimer ce brouillon de boutique ? Cette action est définitive.';

  @override
  String get shopDeleteDraftDone => 'Brouillon supprimé.';

  @override
  String get securityLogoutAllTitle => 'Se déconnecter de tous les appareils';

  @override
  String get securityLogoutAllBody =>
      'Ferme ta session ici et sur tous les autres appareils où tu es connecté(e). Tu devras te reconnecter partout.';

  @override
  String get securityLogoutAllConfirm => 'Tout déconnecter ?';

  @override
  String get securityLogoutAllAction => 'Tout déconnecter';

  @override
  String get chatOfferRemove => 'Retirer le produit';

  @override
  String get messagesMarkUnread => 'Marquer comme non lu';

  @override
  String get messagesMarkRead => 'Marquer comme lu';

  @override
  String get messagesActionError =>
      'Action impossible pour le moment. Réessaie.';

  @override
  String get chatImageLabel => 'Photo';

  @override
  String get chatImageRemove => 'Retirer la photo';

  @override
  String get chatImageLimit => '4 photos maximum par message.';

  @override
  String get offerNewBadge => 'Nouveau';

  @override
  String get favoriteAddLabel => 'Ajouter aux favoris';

  @override
  String get favoriteRemoveLabel => 'Retirer des favoris';

  @override
  String get offerBuyVerb => 'Acheter';

  @override
  String get offerReserveVerb => 'Réserver';

  @override
  String get offerOrderVerb => 'Commander';

  @override
  String offerPhotoCounter(int current, int total) {
    return 'Glisse · $current/$total';
  }

  @override
  String get myShopsTitle => 'Mes boutiques';

  @override
  String myShopsKindLine(String kind) {
    return 'Boutique $kind';
  }

  @override
  String get shopStateActive => 'Active';

  @override
  String get shopStateDraft => 'Brouillon';

  @override
  String get shopStatePending => 'En vérification';

  @override
  String get shopStateRestricted => 'Restreinte';

  @override
  String get shopStateSuspended => 'Suspendue';

  @override
  String get shopStateClosed => 'Fermée';

  @override
  String get feedVisitorPrompt =>
      'Connecte-toi pour aimer, acheter ou réserver.';

  @override
  String get feedVisitorCreate => 'Créer un compte';

  @override
  String get createPostKindVideoHint => 'Courte ou longue';

  @override
  String get createPostKindPhotoHint => 'Une seule image';

  @override
  String get createPostKindCarouselHint => 'Plusieurs photos';

  @override
  String get createPostKindTextHint => 'Annonce ou conseil';

  @override
  String get createPostDraftSave => 'Brouillon';

  @override
  String get studioCover => 'Couverture';

  @override
  String get studioSoundTool => 'Son';

  @override
  String get soundSearch => 'Rechercher un son';

  @override
  String get soundUseOriginal => 'Utiliser mon son original';

  @override
  String get createPostSound => 'Son';

  @override
  String get createPostSoundHint => 'Ajouter un son à la publication';

  @override
  String get uploadSending => 'Publication en cours…';

  @override
  String get uploadSendingHint => 'Envoi et traitement en cours';

  @override
  String get uploadWaiting => 'En attente';

  @override
  String get uploadFailed => 'Échec de l’envoi';

  @override
  String get uploadDone => 'Publié !';

  @override
  String get uploadDoneHint => 'Ta publication est en ligne';

  @override
  String get uploadCancel => 'Annuler';

  @override
  String get uploadRetry => 'Réessayer';

  @override
  String get uploadView => 'Voir';

  @override
  String get uploadQueueTitle => 'Envois en cours';

  @override
  String get uploadRetryFailed => 'Réessayer les échecs';

  @override
  String get uploadQueueNote =>
      'Les envois continuent en arrière-plan. Tu peux fermer cet écran.';

  @override
  String get uploadStatusSending => 'En cours';

  @override
  String get uploadStatusFailed => 'Échec';

  @override
  String get uploadStatusDone => 'Publié';

  @override
  String get uploadKindVideo => 'Vidéo';

  @override
  String get uploadKindPhoto => 'Photo';

  @override
  String get uploadKindText => 'Texte';

  @override
  String uploadKindCarousel(int count) {
    return 'Carrousel · $count photos';
  }

  @override
  String get uploadProcessing => 'Traitement sur le serveur…';

  @override
  String uploadSendingPct(int pct) {
    return 'Envoi · $pct %';
  }

  @override
  String get createPostLinkOfferHint => 'Facultatif';

  @override
  String get createPostLinkedPrice => 'Prix repris du catalogue';

  @override
  String get createPostLinkNote =>
      'Le prix et la disponibilité viennent toujours du catalogue.';

  @override
  String get createPostLinkConfirm => 'Lier cette offre';

  @override
  String get feedNewBadge => 'Nouveau';

  @override
  String get uploadKindOffer => 'Offre';

  @override
  String get createPostTextHint => 'Écris ton message…';

  @override
  String get createPostBackground => 'Fond';

  @override
  String get photoTitle => 'Photo';

  @override
  String get photoReset => 'Rétablir';

  @override
  String get photoDone => 'Terminé';

  @override
  String get photoRatioOriginal => 'Original';

  @override
  String get photoFilterBright => 'Éclat';

  @override
  String get photoFilterWarm => 'Chaud';

  @override
  String get photoFilterCool => 'Frais';

  @override
  String get photoFilterMatte => 'Mat';

  @override
  String get photoFilterMono => 'N&B';

  @override
  String get photoToolCrop => 'Recadrer';

  @override
  String get photoToolFilter => 'Filtre';

  @override
  String get photoToolAdjust => 'Ajuster';

  @override
  String get photoToolText => 'Texte';

  @override
  String get photoToolEffects => 'Effets';

  @override
  String get carouselTitle => 'Carrousel';

  @override
  String get carouselReorderHint => 'Maintiens et glisse pour changer l’ordre';

  @override
  String get carouselRemove => 'Retirer';
}
