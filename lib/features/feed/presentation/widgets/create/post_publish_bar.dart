import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/shared/widgets/ps_gradient_button.dart';

/// Bouton « Publier » ; pendant l'envoi d'une vidéo, un message l'accompagne.
class PostPublishBar extends StatelessWidget {
  const PostPublishBar({
    super.key,
    required this.enabled,
    required this.uploading,
    required this.onPressed,
  });

  final bool enabled;
  final bool uploading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (uploading)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      l10n.createPostUploading,
                      style: const TextStyle(color: PsBrand.bodyText),
                    ),
                  ),
                ],
              ),
            ),
          AnimatedOpacity(
            duration: const Duration(milliseconds: 180),
            opacity: enabled ? 1 : .5,
            child: PsGradientButton(
              label: l10n.createPostSubmit,
              onPressed: onPressed,
              expanded: true,
              gradient: PsBrand.vivid,
              pill: true,
            ),
          ),
        ],
      ),
    );
  }
}
