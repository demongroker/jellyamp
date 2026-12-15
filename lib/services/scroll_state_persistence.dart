import 'package:finamp/models/finamp_models.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

/// P1: remembers the scroll position of each top-level library tab so a cold
/// restart reopens the list where the user left it.
///
/// Stored as a double per ContentType in the `MusicScreenScroll` Hive box
/// (opened in `lib/bootstrap/database.dart`); no Hive schema/adapter change.
class ScrollStatePersistence {
  static const boxName = "MusicScreenScroll";

  static Box<double>? get _box => Hive.isBoxOpen(boxName) ? Hive.box<double>(boxName) : null;

  /// Only top-level tabs (albums, artists, tracks, genres, playlists…) are
  /// remembered; nested views (album/artist/playlist screens) are not.
  static String? keyFor(ContentType? contentType) => contentType?.name;

  static double? load(ContentType? contentType) {
    final key = keyFor(contentType);
    if (key == null) return null;
    try {
      final value = _box?.get(key);
      if (value == null || value.isNaN || value.isInfinite || value <= 0) return null;
      return value;
    } catch (_) {
      return null;
    }
  }

  static void save(ContentType? contentType, double offset) {
    final key = keyFor(contentType);
    if (key == null || offset.isNaN || offset.isInfinite || offset <= 0) return;
    try {
      _box?.put(key, offset);
    } catch (_) {
      // Best-effort: a failed write must never interrupt scrolling.
    }
  }

  static void clear() {
    try {
      _box?.clear();
    } catch (_) {}
  }
}
