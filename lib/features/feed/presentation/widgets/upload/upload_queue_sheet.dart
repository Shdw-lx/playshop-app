import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/glass_tokens.dart';
import 'package:playshop_app/app/theme/ps_text.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/data/upload_queue.dart';
import 'package:playshop_app/features/feed/domain/upload_job.dart';
import 'package:playshop_app/features/feed/presentation/widgets/upload/upload_parts.dart';
import 'package:playshop_app/features/feed/presentation/widgets/upload/upload_text.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';

Future<void> showUploadQueue(BuildContext context) =>
    showPsSheet<void>(context, builder: (_) => const _QueueSheet());

class _QueueSheet extends ConsumerWidget {
  const _QueueSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    // Plus rien à suivre : la feuille se ferme.
    ref.listen<List<UploadJob>>(uploadQueueProvider, (_, jobs) {
      if (jobs.isEmpty && Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    });
    final jobs = ref.watch(uploadQueueProvider);
    final queue = ref.read(uploadQueueProvider.notifier);
    final hasFailed = jobs.any((j) => j.status == UploadStatus.failed);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Text(
              l10n.uploadQueueTitle,
              textAlign: TextAlign.center,
              style: PsText.section.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: p.textPrimary,
              ),
            ),
          ),
          for (final j in jobs)
            _Row(
              job: j,
              onRetry: () => queue.retry(j.id),
              onCancel: () => queue.cancel(j.id),
            ),
          if (hasFailed)
            UploadPill(
              label: l10n.uploadRetryFailed,
              filled: true,
              width: null,
              height: 48,
              onTap: queue.retryFailed,
            ),
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              l10n.uploadQueueNote,
              style: PsText.caption.copyWith(
                fontSize: 12,
                color: p.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.job,
    required this.onRetry,
    required this.onCancel,
  });

  final UploadJob job;
  final VoidCallback onRetry;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final p = context.ps;
    final status = job.status;
    final color = switch (status) {
      UploadStatus.sending => const Color(0xFF7C3AED),
      UploadStatus.failed => p.danger,
      UploadStatus.done => const Color(0xFF22C55E),
      UploadStatus.waiting => p.textSecondary,
    };
    return Material(
      color: PsGlass.fill,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: const BorderSide(color: PsGlass.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: status == UploadStatus.failed ? onRetry : null,
        child: SizedBox(
          height: 68,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 10, 6, 10),
            child: Row(
              spacing: 12,
              children: [
                UploadThumb(job: job, size: 48, radius: 14),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 3,
                    children: [
                      Text(
                        uploadTitle(job, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.bodyStrong.copyWith(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: p.textPrimary,
                        ),
                      ),
                      Text(
                        uploadSubtitle(job, l10n),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PsText.caption.copyWith(
                          fontSize: 11,
                          color: p.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  uploadStatusLabel(job, l10n),
                  style: PsText.caption.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
                if (status == UploadStatus.done)
                  const SizedBox(width: 12)
                else
                  IconButton(
                    onPressed: onCancel,
                    tooltip: l10n.uploadCancel,
                    visualDensity: VisualDensity.compact,
                    icon: Icon(
                      Icons.close_rounded,
                      size: 18,
                      color: p.textSecondary,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
