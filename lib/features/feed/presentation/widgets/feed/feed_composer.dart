import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';

/// « Quoi de neuf ? » + trois raccourcis (maquette 08).
class FeedComposer extends ConsumerWidget {
  const FeedComposer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(myProfileProvider).value;
    void create() => context.push(AppRoutes.create);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: PsBrand.fieldFill,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: PsBrand.fieldBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              FeedAvatar(
                name: profile?.displayName ?? '',
                bytes: profile?.avatarBytes,
                url: profile?.avatarUrl,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Semantics(
                  button: true,
                  label: l10n.feedComposerHint,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(999),
                    onTap: create,
                    child: Container(
                      height: 44,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: PsBrand.fieldBorder),
                      ),
                      child: ExcludeSemantics(
                        child: Text(
                          l10n.feedComposerHint,
                          style: const TextStyle(
                            fontSize: 14.5,
                            color: PsBrand.fieldHint,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              _Shortcut(
                icon: PsIconName.photo,
                label: l10n.feedComposerPhoto,
                onTap: create,
              ),
              const SizedBox(width: 8),
              _Shortcut(
                icon: PsIconName.video,
                label: l10n.feedComposerVideo,
                onTap: create,
              ),
              const SizedBox(width: 8),
              _Shortcut(
                icon: PsIconName.marketBag,
                label: l10n.feedComposerProduct,
                onTap: create,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({
    required this.icon,
    required this.label,
    required this.onTap,
  });
  final PsIconName icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Semantics(
        button: true,
        label: label,
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 44,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: PsBrand.fieldBorder),
            ),
            child: ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  PsIcon(icon, size: 18, outlined: true),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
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
