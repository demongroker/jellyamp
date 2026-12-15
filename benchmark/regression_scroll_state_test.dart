// JellyAmp P1 — regression: remembered library scroll offset helpers.
//
// Exercises the pure key/guard logic in lib/services/scroll_state_persistence.dart
// (the Hive box is not opened in unit tests, so load() must safely return null).
//
// Run:  flutter test benchmark/regression_scroll_state_test.dart
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/services/scroll_state_persistence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only top-level tabs get a persistence key', () {
    expect(ScrollStatePersistence.keyFor(ContentType.tracks), 'tracks');
    expect(ScrollStatePersistence.keyFor(ContentType.albums), 'albums');
    expect(ScrollStatePersistence.keyFor(null), isNull);
  });

  test('load and save are safe no-ops when the box is not open', () {
    expect(ScrollStatePersistence.load(ContentType.tracks), isNull);
    expect(() => ScrollStatePersistence.save(ContentType.tracks, 120.0), returnsNormally);
    expect(() => ScrollStatePersistence.save(null, 120.0), returnsNormally);
    expect(() => ScrollStatePersistence.clear(), returnsNormally);
  });
}
