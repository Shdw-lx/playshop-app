import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:playshop_app/features/catalog/data/offer_providers.dart';
import 'package:playshop_app/features/catalog/domain/offer.dart';
import 'package:playshop_app/features/feed/data/feed_providers.dart';
import 'package:playshop_app/features/feed/domain/feed_item.dart';

/// Publications + offres, de la plus récente à la plus ancienne.
final feedItemsProvider = Provider<AsyncValue<List<FeedItem>>>((ref) {
  final posts = ref.watch(feedControllerProvider);
  final offers = ref.watch(offersProvider(const OfferQuery()));

  if (posts.hasError && !posts.hasValue) {
    return AsyncError(posts.error!, posts.stackTrace ?? StackTrace.empty);
  }
  final offerList = offers.value;
  if (!posts.hasValue || (offerList == null && offers.isLoading)) {
    return const AsyncLoading();
  }

  final items = <FeedItem>[
    for (final p in posts.requireValue) PostItem(p),
    for (final o in offerList ?? const <Offer>[]) OfferItem(o),
  ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return AsyncData(items);
});
