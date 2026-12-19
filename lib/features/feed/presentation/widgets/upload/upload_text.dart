import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/domain/upload_job.dart';
import 'package:playshop_app/features/feed/presentation/post_errors.dart';
import 'package:playshop_app/features/feed/presentation/post_video_errors.dart';
import 'package:playshop_app/features/media/data/media_repository.dart';
import 'package:characters/characters.dart';
import 'package:playshop_app/features/catalog/presentation/offer_errors.dart';

/// « Vidéo · Nouvelle collection », « Carrousel · 4 photos »…
String uploadTitle(UploadJob j, AppLocalizations l10n) {
  final text = j.text;
  final short = text.characters.length > 26
      ? '${text.characters.take(26)}…'
      : text;
  final n = j.images.length;
  final kind = j.isOffer
      ? l10n.uploadKindOffer
      : j.isVideo
      ? l10n.uploadKindVideo
      : n > 1
      ? l10n.uploadKindCarousel(n)
      : n == 1
      ? l10n.uploadKindPhoto
      : l10n.uploadKindText;
  if (short.isEmpty || (n > 1 && !j.isOffer)) return kind;
  return '$kind · $short';
}

String uploadSubtitle(UploadJob j, AppLocalizations l10n) => switch (j.status) {
  UploadStatus.waiting => l10n.uploadWaiting,
  UploadStatus.sending =>
    j.progress == null
        ? l10n.uploadProcessing
        : l10n.uploadSendingPct((j.progress! * 100).round()),
  UploadStatus.done => l10n.uploadDoneHint,
  UploadStatus.failed =>
    j.isOffer ? offerErrorMessage(j.error ?? '', l10n) : _error(j.error, l10n),
};

String uploadStatusLabel(UploadJob j, AppLocalizations l10n) =>
    switch (j.status) {
      UploadStatus.waiting => l10n.uploadWaiting,
      UploadStatus.sending =>
        j.progress == null
            ? l10n.uploadStatusSending
            : '${(j.progress! * 100).round()} %',
      UploadStatus.failed => l10n.uploadStatusFailed,
      UploadStatus.done => l10n.uploadStatusDone,
    };

String _error(Object? e, AppLocalizations l10n) => e is VideoUploadException
    ? videoFailureMessage(e.failure, l10n)
    : postErrorMessage(e ?? '', l10n);
