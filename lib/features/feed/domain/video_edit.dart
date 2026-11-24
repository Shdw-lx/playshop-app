/// Durées minimale et maximale d'une vidéo publiée (après vitesse).
const maxPostVideo = Duration(seconds: 45);
const minPostVideo = Duration(seconds: 1);

/// Un passage gardé de la vidéo d'origine.
class VideoClip {
  const VideoClip(this.start, this.end);
  final Duration start;
  final Duration end;
  Duration get length => end - start;
}

enum VideoFilter { none, mono, warm, cool, vivid }

/// Texte posé sur la vidéo ; x et y entre 0 et 1, mesurés sur l'image entière.
class VideoText {
  const VideoText(this.text, {this.x = .5, this.y = .5});
  final String text;
  final double x;
  final double y;
  VideoText copyWith({String? text, double? x, double? y}) =>
      VideoText(text ?? this.text, x: x ?? this.x, y: y ?? this.y);
}

/// Le montage décidé dans le studio.
class VideoEdit {
  const VideoEdit({
    required this.clips,
    this.speed = 1,
    this.filter = VideoFilter.none,
    this.texts = const [],
  });

  factory VideoEdit.initial(Duration total) => VideoEdit(
    clips: [
      VideoClip(Duration.zero, total > maxPostVideo ? maxPostVideo : total),
    ],
  );

  final List<VideoClip> clips;
  final double speed;
  final VideoFilter filter;
  final List<VideoText> texts;

  Duration get kept => clips.fold(Duration.zero, (sum, c) => sum + c.length);
  Duration get output =>
      Duration(microseconds: (kept.inMicroseconds / speed).round());
  bool get isValid => output >= minPostVideo && output <= maxPostVideo;

  /// Un passage, sans effet : le serveur sait déjà le faire (startMs / endMs).
  bool get isSimple =>
      clips.length == 1 &&
      speed == 1 &&
      filter == VideoFilter.none &&
      texts.isEmpty;

  VideoEdit copyWith({
    List<VideoClip>? clips,
    double? speed,
    VideoFilter? filter,
    List<VideoText>? texts,
  }) => VideoEdit(
    clips: clips ?? this.clips,
    speed: speed ?? this.speed,
    filter: filter ?? this.filter,
    texts: texts ?? this.texts,
  );

  Map<String, dynamic> toJson() => {
    'clips': [
      for (final c in clips)
        {'startMs': c.start.inMilliseconds, 'endMs': c.end.inMilliseconds},
    ],
    'speed': speed,
    'filter': filter.name,
    'texts': [
      for (final t in texts) {'text': t.text, 'x': t.x, 'y': t.y},
    ],
  };
}
