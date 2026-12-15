// JellyAmp P1 — regression: remembered library sort + filters per tab.
//
// Exercises the pure encode/decode helpers in
// lib/services/sort_filter_persistence.dart (no Hive box needed).
//
// Run:  flutter test benchmark/regression_sort_filter_persistence_test.dart
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/models/jellyfin_models.dart' show SortBy, SortOrder;
import 'package:finamp/services/sort_filter_persistence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('sort/filter persistence', () {
    test('round-trips sort order and simple filters', () {
      final config = SortAndFilterConfiguration(
        sortBy: SortBy.dateCreated,
        sortOrder: SortOrder.descending,
        filters: {
          ItemFilter(type: ItemFilterType.isFavorite),
          ItemFilter(type: ItemFilterType.isFullyDownloaded),
          ItemFilter(type: ItemFilterType.startsWithCharacter, extras: "m"),
        },
      );

      final decoded = decodeSortFilterConfig(encodeSortFilterConfig(config));

      expect(decoded, isNotNull);
      expect(decoded!.sortBy, SortBy.dateCreated);
      expect(decoded.sortOrder, SortOrder.descending);
      expect(decoded.filters.length, 3);
      expect(decoded.filters.contains(ItemFilter(type: ItemFilterType.isFavorite)), isTrue);
      expect(decoded.filters.contains(ItemFilter(type: ItemFilterType.isFullyDownloaded)), isTrue);
      expect(
        decoded.filters.contains(ItemFilter(type: ItemFilterType.startsWithCharacter, extras: "m")),
        isTrue,
      );
    });

    test('missing or malformed payloads return null instead of throwing', () {
      expect(decodeSortFilterConfig(null), isNull);
      expect(decodeSortFilterConfig(""), isNull);
      expect(decodeSortFilterConfig("not json"), isNull);
      expect(decodeSortFilterConfig("[1,2,3]"), isNull);
      expect(decodeSortFilterConfig('{"sortBy":"nope","sortOrder":"ascending","filters":[]}'), isNull);
    });
  });
}
