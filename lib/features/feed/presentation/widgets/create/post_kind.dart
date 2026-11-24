/// Les quatre types de publication du Board A (écran 21).
enum PostKind {
  video,
  photo,
  carousel,
  text;

  bool get hasPhotos => this == photo || this == carousel;

  int get maxPhotos => switch (this) {
    PostKind.photo => 1,
    PostKind.carousel => 3,
    _ => 0,
  };
}
