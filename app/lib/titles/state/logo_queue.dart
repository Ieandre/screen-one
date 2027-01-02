import 'dart:async';

import 'package:screen_one_core/screen_one_core.dart';

/// A title of the metadata source: its kind, and its identifier there.
typedef TitleId = (CatalogKind, int);

/// The logos the cards in view still miss, asked one title at a time while
/// the remote rests: the network and the interface stay free for what is
/// selected (CLAUDE.md, « Performance »).
///
/// A card [want]s its logo as long as it is in view and the logo is not
/// known. It starts at rest only once [resume] is called; [pause] lets the
/// title being asked end, and asks no other.
final class LogoQueue {
  /// Asks each title with [_ask].
  new(this._ask);

  final Future<void> Function(TitleId title) _ask;

  /// What each card in view waits for, and whether its row is the one
  /// selected.
  final _wanted = <Object, ({TitleId title, bool first})>{};

  /// The titles asked since the remote stopped: one that could not be had
  /// is asked again only the next time.
  final _asked = <TitleId>{};

  var _resting = false;
  var _asking = false;

  /// [card] misses the logo of [title]; [first] for a card of the row
  /// selected, served before the others.
  void want(Object card, TitleId title, {required bool first}) {
    _wanted[card] = (title: title, first: first);
    _askOn();
  }

  /// [card] has its logo, or is gone.
  void drop(Object card) => _wanted.remove(card);

  /// The remote moves: nothing more is asked.
  void pause() => _resting = false;

  /// The remote stopped: the titles wanted are asked, but [asked], on their
  /// way already.
  void resume({Set<TitleId> asked = const {}}) {
    _resting = true;
    _asked
      ..clear()
      ..addAll(asked);
    _askOn();
  }

  void _askOn() {
    if (_resting && !_asking) unawaited(_askAll());
  }

  Future<void> _askAll() async {
    _asking = true;
    try {
      // The cards of this frame are all counted in before the first is
      // chosen.
      await null;
      while (_resting) {
        final title = _next();
        if (title == null) return;
        _asked.add(title);
        await _ask(title);
      }
    } finally {
      _asking = false;
    }
  }

  TitleId? _next() {
    TitleId? other;
    for (final (:title, :first) in _wanted.values) {
      if (_asked.contains(title)) continue;
      if (first) return title;
      other ??= title;
    }
    return other;
  }
}
