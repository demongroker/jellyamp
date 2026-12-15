import 'package:finamp/components/finamp_app_bar_back_button.dart';
import 'package:finamp/components/global_snackbar.dart';
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/services/downloads_service.dart';
import 'package:finamp/services/smart_downloads_planner.dart';
import 'package:finamp/services/smart_downloads_settings.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:get_it/get_it.dart';

/// P1 #12: Smart Downloads screen. Shows the plan computed from downloaded
/// albums (favourites are always kept; the rest are kept by most recent
/// activity inside keepCount and expire after expiryDays) and lets the user
/// remove the albums the plan marks for eviction.
class SmartDownloadsScreen extends ConsumerStatefulWidget {
  const SmartDownloadsScreen({super.key});

  static const routeName = "/smart-downloads";

  @override
  ConsumerState<SmartDownloadsScreen> createState() => _SmartDownloadsScreenState();
}

class _SmartDownloadsScreenState extends ConsumerState<SmartDownloadsScreen> {
  SmartDownloadsSettings _settings = const SmartDownloadsSettings();
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _settings = SmartDownloadsSettings.load();
  }

  DateTime? _parse(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
  }

  List<SmartDownloadsAlbum> _albums(List<DownloadStub> stubs) {
    final out = <SmartDownloadsAlbum>[];
    for (final stub in stubs) {
      final item = stub.baseItem;
      if (item == null) continue;
      out.add(
        SmartDownloadsAlbum(
          id: stub.id,
          isFavorite: item.userData?.isFavorite ?? false,
          addedAt: _parse(item.dateCreated),
          lastPlayedAt: _parse(item.userData?.lastPlayedDate),
          downloaded: true,
        ),
      );
    }
    return out;
  }

  Future<void> _evict(List<DownloadStub> stubs, Set<String> evictIds) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Remove expired downloads?"),
        content: Text("${evictIds.length} album(s) will be removed from this device. Files are deleted; nothing is touched on the server."),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text("Cancel")),
          FilledButton(onPressed: () => Navigator.of(context).pop(true), child: const Text("Remove")),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _busy = true);
    final downloadsService = GetIt.instance<DownloadsService>();
    var removed = 0;
    for (final stub in stubs) {
      if (!evictIds.contains(stub.id)) continue;
      try {
        await downloadsService.deleteDownload(stub: stub);
        removed++;
      } catch (_) {}
    }
    if (!mounted) return;
    setState(() => _busy = false);
    GlobalSnackbar.message((_) => "Removed $removed album(s)");
  }

  @override
  Widget build(BuildContext context) {
    final downloadsService = GetIt.instance<DownloadsService>();
    final stubs = ref.watch(downloadsService.userDownloadedItemsProvider(DownloadsScreenCategory.albums));
    final albums = _albums(stubs);
    final plan = planSmartDownloads(
      albums: albums,
      keepCount: _settings.keepCount,
      now: DateTime.now(),
      expiryDays: _settings.expiryDays,
    );
    final namesById = {for (final stub in stubs) stub.id: stub.baseItem?.name ?? stub.id};
    final evictNames = plan.evict.map((id) => namesById[id] ?? id).toList()..sort();

    return Scaffold(
      appBar: AppBar(title: const Text("Smart downloads"), leading: const FinampAppBarBackButton()),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            "Favourite albums are never removed. Other downloads are kept by most recent activity and expire after the chosen number of days.",
          ),
          const SizedBox(height: 16),
          Text("Keep ${_settings.keepCount} albums"),
          Slider(
            value: _settings.keepCount.toDouble(),
            min: 1,
            max: 20,
            divisions: 19,
            label: "${_settings.keepCount}",
            onChanged: _busy
                ? null
                : (v) {
                    setState(() {
                      _settings = _settings.copyWith(keepCount: v.round());
                      _settings.save();
                    });
                  },
          ),
          Text("Expire after ${_settings.expiryDays} days without play"),
          Slider(
            value: _settings.expiryDays.toDouble(),
            min: 7,
            max: 180,
            divisions: 173,
            label: "${_settings.expiryDays}",
            onChanged: _busy
                ? null
                : (v) {
                    setState(() {
                      _settings = _settings.copyWith(expiryDays: v.round());
                      _settings.save();
                    });
                  },
          ),
          const Divider(),
          Text("Downloaded albums: ${albums.length}", style: Theme.of(context).textTheme.titleMedium),
          Text("Favourites kept: ${albums.where((a) => a.isFavorite).length}"),
          Text("Kept in window: ${plan.keep.where((id) => !plan.evict.contains(id)).length}"),
          const SizedBox(height: 12),
          if (evictNames.isEmpty)
            const Text("Nothing to remove — every downloaded album is a favourite or still fresh.")
          else ...[
            Text("Marked for removal (${evictNames.length}):", style: Theme.of(context).textTheme.titleMedium),
            for (final name in evictNames) ListTile(dense: true, leading: const Icon(Icons.delete_outline), title: Text(name)),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: _busy ? null : () => _evict(stubs, plan.evict),
              icon: const Icon(Icons.auto_delete),
              label: Text(_busy ? "Removing…" : "Remove ${evictNames.length} album(s)"),
            ),
          ],
        ],
      ),
    );
  }
}
