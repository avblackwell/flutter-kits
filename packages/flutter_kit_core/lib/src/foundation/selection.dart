import 'dart:collection';

import 'package:flutter/foundation.dart';

/// How many items a list view, tree view or table view lets the user select.
enum KitSelectionMode {
  /// Nothing can be selected. The keyboard still moves through the items.
  none,

  /// At most one item is selected.
  single,

  /// Any number of items. Shift extends a range from the anchor, and Ctrl
  /// (Cmd on Apple platforms) adds or removes single items.
  multi,
}

/// The selection of a list view, tree view or table view.
///
/// Tracks three things, as desktop lists do:
///
/// * [selected], the selected items;
/// * [anchor], where a Shift range starts;
/// * [lead], the item the keyboard is on. It can differ from the selection
///   after Ctrl+arrow keys, which move without selecting.
///
/// Items are compared with `==`, so the selection survives re-sorting and
/// rebuilding the item list. Use items with stable equality (ids, records or
/// the same instances).
class KitSelectionController<T> extends ChangeNotifier {
  /// Creates a controller with [selected] items already selected.
  KitSelectionController({Iterable<T> selected = const <Never>[]})
    : _selected = LinkedHashSet<T>.of(selected) {
    if (_selected.isNotEmpty) {
      _anchor = _lead = _selected.last;
    }
  }

  final LinkedHashSet<T> _selected;
  T? _anchor;
  T? _lead;

  /// The selected items, in the order they were selected.
  Set<T> get selected => UnmodifiableSetView<T>(_selected);

  /// Where a Shift range starts, or null.
  T? get anchor => _anchor;

  /// The item the keyboard is on, or null.
  T? get lead => _lead;

  /// Whether [item] is selected.
  bool isSelected(T item) => _selected.contains(item);

  /// Selects only [item], and makes it the anchor and the lead.
  void select(T item) {
    _selected
      ..clear()
      ..add(item);
    _anchor = _lead = item;
    notifyListeners();
  }

  /// Adds [item] to the selection, or removes it if it is selected, and
  /// makes it the anchor and the lead.
  void toggle(T item) {
    if (!_selected.remove(item)) {
      _selected.add(item);
    }
    _anchor = _lead = item;
    notifyListeners();
  }

  /// Selects the items of [order] from the anchor to [to], inclusive,
  /// replacing the selection, and makes [to] the lead. Items for which
  /// [skip] returns true (such as disabled rows) are left out.
  ///
  /// With no anchor in [order], this is the same as [select].
  void selectRange(List<T> order, T to, {bool Function(T item)? skip}) {
    final int end = order.indexOf(to);
    final int start = _anchor == null ? -1 : order.indexOf(_anchor as T);
    if (end < 0 || start < 0) {
      select(to);
      return;
    }
    _selected.clear();
    final int lo = start < end ? start : end;
    final int hi = start < end ? end : start;
    for (int i = lo; i <= hi; i++) {
      if (skip == null || !skip(order[i])) {
        _selected.add(order[i]);
      }
    }
    _lead = to;
    notifyListeners();
  }

  /// Moves the lead to [item] without changing the selection.
  void moveLead(T item) {
    if (_lead == item) {
      return;
    }
    _lead = item;
    notifyListeners();
  }

  /// Selects every item in [items]. The anchor and lead stay where they are.
  void selectAll(Iterable<T> items) {
    _selected
      ..clear()
      ..addAll(items);
    notifyListeners();
  }

  /// Replaces the selection with [items]. The last one becomes the anchor and
  /// the lead unless [lead] is given.
  void setSelection(Iterable<T> items, {T? lead}) {
    _selected
      ..clear()
      ..addAll(items);
    _lead = lead ?? (_selected.isEmpty ? _lead : _selected.last);
    _anchor = _lead;
    notifyListeners();
  }

  /// Clears the selection. The lead stays where it is.
  void clear() {
    if (_selected.isEmpty) {
      return;
    }
    _selected.clear();
    notifyListeners();
  }

  /// Drops selected items, the anchor and the lead when [keep] returns
  /// false for them, such as items that were removed from the list.
  void retainWhere(bool Function(T item) keep) {
    final int before = _selected.length;
    _selected.retainWhere(keep);
    bool changed = before != _selected.length;
    if (_anchor != null && !keep(_anchor as T)) {
      _anchor = null;
      changed = true;
    }
    if (_lead != null && !keep(_lead as T)) {
      _lead = null;
      changed = true;
    }
    if (changed) {
      notifyListeners();
    }
  }
}
