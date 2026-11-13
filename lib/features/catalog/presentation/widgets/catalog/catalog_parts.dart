import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_icon.dart';

/// Petit bouton « + Ajouter » de l'en-tête.
class CatalogAddButton extends StatelessWidget {
  const CatalogAddButton({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      button: true,
      label: l10n.catalogAdd,
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: PsBrand.vivid,
          ),
          child: Text(
            l10n.catalogAdd,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
        ),
      ),
    );
  }
}

/// Aucun produit (ou service) dans cet onglet.
class CatalogEmpty extends StatelessWidget {
  const CatalogEmpty({super.key, required this.services, required this.onAdd});

  final bool services;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 48, 32, 0),
      child: Column(
        children: [
          const PsIcon(PsIconName.marketBag, size: 52, outlined: true),
          const SizedBox(height: 14),
          Text(
            services ? l10n.catalogEmptyServices : l10n.catalogEmptyProducts,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.catalogEmptyBody,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 14.5,
              height: 1.4,
              color: PsBrand.bodyText,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: 220,
            child: PsGradientButton(
              label: l10n.catalogAdd,
              onPressed: onAdd,
              expanded: true,
              gradient: PsBrand.vivid,
              pill: true,
            ),
          ),
        ],
      ),
    );
  }
}
