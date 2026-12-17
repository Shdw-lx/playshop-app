import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/pages/video_studio_page.dart';
import 'package:playshop_app/features/feed/presentation/pick_post_video.dart';
import 'package:playshop_app/features/feed/presentation/post_errors.dart';
import 'package:playshop_app/features/feed/presentation/post_video_errors.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_create_header.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_details_form.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_kind_picker.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_publish_bar.dart';
import 'package:playshop_app/features/media/data/media_repository.dart';
import 'package:playshop_app/shared/utils/pick_post_image.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';
import 'package:playshop_app/features/sounds/data/sound_providers.dart';
import 'package:playshop_app/shared/widgets/ps_background.dart';

/// Création d'une publication (Board A, écrans 21 et 23).
class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  static const _maxImageBytes = 5 * 1024 * 1024; // limite du serveur

  final _text = TextEditingController();
  final List<Uint8List> _images = [];
  PostVideo? _video;
  PostKind? _kind;
  Offer? _offer;
  bool _busy = false;

  bool get _canPublish {
    if (_busy || _kind == null) return false;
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

  void _close() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.feed);
    }
  }

  /// Dans les détails, « retour » ramène au choix du type.
  void _back() {
    if (_busy) return;
    if (_kind == null) return _close();
    setState(() {
      _kind = null;
      _offer = null;
      _video = null;
      _images.clear();
      _text.clear();
    });
  }

  Future<void> _addPhoto() async {
    final l10n = AppLocalizations.of(context);
    if (_images.length >= (_kind?.maxPhotos ?? 0)) return;
    try {
      final bytes = await pickPostImage();
      if (bytes == null || !mounted) return;
      if (bytes.lengthInBytes > _maxImageBytes) {
        PsToast.error(context, l10n.errorImageTooLarge);
        return;
      }
      setState(() => _images.add(bytes));
    } catch (_) {
      if (mounted) PsToast.error(context, l10n.createPostPhotoError);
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

  Future<void> _publish() async {
    if (!_canPublish) return;
    final l10n = AppLocalizations.of(context);
    final offer = _offer;
    setState(() => _busy = true);
    try {
      await ref
          .read(feedControllerProvider.notifier)
          .publish(
            PostDraft(
              text: _text.text,
              images: List.of(_images),
              video: _video,
              shopId: offer?.shopId,
              productId: offer?.id,
              soundId: _video != null
                  ? ref.read(selectedSoundProvider)?.id
                  : null,
            ),
          );
      if (offer != null) ref.invalidate(shopPostsProvider(offer.shopId));
      if (!mounted) return;
      PsToast.success(context, l10n.createPostPublished);
      context.go(AppRoutes.feed);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      PsToast.error(
        context,
        e is VideoUploadException
            ? videoFailureMessage(e.failure, l10n)
            : postErrorMessage(e, l10n),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final kind = _kind;

    return PopScope(
      canPop: kind == null && !_busy,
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
                      onClose: kind == null ? _close : null,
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
                              onRemovePhoto: (i) =>
                                  setState(() => _images.removeAt(i)),
                              onPickVideo: _pickVideo,
                              onRemoveVideo: () =>
                                  setState(() => _video = null),
                              onOffer: (o) => setState(() => _offer = o),
                              onSoon: () => showComingSoon(context),
                              onEditVideo: _openStudio,
                            ),
                    ),
                    if (kind != null)
                      PostPublishBar(
                        enabled: _canPublish,
                        uploading: _busy && _video != null,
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
