import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:playshop_app/features/profile/domain/profile_repository.dart';

/// État de la vérification du pseudo pendant la saisie.
enum HandleStatus { idle, checking, available, taken, reserved, invalid, error }

/// Interroge le serveur 0,45 s après la dernière frappe (pas à chaque lettre)
/// et ignore les réponses devenues périmées.
class HandleChecker extends ChangeNotifier {
  HandleChecker(this._check);

  final Future<UsernameStatus> Function(String handle) _check;

  /// Mêmes règles que le serveur : 3 à 30 caractères.
  static final valid = RegExp(r'^[a-z0-9][a-z0-9._]{1,28}[a-z0-9]$');

  HandleStatus status = HandleStatus.idle;
  Timer? _timer;
  int _seq = 0;

  /// Le serveur a dit que ce pseudo ne peut pas être pris.
  bool get blocksSave =>
      status == HandleStatus.taken ||
      status == HandleStatus.reserved ||
      status == HandleStatus.invalid;

  /// `current` = pseudo actuel de l'utilisateur : inutile de le vérifier.
  void update(String raw, {String? current}) {
    _timer?.cancel();
    final seq = ++_seq;
    final value = raw.trim().toLowerCase();
    if (value.isEmpty ||
        value == current?.toLowerCase() ||
        !valid.hasMatch(value)) {
      _set(HandleStatus.idle);
      return;
    }
    _set(HandleStatus.checking);
    _timer = Timer(const Duration(milliseconds: 450), () async {
      try {
        final result = await _check(value);
        if (seq != _seq) return;
        _set(switch (result) {
          UsernameStatus.available => HandleStatus.available,
          UsernameStatus.taken => HandleStatus.taken,
          UsernameStatus.reserved => HandleStatus.reserved,
          UsernameStatus.invalid => HandleStatus.invalid,
        });
      } catch (_) {
        if (seq == _seq) _set(HandleStatus.error);
      }
    });
  }

  void _set(HandleStatus next) {
    if (status == next) return;
    status = next;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
