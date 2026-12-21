import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;
const _white = PsColors.textPrimary;

/// Les trois actions sur la photo choisie : Recadrer, Filtre, Retirer.
class CarouselActions extends StatelessWidget {
  const CarouselActions({
    super.key,
    required this.onCrop,
    required this.onFilter,
    required this.onRemove,
  });

  final VoidCallback onCrop;
  final VoidCallback onFilter;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      spacing: 8,
      children: [
        _Pill(Icons.crop_rounded, l10n.photoToolCrop, onCrop),
        _Pill(Icons.filter_alt_outlined, l10n.photoToolFilter, onFilter),
        _Pill(Icons.delete_outline_rounded, l10n.carouselRemove, onRemove),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.icon, this.label, this.onTap);

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Material(
      color: _glass,
      clipBehavior: Clip.antiAlias,
      shape: const StadiumBorder(side: BorderSide(color: _line)),
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 48,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 6,
            children: [
              Icon(icon, size: 20, color: _white),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
