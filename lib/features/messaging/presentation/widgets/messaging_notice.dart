import 'package:flutter/material.dart';
import 'package:playshop_app/app/theme/tokens.dart';

/// Message centré (vide, erreur, « bientôt disponible »), avec « Réessayer ».
class MessagingNotice extends StatelessWidget {
  const MessagingNotice({
    super.key,
    required this.title,
    required this.body,
    this.retryLabel,
    this.onRetry,
  });

  final String title;
  final String body;
  final String? retryLabel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            const Icon(
              Icons.chat_bubble_outline_rounded,
              size: 52,
              color: PsBrand.link,
            ),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            Text(
              body,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14.5,
                height: 1.4,
                color: PsBrand.bodyText,
              ),
            ),
            if (onRetry != null)
              TextButton(onPressed: onRetry, child: Text(retryLabel ?? '')),
          ],
        ),
      ),
    );
  }
}
