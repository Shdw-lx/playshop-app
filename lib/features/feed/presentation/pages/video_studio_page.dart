import 'dart:io' show File;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/domain/video_edit.dart'
    hide maxPostVideo;
import 'package:playshop_app/features/feed/presentation/widgets/studio/studio_preview.dart';
import 'package:playshop_app/features/feed/presentation/widgets/studio/studio_rail.dart';
import 'package:playshop_app/features/feed/presentation/widgets/studio/studio_sheets.dart';
import 'package:playshop_app/features/feed/presentation/widgets/studio/studio_timeline.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:video_player/video_player.dart';
import 'package:playshop_app/features/feed/presentation/widgets/studio/studio_web_filter_stub.dart'
    if (dart.library.js_interop) 'package:playshop_app/features/feed/presentation/widgets/studio/studio_web_filter_web.dart';
import 'package:playshop_app/features/sounds/presentation/sound_sheet.dart';

/// Studio de montage (Board A, écran 22). Renvoie la vidéo avec son montage.
class VideoStudioPage extends StatefulWidget {
  const VideoStudioPage({super.key, required this.video});

  final PostVideo video;

  @override
  State<VideoStudioPage> createState() => _VideoStudioPageState();
}

class _VideoStudioPageState extends State<VideoStudioPage> {
  VideoPlayerController? _c;
  late VideoEdit _edit;
  bool _jumping = false;

  Duration get _total => widget.video.duration ?? maxPostVideo;
  Duration _ms(double s) => Duration(milliseconds: (s * 1000).round());

  @override
  void initState() {
    super.initState();
    _edit = widget.video.edit ?? VideoEdit.initial(_total);
    _open();
  }

  Future<void> _open() async {
    final path = widget.video.path;
    if (path == null) return;
    final c = kIsWeb
        ? VideoPlayerController.networkUrl(Uri.parse(path))
        : VideoPlayerController.file(File(path));
    _c = c;
    try {
      await c.initialize();
      await c.setVolume(0);
      await c.setPlaybackSpeed(_edit.speed);
      c.addListener(_tick);
      if (mounted) setState(() {});
      _applyFilter();
      await _play();
    } catch (_) {
      // Pas d'aperçu : le montage reste possible avec les réglages.
    }
  }

  Future<void> _play() async {
    final c = _c;
    if (c == null || !c.value.isInitialized) return;
    await c.seekTo(_edit.clips.first.start);
    await c.play();
  }

  /// Boucle dans la partie gardée.
  void _tick() {
    final c = _c;
    if (c == null || _jumping) return;
    final clip = _edit.clips.first;
    if (c.value.position >= clip.end) {
      _jumping = true;
      c.seekTo(clip.start).whenComplete(() => _jumping = false);
    }
  }

  void _trim(RangeValues v) {
    if (v.end - v.start < .5) return;
    final old = _edit.clips.first;
    final start = _ms(v.start);
    final end = _ms(v.end);
    setState(() => _edit = _edit.copyWith(clips: [VideoClip(start, end)]));
    // On voit tout de suite l'endroit qu'on déplace.
    final moved = start != old.start ? start : end - const Duration(seconds: 1);
    _c?.seekTo(moved < start ? start : moved);
  }

  /// Aperçu du filtre sur le web (sur mobile, c'est la matrice de couleurs).
  void _applyFilter() {
    final path = widget.video.path;
    if (!kIsWeb || path == null) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => applyWebVideoFilter(path, _edit.filter),
    );
  }

  Future<void> _speed() async {
    final l10n = AppLocalizations.of(context);
    final v = await showStudioChoice<double>(
      context,
      title: l10n.studioSpeed,
      current: _edit.speed,
      options: const [(0.5, '0.5×'), (1.0, '1×'), (1.5, '1.5×'), (2.0, '2×')],
    );
    if (v == null) return;
    await _c?.setPlaybackSpeed(v);
    setState(() => _edit = _edit.copyWith(speed: v));
  }

  Future<void> _filter() async {
    final l10n = AppLocalizations.of(context);
    final v = await showStudioChoice<VideoFilter>(
      context,
      title: l10n.studioFilters,
      current: _edit.filter,
      options: [
        (VideoFilter.none, l10n.studioFilterNone),
        (VideoFilter.mono, l10n.studioFilterMono),
        (VideoFilter.warm, l10n.studioFilterWarm),
        (VideoFilter.cool, l10n.studioFilterCool),
        (VideoFilter.vivid, l10n.studioFilterVivid),
      ],
    );
    if (v == null) return;
    setState(() => _edit = _edit.copyWith(filter: v));
    _applyFilter();
  }

  /// `index` null = nouveau texte ; sinon on modifie ou supprime celui-là.
  Future<void> _text([int? index]) async {
    final old = index == null ? null : _edit.texts[index];
    final t = await showStudioText(context, initial: old?.text ?? '');
    if (t == null) return;
    final texts = [..._edit.texts];
    if (index == null) {
      if (t.isNotEmpty) texts.add(VideoText(t));
    } else if (t.isEmpty) {
      texts.removeAt(index);
    } else {
      texts[index] = old!.copyWith(text: t);
    }
    setState(() => _edit = _edit.copyWith(texts: texts));
  }

  void _moveText(int i, double x, double y) {
    final texts = [..._edit.texts];
    texts[i] = texts[i].copyWith(x: x, y: y);
    setState(() => _edit = _edit.copyWith(texts: texts));
  }

  void _next() {
    if (!_edit.isValid) {
      PsToast.error(
        context,
        AppLocalizations.of(context).createPostVideoTooLong,
      );
      return;
    }
    Navigator.of(context).pop(widget.video.withEdit(_edit));
  }

  @override
  void dispose() {
    _c?.removeListener(_tick);
    final path = widget.video.path;
    if (kIsWeb && path != null) applyWebVideoFilter(path, VideoFilter.none);
    _c?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: Stack(
        fit: StackFit.expand,
        children: [
          StudioPreview(
            controller: _c,
            filter: _edit.filter,
            texts: _edit.texts,
            onMove: _moveText,
            onTap: _text,
          ),
          SafeArea(
            child: Column(
              children: [
                StudioTopBar(
                  onBack: () => Navigator.of(context).pop(),
                  onSound: () => showSoundSheet(context),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.topRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 12, right: 4),
                      child: StudioRail(
                        onText: _text,
                        onVoice: () => showComingSoon(context),
                        onFilter: _filter,
                        onSpeed: _speed,
                      ),
                    ),
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        PsBrand.welcomeBackgroundMid.withValues(alpha: .94),
                      ],
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      StudioTimeline(edit: _edit, total: _total, onTrim: _trim),
                      const SizedBox(height: 12),
                      AnimatedOpacity(
                        duration: const Duration(milliseconds: 180),
                        opacity: _edit.isValid ? 1 : .5,
                        child: PsGradientButton(
                          label: l10n.studioNext,
                          onPressed: _next,
                          expanded: true,
                          gradient: PsBrand.vivid,
                          pill: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
