/// P1 #12 (Smart Downloads) — pure planning logic, no Hive/downloads coupling
/// so it can be unit-tested and the downloader only executes the plan.
///
/// Rules:
///  - a favourite album is always kept (never evicted, never expires),
///  - otherwise keep the [keepCount] most recently added/played albums,
///  - a non-favourite album older than [expiryDays] since its last play is
///    marked for eviction even if it is inside the keep window.
class SmartDownloadsAlbum {
  const SmartDownloadsAlbum({
    required this.id,
    required this.isFavorite,
    this.addedAt,
    this.lastPlayedAt,
    this.downloaded = false,
  });

  final String id;
  final bool isFavorite;
  final DateTime? addedAt;
  final DateTime? lastPlayedAt;
  final bool downloaded;
}

class SmartDownloadsPlan {
  const SmartDownloadsPlan({required this.keep, required this.evict, required this.download});

  final Set<String> keep;
  final Set<String> evict;
  final Set<String> download;
}

DateTime? _activity(SmartDownloadsAlbum alb) {
  final a = alb.addedAt;
  final p = alb.lastPlayedAt;
  if (a == null) return p;
  if (p == null) return a;
  return p.isAfter(a) ? p : a;
}

SmartDownloadsPlan planSmartDownloads({
  required List<SmartDownloadsAlbum> albums,
  required int keepCount,
  required DateTime now,
  required int expiryDays,
}) {
  final sorted = [...albums]..sort((a, b) {
      final ta = _activity(a) ?? DateTime.fromMillisecondsSinceEpoch(0);
      final tb = _activity(b) ?? DateTime.fromMillisecondsSinceEpoch(0);
      return tb.compareTo(ta);
    });

  final keep = <String>{};
  final evict = <String>{};
  final download = <String>{};

  var kept = 0;
  for (final album in sorted) {
    final activity = _activity(album);
    final expired = activity != null && now.difference(activity).inDays > expiryDays;
    final withinWindow = kept < keepCount;

    if (album.isFavorite || (withinWindow && !expired)) {
      keep.add(album.id);
      if (!album.isFavorite) kept++;
      if (!album.downloaded) download.add(album.id);
    } else {
      evict.add(album.id);
    }
  }
  return SmartDownloadsPlan(keep: keep, evict: evict, download: download);
}
