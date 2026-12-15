# Jellyamp Dependency Notes

Audit of every **git-pinned** dependency in `pubspec.yaml` (P1 roadmap item 16).
For each: what upstream it shadows, the exact fork + commit we pin, why it exists,
whether an upstream issue/PR was found, and the condition under which we drop the pin.

Regenerate the list of pinned deps at any time with:

```bash
grep -n -B1 -A4 "url: https" pubspec.yaml
```

Status legend: **waiting-upstream** = PR/issue exists and we revert when merged /
**fork-maintained** = our fork is the reference build / **inherited** = carried over
from Finamp before the fork was renamed Jellyamp and its reason should be
re-confirmed before touching it.

Last updated: 2026-12-15.

---

## Runtime dependencies

### just_audio
- **Upstream**: https://github.com/ryanheise/just_audio (pub: `just_audio`)
- **Pinned**: https://github.com/LennartEnns/just_audio_fork `6dfdd07d19f6f037d3f4ff04c397639e4632c687` (`path: just_audio`)
- **Why**: queue/shuffle behaviour not yet available in a published just_audio release.
- **Upstream tracking**: https://github.com/ryanheise/just_audio/pull/1555 (still open at last check).
- **Exit condition**: switch to the official package once PR 1555 (or an equivalent) lands in an
  upstream release and Jellyamp's gapless/shuffle tests pass. **waiting-upstream**
- **Re-test when rebasing**: gapless playback, queue reorder, Android media notification.

### just_audio_media_kit
- **Upstream**: pub package `just_audio_media_kit` (fork repo doubles as the source)
- **Pinned**: same repo, branch `feat/queue-shuffle`
- **Why**: queue + shuffle support on desktop (Linux/Windows media_kit backend).
- **Upstream tracking**: branch is the upstream author's own feature branch; no separate issue filed.
- **Exit condition**: branch merged/published, then pin the released version. **waiting-upstream**
- **Risk**: pinned to a *branch*, not a commit — a force-push changes our build. Fix later by pinning a SHA.

