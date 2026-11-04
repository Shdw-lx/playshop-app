import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Logo « P » PlayShop qui se remplit de bas en haut (progress 0.0 -> 1.0),
/// avec une version pâle en filigrane.
class FillRevealLogo extends StatelessWidget {
  const FillRevealLogo({
    super.key,
    required this.progress,
    this.height = 72,
    this.asset = defaultAsset,
  });

  static const defaultAsset = 'assets/brand/playshop_p.svg';

  /// Proportions du viewBox du SVG (496 x 577).
  static const aspect = 496 / 577;

  final double progress;
  final double height;
  final String asset;

  @override
  Widget build(BuildContext context) {
    final p = progress.clamp(0.0, 1.0);
    final width = height * aspect;
    Widget logo() => SvgPicture.asset(asset, width: width, height: height);

    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Opacity(opacity: 0.18, child: logo()),
          Align(
            alignment: Alignment.bottomCenter,
            child: ClipRect(
              child: Align(
                alignment: Alignment.bottomCenter,
                heightFactor: p,
                child: logo(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
