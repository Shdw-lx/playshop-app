import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/upload_queue.dart';
import 'package:playshop_app/features/feed/domain/upload_job.dart';
import 'package:playshop_app/features/feed/presentation/widgets/upload/upload_parts.dart';
import 'package:playshop_app/features/feed/presentation/widgets/upload/upload_queue_sheet.dart';
import 'package:playshop_app/features/feed/presentation/widgets/upload/upload_text.dart';

/// Bannière en haut du fil : l'envoi en cours, en échec, ou tout juste publié.
/// Un tap ouvre la liste des envois.
class UploadBanner extends ConsumerWidget {
  const UploadBanner({super.key});

  static const _order = [
    UploadStatus.sending,
    UploadStatus.failed,
    UploadStatus.waiting,
    UploadStatus.done,
  ];

  UploadJob? _pick(List<UploadJob> jobs) {
    for (final s in _order) {
      final j = jobs.where((j) => j.status == s).firstOrNull;
      if (j != null) return j;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final job = _pick(ref.watch(uploadQueueProvider));
    if (job == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final queue = ref.read(uploadQueueProvider.notifier);
    final failed = job.status == UploadStatus.failed;
    final done = job.status == UploadStatus.done;

    final title = failed
        ? l10n.uploadFailed
        : done
        ? l10n.uploadDone
        : l10n.uploadSending;

    final Widget action;
    if (failed) {
      action = UploadPill(
        label: l10n.uploadRetry,
        filled: true,
        width: 96,
        height: 34,
        onTap: () => queue.retry(job.id),
      );
    } else if (done) {
      action = UploadPill(
        label: l10n.uploadView,
        filled: true,
        onTap: () {
          final post = job.postId;
          final offer = job.offerId;
          if (post != null) {
            context.push(AppRoutes.feedViewerPath(start: post));
          } else if (offer != null) {
            context.push(AppRoutes.offerPath(offer));
          }
        },
      );
    } else {
      action = UploadPill(
        label: l10n.uploadCancel,
        onTap: () => queue.cancel(job.id),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Material(
        color: uploadFill,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(28),
          side: const BorderSide(color: uploadLine),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => showUploadQueue(context),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Row(
              spacing: 10,
              children: [
                UploadThumb(job: job, size: 56, radius: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.bodyStrong.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: failed ? p.danger : p.textPrimary,
                        ),
                      ),
                      Text(
                        uploadSubtitle(job, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.caption.copyWith(
                          fontSize: 12,
                          color: p.textSecondary,
                        ),
                      ),
                      if (!failed && !done) ...[
                        const SizedBox(height: 3),
                        UploadBar(value: job.progress),
                      ],
                    ],
                  ),
                ),
                action,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
