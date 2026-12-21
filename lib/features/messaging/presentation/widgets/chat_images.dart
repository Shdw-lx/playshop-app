import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/network/absolute_url.dart';
import 'package:playshop_app/core/network/dio_client.dart';

/// Les photos d'un message : une grande, ou une grille de deux colonnes.
/// `bytes` (photos de l'appareil) passe avant `urls` (photos du serveur).
class ChatImages extends ConsumerWidget {
  const ChatImages({super.key, this.urls = const [], this.bytes = const []});

  final List<String> urls;
  final List<Uint8List> bytes;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dio = ref.watch(dioProvider);
    final local = bytes.isNotEmpty;
    final count = local ? bytes.length : urls.length;
    if (count == 0) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, c) {
        final width = c.maxWidth.isFinite ? c.maxWidth : 220.0;
        final side = count == 1 ? width : (width - 6) / 2;

        Widget tile(int i) {
          final url = local ? null : absoluteUrl(dio, urls[i]);
          final Widget image = local
              ? Image.memory(bytes[i], fit: BoxFit.cover)
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: PsColors.white20,
                    child: Icon(
                      Icons.broken_image_outlined,
                      color: Colors.white54,
                    ),
                  ),
                );
          return GestureDetector(
            onTap: () => showChatImage(
              context,
              bytes: local ? bytes[i] : null,
              url: url,
            ),
            child: SizedBox(
              width: side,
              height: count == 1 ? side * .75 : side,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: image,
              ),
            ),
          );
        }

        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [for (var i = 0; i < count; i++) tile(i)],
        );
      },
    );
  }
}

/// Photo en plein écran, zoomable.
Future<void> showChatImage(
  BuildContext context, {
  Uint8List? bytes,
  String? url,
}) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        children: [
          Positioned.fill(
            child: InteractiveViewer(
              child: Center(
                child: bytes != null
                    ? Image.memory(bytes)
                    : Image.network(url ?? ''),
              ),
            ),
          ),
          Positioned(
            top: 8,
            right: 8,
            child: SafeArea(
              child: IconButton(
                tooltip: MaterialLocalizations.of(ctx).closeButtonTooltip,
                onPressed: () => Navigator.of(ctx).pop(),
                icon: const Icon(Icons.close_rounded, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
