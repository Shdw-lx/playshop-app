import 'package:playshop_app/features/feed/domain/video_edit.dart';
import 'package:web/web.dart' as web;

/// Filtre CSS sur l'élément <video> du navigateur qui lit `src` : Flutter ne
/// peut pas recolorer une vidéo web. Approximation de l'aperçu seulement.
void applyWebVideoFilter(String src, VideoFilter filter) {
  final css = switch (filter) {
    VideoFilter.none => '',
    VideoFilter.mono => 'grayscale(1)',
    VideoFilter.warm => 'sepia(.35) saturate(1.2) hue-rotate(-10deg)',
    VideoFilter.cool => 'saturate(1.1) hue-rotate(20deg)',
    VideoFilter.vivid => 'saturate(1.5) contrast(1.05)',
  };

  _apply(web.document.querySelectorAll('video'), src, css);
  final shadow = web.document.querySelector('flt-glass-pane')?.shadowRoot;
  if (shadow != null) _apply(shadow.querySelectorAll('video'), src, css);
}

void _apply(web.NodeList list, String src, String css) {
  for (var i = 0; i < list.length; i++) {
    final el = list.item(i) as web.HTMLVideoElement;
    if (el.src == src) el.style.filter = css;
  }
}
