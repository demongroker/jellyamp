# Changelog

All notable changes to Jellyamp are documented here, grouped by
**Added / Changed / Fixed / Security**, following [Keep a Changelog](https://keepachangelog.com/).
Tags are semver (`vX.Y.Z`) — the in-app update checker parses them.

## [Unreleased]

## [1.2.43] — 2026-12-29

### Changed
- **New logo**: j-wave mark (white J + sky-blue wave) for launcher, adaptive icon,
  monochrome layer, splash and in-app icon; near-black #0A0A0A background.
- **AMOLED containers flattened** to #0A0A0A (now-playing card no longer reads ~#141416).

## [1.2.42] — 2026-12-29

### Changed
- **One accent, calmer home**: the purple→pink→orange Shuffle All block is now a
  compact `Shuffle all` pill on the theme accent; 16 dp radius scale.
- **AMOLED by default** for fresh installs, and the AMOLED scheme now blacks out the
  container levels too (not just page/surface).
- **Offline banner pushes content down** instead of floating over the header title.

## [1.2.41] — 2026-12-29

### Added
- **Offline mode** switch at the top of the More (3-dot) menu, with the same
  behaviour as the Settings switch (pauses auto-offline, keeps the queue-reload
  prompt).

## [1.2.40] — 2026-12-29

### Fixed
- **Screen reader**: the "Library views" and "Main navigation" labels are now
  explicit semantics containers with `explicitChildNodes`, so they stay separate
  nodes instead of merging into the screen's root node.

## [1.2.39] — 2026-12-29

### Fixed
- **Home shelves**: the real failure cause now shows under a failed shelf
  ("Server unreachable — Cloudflare tunnel is down (1033)", timeout, expired
  sign-in, or "Server error — HTTP n"), with a **Retry all** action that refetches
  every configured section.
- **Download-interrupted snackbar**: the short foreground message is chosen from
  the live app lifecycle, so the long background wording only appears when the app
  is actually in the background.

### Changed
- **Screen reader**: the top tab strip is announced as "Library views" and the
  bottom bar as "Main navigation", so the two Home tabs are distinguishable.

## [1.2.38] — 2026-12-16

### Added
- **Library health** screen (Home menu → Library health): audits albums for
  missing artwork, unknown year, and duplicate album names, with counts per
  category and a matching album list.

## [1.2.37] — 2026-12-16

### Added
- **Audio quality** library views (Home menu → Audio quality): filter chips for
  Lossless (flac/alac/wav/ape/aiff/tta/wv), Hi-Res (>16-bit or >48 kHz),
  24-bit, and 96 kHz+, reading `MediaSources` from the server; tapping a title
  plays the filtered list.

## [1.2.36] — 2026-12-16

### Added
- **Rediscover** screen (Home menu → Rediscover): three server-backed shelves —
  Never played, Favourites not played recently, Not played in a long time —
  using Jellyfin `IsUnplayed` / `IsFavorite` / `IsPlayed` filters sorted by
  `SortName` / `DatePlayed`; tapping a track plays the shelf queue.

## [1.2.35] — 2026-12-15

### Added
- Tracks-tab selection bar: bulk **Add to playlist** opens the existing
  multi-item playlist actions menu (existing playlist, new playlist, favourites)
  with every selected track.

## [1.2.34] — 2026-12-15

### Added
- Tracks-tab selection bar: bulk **Download** enqueues every selected track via
  the existing DownloadsService.addDownload path, using the same download
  profile/location as the single-item download dialog.

## [1.2.33] — 2026-12-15

### Added
- Tracks-tab selection bar: bulk **Add to favorites** (heart) sets every selected
  track to favourite through the existing IsFavorite notifier (server sync,
  offline guard and playback-state refresh stay in one place).

## [1.2.32] — 2026-12-15

### Added
- Smart downloads screen (Downloads → ✨): computes a keep/expire plan from
  downloaded albums — favourites are never removed, the rest are kept by most
  recent added/played activity, and albums idle longer than the expiry window
  are marked for removal. Keep-count and expiry-days persist via Hive
  (`SmartDownloads` box); preview list and confirmed removal use the existing
  DownloadsService.deleteDownload.

## [1.2.31] — 2026-12-15

### Added
- Tracks tab multi-select: long-press a track to enter selection mode; tap toggles,
  selected rows tint with a check icon, contextual bar shows count with Clear,
  Select all (loaded pages) and Add to queue. Backed by pure `SelectionModel`
  (toggle, anchor, range, select-all, retain-visible, clear) with unit tests.


## [1.2.30] - 2026-12-15

### Added
- **Remembered scroll position**: each top-level library tab restores its scroll
  offset on the next launch (debounced save while scrolling, flush on dispose).
  Resetting tab settings clears the saved offsets.


## [1.2.29] - 2026-12-15

### Added
- **Settings search**: a search field at the top of Settings filters the list as
  you type, matching page titles and keywords (e.g. "density", "transcode",
  "offline", "font", "certificate"). Multiple words are AND-ed.


## [1.2.28] - 2026-12-15

### Added
- **Remembered sort and filters**: each library tab now restores its sort order
  and active filters (favorite, downloaded, played, genre, artist, starts-with,
  search term) on the next app launch. Resetting tab settings clears the saved state.


## [1.2.27] - 2026-12-15

### Added
- **Library density setting** (Settings → Layout → Library density): Comfortable
  (default), Compact, or Ultra-compact. It tightens list density, tile padding and
  row spacing in the library and search lists without changing the player screen or
  your text size.


## [1.2.26] - 2026-12-15

### Added
- **Search works offline.** With Offline Mode on — or when the server cannot be
  reached — the search bar now searches your downloaded library (artists, albums,
  tracks, playlists) instead of failing with a network error. All the power-user
  filters still apply (`artist:`, `album:`, `track:`, `playlist:`, `year:`,
  `genre:`, `codec:`, `bit:`, `downloaded:true`). Genres are left out while
  offline because genre pages need the server.

## [1.2.25] - 2026-12-08

### Changed
- **Fewer buttons on the phone.** The header search icon is gone (the bottom bar has
  Search), the floating Shuffle button is gone (same reason, and it covered the last row),
  and the title no longer pretends to open a menu that does not exist on this screen.

## [1.2.24] - 2026-12-08

### Changed
- **Lyrics now fill the screen.** Opening lyrics hides the app bar and the transport
  controls and goes edge-to-edge; a ⌄ chip closes the page and the expand icon brings the
  player back. The current line sits centred with the album prelude shrunk to fit.
- **Karaoke highlighting on every synced line.** Lines that arrive without word timings
  are now split into per-word timings from their own duration, and each word fills
  letter-by-letter as it is sung, in the accent colour with a soft glow — so plain LRC
  files animate like the word-synced ones instead of snapping on line by line.

## [1.2.23] - 2026-12-08

### Changed
- **The bottom bar is now Home · Search · Shuffle.** Search and Shuffle are the two things
  you actually reach for, so they get thumb space; Shuffle starts a shuffled queue of the
  whole library in one tap and the bar stays where it was. Album/artist browsing is still
  in the header tabs.

## [1.2.22] - 2026-12-08

### Changed
- **Phone navigation is three tabs: Home · Library · Search.** The library browsing tabs
  (albums, artists, songs, playlists) now live behind one bottom destination, and one tap
  on Search opens the search field instead of hunting for it in a header. Wide screens
  keep the side rail.

## [1.2.21] - 2026-12-08

### Changed
- **New launcher icon.** The app now wears its own mark — the teal-to-green Jellyamp bars —
  instead of the old Finamp artwork, with a matching adaptive icon (gradient background,
  bar foreground, monochrome layer for themed icons) and a matching splash screen.
- **The app names itself Jellyamp everywhere.** Every translated string, tagline and
  description that still said "Finamp" now says "Jellyamp". Upstream credit stays in the
  README and licence, where it belongs.

## [1.2.20] - 2026-12-08

### Fixed
- **The playback time could freeze while music kept playing.** One exception while
  translating a player event into the app's playback state cancelled that event
  subscription for the rest of the session: the position readout, progress slider and
  media notification froze at the last value, and synced lyrics drifted ahead because
  they read the real player clock. Event handling is now isolated — a failed event is
  logged and the next one still updates the UI.

## [1.2.19] - 2026-12-04

### Changed
- **The whole app now uses the cosmic palette.** The theme was seeded from the old gold brand colour,
  which Material turned into purple-to-orange across the UI. It is now seeded from cosmic violet, with
  void/indigo surfaces and crimson as the tertiary accent — so the app matches its launcher icon.
  Accent-from-artwork remains available as a setting for anyone who prefers album-driven colour.

## [1.2.18] - 2026-12-04

### Changed
- **Launcher icon moved to the cosmic house palette.** Deep void base, indigo–violet nebula and a
  luminous violet jelly bell; monochrome layer and legacy mipmaps regenerated to match.

## [1.2.17] - 2026-12-04

### Changed
- **Cosmic launcher icon.** The adaptive icon is a nebula background layer with a glowing
  jelly-bell-and-equaliser foreground, a monochrome layer for Android 13 themed icons, and legacy
  mipmaps regenerated at every density.
- **Redesigned lyrics page.** Blurred album art sits behind the lyrics, the active line is bold and
  slightly larger, and neighbouring lines are dimmed instead of flat grey. Scrolling, tap-to-seek and
  cue highlighting are unchanged.

## [1.2.9] - 2026-11-22

### Changed
- **The shared APK is now named after the build.** The local download server and the share sheet
  used to hardcode `Jellyamp.apk`, so a second install or a partially downloaded file could
  overwrite or be mistaken for another build. The copy is now named from the installed package
  (version included) via `package_info_plus`, and both the HTTP `Content-Disposition` header and
  the share-sheet file name follow it.
- **Stale copies are cleaned up.** Each share leaves its own copy in the `jellyamp_share` cache
  directory, which the OS can reclaim but rarely does; older `Jellyamp-*.apk` copies are now
  deleted when a new one is prepared.

## [1.2.8] - 2026-11-20

### Changed
- **Cards read as panels on AMOLED.** The navy card token moved `#1B2740` → `#22314F` and
  `cardTheme` now draws a **1 dp `scheme.outline` edge** (`#2A3A57` in dark), so a card is no
  longer the same near-black as the page behind it. Dark cards explicitly use the card token;
  light keeps its derived surface tone.
- **Danger red `#F85149` → `#FF7469`.** The lighter card dropped refusal text to 3.87:1; it is
  now 4.91:1. Measured pairs on the new card: body 11.00:1, muted 6.33:1, gold 6.16:1,
  success 5.10:1, warning 5.13:1.
- Light mode unchanged: primary stays the darkened gold `#7A5F14` (6.04:1 on white).

## [1.2.7] - 2026-11-20

### Changed
- **Navy + gold house brand.** JellyAmp now shares one identity with Hermes, VideoDroid and
  Vela. Both curated `ColorScheme`s were rewritten to the shared tokens: dark is navy
  `#0B1220` base / `#111A2B` surface / `#1B2740` cards with gold `#D4AF37`; light is white
  surfaces with a **darkened gold** `#7A5F14` primary, because full gold fails contrast on
  white. Glass chrome, the now-playing bar, the home header and quick-action buttons were
  repointed from the old charcoal hexes to the navy ones so nothing is left half-migrated.
- **Android now uses the curated brand too.** `getColorScheme` used to force the *ember*
  orange preset on Android, so the curated scheme only ever appeared on iOS — the brand
  never matched on the owner's phone. Ember is still selectable as a custom accent, and a
  user-picked accent still wins over the brand.
- Brand constants renamed `ice*` → `brand*` (`brandPrimaryColor`, `brandBgColor`,
  `brandSurfaceColor`, `brandHighlightColor`); all usages updated. Default accent for new
  installs is gold; **existing users keep their stored accent**.

### Not in this release
- The playback-transparency panel (codec, bitrate, transcode reason) is still to come.
- No device install or screenshot verification yet — palette and contrast are untested on a phone.

## [1.2.6] - 2026-11-13

### Added
- **Duplicate artists and albums are merged in search.** Jellyfin happily returns two
  `MusicArtist` rows for one band (one with artwork, one with a plain disc) and two
  `MusicAlbum` rows under the same title. Search now folds them: artists group by a normalised
  name (case, spacing, punctuation, diacritics, a leading "The ", and `&`/`+` vs "and"), and the
  entry **with artwork wins** so the row looks like the artist the user knows; the other ids are
  attached to it.
- **Same-title albums that are genuinely different stay separate but become distinguishable.**
  Two albums merge only when the artist and title match *and* at least half of their combined
  track titles overlap (Jaccard ≥ 0.5, so a 4-track reissue sharing one song with an 11-track
  album is not the same release). Otherwise both rows are kept and labelled
  `1989 · 11 tracks · On device` / `2008 · 4 tracks · Server`. Track lists are fetched only for
  titles that appear more than once, so the extra work is bounded by actual duplicates.
- Downloads are untouched by the fold: playback still resolves the downloaded file for any track
  that is downloaded (downloads are keyed by server id), and downloaded tracks keep their SD badge.

## [1.2.5] - 2026-11-13

### Security
- **`MediaItemContentProvider` no longer reads or fetches anything it is asked to.** The provider is
  exported, so any app on the phone could make it open an app-private file or fetch an arbitrary URL
  from Jellyamp's network identity. A local path must now resolve inside an allowed media directory
  (`files/images`, `files/downloads`, `cache/images`, the app's external `images`/`downloads`), and a
  remote URL must be `https` unless the host is an explicit private/loopback literal for a LAN
  Jellyfin; remote reads are capped at 16 MB with connect/read timeouts.

### Added
- **At sea / low-data mode** (Downloads settings): one switch that sets Opus 128 kbps (AAC on iOS) and
  a 90 s buffer, and puts your previous codec/bitrate/buffer back when switched off.
- **Resumable, stall-tolerant downloads** for the in-app APK update and for sharing an original audio
  file: bytes land in a `.part` file, a retry resumes with an HTTP `Range` request instead of
  restarting, and a stream that stops sending bytes aborts after 30 s instead of hanging on
  "Downloading… 43 %" forever. A server that ignores `Range` restarts the file cleanly, and a failed
  checksum deletes the partial file so it can never be resumed from.

### Changed
- **CI now gates on `flutter analyze` and the `benchmark/regression_*` suite** before building the
  APK, so a release cannot ship on a red test. The decoded keystore and `key.properties` are removed
  with `if: always()`, and the build fails if they survive.
- **Jellyfin hosts are injected at build time** from the `NSC_HOSTS` CI secret (or a gitignored
  `android/nsc-hosts.local`) instead of being committed; the checked-in network-security-config
  contains loopback only.

### Fixed
- The `regression_auth_persistence` test asserted that the token was still absent after
  `setAuthHeader()`, but that call hydrates from secure storage on purpose (a background isolate would
  otherwise send an empty `Token` and 401). The test now asserts the real contract: the header carries
  the vaulted token.

## [1.2.3] - 2026-10-18

### Fixed
- **Library requests failed right after login over plain http.** Logging in
  worked, then every library GET returned "Could not fetch the response for
  GET" / "Error loading items" / "Connection interrupted, pausing downloads".
  The access token is stored in secure storage and blanked in Isar by design;
  the foreground isolate keeps it cached in memory, but the background request
  isolate started with an empty cache and read the blanked record, so it built
  an `Authorization` header with no `Token` and every request 401'd.
  `setAuthHeader()` now hydrates tokens from secure storage first, and the
  worker isolate re-runs it when the current user changes.

## [1.2.2] - 2026-10-17
### Fixed
- **Updater**: installing in-app now requires a published SHA-256. A release
  with no checksum line is refused with a clear message instead of installing
  unverified; the mismatch block is unchanged.
- **Release workflow**: branch pushes can no longer target a `v*` release —
  only tag pushes create/publish one. `contents: write` is scoped to the
  tag-only release jobs, so build jobs run read-only.
- **Desktop assets**: Windows `.msix`/`.zip` now get matching `.sha256` files
  on tag builds, and the release body always carries the `SHA-256:` line the
  in-app updater parses.
- **Version string**: app reports 1.2.2, so the updater stops offering the
  already-installed build.

## [1.2.1] - 2026-10-17
### Changed
- **Branding**: desktop outputs and Linux bundle files renamed `finamp` →
  `jellyamp` — asset names `jellyamp-v<version>-linux-<arch>.tar.gz`,
  `Jellyamp-v<version>-Windows.msix/.zip`, plus the `.desktop` file and the
  metainfo id. Finamp credit and the MPL-2.0 licence are unchanged.
- v1.2.0 release `target_commitish` corrected to `features/jellyamp-1.1`.

## [1.2.0] - 2026-10-16
### Added
- **CI**: every APK build now publishes a matching `<apk>.sha256` alongside the
  APK (workflow artifact and draft release), so a build's checksum always ships
  with it.
- **CI**: healthcheck/test workflow pinned to Flutter **3.44.9** (same as the APK
  build) so formatting and codegen checks agree with the branch.

### Changed
- **UI — clearer seek bar**: the progress slider now uses a 6px rounded track and
  a visible rounded thumb with a soft halo, making it easy to grab and read over
  any artwork.
- **UI — theme consistency**: rounded cards and uniform list-tile padding across
  the library, downloads and queue; matched bottom-nav / side-rail styling;
  consistent progress, scrollbar, icon-button and segmented-button themes.
- **UI — dark mode**: cards lift to `surfaceContainerLow` and the scaffold raises
  off pure black, so surfaces separate instead of blending together.
- **QoL — snappier search**: search debounce tightened 400 ms → 250 ms.

### Fixed
- **Housekeeping/versioning**: `.gitignore` now covers `*.pfx` / `*.p12` / `*.cer`
  in one place, so no signing material can be committed.
- Pre-existing `dart format` and `pubspec.lock` drift on the 1.1 branch, cleared
  under the pinned Flutter 3.44.9 toolchain.

### Notes
- Dynamic colour from album art, mini-player swipe-to-skip, the sleep timer and
  the downloaded-track indicator were already present in 1.1 and were deliberately
  left as-is rather than duplicated.

## [1.0.0] - 2026-08-16
### Added
- **Core hardening milestone** — completes the P0 power-user audit:
  - `downloaded:true/false` search filter (via the download store)
  - Album quality semantics — an album matches `codec:`/`bit:` only when ALL its tracks do
  - Transcoding explanation — track sheet shows source → output → reason
  - Search result limits ("View all N") + stale-query auto-dispose
### Fixed
- Search `codec:`/`bit:`/`year:` filters now work (were reading missing MediaSources/ProductionYear fields)

## [0.9.37] - 2026-08-16
### Security
- SHA-256 verification before install (checksum published in the release body)
- Exact APK asset selection (`jellyamp-<version>.apk`) instead of "first *.apk"
- Human-readable update errors

## [0.9.36] - 2026-08-16
### Added
- Unified grouped search (Artists/Albums/Tracks/Playlists/Genres) + query syntax
- ROADMAP.md + CHANGELOG.md

## [0.9.35] - 2026-08-16
### Added
- Remember the last Jellyfin server URL across launches
### Fixed
- Update banner overlapping the Home tab
- Gradle daemon 2nd-build crash (raised metaspace to 1G)

## [0.9.34] - 2026-08-16
### Added
- System notification when a new version is available
- Release note shown in-app under the version line

## [0.9.33] - 2026-08-15
### Added
- "Clear After Current" queue action

## [0.9.32] - 2026-08-15
### Changed
- Update banner moved onto the Home screen (was hidden in Settings)

## [0.9.31] - 2026-08-15
### Added
- Undo after removing a track from the queue

## [0.9.30] - 2026-08-15
### Added
- In-app APK download + install (no browser)

## [0.9.29] - 2026-08-15
### Added
- Track info sheet (codec, bitrate, bit depth, sample rate, channels, container, file size, path, server)
- Direct Play / Direct Streaming / Transcoding distinction on the Now Playing chip
- Year + Rating sort options for Albums and Tracks
### Fixed
- Stray `static` breaking release builds
- SDK floor raised to Dart 3.7 (upstream wildcard `_` params)

## [0.9.28-ice-glass] - 2026-08-12
### Added
- Ice liquid-glass theme (charcoal base + ice-cyan accent)
- Jellyamp logo + launcher assets; APK size reduction

## [0.9.27-icon-fix] - 2026-08-12
### Fixed
- Launcher icon

## [0.9.26-jellyamp-ui] - 2026-08-12
### Changed
- Home / UI polish

## [0.9.25] - 2026-08-12 (rebrand baseline)
### Added
- Rebrand Finamp → Jellyamp (`com.demongroker.jellyamp`, `Jellyamp` client header)
- Share original FLAC audio; share / copy Jellyfin link and "Artist — Title"
- Long-press / double-tap seek gestures
- Share APK over Wi-Fi
### Security
- Privacy build: no storage/media/camera/location runtime prompts; app-private downloads; `allowBackup=false`
