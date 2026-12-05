import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/shops/data/shop_lifecycle.dart';
import 'package:playshop_app/features/shops/domain/shop.dart';
import 'package:playshop_app/features/shops/presentation/shop_errors.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Brouillon de boutique (propriétaire) : ce qui manque, envoi en
/// vérification et suppression.
class ShopDraftCard extends ConsumerStatefulWidget {
  const ShopDraftCard({super.key, required this.shop});

  final Shop shop;

  @override
  ConsumerState<ShopDraftCard> createState() => _ShopDraftCardState();
}

class _ShopDraftCardState extends ConsumerState<ShopDraftCard> {
  bool _busy = false;

  String _message(Object e, AppLocalizations l10n) {
    final text = shopErrorMessage(e, l10n);
    final status = e is DioException ? e.response?.statusCode : null;
    final refused = status != null && status >= 400 && status < 500;
    return text == l10n.authErrorGeneric && refused
        ? l10n.shopSubmitError
        : text;
  }

  Future<void> _submit() async {
    final l10n = AppLocalizations.of(context);
    final life = ref.read(shopLifecycleProvider);
    setState(() => _busy = true);
    try {
      await life.submit(widget.shop.id);
      if (mounted) PsToast.success(context, l10n.shopSubmitDone);
    } catch (e) {
      if (mounted) PsToast.error(context, _message(e, l10n));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF15123A),
        title: Text(
          l10n.shopDeleteDraft,
          style: const TextStyle(color: Colors.white),
        ),
        content: Text(
          l10n.shopDeleteDraftConfirm,
          style: const TextStyle(color: PsBrand.bodyText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.collectionsCancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              l10n.shopDeleteDraft,
              style: const TextStyle(color: PsBrand.error),
            ),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    final life = ref.read(shopLifecycleProvider);
    final router = GoRouter.of(context);
    setState(() => _busy = true);
    try {
      await life.deleteDraft(widget.shop.id);
      if (!mounted) return;
      PsToast.success(context, l10n.shopDeleteDraftDone);
      router.go(AppRoutes.profile);
      life.refresh();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      PsToast.error(context, _message(e, l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final missing = widget.shop.missingFields;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: PsBrand.amber.withValues(alpha: .12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: PsBrand.amber.withValues(alpha: .45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              const Icon(Icons.info_outline_rounded, color: PsBrand.amber),
              Expanded(
                child: Text(
                  l10n.shopStatusDraft,
                  style: const TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          if (missing.isNotEmpty) ...[
            Text(
              l10n.shopMissingTitle,
              style: const TextStyle(fontSize: 13, color: PsBrand.bodyText),
            ),
            for (final f in missing)
              Text(
                '• ${_label(f, l10n)}',
                style: const TextStyle(fontSize: 13.5, color: Colors.white),
              ),
          ],
          PsGradientButton(
            label: l10n.shopSubmitAction,
            onPressed: _busy || missing.isNotEmpty ? null : _submit,
            expanded: true,
            gradient: PsBrand.vivid,
            pill: true,
          ),
          Center(
            child: TextButton(
              onPressed: _busy ? null : _delete,
              child: Text(
                l10n.shopDeleteDraft,
                style: const TextStyle(color: PsBrand.error),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Nom lisible d'un champ manquant (les clés exactes viennent du serveur).
String _label(String key, AppLocalizations l10n) {
  final k = key.toLowerCase();
  if (k.contains('logo')) return l10n.shopLogoLabel;
  if (k.contains('cover')) return l10n.shopCoverLabel;
  if (k.contains('categ')) return l10n.shopCategoryTitle;
  if (k.contains('desc')) return l10n.shopAboutDescription;
  if (k.contains('city')) return l10n.shopCityHint;
  if (k.contains('country')) return l10n.shopCountryHint;
  if (k.contains('name')) return l10n.shopNameHint;
  return key;
}
