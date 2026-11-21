import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/router/routes.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/post.dart';
import 'package:playshop_app/features/feed/presentation/post_errors.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_image_preview.dart';
import 'package:playshop_app/features/feed/presentation/widgets/create/post_toolbar.dart';
import 'package:playshop_app/features/feed/presentation/widgets/feed/feed_avatar.dart';
import 'package:playshop_app/shared/utils/pick_post_image.dart';
import 'package:playshop_app/shared/widgets/ps_back_button.dart';
import 'package:playshop_app/shared/widgets/ps_coming_soon.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';
import 'package:playshop_app/shared/widgets/ps_toast.dart';

/// Création d'une publication : texte et/ou photo.
class CreatePostScreen extends ConsumerStatefulWidget {
  const CreatePostScreen({super.key});

  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _text = TextEditingController();
  Uint8List? _image;
  bool _busy = false;

  bool get _canPublish =>
      !_busy && (_text.text.trim().isNotEmpty || _image != null);

  @override
  void initState() {
    super.initState();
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

  Future<void> _pickPhoto() async {
    final l10n = AppLocalizations.of(context);
    try {
      final bytes = await pickPostImage();
      if (bytes == null || !mounted) return;
      if (bytes.lengthInBytes > 5 * 1024 * 1024) {
        PsToast.error(context, l10n.errorImageTooLarge);
        return;
      }
      setState(() => _image = bytes);
    } catch (_) {
      if (mounted) PsToast.error(context, l10n.createPostPhotoError);
    }
  }

  Future<void> _publish() async {
    if (!_canPublish) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      await ref
          .read(feedControllerProvider.notifier)
          .publish(PostDraft(text: _text.text, imageBytes: _image));
      if (!mounted) return;
      PsToast.success(context, l10n.createPostPublished);
      context.go(AppRoutes.feed);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      PsToast.error(context, postErrorMessage(e, l10n));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(myProfileProvider).value;

    return Scaffold(
      backgroundColor: PsBrand.welcomeBackgroundMid,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 8, 16, 0),
                  child: Row(
                    children: [
                      PsBackButton(
                        label: l10n.actionGoBack,
                        circled: true,
                        onPressed: _close,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            l10n.createPostTitle,
                            style: const TextStyle(
                              fontSize: 19,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                    children: [
                      Row(
                        children: [
                          FeedAvatar(
                            name: me?.displayName ?? '',
                            bytes: me?.avatarBytes,
                            url: me?.avatarUrl,
                            size: 42,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              me?.displayName ?? '',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _text,
                        minLines: 4,
                        maxLines: 10,
                        maxLength: 1000,
                        textCapitalization: TextCapitalization.sentences,
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.4,
                          color: Colors.white,
                        ),
                        decoration: InputDecoration(
                          hintText: l10n.createPostHint,
                          hintStyle: const TextStyle(color: PsBrand.fieldHint),
                          border: InputBorder.none,
                          counterStyle: const TextStyle(
                            color: PsBrand.fieldHint,
                          ),
                        ),
                      ),
                      if (_image != null) ...[
                        const SizedBox(height: 8),
                        PostImagePreview(
                          bytes: _image!,
                          onRemove: () => setState(() => _image = null),
                        ),
                      ],
                      const SizedBox(height: 16),
                      PostToolbar(
                        onPhoto: _pickPhoto,
                        onProduct: () => context.push(AppRoutes.newOffer),
                        onSoon: () => showComingSoon(context),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  child: AnimatedOpacity(
                    duration: const Duration(milliseconds: 180),
                    opacity: _canPublish ? 1 : .5,
                    child: PsGradientButton(
                      label: l10n.createPostSubmit,
                      onPressed: _publish,
                      expanded: true,
                      gradient: PsBrand.vivid,
                      pill: true,
                    ),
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
