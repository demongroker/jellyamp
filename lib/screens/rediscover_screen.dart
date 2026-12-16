import 'package:finamp/components/AlbumScreen/track_list_tile.dart';
import 'package:finamp/components/finamp_app_bar_back_button.dart';
import 'package:finamp/components/now_playing_bar.dart';
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/models/jellyfin_models.dart';
import 'package:finamp/models/music_models.dart';
import 'package:finamp/services/jellyfin_api_helper.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

/// P2 #16 — Rediscover / Forgotten Music.
/// Three server-backed shelves: never played, favourites not played recently
/// (oldest play first), and played-but-not-recently.
class RediscoverScreen extends StatelessWidget {
  const RediscoverScreen({super.key});

  static const routeName = "/rediscover";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Rediscover'),
        leading: const FinampAppBarBackButton(),
      ),
      body: const _RediscoverBody(),
      bottomNavigationBar: const NowPlayingBar(),
    );
  }
}

class _RediscoverShelf {
  const _RediscoverShelf(this.title, this.filters, this.sortBy, this.isFavorite);
  final String title;
  final String filters;
  final String sortBy;
  final bool? isFavorite;
}

const _shelves = [
  _RediscoverShelf('Never played', 'IsUnplayed', 'SortName', null),
  _RediscoverShelf('Favourites not played recently', 'IsFavorite', 'DatePlayed', true),
  _RediscoverShelf('Not played in a long time', 'IsPlayed', 'DatePlayed', null),
];

class _RediscoverBody extends StatefulWidget {
  const _RediscoverBody();

  @override
  State<_RediscoverBody> createState() => _RediscoverBodyState();
}

class _RediscoverBodyState extends State<_RediscoverBody> {
  final Map<int, Future<List<BaseItemDto>>> _futures = {};

  @override
  void initState() {
    super.initState();
    for (var i = 0; i < _shelves.length; i++) {
      _futures[i] = _load(_shelves[i]);
    }
  }

  Future<List<BaseItemDto>> _load(_RediscoverShelf shelf) async {
    final api = GetIt.instance<JellyfinApiHelper>();
    final items = await api.getItems(
      includeItemTypes: "Audio",
      recursive: true,
      filters: shelf.filters,
      isFavorite: shelf.isFavorite,
      sortBy: shelf.sortBy,
      sortOrder: "Ascending",
      fields: "MediaSources",
      limit: 25,
    );
    return items ?? [];
  }

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: _shelves.length,
      itemBuilder: (context, index) {
        final shelf = _shelves[index];
        return FutureBuilder<List<BaseItemDto>>(
          future: _futures[index],
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            final tracks = snapshot.data ?? const <BaseItemDto>[];
            if (tracks.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                  child: Text(
                    shelf.title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                ...tracks.indexed.map((entry) {
                  final (i, track) = entry;
                  return TrackListTile(
                    key: ValueKey('${shelf.title}-${track.id}'),
                    item: track,
                    index: i,
                    parentPlayable: PrecalculatedPlayable(
                      source: QueueItemSource.rawId(
                        type: QueueItemSourceType.unknown,
                        name: QueueItemSourceName(
                          type: QueueItemSourceNameType.preTranslated,
                          pretranslatedName: shelf.title,
                        ),
                        id: 'rediscover-${shelf.sortBy}-$i',
                      ),
                      tracks: tracks,
                    ),
                  );
                }),
              ],
            );
          },
        );
      },
    );
  }
}
