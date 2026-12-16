import 'package:collection/collection.dart';
import 'package:finamp/components/AlbumScreen/track_list_tile.dart';
import 'package:finamp/components/finamp_app_bar_back_button.dart';
import 'package:finamp/components/now_playing_bar.dart';
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/models/jellyfin_models.dart';
import 'package:finamp/models/music_models.dart';
import 'package:finamp/services/jellyfin_api_helper.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

/// P2 #17 — Audio-quality library views: Lossless / Hi-Res / 24-bit / 96 kHz+.
class AudioQualityScreen extends StatelessWidget {
  const AudioQualityScreen({super.key});

  static const routeName = "/audioquality";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Audio quality'),
        leading: const FinampAppBarBackButton(),
      ),
      body: const _AudioQualityBody(),
      bottomNavigationBar: const NowPlayingBar(),
    );
  }
}

enum _QualityMode { lossless, hiRes, bit24, khz96 }

const _losslessCodecs = {'flac', 'alac', 'wav', 'ape', 'aiff', 'tta', 'wv'};

bool _matches(BaseItemDto track, _QualityMode mode) {
  final m = track.mediaSources?.firstOrNull;
  if (m == null) return false;
  final audio = m.mediaStreams?.firstWhereOrNull((s) => s.type == 'Audio');
  if (audio == null) return false;
  switch (mode) {
    case _QualityMode.lossless:
      return _losslessCodecs.contains((audio.codec ?? '').toLowerCase());
    case _QualityMode.hiRes:
      return (audio.bitDepth ?? 16) > 16 || (audio.sampleRate ?? 44100) > 48000;
    case _QualityMode.bit24:
      return (audio.bitDepth ?? 0) >= 24;
    case _QualityMode.khz96:
      return (audio.sampleRate ?? 0) >= 96000;
  }
}

String _qualityLabel(_QualityMode mode) {
  switch (mode) {
    case _QualityMode.lossless:
      return 'Lossless';
    case _QualityMode.hiRes:
      return 'Hi-Res';
    case _QualityMode.bit24:
      return '24-bit';
    case _QualityMode.khz96:
      return '96 kHz+';
  }
}

class _AudioQualityBody extends StatefulWidget {
  const _AudioQualityBody();

  @override
  State<_AudioQualityBody> createState() => _AudioQualityBodyState();
}

class _AudioQualityBodyState extends State<_AudioQualityBody> {
  _QualityMode _mode = _QualityMode.lossless;
  late final Future<List<BaseItemDto>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<List<BaseItemDto>> _load() async {
    final api = GetIt.instance<JellyfinApiHelper>();
    final items = await api.getItems(
      includeItemTypes: "Audio",
      recursive: true,
      sortBy: "SortName",
      sortOrder: "Ascending",
      fields: "MediaSources",
      limit: 1000,
    );
    return items ?? [];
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
          return Center(child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not load library: ${snapshot.error}'),
          ));
        }
        final all = snapshot.data ?? const <BaseItemDto>[];
        final tracks = all.where((t) => _matches(t, _mode)).toList();
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final mode in _QualityMode.values)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(_qualityLabel(mode)),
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
                  '${tracks.length} of ${all.length} titles · ${_qualityLabel(_mode)}',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
              ),
            ),
            Expanded(
              child: tracks.isEmpty
                  ? Center(child: Text('No ${_qualityLabel(_mode)} titles found.'))
                  : ListView.builder(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: tracks.length,
                      itemBuilder: (context, index) => TrackListTile(
                        item: tracks[index],
                        index: index,
                        parentPlayable: PrecalculatedPlayable(
                          source: QueueItemSource.rawId(
                            type: QueueItemSourceType.unknown,
                            name: QueueItemSourceName(
                              type: QueueItemSourceNameType.preTranslated,
                              pretranslatedName: 'Audio quality — ${_qualityLabel(_mode)}',
                            ),
                            id: 'audio-quality-${_mode.name}',
                          ),
                          tracks: tracks,
                        ),
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}
