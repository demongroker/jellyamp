// JellyAmp P1 — regression: multi-select selection model.
//
// Pure logic that backs the bulk-action bar (long-press toggle, select all,
// retain-visible on filter change, clear).
//
// Run:  flutter test benchmark/regression_selection_model_test.dart
import 'package:finamp/services/selection_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('toggle adds and removes, tracking the anchor', () {
    var s = const SelectionModel().toggle('a');
    expect(s.contains('a'), isTrue);
    expect(s.anchor, 'a');
    s = s.toggle('b');
    expect(s.length, 2);
    expect(s.anchor, 'b');
    s = s.toggle('b');
    expect(s.contains('b'), isFalse);
    expect(s.contains('a'), isTrue);
  });

  test('toggleKeepingAnchor does not move the anchor', () {
    var s = const SelectionModel().toggle('a');
    s = s.toggleKeepingAnchor('b');
    expect(s.anchor, 'a');
    expect(s.contains('b'), isTrue);
  });

  test('selectAll selects every visible id', () {
    final s = const SelectionModel().selectAll(['a', 'b', 'c']);
    expect(s.length, 3);
    expect(s.anchor, 'a');
  });

  test('retainVisible drops hidden ids and fixes the anchor', () {
    var s = const SelectionModel().selectAll(['a', 'b']);
    s = s.retainVisible(['b', 'c']);
    expect(s.contains('a'), isFalse);
    expect(s.contains('b'), isTrue);
    expect(s.anchor, 'b');
  });

  test('toggleRange selects the inclusive span from the anchor', () {
    var s = const SelectionModel().toggle('b');
    s = s.toggleRange('d', ['a', 'b', 'c', 'd', 'e']);
    expect(s.ids, {'b', 'c', 'd'});
    expect(s.anchor, 'b');
  });

  test('toggleRange falls back to toggle when no anchor/visible match', () {
    var s = const SelectionModel().toggle('x');
    s = s.toggleRange('a', ['a', 'b']);
    expect(s.ids, {'x', 'a'});
  });

  test('clear empties the selection', () {
    expect(const SelectionModel().selectAll(['a']).clear().isEmpty, isTrue);
  });
}
