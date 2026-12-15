import 'dart:convert';

import 'package:hive_ce_flutter/hive_flutter.dart';

/// P1 #12: user knobs for Smart Downloads, stored as one JSON string in the
/// `SmartDownloads` Hive box so no schema/type-adapter change is needed.
class SmartDownloadsSettings {
  const SmartDownloadsSettings({this.keepCount = 5, this.expiryDays = 30});

  final int keepCount;
  final int expiryDays;

  static const boxName = "SmartDownloads";
  static const defaultKeepCount = 5;
  static const defaultExpiryDays = 30;

  static Box<String>? get _box => Hive.isBoxOpen(boxName) ? Hive.box<String>(boxName) : null;

  static SmartDownloadsSettings load() {
    try {
      final raw = _box?.get("settings");
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          final keep = (decoded["keepCount"] as num?)?.toInt() ?? defaultKeepCount;
          final expiry = (decoded["expiryDays"] as num?)?.toInt() ?? defaultExpiryDays;
          return SmartDownloadsSettings(
            keepCount: keep.clamp(1, 50),
            expiryDays: expiry.clamp(1, 365),
          );
        }
      }
    } catch (_) {
      // Best-effort: malformed settings fall back to defaults.
    }
    return const SmartDownloadsSettings();
  }

  SmartDownloadsSettings copyWith({int? keepCount, int? expiryDays}) => SmartDownloadsSettings(
    keepCount: (keepCount ?? this.keepCount).clamp(1, 50),
    expiryDays: (expiryDays ?? this.expiryDays).clamp(1, 365),
  );

  void save() {
    try {
      _box?.put("settings", jsonEncode({"keepCount": keepCount, "expiryDays": expiryDays}));
    } catch (_) {}
  }
}
