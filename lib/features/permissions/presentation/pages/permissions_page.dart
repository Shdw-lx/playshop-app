import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/permissions/data/permissions_controller.dart';
import 'package:playshop_app/features/permissions/presentation/widgets/permission_card.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';
import 'package:playshop_app/shared/widgets/ps_button.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// « Reste informé » (maquette 29).
/// [onDone] : où aller après « Continuer » / « Plus tard » (par défaut : retour,
/// ou accueil si la page n'a pas d'historique).
class PermissionsPage extends ConsumerStatefulWidget {
  const PermissionsPage({super.key, this.onDone});

  final VoidCallback? onDone;

  @override
  ConsumerState<PermissionsPage> createState() => _PermissionsPageState();
}

class _PermissionsPageState extends ConsumerState<PermissionsPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Au retour des réglages du téléphone, on relit l'état réel.
    _lifecycle = AppLifecycleListener(
      onResume: () => ref.invalidate(permissionsProvider),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _done() {
    final cb = widget.onDone;
    if (cb != null) return cb();
    context.canPop() ? context.pop() : context.go('/');
  }

  Future<void> _toggle(AppPermission p, bool on) async {
    final l10n = AppLocalizations.of(context);
    final outcome = await ref
        .read(permissionsProvider.notifier)
        .toggle(p, on: on);
    if (!mounted) return;
    switch (outcome) {
      case PermissionOutcome.granted:
        break;
      case PermissionOutcome.openedSettings:
        PsToast.info(context, l10n.permissionsOpenedSettings);
      case PermissionOutcome.denied:
        PsToast.warning(context, l10n.permissionsDenied);
      case PermissionOutcome.unsupported:
        PsToast.warning(context, l10n.permissionsUnsupported);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final granted = ref.watch(permissionsProvider).value ?? const {};

    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 16,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.permissionsTitle,
                        style: PsText.title.copyWith(color: p.textPrimary),
                      ),
                    ),
                    Text(
                      l10n.permissionsSubtitle,
                      style: PsText.secondary.copyWith(
                        fontSize: 14,
                        color: p.textSecondary,
                      ),
                    ),
                    PermissionCard(
                      icon: Icons.notifications_none_rounded,
                      title: l10n.permissionsNotifTitle,
                      body: l10n.permissionsNotifBody,
                      value: granted[AppPermission.notifications] ?? false,
                      onChanged: (v) => _toggle(AppPermission.notifications, v),
                    ),
                    PermissionCard(
                      icon: Icons.location_on_outlined,
                      title: l10n.permissionsLocTitle,
                      body: l10n.permissionsLocBody,
                      value: granted[AppPermission.location] ?? false,
                      onChanged: (v) => _toggle(AppPermission.location, v),
                    ),
                    const Spacer(),
                    PsButton(label: l10n.permissionsContinue, onPressed: _done),
                    Center(
                      child: TextButton(
                        onPressed: _done,
                        child: Text(
                          l10n.permissionsLater,
                          style: PsText.secondary.copyWith(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: p.textSecondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
