import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/permissions/data/permissions_controller.dart';
import 'package:playshop_app/features/permissions/presentation/widgets/permission_card.dart';
import 'package:playshop_app/shared/widgets/ps_glow_background.dart';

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
    final message = switch (outcome) {
      PermissionOutcome.granted => null,
      PermissionOutcome.openedSettings => l10n.permissionsOpenedSettings,
      PermissionOutcome.denied => l10n.permissionsDenied,
      PermissionOutcome.unsupported => l10n.permissionsUnsupported,
    };
    if (message != null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final granted = ref.watch(permissionsProvider).value ?? const {};
    final radius = BorderRadius.circular(18);

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: PsGlowBackground(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 14,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        l10n.permissionsTitle,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    Text(
                      l10n.permissionsSubtitle,
                      style: const TextStyle(
                        fontSize: 15,
                        color: PsBrand.bodyText,
                      ),
                    ),
                    const SizedBox(height: 6),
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
                    // « Continuer » : bouton plein, en dégradé.
                    Semantics(
                      button: true,
                      label: l10n.permissionsContinue,
                      excludeSemantics: true,
                      child: Material(
                        color: Colors.transparent,
                        child: Ink(
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: PsBrand.vivid,
                            borderRadius: radius,
                          ),
                          child: InkWell(
                            borderRadius: radius,
                            onTap: _done,
                            child: Center(
                              child: Text(
                                l10n.permissionsContinue,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    // « Plus tard » : bouton avec contour, bien visible.
                    Semantics(
                      button: true,
                      label: l10n.permissionsLater,
                      excludeSemantics: true,
                      child: Material(
                        color: Colors.transparent,
                        child: Ink(
                          height: 52,
                          decoration: BoxDecoration(
                            color: PsBrand.fieldFill,
                            borderRadius: radius,
                            border: Border.all(color: PsBrand.fieldBorder),
                          ),
                          child: InkWell(
                            borderRadius: radius,
                            onTap: _done,
                            child: Center(
                              child: Text(
                                l10n.permissionsLater,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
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
