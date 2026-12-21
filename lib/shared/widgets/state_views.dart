import 'package:flutter/material.dart';
import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/app/theme/tokens.dart';
import 'package:playshop_app/core/errors/failure.dart';
import 'package:playshop_app/core/errors/failure_message.dart';

/// États explicites exigés par le cahier (§22.3) : chargement, vide, erreur,
/// indisponibilité. Le succès est l'écran lui-même.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Semantics(
        label: l10n.stateLoading,
        liveRegion: true,
        child: const CircularProgressIndicator(),
      ),
    );
  }
}

class _MessageView extends StatelessWidget {
  const _MessageView({required this.title, this.message, this.action});

  final String title;
  final String? message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(PsSpacing.xl),
        child: Semantics(
          liveRegion: true,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title, style: text.titleMedium, textAlign: TextAlign.center),
              if (message != null) ...[
                const SizedBox(height: PsSpacing.sm),
                Text(
                  message!,
                  style: text.bodyMedium,
                  textAlign: TextAlign.center,
                ),
              ],
              if (action != null) ...[
                const SizedBox(height: PsSpacing.lg),
                action!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, this.title, this.message});
  final String? title;
  final String? message;

  @override
  Widget build(BuildContext context) => _MessageView(
    title: title ?? AppLocalizations.of(context).stateEmptyTitle,
    message: message,
  );
}

class UnavailableView extends StatelessWidget {
  const UnavailableView({super.key, this.message});
  final String? message;

  @override
  Widget build(BuildContext context) => _MessageView(
    title: AppLocalizations.of(context).stateUnavailableTitle,
    message: message,
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.failure, this.onRetry});
  final Failure failure;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _MessageView(
      title: failure.message(l10n),
      action: onRetry == null
          ? null
          : OutlinedButton(onPressed: onRetry, child: Text(l10n.actionRetry)),
    );
  }
}
