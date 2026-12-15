import 'dart:convert';

import 'package:finamp/models/finamp_models.dart';
import 'package:hive_ce_flutter/hive_flutter.dart';

/// P1: remembers each library tab's sort + filters across app restarts.
///
/// Stored as one JSON string per [ContentType] in the `SortFilterState` Hive
/// box (opened in `lib/bootstrap/database.dart`), so no Hive schema/type-adapter
/// change is needed.
class SortFilterPersistence {
  static const boxName = "SortFilterState";

  static Box<String>? get _box => Hive.isBoxOpen(boxName) ? Hive.box<String>(boxName) : null;

  static SortAndFilterConfiguration? load(ContentType contentType) {
    try {
      return decodeSortFilterConfig(_box?.get(contentType.name));
    } catch (_) {
      return null;
    }
  }

  static void save(ContentType contentType, SortAndFilterConfiguration config) {
    try {
      _box?.put(contentType.name, encodeSortFilterConfig(config));
    } catch (_) {
      // Persistence is best-effort: a failed write must never break the list.
    }
  }

  static void clear() {
    try {
      _box?.clear();
    } catch (_) {}
  }
}

String encodeSortFilterConfig(SortAndFilterConfiguration config) => jsonEncode(config.toJson());

/// Returns null for missing, malformed, or stale (unknown enum) payloads so the
/// caller falls back to the tab's default sort instead of crashing.
SortAndFilterConfiguration? decodeSortFilterConfig(String? raw) {
  if (raw == null || raw.isEmpty) return null;
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) return null;
    return SortAndFilterConfiguration.fromJson(decoded);
  } catch (_) {
    return null;
  }
}
