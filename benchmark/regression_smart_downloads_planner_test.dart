// JellyAmp P1 — regression: Smart Downloads planner.
//
// Pure logic behind the smart-downloads rules (keep latest N, always keep
// favourites, expire stale non-favourites).
//
// Run:  flutter test benchmark/regression_smart_downloads_planner_test.dart
import 'package:finamp/services/smart_downloads_planner.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final now = DateTime.utc(2026, 12, 15);

  SmartDownloadsAlbum album(String id, {bool fav = false, int daysAgo = 0, bool dl = false}) =>
      SmartDownloadsAlbum(
        id: id,
        isFavorite: fav,
        addedAt: now.subtract(Duration(days: daysAgo)),
        downloaded: dl,
      );

  test('keeps the N most recent and downloads missing ones', () {
    final plan = planSmartDownloads(
      albums: [album('a', daysAgo: 1), album('b', daysAgo: 2), album('c', daysAgo: 3, dl: true)],
      keepCount: 2,
      now: now,
      expiryDays: 30,
    );
    expect(plan.keep, {'a', 'b'});
    expect(plan.download, {'a', 'b'});
    expect(plan.evict, {'c'});
  });

  test('favourites are always kept even when old or outside the window', () {
    final plan = planSmartDownloads(
      albums: [album('fav', fav: true, daysAgo: 99), album('new', daysAgo: 1)],
      keepCount: 1,
      now: now,
      expiryDays: 30,
    );
    expect(plan.keep, contains('fav'));
    expect(plan.keep, contains('new'));
    expect(plan.evict, isEmpty);
  });

  test('stale non-favourites expire even inside the keep window', () {
    final plan = planSmartDownloads(
      albums: [album('old', daysAgo: 40)],
      keepCount: 5,
      now: now,
      expiryDays: 30,
    );
    expect(plan.evict, {'old'});
    expect(plan.download, isEmpty);
  });

  test('empty library gives an empty plan', () {
    final plan = planSmartDownloads(albums: const [], keepCount: 3, now: now, expiryDays: 30);
    expect(plan.keep, isEmpty);
    expect(plan.evict, isEmpty);
    expect(plan.download, isEmpty);
  });
}
