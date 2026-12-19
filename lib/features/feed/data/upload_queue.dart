import 'dart:async';

import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/upload_progress.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/domain/upload_job.dart';

typedef _Result = ({String? postId, String? offerId});

/// File des envois (publications et offres). Elle vit pendant toute la
/// session : on peut quitter l'écran de création, l'envoi continue.
class UploadQueue extends Notifier<List<UploadJob>> {
  bool _running = false;
  final _cancelled = <String>{};
  final _tokens = <String, CancelToken>{};
  int _seq = 0;

  @override
  List<UploadJob> build() => const [];

  void enqueue(PostDraft draft) =>
      _add(UploadJob(id: 'up-${_seq++}', post: draft));

  void enqueueOffer(OfferDraft draft) =>
      _add(UploadJob(id: 'up-${_seq++}', offer: draft));

  void _add(UploadJob job) {
    state = [...state, job];
    _drain();
  }

  void retry(String id) {
    _patch(
      id,
      (j) => j.copyWith(status: UploadStatus.waiting, clearError: true),
    );
    _drain();
  }

  void retryFailed() {
    state = [
      for (final j in state)
        j.status == UploadStatus.failed
            ? j.copyWith(status: UploadStatus.waiting, clearError: true)
            : j,
    ];
    _drain();
  }

  /// Retire l'envoi. S'il est déjà parti, ce qui a été créé est supprimé dès
  /// que le serveur répond.
  void cancel(String id) {
    final job = state.where((j) => j.id == id).firstOrNull;
    if (job == null) return;
    if (job.status == UploadStatus.sending) {
      _cancelled.add(id);
      _tokens[id]?.cancel();
    }
    _drop(id);
  }

  void _drop(String id) => state = [
    for (final j in state)
      if (j.id != id) j,
  ];

  void _patch(String id, UploadJob Function(UploadJob) change) =>
      state = [for (final j in state) j.id == id ? change(j) : j];

  void _setProgress(String id, double? v) {
    final job = state.where((j) => j.id == id).firstOrNull;
    if (job == null) return;
    final old = job.progress;
    if (v != null && old != null && (v - old).abs() < .01) return;
    _patch(id, (j) => j.copyWith(progress: v, clearProgress: v == null));
  }

  Future<void> _drain() async {
    if (_running) return;
    _running = true;
    try {
      while (true) {
        final next = state
            .where((j) => j.status == UploadStatus.waiting)
            .firstOrNull;
        if (next == null) break;
        await _send(next);
      }
    } finally {
      _running = false;
    }
  }

  Future<_Result> _publish(
    UploadJob job,
    CancelToken token,
    UploadProgress progress,
  ) async {
    final offer = job.offer;
    if (offer != null) {
      final created = await ref
          .read(offerRepositoryProvider)
          .create(offer, onProgress: progress, cancelToken: token);
      // Le serveur publie aussi l'annonce de l'offre dans le fil.
      ref
        ..invalidate(offersProvider)
        ..invalidate(shopOffersProvider)
        ..invalidate(myOffersProvider)
        ..invalidate(feedControllerProvider);
      return (postId: null, offerId: created.id);
    }
    final draft = job.post!;
    final post = await ref
        .read(feedControllerProvider.notifier)
        .publish(draft, onProgress: progress, cancelToken: token);
    final shopId = draft.shopId;
    if (shopId != null) ref.invalidate(shopPostsProvider(shopId));
    return (postId: post.id, offerId: null);
  }

  Future<void> _undo(_Result r) async {
    final postId = r.postId;
    final offerId = r.offerId;
    if (postId != null) {
      await ref.read(feedControllerProvider.notifier).remove(postId);
    }
    if (offerId != null) await ref.read(deleteOfferProvider)(offerId);
  }

  Future<void> _send(UploadJob job) async {
    _patch(
      job.id,
      (j) => j.copyWith(status: UploadStatus.sending, progress: 0.0),
    );
    final token = CancelToken();
    _tokens[job.id] = token;
    try {
      final r = await _publish(job, token, (v) => _setProgress(job.id, v));
      if (_cancelled.remove(job.id)) {
        await _undo(r);
        return;
      }
      _patch(
        job.id,
        (j) => j.copyWith(
          status: UploadStatus.done,
          postId: r.postId,
          offerId: r.offerId,
        ),
      );
      Timer(const Duration(seconds: 4), () => _drop(job.id));
    } catch (e) {
      if (_cancelled.remove(job.id)) return;
      _patch(job.id, (j) => j.copyWith(status: UploadStatus.failed, error: e));
    } finally {
      _tokens.remove(job.id);
    }
  }
}

final uploadQueueProvider = NotifierProvider<UploadQueue, List<UploadJob>>(
  UploadQueue.new,
);
