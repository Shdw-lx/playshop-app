import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/feed/presentation/photo_actions.dart';
import 'package:playshop_app/features/feed/presentation/widgets/carousel/carousel_actions.dart';
import 'package:playshop_app/features/feed/presentation/widgets/carousel/carousel_header.dart';
import 'package:playshop_app/features/feed/presentation/widgets/carousel/carousel_thumbs.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_done_bar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/photo/photo_filters.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';
import 'package:playshop_app/app/theme/tokens.dart';

const _glass = PsColors.surfaceGlass;
const _line = PsColors.white10;

/// Éditeur de carrousel (P2) : ordre, retouche et retrait de chaque photo.
/// Renvoie la liste finale ; avec « retour », il ne change rien.
class CarouselEditorPage extends StatefulWidget {
  const CarouselEditorPage({
    super.key,
    required this.images,
    required this.max,
  });

  final List<Uint8List> images;
  final int max;

  @override
  State<CarouselEditorPage> createState() => _CarouselEditorPageState();
}

class _CarouselEditorPageState extends State<CarouselEditorPage> {
  late final List<Uint8List> _images = List.of(widget.images);
  final _page = PageController();
  int _index = 0;

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  /// Aligne le grand aperçu sur la photo choisie, une fois la liste à jour.
  void _sync() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (_page.hasClients) _page.jumpToPage(_index);
  });

  void _reorder(int from, int to) {
    final target = to > from ? to - 1 : to;
    setState(() {
      _images.insert(target, _images.removeAt(from));
      _index = target;
    });
    _sync();
  }

  Future<void> _add() async {
    final bytes = await pickCheckedPhoto(context);
    if (bytes == null || !mounted) return;
    setState(() {
      _images.add(bytes);
      _index = _images.length - 1;
    });
    _sync();
  }

  Future<void> _retouch(PhotoTool tool) async {
    final out = await retouchPhoto(context, _images[_index], tool: tool);
    if (mounted) setState(() => _images[_index] = out);
  }

  void _remove() {
    if (_images.length == 1) return Navigator.of(context).pop(<Uint8List>[]);
    setState(() {
      _images.removeAt(_index);
      _index = _index.clamp(0, _images.length - 1);
    });
    _sync();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PsBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Column(
                spacing: 12,
                children: [
                  CarouselHeader(
                    count: _images.length,
                    max: widget.max,
                    onBack: () => Navigator.of(context).pop(),
                  ),
                  Expanded(child: _preview()),
                  CarouselThumbs(
                    images: _images,
                    index: _index,
                    canAdd: _images.length < widget.max,
                    onSelect: (i) => setState(() {
                      _index = i;
                      _page.animateToPage(
                        i,
                        duration: const Duration(milliseconds: 250),
                        curve: Curves.easeOut,
                      );
                    }),
                    onReorder: _reorder,
                    onAdd: _add,
                  ),
                  Text(
                    l10n.carouselReorderHint,
                    style: const TextStyle(
                      fontSize: 11,
                      color: PsColors.textSecondary,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: CarouselActions(
                      onCrop: () => _retouch(PhotoTool.crop),
                      onFilter: () => _retouch(PhotoTool.filter),
                      onRemove: _remove,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: PhotoDoneBar(
                      busy: false,
                      onPressed: () => Navigator.of(context).pop(_images),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _preview() => Container(
    margin: const EdgeInsets.symmetric(horizontal: 16),
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: _glass,
      borderRadius: BorderRadius.circular(32),
      border: Border.all(color: _line),
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(26),
      child: Stack(
        fit: StackFit.expand,
        children: [
          PageView.builder(
            controller: _page,
            itemCount: _images.length,
            onPageChanged: (i) => setState(() => _index = i),
            itemBuilder: (_, i) =>
                Image.memory(_images[i], fit: BoxFit.contain),
          ),
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                width: 66,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: PsColors.surfaceGlassSolid,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Text(
                  '${_index + 1} / ${_images.length}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: PsColors.textPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
