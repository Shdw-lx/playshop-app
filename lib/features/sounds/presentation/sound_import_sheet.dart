import 'package:dio/dio.dart';

import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/sounds/data/sound_providers.dart';
import 'package:playshop_app/features/sounds/domain/sound.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

Future<Sound?> showSoundImportSheet(BuildContext context) {
  return showModalBottomSheet<Sound>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: PsBrand.welcomeBackgroundTop,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const _SoundImportSheet(),
  );
}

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
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          20,
          0,
          20,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.soundImport,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: _busy ? null : _pick,
              icon: const Icon(Icons.audio_file_outlined),
              label: Text(_file?.name ?? l10n.soundPickFile),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              enabled: !_busy,
              maxLength: 80,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: l10n.soundTitle,
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _artist,
              enabled: !_busy,
              maxLength: 80,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: l10n.soundArtist,
                counterText: '',
              ),
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: _rights,
              onChanged: _busy
                  ? null
                  : (v) => setState(() => _rights = v ?? false),
              title: Text(
                l10n.soundRights,
                style: const TextStyle(fontSize: 13, color: Colors.white),
              ),
            ),
            const SizedBox(height: 8),
            if (_busy)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    l10n.soundProcessing,
                    style: const TextStyle(color: Colors.white),
                  ),
                ],
              )
            else
              AnimatedOpacity(
                duration: const Duration(milliseconds: 180),
                opacity: _ready ? 1 : .5,
                child: PsGradientButton(
                  label: l10n.soundSend,
                  onPressed: _send,
                  expanded: true,
                  gradient: PsBrand.vivid,
                  pill: true,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
