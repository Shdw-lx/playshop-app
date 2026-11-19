import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/presentation/widgets/settings/feed_layout_sheet.dart';
import 'package:playshop_app/features/auth/presentation/widgets/settings/settings_widgets.dart';
import 'package:playshop_app/features/feed/data/feed_layout_provider.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

/// Paramètres : compte, préférences, confidentialité, aide.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.profile);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final layout = ref.watch(feedLayoutProvider);
    void soon() => showComingSoon(context);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 28),
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: l10n.actionGoBack,
                        onPressed: () => _back(context),
                        icon: const Icon(
                          Icons.arrow_back_rounded,
                          color: Colors.white,
                        ),
                      ),
                      Semantics(
                        header: true,
                        child: Text(
                          l10n.settingsTitle,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SettingsSection(
                    title: l10n.settingsSectionAccount,
                    rows: [
                      SettingsRow(
                        icon: Icons.person_outline_rounded,
                        label: l10n.settingsEditProfile,
                        onTap: () => context.push(AppRoutes.profileEdit),
                      ),
                      SettingsRow(
                        icon: Icons.verified_user_outlined,
                        label: l10n.settingsStatuses,
                        onTap: () => context.push(AppRoutes.statuses),
                      ),
                      SettingsRow(
                        icon: Icons.bookmark_border_rounded,
                        label: l10n.favoritesTitle,
                        onTap: () => context.push(AppRoutes.favorites),
                      ),
                    ],
                  ),
                  SettingsSection(
                    title: l10n.settingsSectionPreferences,
                    rows: [
                      SettingsRow(
                        icon: Icons.view_agenda_outlined,
                        label: l10n.settingsFeedLayoutTitle,
                        value: layout == FeedLayout.list
                            ? l10n.settingsFeedLayoutList
                            : l10n.settingsFeedLayoutImmersive,
                        onTap: () => showFeedLayoutSheet(context),
                      ),
                      SettingsRow(
                        icon: Icons.language_rounded,
                        label: l10n.settingsLanguage,
                        value: l10n.settingsLanguageName,
                        onTap: soon,
                      ),
                      SettingsRow(
                        icon: Icons.dark_mode_outlined,
                        label: l10n.settingsTheme,
                        onTap: soon,
                      ),
                      SettingsRow(
                        icon: Icons.notifications_none_rounded,
                        label: l10n.settingsNotifications,
                        onTap: soon,
                      ),
                    ],
                  ),
                  SettingsSection(
                    title: l10n.settingsSectionPrivacy,
                    rows: [
                      SettingsRow(
                        icon: Icons.lock_outline_rounded,
                        label: l10n.settingsPrivacy,
                        onTap: soon,
                      ),
                      SettingsRow(
                        icon: Icons.shield_outlined,
                        label: l10n.settingsSecurity,
                        onTap: soon,
                      ),
                    ],
                  ),
                  SettingsSection(
                    title: l10n.settingsSectionHelp,
                    rows: [
                      SettingsRow(
                        icon: Icons.help_outline_rounded,
                        label: l10n.settingsHelp,
                        onTap: soon,
                      ),
                      SettingsRow(
                        icon: Icons.description_outlined,
                        label: l10n.settingsTerms,
                        onTap: soon,
                      ),
                      SettingsRow(
                        icon: Icons.person_off_outlined,
                        label: l10n.settingsCloseAccount,
                        destructive: true,
                        onTap: soon,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
