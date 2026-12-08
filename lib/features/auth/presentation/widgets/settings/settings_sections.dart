import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';

/// Les sections de la page Paramètres (maquette 42).
enum SettingsSection {
  account,
  statuses,
  favorites,
  interests,
  privacy,
  notifications,
  security,
  language,
  help,
  closeAccount,
}

extension SettingsSectionUi on SettingsSection {
  IconData get icon => switch (this) {
    SettingsSection.account => Icons.person_outline_rounded,
    SettingsSection.statuses => Icons.verified_user_outlined,
    SettingsSection.favorites => Icons.bookmark_border_rounded,
    SettingsSection.interests => Icons.interests_outlined,
    SettingsSection.privacy => Icons.lock_outline_rounded,
    SettingsSection.notifications => Icons.notifications_none_rounded,
    SettingsSection.security => Icons.shield_outlined,
    SettingsSection.language => Icons.language_rounded,
    SettingsSection.help => Icons.help_outline_rounded,
    SettingsSection.closeAccount => Icons.person_off_outlined,
  };

  String title(AppLocalizations l10n) => switch (this) {
    SettingsSection.account => l10n.settingsSectionAccount,
    SettingsSection.statuses => l10n.settingsStatuses,
    SettingsSection.favorites => l10n.favoritesTitle,
    SettingsSection.interests => l10n.interestsTitle,
    SettingsSection.privacy => l10n.settingsPrivacy,
    SettingsSection.notifications => l10n.settingsNotifications,
    SettingsSection.security => l10n.settingsSecurity,
    SettingsSection.language => l10n.settingsLanguage,
    SettingsSection.help => l10n.settingsHelp,
    SettingsSection.closeAccount => l10n.settingsCloseAccount,
  };

  String? subtitle(AppLocalizations l10n) => switch (this) {
    SettingsSection.account => l10n.settingsAccountHint,
    SettingsSection.privacy => l10n.settingsPrivacyHint,
    SettingsSection.notifications => l10n.settingsNotificationsHint,
    SettingsSection.security => l10n.settingsSecurityHint,
    SettingsSection.language => l10n.settingsLanguageName,
    SettingsSection.interests => l10n.settingsInterestsHint,
    _ => null,
  };

  bool get destructive => this == SettingsSection.closeAccount;

  /// Page plein écran de cette section (nul : pas encore construite).
  String? get route => switch (this) {
    SettingsSection.account => AppRoutes.profileEdit,
    SettingsSection.statuses => AppRoutes.statuses,
    SettingsSection.favorites => AppRoutes.favorites,
    SettingsSection.interests => AppRoutes.interests,
    SettingsSection.notifications => AppRoutes.permissions,
    SettingsSection.security => AppRoutes.security,
    _ => null,
  };

  /// Peut s'afficher dans le panneau de droite (grand écran).
  bool get embeddable =>
      this == SettingsSection.account ||
      this == SettingsSection.statuses ||
      this == SettingsSection.favorites ||
      this == SettingsSection.interests ||
      this == SettingsSection.security;
}
