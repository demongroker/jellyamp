/// P1 #8 (multi-select) — pure selection model, independent of widgets and
/// services so the bulk-action UI can stay thin and this can be unit-tested.
///
/// A selection is a set of item ids plus the id the user long-pressed first
/// (the "anchor" used for select-all / clear semantics).
class SelectionModel {
  const SelectionModel({this.ids = const <String>{}, this.anchor});

  final Set<String> ids;
  final String? anchor;

  bool get isEmpty => ids.isEmpty;
  bool get isNotEmpty => ids.isNotEmpty;
  int get length => ids.length;

  bool contains(String id) => ids.contains(id);

  /// Long-press behaviour: toggles [id] and makes it the anchor when adding.
  SelectionModel toggle(String id) {
    if (ids.contains(id)) {
      final next = {...ids}..remove(id);
      return SelectionModel(
        ids: Set.unmodifiable(next),
        anchor: anchor == id ? (next.isEmpty ? null : next.first) : anchor,
      );
    }
    return SelectionModel(
      ids: Set.unmodifiable({...ids, id}),
      anchor: id,
    );
  }

  /// Normal tap while selecting: toggles [id] but keeps the anchor.
  SelectionModel toggleKeepingAnchor(String id) {
    final next = {...ids};
    if (!next.remove(id)) next.add(id);
    return SelectionModel(ids: Set.unmodifiable(next), anchor: anchor);
  }

  /// Selects every id in [visibleIds]; ids outside the current visible list are
  /// dropped so a filter change never leaves invisible items selected.
  SelectionModel selectAll(Iterable<String> visibleIds) => SelectionModel(
        ids: Set.unmodifiable(visibleIds.toSet()),
        anchor: visibleIds.isEmpty ? null : visibleIds.first,
      );

  /// Drops selected ids that are no longer part of [visibleIds].
  SelectionModel retainVisible(Iterable<String> visibleIds) {
    final visible = visibleIds.toSet();
    final next = ids.where(visible.contains).toSet();
    if (next.length == ids.length) return this;
    return SelectionModel(
      ids: Set.unmodifiable(next),
      anchor: (anchor != null && next.contains(anchor)) ? anchor : (next.isEmpty ? null : next.first),
    );
  }

  SelectionModel clear() => const SelectionModel();
}
