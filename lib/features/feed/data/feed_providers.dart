import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/core/config/app_config.dart';
import 'package:playshop_app/features/auth/data/profile_providers.dart';
import 'package:playshop_app/features/feed/data/feed_local_store.dart';
import 'package:playshop_app/features/feed/data/local_feed_repository.dart';
import 'package:playshop_app/features/feed/domain/post.dart';

// TODO: copie ici l'import de appConfigProvider (voir shop_providers.dart)

final feedLocalStoreProvider = Provider<FeedLocalStore>((ref) {
  return FeedLocalStore();
});

final feedRepositoryProvider = Provider<FeedRepository>((ref) {
  if (ref.watch(appConfigProvider).isProd) {
    throw UnimplementedError('FeedRepository : API pas encore branchée.');
  }
  return LocalFeedRepository(
    ref.watch(feedLocalStoreProvider),
    () => ref.read(myProfileProvider.future),
  );
});

/// Liste des publications + actions (publier, aimer, supprimer).
class FeedController extends AsyncNotifier<List<Post>> {
  FeedRepository get _repo => ref.read(feedRepositoryProvider);

  @override
  Future<List<Post>> build() => ref.watch(feedRepositoryProvider).feed();

  Future<void> publish(PostDraft draft) async {
    final post = await _repo.create(draft);
    state = AsyncData([post, ...state.value ?? const <Post>[]]);
  }

  Future<void> toggleLike(String id) async {
    final updated = await _repo.toggleLike(id);
    state = AsyncData([
      for (final p in state.value ?? const <Post>[])
        if (p.id == id) updated else p,
    ]);
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    state = AsyncData([
      for (final p in state.value ?? const <Post>[])
        if (p.id != id) p,
    ]);
  }
}

final feedControllerProvider =
    AsyncNotifierProvider<FeedController, List<Post>>(FeedController.new);
