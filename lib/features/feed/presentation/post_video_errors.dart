import 'package:playshop_app/app/l10n/generated/app_localizations.dart';
import 'package:playshop_app/features/media/data/media_repository.dart';

String videoFailureMessage(VideoFailure f, AppLocalizations l10n) =>
    switch (f) {
      VideoFailure.tooLong => l10n.createPostVideoTooLong,
      VideoFailure.tooLarge => l10n.createPostVideoTooLarge,
      VideoFailure.timeout => l10n.createPostVideoTimeout,
      VideoFailure.unsupported ||
      VideoFailure.failed => l10n.createPostVideoError,
    };
