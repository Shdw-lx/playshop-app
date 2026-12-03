import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

enum AppPermission { notifications, location }

enum PermissionOutcome { granted, denied, openedSettings, unsupported }

extension on AppPermission {
  Permission get handle => switch (this) {
    AppPermission.notifications => Permission.notification,
    AppPermission.location => Permission.locationWhenInUse,
  };
}

/// Permission accordée ou non, pour chaque autorisation de l'écran.
class PermissionsNotifier extends AsyncNotifier<Map<AppPermission, bool>> {
  @override
  Future<Map<AppPermission, bool>> build() async => {
    for (final p in AppPermission.values) p: await _granted(p),
  };

  Future<bool> _granted(AppPermission p) async {
    try {
      return (await p.handle.status).isGranted;
    } on Object {
      return false; // plateforme sans gestion de cette permission
    }
  }

  /// Active (demande) ou désactive (ouvre les réglages) une autorisation.
  /// Le système ne permet pas de retirer une permission depuis l'app.
  Future<PermissionOutcome> toggle(AppPermission p, {required bool on}) async {
    try {
      if (!on) {
        return await openAppSettings()
            ? PermissionOutcome.openedSettings
            : PermissionOutcome.unsupported;
      }
      final status = await p.handle.request();
      if (status.isGranted) {
        state = AsyncData({...?state.value, p: true});
        return PermissionOutcome.granted;
      }
      if (status.isPermanentlyDenied) {
        return await openAppSettings()
            ? PermissionOutcome.openedSettings
            : PermissionOutcome.denied;
      }
      return PermissionOutcome.denied;
    } on Object {
      return PermissionOutcome.unsupported;
    }
  }
}

final permissionsProvider =
    AsyncNotifierProvider<PermissionsNotifier, Map<AppPermission, bool>>(
      PermissionsNotifier.new,
    );
