import 'package:flutter/material.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_audio.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_carousel.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_frame.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/immersive_video.dart';

/// Le média d'une publication : vidéo, carrousel de photos ou photo seule.
class ImmersiveGallery extends StatelessWidget {
  const ImmersiveGallery({super.key, required this.post, required this.active});

  final Post post;

  /// Page affichée à l'écran : la vidéo et le son ne jouent que dans ce cas.
  final bool active;

  @override
  Widget build(BuildContext context) {
    final video = post.videoUrl;
    if (video != null) {
      return ImmersiveVideo(
        key: ValueKey(video),
        postId: post.id,
        url: video,
        poster: post.imageUrls.firstOrNull,
        active: active,
        sound: post.sound,
      );
    }
    final sound = post.sound;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (post.imageUrls.length > 1)
          ImmersiveCarousel(postId: post.id, urls: post.imageUrls)
        else
          ImmersiveMedia(id: post.id, url: post.imageUrls.firstOrNull),
        if (sound != null)
          ImmersiveAudio(
            key: ValueKey(sound.url),
            url: sound.url,
            active: active,
          ),
      ],
    );
  }
}
