import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_divider.dart';

/// Texte rempli par un dégradé (violet → bleu par défaut).
class PsGradientText extends StatelessWidget {
  const PsGradientText(
    this.text, {
    super.key,
    this.style,
    this.gradient = PsBrand.vivid,
    this.textAlign,
  });

  final String text;
  final TextStyle? style;
  final Gradient gradient;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return ShaderMask(
      blendMode: BlendMode.srcIn,
      shaderCallback: (b) =>
          gradient.createShader(Rect.fromLTWH(0, 0, b.width, b.height)),
      child: Text(
        text,
        textAlign: textAlign,
        style: (style ?? const TextStyle()).copyWith(color: Colors.white),
      ),
    );
  }
}

/// Titre à deux tons : [lead] en blanc, [accent] (un mot ou deux courts) en
/// dégradé, [suffix] optionnel (emoji…), puis un trait lumineux fin dessous.
/// Le mot en dégradé ne passe pas à la ligne : le garder court.
class PsGradientHeadline extends StatelessWidget {
  const PsGradientHeadline({
    super.key,
    required this.accent,
    this.lead = '',
    this.suffix,
    this.style,
    this.center = false,
    this.divider = true,
    this.dividerWidth,
  });

  final String lead;
  final String accent;
  final String? suffix;
  final TextStyle? style;
  final bool center;
  final bool divider;
  final double? dividerWidth;

  @override
  Widget build(BuildContext context) {
    final base = (style ?? Theme.of(context).textTheme.headlineMedium)!
        .copyWith(
          fontWeight: FontWeight.w800,
          height: 1.15,
          color: context.ps.textPrimary,
        );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: center
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            style: base,
            children: [
              if (lead.isNotEmpty) TextSpan(text: '$lead '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: PsGradientText(accent, style: base),
              ),
              if (suffix != null) TextSpan(text: ' $suffix'),
            ],
          ),
          textAlign: center ? TextAlign.center : TextAlign.start,
        ),
        if (divider) ...[
          const SizedBox(height: 10),
          PsGradientDivider(width: dividerWidth ?? 140),
        ],
      ],
    );
  }
}
