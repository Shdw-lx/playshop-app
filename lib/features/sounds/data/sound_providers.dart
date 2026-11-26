import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/network/dio_client.dart';
import 'package:playshop_app/features/sounds/data/sound_repository.dart';
import 'package:playshop_app/features/sounds/domain/sound.dart';

final soundRepositoryProvider = Provider<SoundRepository>(
  (ref) => SoundRepository(ref.watch(dioProvider)),
);

/// Mes sons importés.
final mySoundsProvider = FutureProvider.autoDispose<List<Sound>>(
  (ref) => ref.watch(soundRepositoryProvider).mine(),
);

/// Le son choisi pour la publication en cours (null = aucun).
class SelectedSound extends Notifier<Sound?> {
  @override
  Sound? build() => null;

  void choose(Sound? sound) => state = sound;
}

final selectedSoundProvider = NotifierProvider<SelectedSound, Sound?>(
  SelectedSound.new,
);
