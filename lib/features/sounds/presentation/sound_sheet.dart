import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/sounds/data/sound_providers.dart';
import 'package:playshop_app/features/sounds/domain/sound.dart';
import 'package:playshop_app/features/sounds/presentation/sound_import_sheet.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;
const _white = PsColors.textPrimary;
const _muted = PsColors.textSecondary;
const _violet = PsColors.violet400;

/// « Choisir un son » (maquette S4) : mes sons, ou en importer un.
Future<void> showSoundSheet(BuildContext context) =>
    showPsSheet<void>(context, builder: (_) => const _SoundSheet());

class _SoundSheet extends ConsumerStatefulWidget {
  const _SoundSheet();

  @override
  ConsumerState<_SoundSheet> createState() => _SoundSheetState();
}

class _SoundSheetState extends ConsumerState<_SoundSheet> {
  final _query = TextEditingController();

  @override
  void initState() {
    super.initState();
    _query.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  void _pick(Sound? s) {
    ref.read(selectedSoundProvider.notifier).choose(s);
    if (s != null) PsToast.success(context, '♪ ${s.label}');
    Navigator.of(context).pop();
  }

  Future<void> _import() async {
    final sound = await showSoundImportSheet(context);
    if (sound == null) return;
    ref.invalidate(mySoundsProvider);
    if (!sound.isReady || !mounted) return;
    _pick(sound);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sounds = ref.watch(mySoundsProvider);
    final selected = ref.watch(selectedSoundProvider);
    final q = _query.text.trim().toLowerCase();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.soundSheetTitle,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _white,
              ),
            ),
          ),
          const SizedBox(height: 18),
          _Search(controller: _query, hint: l10n.soundSearch),
          const SizedBox(height: 12),
          Flexible(
            child: sounds.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (_, _) => Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.feedErrorTitle,
                        style: const TextStyle(color: _white),
                      ),
                    ),
                    TextButton(
                      onPressed: () => ref.invalidate(mySoundsProvider),
                      child: Text(l10n.actionRetry),
                    ),
                  ],
                ),
              ),
              data: (all) {
                final list = all
                    .where((s) => s.label.toLowerCase().contains(q))
                    .toList();
                if (list.isEmpty) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      l10n.soundEmpty,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: _muted),
                    ),
                  );
                }
                return ListView.separated(
                  shrinkWrap: true,
                  itemCount: list.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, i) => _SoundRow(
                    sound: list[i],
                    selected: selected?.id == list[i].id,
                    onTap: () => _pick(list[i]),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (selected != null) ...[
            _PillButton(label: l10n.soundUseOriginal, onTap: () => _pick(null)),
            const SizedBox(height: 10),
          ],
          _PillButton(label: l10n.soundImport, onTap: _import),
        ],
      ),
    );
  }
}

class _Search extends StatelessWidget {
  const _Search({required this.controller, required this.hint});

  final TextEditingController controller;
  final String hint;

  @override
  Widget build(BuildContext context) => Container(
    height: 48,
    padding: const EdgeInsets.symmetric(horizontal: 16),
    decoration: BoxDecoration(
      color: _glass,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: _line),
    ),
    child: Row(
      spacing: 12,
      children: [
        const Icon(Icons.search_rounded, size: 22, color: _muted),
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(fontSize: 14, color: _white),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: const TextStyle(color: PsColors.slate500),
              filled: false,
              fillColor: Colors.transparent,
              isDense: true,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
            ),
          ),
        ),
      ],
    ),
  );
}

class _SoundRow extends StatelessWidget {
  const _SoundRow({
    required this.sound,
    required this.selected,
    required this.onTap,
  });

  final Sound sound;
  final bool selected;
  final VoidCallback onTap;

  String _subtitle() {
    final ms = sound.durationMs;
    if (ms == null) return sound.artist;
    final d = Duration(milliseconds: ms);
    final t = '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';
    return sound.artist.isEmpty ? t : '${sound.artist} · $t';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final ready = sound.isReady;
    return Material(
      color: _glass,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(
          color: selected ? _violet.withValues(alpha: .6) : _line,
        ),
      ),
      child: InkWell(
        onTap: ready ? onTap : null,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 12,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: PsColors.accent30,
                  ),
                  child: const Icon(
                    Icons.play_arrow_rounded,
                    size: 20,
                    color: _white,
                  ),
                ),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        sound.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: ready ? _white : PsColors.slate500,
                        ),
                      ),
                      Text(
                        _subtitle(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Icon(Icons.check_rounded, color: _violet)
                else if (!ready)
                  _StatusPill(
                    label: sound.status == SoundStatus.failed
                        ? l10n.soundFailed
                        : l10n.soundProcessing,
                    failed: sound.status == SoundStatus.failed,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.label, required this.failed});

  final String label;
  final bool failed;

  @override
  Widget build(BuildContext context) => Container(
    height: 28,
    padding: const EdgeInsets.symmetric(horizontal: 12),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: PsColors.surfaceRaisedGlass,
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: _line),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        color: failed ? PsColors.danger : _muted,
      ),
    ),
  );
}

class _PillButton extends StatelessWidget {
  const _PillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: _glass,
    clipBehavior: Clip.antiAlias,
    shape: const StadiumBorder(side: BorderSide(color: _line)),
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 52,
        width: double.infinity,
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: _white,
            ),
          ),
        ),
      ),
    ),
  );
}
