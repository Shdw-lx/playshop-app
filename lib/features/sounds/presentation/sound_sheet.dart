import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/sounds/data/sound_providers.dart';
import 'package:playshop_app/features/sounds/domain/sound.dart';
import 'package:playshop_app/features/sounds/presentation/sound_import_sheet.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// « Ajouter un son » : mes sons, ou en importer un.
Future<void> showSoundSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _SoundSheet(),
  );
}

class _SoundSheet extends ConsumerWidget {
  const _SoundSheet();

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final sound = await showSoundImportSheet(context);
    if (sound == null) return;
    ref.invalidate(mySoundsProvider);
    if (!sound.isReady || !context.mounted) return;
    ref.read(selectedSoundProvider.notifier).choose(sound);
    PsToast.success(context, '♪ ${sound.label}');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final sounds = ref.watch(mySoundsProvider);
    final selected = ref.watch(selectedSoundProvider);

    void pick(Sound? s) {
      ref.read(selectedSoundProvider.notifier).choose(s);
      if (s != null) PsToast.success(context, '♪ ${s.label}');
      Navigator.of(context).pop();
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text(
                l10n.soundSheetTitle,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ),
            if (selected != null)
              ListTile(
                leading: const Icon(
                  Icons.music_off_rounded,
                  color: Colors.white,
                ),
                title: Text(
                  l10n.soundNone,
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () => pick(null),
              ),
            Flexible(
              child: sounds.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (_, _) => ListTile(
                  title: Text(
                    l10n.feedErrorTitle,
                    style: const TextStyle(color: Colors.white),
                  ),
                  trailing: TextButton(
                    onPressed: () => ref.invalidate(mySoundsProvider),
                    child: Text(l10n.actionRetry),
                  ),
                ),
                data: (list) => list.isEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(20),
                        child: Text(
                          l10n.soundEmpty,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: PsBrand.fieldHint),
                        ),
                      )
                    : ListView(
                        shrinkWrap: true,
                        children: [
                          for (final s in list)
                            ListTile(
                              enabled: s.isReady,
                              leading: Icon(
                                switch (s.status) {
                                  SoundStatus.ready => Icons.music_note_rounded,
                                  SoundStatus.processing =>
                                    Icons.hourglass_top_rounded,
                                  SoundStatus.failed => Icons.error_outline,
                                },
                                color: s.status == SoundStatus.failed
                                    ? PsBrand.error
                                    : Colors.white,
                              ),
                              title: Text(
                                s.title,
                                style: const TextStyle(color: Colors.white),
                              ),
                              subtitle: Text(
                                switch (s.status) {
                                  SoundStatus.ready => s.artist,
                                  SoundStatus.processing =>
                                    l10n.soundProcessing,
                                  SoundStatus.failed => l10n.soundFailed,
                                },
                                style: const TextStyle(
                                  color: PsBrand.fieldHint,
                                ),
                              ),
                              trailing: selected?.id == s.id
                                  ? const Icon(
                                      Icons.check_rounded,
                                      color: PsBrand.link,
                                    )
                                  : null,
                              onTap: () => pick(s),
                            ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _import(context, ref),
                  icon: const Icon(Icons.upload_rounded),
                  label: Text(l10n.soundImport),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
