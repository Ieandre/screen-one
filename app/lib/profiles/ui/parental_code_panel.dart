import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/profiles/ui/profile_looks.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// What the parental code is typed for.
enum CodeTask {
  /// To go past a padlock: the code.
  check,

  /// To make it: the new code, twice.
  create,

  /// To change it: the code, then the new one twice.
  change,
}

/// How many digits a parental code has.
const parentalCodeLength = 4;

/// The panel of the parental code (`Parametres.dc.html`): it slides from
/// the right when [task] is given, and asks for the code with the keys on
/// screen, or the digits of the remote.
///
/// [onDone] once the code was right, or kept; [onClose] to close it
/// without, as Back does on the screen that holds it. That screen keeps
/// the selection out of itself while the panel is open.
class ParentalCodePanel extends ConsumerStatefulWidget {
  /// The panel, open for [task], closed without.
  const new({
    required this.task,
    required this.onDone,
    required this.onClose,
    super.key,
  });

  /// What the code is typed for; null when closed.
  final CodeTask? task;

  /// The code was right, or kept.
  final VoidCallback onDone;

  /// Closes the panel, the task undone.
  final VoidCallback onClose;

  @override
  ConsumerState<ParentalCodePanel> createState() => _ParentalCodePanelState();
}

/// Where a task stands.
enum _Step {
  /// The code kept is typed.
  current,

  /// A new code is typed.
  fresh,

  /// The new code is typed again.
  again,
}

class _ParentalCodePanelState extends ConsumerState<ParentalCodePanel> {
  final _start = FocusNode(debugLabel: 'Code');
  _Step _step = _Step.current;
  var _typed = '';
  String? _fresh;
  String? _error;
  var _attempt = 0;
  Timer? _check;

  @override
  void initState() {
    super.initState();
    if (widget.task case final task?) _begin(task);
  }

  @override
  void didUpdateWidget(ParentalCodePanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    final task = widget.task;
    if (task != null && task != oldWidget.task) _begin(task);
    if (task == null) _check?.cancel();
  }

  @override
  void dispose() {
    _check?.cancel();
    _start.dispose();
    super.dispose();
  }

  void _begin(CodeTask task) {
    _check?.cancel();
    _step = task == CodeTask.create ? _Step.fresh : _Step.current;
    _typed = '';
    _fresh = null;
    _error = null;
    _attempt = 0;
    // The keys show as the panel slides in: the selection on 5, in their
    // middle.
    selectOnceBuilt(_start);
  }

  void _type(int digit) {
    if (widget.task == null || _typed.length >= parentalCodeLength) return;
    setState(() {
      _typed += '$digit';
      _error = null;
    });
    if (_typed.length == parentalCodeLength) {
      // The fourth dot shows before the code is checked.
      _check = Timer(ScreenOneMotion.pinCheck, () => unawaited(_typedAll()));
    }
  }

  void _erase() {
    if (_typed.isEmpty || _typed.length == parentalCodeLength) return;
    setState(() => _typed = _typed.substring(0, _typed.length - 1));
  }

  Future<void> _typedAll() async {
    final task = widget.task;
    if (task == null) return;
    final typed = _typed;
    final code = ref.read(parentalCodeProvider.notifier);
    final text = AppLocalizations.of(context);
    switch (_step) {
      case _Step.current:
        final right = await code.isCode(typed);
        if (!mounted || widget.task != task) return;
        if (!right) {
          _wrong(text.profileWrongCode, _Step.current);
        } else if (task == CodeTask.check) {
          widget.onDone();
        } else {
          setState(() {
            _step = _Step.fresh;
            _typed = '';
          });
        }
      case _Step.fresh:
        setState(() {
          _fresh = typed;
          _step = _Step.again;
          _typed = '';
        });
      case _Step.again:
        if (typed != _fresh) {
          _wrong(text.profileCodesDiffer, _Step.fresh);
          return;
        }
        final kept = await code.keep(typed);
        if (!mounted || widget.task != task) return;
        if (kept) {
          widget.onDone();
        } else {
          _wrong(text.profileCodeNotKept, _Step.fresh);
        }
    }
  }

  void _wrong(String error, _Step step) => setState(() {
    _error = error;
    _attempt++;
    _step = step;
    _typed = '';
  });

  /// The digits of the remote, or of a keyboard, type too; Backspace
  /// erases.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.backspace) {
      _erase();
      return KeyEventResult.handled;
    }
    final digit = _digits[key];
    if (digit == null) return KeyEventResult.ignored;
    _type(digit);
    return KeyEventResult.handled;
  }

  static final Map<LogicalKeyboardKey, int> _digits = {
    for (final (index, key) in const [
      LogicalKeyboardKey.digit0,
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit9,
    ].indexed)
      key: index,
    for (final (index, key) in const [
      LogicalKeyboardKey.numpad0,
      LogicalKeyboardKey.numpad1,
      LogicalKeyboardKey.numpad2,
      LogicalKeyboardKey.numpad3,
      LogicalKeyboardKey.numpad4,
      LogicalKeyboardKey.numpad5,
      LogicalKeyboardKey.numpad6,
      LogicalKeyboardKey.numpad7,
      LogicalKeyboardKey.numpad8,
      LogicalKeyboardKey.numpad9,
    ].indexed)
      key: index,
  };

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: _onKey,
      child: PinPanel(
        open: widget.task != null,
        title: switch (_step) {
          _Step.current => text.profileCodeTitle,
          _Step.fresh => text.profileNewCodeTitle,
          _Step.again => text.profileConfirmCodeTitle,
        },
        text: _step == _Step.fresh ? text.profileNewCodeText : null,
        filled: _typed.length,
        error: _error,
        attempt: _attempt,
        pad: PinPad(
          onDigit: _type,
          onErase: _erase,
          eraseLabel: text.profileErase,
          start: _start,
        ),
      ),
    );
  }
}
