import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';

const _glass = Color(0x8C1A1A22);
const _line = Color(0x1AFFFFFF);

/// Barre du bas (S5) : « Brouillon » et « Publier » dans une pilule en verre.
class PostPublishBar extends StatelessWidget {
  const PostPublishBar({
    super.key,
    required this.enabled,
    required this.uploading,
    required this.onPressed,
    this.onDraft,
  });

  final bool enabled;
  final bool uploading;
  final VoidCallback onPressed;
  final VoidCallback? onDraft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (uploading)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: 10,
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  Flexible(
                    child: Text(
                      l10n.createPostUploading,
                      style: const TextStyle(color: Color(0xFF9CA3AF)),
                    ),
                  ),
                ],
              ),
            ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _glass,
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: _line),
            ),
            child: Row(
              spacing: 8,
              children: [
                if (onDraft != null)
                  Expanded(
                    child: _Pill(
                      label: l10n.createPostDraftSave,
                      onTap: onDraft!,
                    ),
                  ),
                Expanded(
                  child: Opacity(
                    opacity: enabled ? 1 : .5,
                    child: _Pill(
                      label: l10n.createPostSubmit,
                      gradient: true,
                      onTap: enabled ? onPressed : null,
                    ),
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

class _Pill extends StatelessWidget {
  const _Pill({
    required this.label,
    required this.onTap,
    this.gradient = false,
  });

  final String label;
  final VoidCallback? onTap;
  final bool gradient;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    child: Material(
      color: gradient ? null : const Color(0x14FFFFFF),
      clipBehavior: Clip.antiAlias,
      shape: const StadiumBorder(),
      child: Ink(
        decoration: gradient
            ? const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF7C3AED), Color(0xFF3B82F6)],
                ),
              )
            : null,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Center(
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFFF8FAFC),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
