import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';

enum PsButtonKind { primary, secondary, danger }

/// Bouton pilule. `primary` = niveau néon : une seule action principale
/// par écran. Dans un Row, l'envelopper dans Expanded (ou `expand: false`).
class PsButton extends StatelessWidget {
  const PsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.kind = PsButtonKind.primary,
    this.leading,
    this.trailing,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final PsButtonKind kind;
  final IconData? leading;
  final IconData? trailing;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final p = context.ps;
    final enabled = onPressed != null && !loading;
    final shape = BorderRadius.circular(PsGlass.radiusButton);

    final BoxDecoration deco;
    switch (kind) {
      case PsButtonKind.primary:
        deco = BoxDecoration(
          borderRadius: shape,
          gradient: PsGradients.primary,
          border: Border.all(color: const Color(0x40FFFFFF)),
          boxShadow: [
            BoxShadow(
              color: PsGlass.haloViolet.withValues(alpha: 0.45),
              blurRadius: 22,
            ),
          ],
        );
      case PsButtonKind.secondary:
        deco = BoxDecoration(
          borderRadius: shape,
          color: PsGlass.fill,
          border: Border.all(color: p.accent.withValues(alpha: 0.55)),
        );
      case PsButtonKind.danger:
        deco = BoxDecoration(
          borderRadius: shape,
          gradient: LinearGradient(colors: [p.danger, const Color(0xFFE11D48)]),
          border: Border.all(color: const Color(0x40FFFFFF)),
          boxShadow: [
            BoxShadow(color: p.danger.withValues(alpha: 0.4), blurRadius: 20),
          ],
        );
    }

    final textStyle = PsText.button.copyWith(color: Colors.white);
    final content = loading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[
                Icon(leading, size: 20, color: Colors.white),
                const SizedBox(width: PsSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  style: textStyle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: PsSpacing.sm),
                Icon(trailing, size: 20, color: Colors.white),
              ],
            ],
          );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: DecoratedBox(
          decoration: deco,
          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: shape,
              onTap: enabled ? onPressed : null,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: PsSizes.buttonHeight,
                  minWidth: expand ? double.infinity : 0,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Center(widthFactor: 1, child: content),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
