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
  String get actionSignIn => 'Sign in';

  @override
  String get actionSignOut => 'Sign out';

  @override
  String get actionSkip => 'Skip';

  @override
  String get actionBack => 'Previous';

  @override
  String get actionNext => 'Next';

  @override
  String get actionStart => 'Get started';

  @override
  String get actionCreateAccount => 'Create my account';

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
  String get navCreate => 'Create';

  @override
  String get signInDevButton => 'Test sign-in (dev)';

  @override
  String get splashTagline => 'Watch. Discover. Buy in person.';

  @override
  String get onboarding1Line1 => 'Welcome to';

  @override
  String get onboarding1Body =>
      'Discover, shop and enjoy a unique shopping experience.';

  @override
  String get onboarding2Line1 => 'Explore';

  @override
  String get onboarding2Prefix => 'the best';

  @override
  String get onboarding2Accent => 'shops';

  @override
  String get onboarding2Body =>
      'Find your favourite shops near you and browse their storefronts.';

  @override
  String get onboarding3Line1 => 'Pick up your order';

  @override
  String get onboarding3Prefix => 'right in';

  @override
  String get onboarding3Accent => 'store';

  @override
  String get onboarding3Body =>
      'You inspect the item on the spot, then confirm the handover.';

  @override
  String get onboarding4Line1 => 'Pay with confidence';

  @override
  String get onboarding4Prefix => 'with';

  @override
  String get onboarding4Body =>
      'Your payment is protected until you confirm. Earn rewards on eligible purchases too.';
}
