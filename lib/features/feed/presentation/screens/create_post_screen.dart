import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/pages/video_studio_page.dart';
import 'package:playshop_app/features/feed/presentation/pick_post_video.dart';
import 'package:playshop_app/features/feed/presentation/post_video_errors.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_create_header.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_details_form.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind_picker.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_publish_bar.dart';
import 'package:playshop_app/features/media/data/media_repository.dart';
import 'package:playshop_app/features/feed/presentation/pages/carousel_editor_page.dart';
import 'package:playshop_app/features/feed/presentation/photo_actions.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/features/sounds/data/sound_providers.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';
import 'package:playshop_app/features/sounds/presentation/sound_sheet.dart';
import 'package:playshop_app/features/feed/data/upload_queue.dart';
import 'package:playshop_app/shared/utils/navigation.dart';

/// Création d'une publication (Board A, écrans 21 et 23).
class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _text = TextEditingController();
  final List<Uint8List> _images = [];
  PostVideo? _video;
  PostKind? _kind;
  Offer? _offer;

  bool get _canPublish {
    if (_kind == null) return false;
    if (_kind == PostKind.video && _video == null) return false;
    return _text.text.trim().isNotEmpty ||
        _images.isNotEmpty ||
        _video != null ||
        _offer != null;
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(selectedSoundProvider.notifier).choose(null),
    );
    _text.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  /// Dans les détails, « retour » ramène au choix du type.
  void _back() {
    if (_kind == null) return closeOrGo(context, AppRoutes.feed);
    setState(() {
      _kind = null;
      _offer = null;
      _video = null;
      _images.clear();
      _text.clear();
      ref.read(selectedSoundProvider.notifier).choose(null);
    });
  }

  Future<void> _addPhoto() async {
    if (_kind == PostKind.carousel) return _carousel();
    if (_images.length >= (_kind?.maxPhotos ?? 0)) return;
    final picked = await pickCheckedPhoto(context);
    if (picked == null || !mounted) return;
    final bytes = await retouchPhoto(context, picked);
    if (mounted) setState(() => _images.add(bytes));
  }

  Future<void> _editPhoto(int i) async {
    if (_kind == PostKind.carousel) return _carousel();
    final bytes = await retouchPhoto(context, _images[i]);
    if (mounted && i < _images.length) setState(() => _images[i] = bytes);
  }

  /// Carrousel : l'éditeur (P2) gère l'ordre, la retouche et l'ajout.
  Future<void> _carousel() async {
    var start = List<Uint8List>.of(_images);
    if (start.isEmpty) {
      final first = await pickCheckedPhoto(context);
      if (first == null || !mounted) return;
      start = [first];
    }
    final out = await Navigator.of(context).push<List<Uint8List>>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) =>
            CarouselEditorPage(images: start, max: PostKind.carousel.maxPhotos),
      ),
    );
    if (out != null && mounted) {
      setState(
        () => _images
          ..clear()
          ..addAll(out),
      );
    }
  }

  Future<void> _pickVideo() async {
    final l10n = AppLocalizations.of(context);
    try {
      final v = await pickPostVideo();
      if (v == null || !mounted) return;
      setState(() => _video = v);
      await _openStudio();
    } on VideoUploadException catch (e) {
      if (mounted) PsToast.error(context, videoFailureMessage(e.failure, l10n));
    } catch (_) {
      if (mounted) PsToast.error(context, l10n.createPostVideoError);
    }
  }

  /// Le studio renvoie la vidéo montée ; si on le quitte, on garde la vidéo.
  Future<void> _openStudio() async {
    final v = _video;
    if (v == null) return;
    final edited = await Navigator.of(context).push<PostVideo>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => VideoStudioPage(video: v),
      ),
    );
    if (edited != null && mounted) setState(() => _video = edited);
  }

  void _publish() {
    if (!_canPublish) return;
    final offer = _offer;
    ref
        .read(uploadQueueProvider.notifier)
        .enqueue(
          PostDraft(
            text: _text.text,
            images: List.of(_images),
            video: _video,
            shopId: offer?.shopId,
            productId: offer?.id,
            soundId: (_video != null || _images.isNotEmpty || offer != null)
                ? ref.read(selectedSoundProvider)?.id
                : null,
          ),
        );
    context.go(AppRoutes.feed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kind = _kind;
    final sound = ref.watch(selectedSoundProvider);

    return PopScope(
      canPop: kind == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: PsBackground(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  children: [
                    PostCreateHeader(
                      title: kind == null
                          ? l10n.createPostTitle
                          : l10n.createPostDetailsTitle,
                      onBack: _back,
                      onClose: kind == null
                          ? () => closeOrGo(context, AppRoutes.feed)
                          : null,
                    ),
                    Expanded(
                      child: kind == null
                          ? PostKindPicker(
                              onKind: (k) => setState(() => _kind = k),
                              onDrafts: () => showComingSoon(context),
                              onOffers: () => context.push(AppRoutes.myOffers),
                            )
                          : PostDetailsForm(
                              kind: kind,
                              text: _text,
                              images: _images,
                              video: _video,
                              offer: _offer,
                              onAddPhoto: _addPhoto,
                              onEditPhoto: _editPhoto,
                              onRemovePhoto: (i) =>
                                  setState(() => _images.removeAt(i)),
                              onPickVideo: _pickVideo,
                              onRemoveVideo: () =>
                                  setState(() => _video = null),
                              onOffer: (o) => setState(() => _offer = o),
                              onSoon: () => showComingSoon(context),
                              onEditVideo: _openStudio,
                              sound: sound,
                              onSound: () => showSoundSheet(context),
                            ),
                    ),
                    if (kind != null)
                      PostPublishBar(
                        enabled: _canPublish,
                        uploading: false,
                        onPressed: _publish,
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
