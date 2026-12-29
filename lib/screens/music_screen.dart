import 'dart:async';

import 'package:finamp/components/HomeScreen/finamp_music_screen_header.dart';
import 'package:finamp/components/HomeScreen/home_screen_content.dart';
import 'package:finamp/components/MusicScreen/artist_type_selection_row.dart';
import 'package:finamp/components/MusicScreen/music_screen_tab_view.dart';
import 'package:finamp/components/MusicScreen/search_results_view.dart';
import 'package:finamp/components/MusicScreen/sort_and_filter_row.dart';
import 'package:finamp/components/global_snackbar.dart';
import 'package:finamp/components/now_playing_bar.dart';
import 'package:finamp/l10n/app_localizations.dart';
import 'package:finamp/models/finamp_models.dart';
import 'package:finamp/theme/jellyamp_theme.dart';
import 'package:finamp/models/music_models.dart';
import 'package:finamp/services/audio_service_helper.dart';
import 'package:finamp/services/finamp_settings_helper.dart';
import 'package:finamp/services/finamp_user_helper.dart';
import 'package:finamp/services/item_by_id_provider.dart';
import 'package:finamp/services/jellyfin_api_helper.dart';
import 'package:finamp/services/current_track_metadata_provider.dart';
import 'package:finamp/services/media_state_stream.dart';
import 'package:finamp/services/music_player_background_task.dart';
import 'package:finamp/components/HomeScreen/home_shuffle_view.dart';
import 'package:finamp/components/now_playing_bar.dart';
import 'package:finamp/services/music_providers.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tabler_icons/flutter_tabler_icons.dart';
import 'package:get_it/get_it.dart';
import 'package:logging/logging.dart';

import '../models/jellyfin_models.dart';

final _musicScreenLogger = Logger("MusicScreen");

class MusicScreen extends ConsumerStatefulWidget {
  const MusicScreen({super.key, this.singleTabConfig, this.initialTab, this.allowFilters});

  /// The initial tab type to show. Can also be provided as an argument in a named route
  final ContentType? initialTab;
  final bool Function(ItemFilter)? allowFilters;

  static const routeName = "/music";

  // Optional parameters for genre and tab filtering
  final HomeScreenSectionConfiguration? singleTabConfig;

  bool get showHeader => singleTabConfig == null;

  @override
  ConsumerState<MusicScreen> createState() => _MusicScreenState();
}

class _MusicScreenState extends ConsumerState<MusicScreen> with TickerProviderStateMixin {
  bool isSearching = false;
  TextEditingController textEditingController = TextEditingController();
  String? searchQuery;
  final Map<ContentType, MusicRefreshCallback> refreshMap = {};
  final Map<ContentType, SortAndFilterController> sortAndFilterControllerMap = {};

  TabController? _tabController;

  final _audioServiceHelper = GetIt.instance<AudioServiceHelper>();
  final _jellyfinApiHelper = GetIt.instance<JellyfinApiHelper>();

  QueueItemSource get musicScreenSource => QueueItemSource.rawId(
    type:
        ref.watch(finampSettingsProvider.onlyShowFavorites)
            ? QueueItemSourceType.favorites
            : QueueItemSourceType.allTracks,
    name: QueueItemSourceName(
      type:
          ref.watch(finampSettingsProvider.onlyShowFavorites)
              ? QueueItemSourceNameType.yourLikes
              : QueueItemSourceNameType.musicScreenTracks,
    ),
    id: "allTracks",
    library: currentLibraryPlaceholder.resolve2(ref),
  );

  void _stopSearching() {
    setState(() {
      textEditingController.clear();
      searchQuery = null;
      isSearching = false;
    });
  }

  /// Which bottom destination is active: Home, Library (any browsing tab) or Search.
  int _navIndex(List<ContentType> tabs, bool searching) {
    if (searching) return 1;
    final index = _tabController?.index ?? 0;
    if (index >= 0 && index < tabs.length && tabs[index] == ContentType.home) return 0;
    return 0;
  }

  /// Shuffle every song in the library right now — the one thing this bar is for.
  Future<void> _shuffleEverything() async {
    try {
      await _audioServiceHelper.shuffleAll(onlyShowFavorites: false);
    } catch (e) {
      GlobalSnackbar.error(e);
    }
  }

