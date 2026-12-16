import 'package:collection/collection.dart';
import 'package:finamp/components/finamp_app_bar_back_button.dart';
import 'package:finamp/components/now_playing_bar.dart';
import 'package:finamp/models/jellyfin_models.dart';
import 'package:finamp/services/jellyfin_api_helper.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

/// P2 #22 — Library health: missing artwork / unknown year / duplicate albums.
class LibraryHealthScreen extends StatelessWidget {
  const LibraryHealthScreen({super.key});

  static const routeName = "/libraryhealth";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Library health'),
        leading: const FinampAppBarBackButton(),
      ),
      body: const _LibraryHealthBody(),
      bottomNavigationBar: const NowPlayingBar(),
    );
  }
}

enum _HealthMode { missingArt, unknownYear, duplicates }

class _LibraryHealthBody extends StatefulWidget {
  const _LibraryHealthBody();

  @override
  State<_LibraryHealthBody> createState() => _LibraryHealthBodyState();
}

class _LibraryHealthBodyState extends State<_LibraryHealthBody> {
  _HealthMode _mode = _HealthMode.missingArt;
  late final Future<List<BaseItemDto>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<BaseItemDto>> _load() async {
    final api = GetIt.instance<JellyfinApiHelper>();
    final items = await api.getItems(
      includeItemTypes: "MusicAlbum",
      recursive: true,
      sortBy: "SortName",
      sortOrder: "Ascending",
      fields: "ChildCount,Genres",
      limit: 2000,
    );
    return items ?? [];
  }

  String _label(_HealthMode m) {
    switch (m) {
      case _HealthMode.missingArt:
        return 'Missing artwork';
      case _HealthMode.unknownYear:
        return 'Unknown year';
      case _HealthMode.duplicates:
        return 'Duplicate names';
    }
  }

  List<BaseItemDto> _filter(List<BaseItemDto> all, _HealthMode m) {
    switch (m) {
      case _HealthMode.missingArt:
        return all.where((a) => !a.hasOwnImage).toList();
      case _HealthMode.unknownYear:
        return all
            .where((a) => a.productionYear == null || a.productionYear == 0)
            .toList();
      case _HealthMode.duplicates:
        final counts = <String, int>{};
        for (final a in all) {
          final key = (a.name ?? '').trim().toLowerCase();
          counts[key] = (counts[key] ?? 0) + 1;
        }
        return all
            .where((a) => (counts[(a.name ?? '').trim().toLowerCase()] ?? 0) > 1)
            .toList();
    }
  }

  String _subtitle(BaseItemDto album) {
    final artist = album.albumArtist ?? album.artists?.join(', ') ?? '';
    final year = album.productionYear?.toString() ?? 'Unknown year';
    final tracks = album.childCount != null ? ' · ${album.childCount} tracks' : '';
    return [if (artist.isNotEmpty) artist, year, tracks.trim().replaceFirst('· ', '')]
        .where((s) => s.isNotEmpty)
        .join(' · ')
        .replaceAll(' ·  · ', ' · ');
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<BaseItemDto>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Could not load library: ${snapshot.error}'),
            ),
          );
        }
        final all = snapshot.data ?? const <BaseItemDto>[];
        final items = _filter(all, _mode);
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final mode in _HealthMode.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text('${_label(mode)} (${_filter(all, mode).length})'),
                          selected: mode == _mode,
                          onSelected: (_) => setState(() => _mode = mode),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  '${items.length} of ${all.length} albums · ${_label(_mode)}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(child: Text('No ${_label(_mode).toLowerCase()} issues. 🎉'))
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final a = items[index];
                        return ListTile(
                          leading: const Icon(Icons.album_outlined),
                          title: Text(a.name ?? 'Untitled'),
                          subtitle: Text(_subtitle(a)),
                        );
                      },
                    ),
            ),
          ],
        );
      },
    );
  }
}