### media_kit_libs_windows_audio
- **Upstream**: pub package `media_kit_libs_windows_audio` (upstream repo not confirmed in this audit)
- **Pinned**: https://github.com/Komodo5197/media-kit `9659892e095266beffeb71969db733afe9b6c424` (`libs/windows/media_kit_libs_windows_audio`)
- **Why**: transcoding on Windows does not work with the current media-kit release; this fork bundles a newer MPV build (https://github.com/zhongfly/mpv-winbuild).
- **Upstream tracking**: none filed.
- **Exit condition**: published media_kit release with an MPV build that supports transcoding. **fork-maintained**
- **Re-test**: Windows transcoding (FLAC → Opus/AAC).

### smtc_windows
- **Upstream**: pub package `smtc_windows` (fork repo doubles as the source)
- **Pinned**: same repo `7ece49cc16a459aaa0718ed23458802533daef37`
- **Why**: Windows system media transport controls (SMTC). Paired with `flutter_rust_bridge: 2.11.1` pinned exactly because smtc_windows and flutter_discord_rpc both require that exact version despite loose constraints.
- **Upstream tracking**: none filed.
- **Exit condition**: published smtc_windows that resolves without overriding flutter_rust_bridge. **fork-maintained**

### flutter_user_certificates_android
- **Upstream**: https://github.com/johnstef99/flutter_user_certificates_android (pub: `flutter_user_certificates_android`)
- **Pinned**: https://github.com/jfly/flutter_user_certificates_android `db81e4ff3222a7db1308ed03c4bc3142c0d271d5`
- **Why**: client-certificate support for the "Client certificate" settings screen.
- **Upstream tracking**: https://github.com/johnstef99/flutter_user_certificates_android/pull/2 (open at last check).
- **Exit condition**: PR merged and published; then use the pub version. **waiting-upstream**

### split_view
- **Upstream**: pub package `split_view` (upstream repo not confirmed in this audit)
- **Pinned**: https://github.com/odriverobotics/split_view `8b2b0f0e1c8470183cb2df40815a05bfdb3fe219`
- **Why**: upstream appears unmaintained; this fork separates handle visual size from grabbable hit area (needed for the desktop split layout).
- **Upstream tracking**: none filed (upstream inactive).
- **Exit condition**: a maintained split-view package gains separate visual/hit-area sizing, or Jellyamp replaces it. **fork-maintained**

### isar_flutter_libs
- **Upstream**: pub package `isar_flutter_libs` (upstream repo not confirmed in this audit)
- **Pinned**: https://github.com/Komodo5197/isar_flutter_libs `21c20862e94bb33fca9e9c14b5ca72fc41307f4b`
- **Why**: isar core build with Android compilation fixes; override also supplies Linux ARM binaries.
- **Coupled**: if this ref changes, the Linux ARM build step in `.github/workflows/build.yml` (isar clone) must be updated too.
- **Upstream tracking**: none filed.
- **Exit condition**: published isar_flutter_libs with the Android fixes and aarch64 Linux binaries. **fork-maintained**

### palette_generator
- **Upstream**: pub package `palette_generator` (upstream repo not confirmed in this audit)
- **Pinned**: https://github.com/jmshrv/packages `4992c3b` (`packages/palette_generator`)
- **Why**: inherited Finamp pin (theme colour extraction). Reason not documented upstream.
- **Upstream tracking**: none found.
- **Exit condition**: confirm against the current `flutter/packages` palette_generator; drop the pin if identical behaviour. **inherited — verify before changing**

### balanced_text
- **Upstream**: pub package `balanced_text` (upstream repo not confirmed in this audit)
- **Pinned**: https://github.com/Komodo5197/flutter-balanced-text `a6e93dad04f650734eaa6fa4d332800c7523b2a7`
- **Why**: fixes ellipsis not showing when `maxLines == 1`.
- **Upstream tracking**: none filed.
- **Exit condition**: upstream fix published. **fork-maintained**
- **Re-test**: long titles on one line (do they end in "…"?).

### flutter_carplay
- **Upstream**: pub package `flutter_carplay` (fork repo doubles as the source)
- **Pinned**: same repo `017ce2e`
- **Why**: inherited Finamp pin (CarPlay integration); reason not documented in pubspec.
- **Upstream tracking**: none found.
- **Exit condition**: confirm why the published version is insufficient; drop or keep. **inherited — verify before changing**

## Dev / override dependencies

### isar_generator
- **Upstream**: pub package `isar_generator` (upstream repo not confirmed in this audit)
- **Pinned**: https://github.com/callumw-k/isar `f070a067378c215b9212a2a22ea593293671c9c9` (`packages/isar_generator`)
- **Why**: analyzer 7.0.0 compatibility so `build_runner` works with the current Flutter SDK.
- **Upstream tracking**: none filed.
- **Exit condition**: isar_generator published with analyzer 7 support. **fork-maintained**

### isar (dependency_overrides)
- **Pinned**: https://github.com/Komodo5197/isar-community `a602cd8999048faba043f7e1ce7ba92f4d812762` (`packages/isar`)
- **Why**: force the community fork so it accepts the baseline isar generator; also allows custom Linux ARM binary builds. Generated files are identical.
- **Exit condition**: isar 3.x officially supports the pinned generator + Linux ARM. **fork-maintained**

---

## General policy

- Pin a **commit SHA**, never a branch name (the one exception today is `just_audio_media_kit`'s
  `feat/queue-shuffle` — fix when it next causes a surprise).
- Every new git pin must add an entry here the same day, with an exit condition.
- When rebasing onto a new `finamp-app/finamp` redesign commit, re-test these first:
  - Gapless playback
  - Queue management
  - Windows build (if applicable)
  - Android media notification / lockscreen
  - Client certificate settings screen
  - Theme colour extraction
