// JellyAmp P1 — regression: settings search matcher.
//
// Exercises the pure filterSettingsEntries helper used by the Settings screen
// search field (no widgets, no network).
//
// Run:  flutter test benchmark/regression_settings_search_test.dart
import 'package:finamp/utils/settings_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final labels = ["Transcoding", "Downloads", "Layout and theme", "Language"];
  final keywords = [
    ["transcode", "bitrate", "codec", "quality"],
    ["download", "storage", "offline"],
    ["density", "compact", "font", "dark"],
    ["locale"],
  ];

  test('empty or whitespace query returns every entry', () {
    expect(filterSettingsEntries(labels: labels, keywords: keywords, query: ""), [0, 1, 2, 3]);
    expect(filterSettingsEntries(labels: labels, keywords: keywords, query: "   "), [0, 1, 2, 3]);
  });

  test('matches by label and by keyword, case-insensitively', () {
    expect(filterSettingsEntries(labels: labels, keywords: keywords, query: "TRANSCODE"), [0]);
    expect(filterSettingsEntries(labels: labels, keywords: keywords, query: "density"), [2]);
    expect(filterSettingsEntries(labels: labels, keywords: keywords, query: "offline"), [1]);
  });

  test('multiple tokens are AND-ed', () {
    expect(filterSettingsEntries(labels: labels, keywords: keywords, query: "download storage"), [1]);
    expect(filterSettingsEntries(labels: labels, keywords: keywords, query: "download font"), isEmpty);
  });

  test('unknown query returns no entries', () {
    expect(filterSettingsEntries(labels: labels, keywords: keywords, query: "zzzz"), isEmpty);
  });
}
