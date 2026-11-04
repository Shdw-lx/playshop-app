// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'PlayShop';

  @override
  String get actionRetry => 'Try again';

  @override
  String get stateLoading => 'Loading…';

  @override
  String get stateEmptyTitle => 'Nothing to show yet';

  @override
  String get stateUnavailableTitle => 'Currently unavailable';

  @override
  String get errorNetwork =>
      'Can\'t connect. Check your network and try again.';

  @override
  String get errorTimeout =>
      'The server is taking too long to respond. Try again.';

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorForbidden => 'You don\'t have permission to do this.';

  @override
  String get errorNotFound => 'Content not found.';

  @override
  String get errorConflict =>
      'This action is no longer possible (things have changed). Refresh and try again.';

  @override
  String get errorValidation =>
      'Some information is invalid. Check the highlighted fields.';

  @override
  String get errorRateLimited =>
      'Too many attempts. Please wait a moment before trying again.';

  @override
  String get errorServer =>
      'Something went wrong on our side. Try again later.';

  @override
  String get errorUnknown => 'Something went wrong.';

  @override
  String get fieldRequired => 'This field is required.';

  @override
  String get fieldInvalidEmail => 'Invalid email address.';

  @override
  String get fieldInvalidPhone => 'Invalid phone number.';

  @override
  String get navHome => 'Home';

  @override
  String get navDiscover => 'Discover';

  @override
  String get navMessages => 'Messages';

  @override
  String get navProfile => 'Profile';

  @override
  String get actionSignIn => 'Sign in';

  @override
  String get actionSignOut => 'Sign out';

  @override
  String get signInDevButton => 'Test sign-in (dev)';

  @override
  String get navCreate => 'Create';

  @override
  String get splashTagline => 'Watch. Discover. Buy in person.';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionNext => 'Next';

  @override
  String get actionStart => 'Get started';

  @override
  String get actionSee => 'View';

  @override
  String get onboarding1Title => 'Watch, and find what you like';

  @override
  String get onboarding1Body =>
      'A feed of videos and photos from shops near you. No account needed to explore.';

  @override
  String get onboarding1OfferTitle => 'Wax dress, size M';

  @override
  String get onboarding1OfferCaption => 'Pick up in store';

  @override
  String get onboarding2Title => 'One offer seen, one real offer';

  @override
  String get onboarding2Body =>
      'The price shown is the shop\'s price. You pay through PlayShop, inspect in person, then confirm.';

  @override
  String get onboarding2OfferTitle => 'Audio headset';

  @override
  String get onboarding2OfferCaption => 'Inspect on site';

  @override
  String get onboarding3Title => 'Open your shop, keep your account';

  @override
  String get onboarding3Body =>
      'Products, services or both. One account to buy, publish and sell.';

  @override
  String get onboarding3OfferTitle => 'Relaxing massage';

  @override
  String get onboarding3OfferCaption => 'By appointment';
}
