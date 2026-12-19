import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_crop_panel.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_done_bar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_editor_header.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_editor_tools.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_encoder.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_filters.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_grid_painter.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Éditeur photo (P1) : recadrage et filtres (le reste : « bientôt »).
class PhotoEditorPage extends StatefulWidget {
  const PhotoEditorPage({
    super.key,
    required this.bytes,
    this.tool = PhotoTool.crop,
  });

  final Uint8List bytes;

  /// Outil ouvert au départ (Recadrer ou Filtre).
  final PhotoTool tool;
  @override
  State<PhotoEditorPage> createState() => _PhotoEditorPageState();
}

class _PhotoEditorPageState extends State<PhotoEditorPage> {
  final _frameKey = GlobalKey();
  final _view = TransformationController();
  late PhotoTool _tool = widget.tool;
  PhotoRatio _ratio = PhotoRatio.original;
  PhotoFilter _filter = PhotoFilter.original;
  double? _source;
  bool _busy = false;
  bool get _touched =>
      _ratio != PhotoRatio.original ||
      _filter != PhotoFilter.original ||
      !_view.value.isIdentity();

  @override
  void initState() {
    super.initState();
    imageRatio(
      widget.bytes,
    ).then((r) => mounted ? setState(() => _source = r.clamp(.5, 2.0)) : null);
  }

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  void _setRatio(PhotoRatio r) => setState(() {
    _ratio = r;
    _view.value = Matrix4.identity();
  });

  void _reset() {
    _setRatio(PhotoRatio.original);
    setState(() => _filter = PhotoFilter.original);
  }

  void _pickTool(PhotoTool t) => t == PhotoTool.crop || t == PhotoTool.filter
      ? setState(() => _tool = t)
      : showComingSoon(context);

  Future<void> _done() async {
    if (!_touched) return Navigator.of(context).pop(widget.bytes);
    setState(() => _busy = true);
    try {
      final out = await captureJpeg(_frameKey);
      if (mounted) Navigator.of(context).pop(out);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      PsToast.error(context, AppLocalizations.of(context).createPostPhotoError);
    }
  }

  @override
  Widget build(BuildContext context) {
    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                spacing: 14,
                children: [
                  PhotoEditorHeader(canReset: _touched, onReset: _reset),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: LayoutBuilder(builder: (_, c) => _frame(c)),
                    ),
                  ),
                  SizedBox(
                    height: 80,
                    child: _tool == PhotoTool.crop
                        ? PhotoCropPanel(
                            ratio: _ratio,
                            view: _view,
                            frameKey: _frameKey,
                            onRatio: _setRatio,
                          )
                        : PhotoFilterStrip(
                            bytes: widget.bytes,
                            filter: _filter,
                            onFilter: (f) => setState(() => _filter = f),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: PhotoToolbar(tool: _tool, onTool: _pickTool),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: PhotoDoneBar(busy: _busy, onPressed: _done),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _frame(BoxConstraints c) {
    final r = _ratio.value ?? _source;
    if (r == null) return const SizedBox.shrink();
    var w = c.maxWidth;
    var h = w / r;
    if (h > c.maxHeight) {
      h = c.maxHeight;
      w = h * r;
    }
    return Center(
      child: SizedBox(
        width: w,
        height: h,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: RepaintBoundary(
                key: _frameKey,
                child: ColorFiltered(
                  colorFilter: ColorFilter.matrix(_filter.matrix),
                  child: InteractiveViewer(
                    transformationController: _view,
                    minScale: 1,
                    maxScale: 4,
                    child: Image.memory(widget.bytes, fit: BoxFit.cover),
                  ),
                ),
              ),
            ),
            const IgnorePointer(
              child: CustomPaint(painter: PhotoGridPainter()),
            ),
          ],
        ),
      ),
    );
  }
}
