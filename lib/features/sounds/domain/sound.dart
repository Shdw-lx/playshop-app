enum SoundStatus { processing, ready, failed }

/// Un son importé (musique ou voix) qu'on peut poser sur une vidéo.
class Sound {
  const Sound({
    required this.id,
    required this.title,
    required this.artist,
    required this.url,
    required this.status,
    this.durationMs,
  });

  final String id;
  final String title;
  final String artist;
  final String? url;
  final SoundStatus status;
  final int? durationMs;

  bool get isReady => status == SoundStatus.ready;
  String get label => artist.isEmpty ? title : '$title · $artist';
}
