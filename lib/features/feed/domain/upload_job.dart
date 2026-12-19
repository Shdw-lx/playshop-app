import 'dart:typed_data';

import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/domain/post.dart';

enum UploadStatus { waiting, sending, failed, done }

/// Un envoi suivi dans la file : une publication OU une offre.
class UploadJob {
  const UploadJob({
    required this.id,
    this.post,
    this.offer,
    this.status = UploadStatus.waiting,
    this.progress,
    this.error,
    this.postId,
    this.offerId,
  });

  final String id;
  final PostDraft? post;
  final OfferDraft? offer;
  final UploadStatus status;

  /// 0 à 1 ; null = le serveur traite (barre indéterminée).
  final double? progress;
  final Object? error;
  final String? postId;
  final String? offerId;

  List<Uint8List> get images => post?.images ?? offer?.photos ?? const [];
  bool get isVideo => post?.video != null;
  bool get isOffer => offer != null;
  String get text => post?.text.trim() ?? offer?.name.trim() ?? '';

  UploadJob copyWith({
    UploadStatus? status,
    double? progress,
    bool clearProgress = false,
    Object? error,
    bool clearError = false,
    String? postId,
    String? offerId,
  }) => UploadJob(
    id: id,
    post: post,
    offer: offer,
    status: status ?? this.status,
    progress: clearProgress ? null : (progress ?? this.progress),
    error: clearError ? null : (error ?? this.error),
    postId: postId ?? this.postId,
    offerId: offerId ?? this.offerId,
  );
}
