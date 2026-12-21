import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_filters.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;
const _muted = PsColors.textSecondary;
const _white = PsColors.textPrimary;
const _violet = PsColors.accent;

const _icons = {
  PhotoTool.crop: Icons.crop_rounded,
  PhotoTool.filter: Icons.filter_alt_outlined,
  PhotoTool.adjust: Icons.tune_rounded,
  PhotoTool.text: Icons.text_fields_rounded,
  PhotoTool.effects: Icons.auto_awesome_outlined,
};

String _toolLabel(PhotoTool t, AppLocalizations l) => switch (t) {
  PhotoTool.crop => l.photoToolCrop,
  PhotoTool.filter => l.photoToolFilter,
  PhotoTool.adjust => l.photoToolAdjust,
  PhotoTool.text => l.photoToolText,
  PhotoTool.effects => l.photoToolEffects,
};

/// Barre d'outils en verre (P1) : l'outil actif est sur une pastille violette.
class PhotoToolbar extends StatelessWidget {
  const PhotoToolbar({super.key, required this.tool, required this.onTool});

  final PhotoTool tool;
  final ValueChanged<PhotoTool> onTool;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      height: 52,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: _glass,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: _line),
      ),
      child: Row(
        children: [
          for (final t in PhotoTool.values)
            Expanded(
              child: Tooltip(
                message: _toolLabel(t, l10n),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onTool(t),
                  child: Container(
                    alignment: Alignment.center,
                    decoration: t == tool
                        ? BoxDecoration(
                            color: _violet.withValues(alpha: .3),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(color: _line),
                          )
                        : null,
                    child: Icon(
                      _icons[t],
                      size: 24,
                      color: t == tool ? _white : _muted,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Choix du format de recadrage.
class PhotoRatioBar extends StatelessWidget {
  const PhotoRatioBar({super.key, required this.ratio, required this.onRatio});

  final PhotoRatio ratio;
  final ValueChanged<PhotoRatio> onRatio;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final r in PhotoRatio.values)
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: GestureDetector(
              onTap: () => onRatio(r),
              child: Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: r == ratio ? _violet.withValues(alpha: .3) : _glass,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: _line),
                ),
                child: Text(
                  r.label(l10n),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: r == ratio ? _white : _muted,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Vignettes des filtres, calculées sur la vraie photo.
class PhotoFilterStrip extends StatelessWidget {
  const PhotoFilterStrip({
    super.key,
    required this.bytes,
    required this.filter,
    required this.onFilter,
  });

  final Uint8List bytes;
  final PhotoFilter filter;
  final ValueChanged<PhotoFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      children: [
        for (final f in PhotoFilter.values)
          GestureDetector(
            onTap: () => onFilter(f),
            child: Container(
              width: 66,
              margin: const EdgeInsets.only(right: 4),
              child: Column(
                spacing: 4,
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        width: 2,
                        color: f == filter ? _white : PsColors.white12,
                      ),
                    ),
                    child: ColorFiltered(
                      colorFilter: ColorFilter.matrix(f.matrix),
                      child: Image.memory(
                        bytes,
                        fit: BoxFit.cover,
                        cacheWidth: 120,
                      ),
                    ),
                  ),
                  Text(
                    f.label(l10n),
                    maxLines: 1,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: f == filter ? _white : PsColors.slate300,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
