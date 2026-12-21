import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/sounds/data/sound_providers.dart';
import 'package:playshop_app/features/sounds/domain/sound.dart';
import 'package:playshop_app/shared/widgets/ps_cta_bar.dart';
import 'package:playshop_app/shared/widgets/ps_sheet.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;
const _white = PsColors.textPrimary;

Future<Sound?> showSoundImportSheet(BuildContext context) =>
    showPsSheet<Sound>(context, builder: (_) => const _SoundImportSheet());

class _SoundImportSheet extends ConsumerStatefulWidget {
  const _SoundImportSheet();

  @override
  ConsumerState<_SoundImportSheet> createState() => _SoundImportSheetState();
}

class _SoundImportSheetState extends ConsumerState<_SoundImportSheet> {
  static const _maxBytes = 25 * 1024 * 1024; // limite douce côté app

  final _title = TextEditingController();
  final _artist = TextEditingController();
  PlatformFile? _file;
  Uint8List? _bytes;
  bool _rights = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _title.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _title.dispose();
    _artist.dispose();
    super.dispose();
  }

  bool get _ready =>
      !_busy && _rights && _bytes != null && _title.text.trim().isNotEmpty;

  Future<void> _pick() async {
    final l10n = AppLocalizations.of(context);
    final file = await FilePicker.pickFile(type: FileType.audio);
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (bytes.lengthInBytes > _maxBytes) {
      PsToast.error(context, l10n.soundErrorTooLarge);
      return;
    }
    setState(() {
      _file = file;
      _bytes = bytes;
      if (_title.text.isEmpty) {
        _title.text = file.name.replaceFirst(RegExp(r'\.[^.]+$'), '');
      }
    });
  }

  String _message(Object e, AppLocalizations l10n) {
    if (e is DioException) {
      final data = e.response?.data;
      final code = data is Map ? '${data['code']}'.toLowerCase() : '';
      if (code == 'sound_too_large') return l10n.soundErrorTooLarge;
      if (code == 'audio_not_allowed' || code == 'invalid_audio') {
        return l10n.soundErrorFormat;
      }
    }
    return l10n.soundErrorGeneric;
  }

  Future<void> _send() async {
    if (!_ready) return;
    final l10n = AppLocalizations.of(context);
    final file = _file!;
    setState(() => _busy = true);
    try {
      final sound = await ref
          .read(soundRepositoryProvider)
          .upload(
            bytes: _bytes!,
            name: file.name,
            title: _title.text.trim(),
            artist: _artist.text.trim(),
          );
      if (!mounted) return;
      if (sound.status == SoundStatus.failed) {
        setState(() => _busy = false);
        PsToast.error(context, l10n.soundFailed);
        return;
      }
      Navigator.of(context).pop(sound);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      PsToast.error(context, _message(e, l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 12,
        children: [
          Semantics(
            header: true,
            child: Text(
              l10n.soundImport,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: _white,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Material(
            color: _glass,
            clipBehavior: Clip.antiAlias,
            shape: const StadiumBorder(side: BorderSide(color: _line)),
            child: InkWell(
              onTap: _busy ? null : _pick,
              child: SizedBox(
                height: 52,
                child: Row(
                  spacing: 12,
                  children: [
                    const SizedBox(width: 8),
                    const Icon(Icons.audio_file_outlined, color: _white),
                    Expanded(
                      child: Text(
                        _file?.name ?? l10n.soundPickFile,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                  ],
                ),
              ),
            ),
          ),
          _Field(controller: _title, hint: l10n.soundTitle, enabled: !_busy),
          _Field(controller: _artist, hint: l10n.soundArtist, enabled: !_busy),
          Material(
            color: _glass,
            clipBehavior: Clip.antiAlias,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(22),
              side: const BorderSide(color: _line),
            ),
            child: InkWell(
              onTap: _busy ? null : () => setState(() => _rights = !_rights),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
                child: Row(
                  children: [
                    Checkbox(
                      value: _rights,
                      activeColor: PsColors.accent,
                      onChanged: _busy
                          ? null
                          : (v) => setState(() => _rights = v ?? false),
                    ),
                    Expanded(
                      child: Text(
                        l10n.soundRights,
                        style: const TextStyle(fontSize: 13, color: _white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_busy)
            Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 10,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  Text(
                    l10n.soundProcessing,
                    style: const TextStyle(color: _white),
                  ),
                ],
              ),
            )
          else
            PsCtaBar(label: l10n.soundSend, dimmed: !_ready, onPressed: _send),
        ],
      ),
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.controller,
    required this.hint,
    required this.enabled,
  });

  final TextEditingController controller;
  final String hint;
  final bool enabled;

  @override
  Widget build(BuildContext context) => Container(
    height: 52,
    padding: const EdgeInsets.symmetric(horizontal: 20),
    alignment: Alignment.center,
    decoration: BoxDecoration(
      color: _glass,
      borderRadius: BorderRadius.circular(26),
      border: Border.all(color: _line),
    ),
    child: TextField(
      controller: controller,
      enabled: enabled,
      maxLength: 80,
      style: const TextStyle(fontSize: 14, color: _white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: PsColors.slate500),
        counterText: '',
        filled: false,
        fillColor: Colors.transparent,
        isDense: true,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
      ),
    ),
  );
}