  void _onNavSelected(int destination, List<ContentType> tabs) {
    if (destination == 2) {
      // Action, not a place: the bar snaps back to where you were.
      _shuffleEverything();
      return;
    }
    if (destination == 1) {
      if (!isSearching) {
        setState(() {
          isSearching = true;
          final notHome = tabs.indexWhere((tab) => tab != ContentType.home);
          if (_tabController != null && notHome >= 0) _tabController!.index = notHome;
        });
      }
      return;
    }
    if (isSearching) _stopSearching();
    final target = destination == 0
        ? tabs.indexOf(ContentType.home)
        : tabs.indexWhere((tab) => tab != ContentType.home);
    if (_tabController != null && target >= 0) {
      setState(() {
        _tabController!.index = target;
      });
    }
  }

  void _tabIndexCallback() {
    // We have to rebuild, otherwise the Action Buttons
    // in the AppBar might not get the correct current tab
    setState(() {});
  }

  void _buildTabController() {
    _tabController?.removeListener(_tabIndexCallback);
    _tabController?.dispose();

    if (widget.singleTabConfig != null) {
      _tabController = TabController(length: 1, vsync: this, initialIndex: 0);
    } else {
      final tabs = ref
          .watch(finampSettingsProvider.tabOrder)
          .where((x) => x.isTab)
          .where((e) => ref.watch(finampSettingsProvider.select((value) => value.value?.showTabs[e])) ?? false);

      _tabController = TabController(
        length: tabs.length,
        vsync: this,
        initialIndex: widget.initialTab == null ? 0 : tabs.toList().indexOf(widget.initialTab!),
      );
    }

    _tabController!.addListener(_tabIndexCallback);
  }

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    _tabController?.dispose();
    textEditingController.dispose();
    super.dispose();
  }

  FloatingActionButton? getFloatingActionButton(List<ContentType> sortedTabs) {
    // On phones Shuffle lives in the bottom bar, so the floating button only
    // repeated it (and covered the last row of the list).
    if (MediaQuery.widthOf(context) < 700) return null;
    final currentTab = sortedTabs.elementAt(_tabController!.index);
    // Show the floating action button only on the albums, artists, generes and tracks tab.
    if (_tabController!.index == sortedTabs.indexOf(ContentType.tracks)) {
      return FloatingActionButton(
        tooltip: AppLocalizations.of(context)!.shuffleAll,
        onPressed: () async {
          try {
            final config = sortAndFilterControllerMap[currentTab]!.resolveConfig();
            BaseItemDto? genreFilter;
            if (config.genreFilter != null) {
              genreFilter = await ref.read(itemByIdProvider(config.genreFilter!.id).future);
            }
            await _audioServiceHelper.shuffleAll(
              onlyShowFavorites: config.filters.any((filter) => filter.type == ItemFilterType.isFavorite),
              genreFilter: genreFilter,
            );
          } catch (e) {
            GlobalSnackbar.error(e);
          }
        },
        child: const Icon(TablerIcons.arrows_shuffle),
      );
    } else if ([ContentType.genericArtists, ContentType.albums, ContentType.genres].contains(currentTab)) {
      return FloatingActionButton(
        tooltip: AppLocalizations.of(context)!.startMix,
        onPressed: () async {
          try {
            switch (currentTab) {
              // TODO should this distinguish between artist types somehow?
              case _ when currentTab.isArtist:
                if (_jellyfinApiHelper.selectedMixArtists.isEmpty) {
                  GlobalSnackbar.message((scaffold) => AppLocalizations.of(context)!.startMixNoTracksArtist);
                } else {
                  await _audioServiceHelper.startInstantMixForArtists(_jellyfinApiHelper.selectedMixArtists);
                  _jellyfinApiHelper.clearArtistMixBuilderList();
                }
                break;
              case ContentType.albums:
                if (_jellyfinApiHelper.selectedMixAlbums.isEmpty) {
                  GlobalSnackbar.message((scaffold) => AppLocalizations.of(context)!.startMixNoTracksAlbum);
                } else {
                  await _audioServiceHelper.startInstantMixForAlbums(_jellyfinApiHelper.selectedMixAlbums);
                }
                break;
              case ContentType.genres:
                if (_jellyfinApiHelper.selectedMixGenres.isEmpty) {
                  GlobalSnackbar.message((scaffold) => AppLocalizations.of(context)!.startMixNoTracksGenre);
                } else {
                  await _audioServiceHelper.startInstantMixForGenres(_jellyfinApiHelper.selectedMixGenres);
                }
                break;
              default:
            }
          } catch (e) {
            GlobalSnackbar.error(e);
          }
        },
        child: const Icon(TablerIcons.category_2),
      );
    } else {
      return null;
    }
  }

  void refreshTab(ContentType tabType) {
    refreshMap[tabType]?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (_tabController == null) {
      _buildTabController();
    }
    ref.watch(FinampUserHelper.finampCurrentUserProvider);
    // Get the filtered tab or the tabs from the user's tab order,
    // and filter them to only include enabled tabs
    final sortedTabs =
        widget.singleTabConfig != null
            ? [
              switch (widget.singleTabConfig!.base) {
                QueuesHomeSection() => ContentType.home,
                TabsHomeSection tabSection => tabSection.contentType,
                CollectionHomeSection() => ContentType.mixed,
              },
            ]
            : ref
                .watch(finampSettingsProvider.tabOrder)
                .where((e) => ref.watch(finampSettingsProvider.showTabs(e)) ?? false);

    if (sortedTabs.length != _tabController?.length) {
      _musicScreenLogger.info(
        "Rebuilding MusicScreen tab controller (${sortedTabs.length} != ${_tabController?.length})",
      );
      _buildTabController();
    }

    if (sortedTabs.isEmpty) {
      FinampSetters.setShowTabs(ContentType.home, true);
      // This widget should rebuild with an enabled tab on the next frame, just return empty for now.
      return SizedBox.shrink();
    }

    refreshMap[sortedTabs.elementAt(_tabController!.index)] = MusicRefreshCallback();

    final density = ref.watch(finampSettingsProvider.libraryDensity);
    final baseTheme = Theme.of(context);
    return Theme(
      data: baseTheme.copyWith(
        visualDensity: jellyAmpLibraryDensity(density),
        listTileTheme: density == LibraryDensity.comfortable
            ? null
            : (baseTheme.listTileTheme ?? const ListTileThemeData()).copyWith(
                minVerticalPadding: density == LibraryDensity.ultraCompact ? 0 : 4,
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
              ),
      ),
      child: PopScope(
      canPop: !isSearching,
      onPopInvokedWithResult: (popped, result) {
        if (isSearching) {
          _stopSearching();
        }
      },
      child: Scaffold(
        extendBody: true,
        appBar: FinampMusicScreenHeader(
          singleTabConfig: widget.singleTabConfig,
          sortedTabs: sortedTabs.toList(),
          tabController: _tabController,
          onSearch:
              () => setState(() {
                isSearching = true;
                if (_tabController != null &&
                    !_tabController!.indexIsChanging &&
                    sortedTabs.elementAt(_tabController!.index) == ContentType.home) {
                  // we can't search on the home tab yet
                  _tabController!.index = sortedTabs.toList().indexWhere(
                    (ContentType tabType) => tabType != ContentType.home,
                  );
                }
              }),
          onStopSearch: _stopSearching,
          onUpdateSearchQuery: (value) {
            setState(() {
              searchQuery = value;
            });
          },
          refreshTab: () => refreshTab(sortedTabs.elementAt(_tabController!.index)),
          textEditingController: textEditingController,
          isSearching: isSearching,
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Phone navigation: three destinations instead of a tab strip plus a menu
            // button. Wide layouts keep the rail, so this only shows on narrow screens.
            // The mini player always sits above the bar, never underneath it.
            NowPlayingBar(),
            if (MediaQuery.sizeOf(context).width < 700)
              Semantics(
                container: true,
                explicitChildNodes: true,
                label: 'Main navigation',
                child: NavigationBar(
                  height: 64,
                  selectedIndex: _navIndex(sortedTabs.toList(), isSearching),
                  onDestinationSelected: (index) => _onNavSelected(index, sortedTabs.toList()),
                  // Search and Shuffle are what this library is actually used for, so they
                  // are the two thumb-reachable actions. Library browsing stays in the header.
                  destinations: const [
                    NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(Icons.home),
                      label: 'Home',
                    ),
                    NavigationDestination(icon: Icon(Icons.search), label: 'Search'),
                    NavigationDestination(
                      icon: Icon(TablerIcons.arrows_shuffle),
                      label: 'Shuffle',
                    ),
                  ],
                ),
              ),
          ],
        ),
        floatingActionButton: Padding(
          padding: EdgeInsets.only(right: ref.watch(finampSettingsProvider.showFastScroller) ? 24.0 : 8.0),
          child: getFloatingActionButton(sortedTabs.toList()),
        ),
        body: Builder(
          builder: (context) {
            if (isSearching && (searchQuery?.isNotEmpty ?? false)) {
              return SearchResultsView(query: searchQuery!);
            }
            final child = TabBarView(
              controller: _tabController,
              physics:
                  ref.watch(finampSettingsProvider.disableGesture) || MediaQuery.disableAnimationsOf(context)
                      ? const NeverScrollableScrollPhysics()
                      : widget.singleTabConfig != null
                      ? NeverScrollableScrollPhysics()
                      : AlwaysScrollableScrollPhysics(),
              dragStartBehavior: DragStartBehavior.down,
              children:
                  sortedTabs.map((tabType) {
                    if (tabType == ContentType.home && widget.singleTabConfig == null) {
                      return Consumer(builder: (context, ref, _) {
                        final media = ref.watch(mediaStateProvider);
                        final track = ref.watch(currentTrackProvider).valueOrNull;
                        final base = track?.baseItem;
                        NowPlaying? nowPlaying;
                        if (base != null || media?.mediaItem != null) {
                          nowPlaying = NowPlaying(
                            title: base?.name ?? media.mediaItem?.title ?? "",
                            artist: base?.albumArtist ?? media.mediaItem?.artist,
                            imageUrl: base == null
                                ? null
                                : GetIt.instance<JellyfinApiHelper>()
                                    .getImageUrl(item: base)
                                    ?.toString(),
                            isPlaying: media.playbackState.playing,
                            position: Duration(
                                milliseconds:
                                    media.playbackState.position.inMilliseconds),
                            duration: media.mediaItem?.duration,
                          );
                        }
                        final handler =
                            GetIt.instance<MusicPlayerBackgroundTask>();
                        return HomeScreenContent(
                          refresh: refreshMap[tabType],
                          libraries: const ['Favorites', 'Albums', 'Artists'],
                          nowPlaying: nowPlaying,
                          onNowPlayingTap: () => NowPlayingBar.openPlayerScreen(),
                          onTogglePlayPause: () =>
                              unawaited(handler.togglePlayback()),
                          onSearch: () => setState(() {
                            isSearching = true;
                            if (_tabController != null &&
                                !_tabController!.indexIsChanging &&
                                sortedTabs.elementAt(_tabController!.index) ==
                                    ContentType.home) {
                              // we can't search on the home tab yet
                              _tabController!.index = sortedTabs.toList().indexWhere(
                                    (ContentType tabType) =>
                                        tabType != ContentType.home,
                                  );
                            }
                          }),
                          onBrowse: () => setState(() {
                            if (_tabController != null) {
                              _tabController!.index = sortedTabs.toList().indexWhere(
                                    (ContentType tabType) =>
                                        tabType != ContentType.home,
                                  );
                            }
                          }),
                        );
                      });
                    }
                    final contentTabType =
                        tabType == ContentType.genericArtists
                            ? ref.watch(finampSettingsProvider.defaultArtistType).tabType
                            : tabType;
                    sortAndFilterControllerMap[contentTabType] ??=
                        widget.singleTabConfig != null
                            ? SortAndFilterController(
                              startingConfig: widget.singleTabConfig!.sortConfig,
                              contentType: contentTabType,
                            )
                            : SortAndFilterController.trackSettings(contentTabType);

                    FinampDisplayable? displayable;
                    if (widget.singleTabConfig != null) {
                      displayable = ref.watch(resolveSectionProvider(widget.singleTabConfig!)).value;
                      // TODO precache resolved sections?  Or remove baked in item somehow?  Or save items into home screen settings?
                      if (displayable == null) {
                        return SizedBox.shrink();
                      }
                      if (displayable is FinampSortable) {
                        displayable = displayable.copyWith(
                          ref
                              .watch(resolveSortProvider(sortAndFilterControllerMap[contentTabType]!))
                              .copyWithSearch(searchQuery),
                        );
                      }
                    } else {
                      displayable = MusicScreenPlayable(
                        tab: contentTabType,
                        library: currentLibraryPlaceholder,
                        source: musicScreenSource,
                        sortConfig: ref
                            .watch(resolveSortProvider(sortAndFilterControllerMap[contentTabType]!))
                            .copyWithSearch(searchQuery),
                      );
                    }

                    return Column(
                      children: [
                        if (displayable is FinampSortable)
                          SortAndFilterRow(
                            tabType: contentTabType,
                            controller: sortAndFilterControllerMap[contentTabType]!,
                            allowFilters: widget.allowFilters,
                          ),
                        ArtistTypeSelectionRow(
                          tabType: tabType,
                          defaultArtistType: ref.watch(finampSettingsProvider.defaultArtistType),
                          refreshTab: refreshTab,
                          singleTabConfig: widget.singleTabConfig,
                        ),
                        Expanded(
                          // Prevent track highlight background from showing on header
                          child: Material(
                            child: MusicScreenTabView(
                              refresh: refreshMap[tabType],
                              allowTrackGestures: widget.singleTabConfig != null,
                              displayable: displayable,
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
            );

            // JAMP-003: no permanent rail on phone widths. The home shell uses
            // the full width; its useful destinations live in the top-bar menu.
            return child;
          },
        ),
      ),
    ),
    );
  }
}
