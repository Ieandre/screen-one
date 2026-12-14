import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/profiles/state/profile_list.dart';
import 'package:screen_one/profiles/ui/profile_looks.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The choices of « Contenus pour adultes » (`Parametres.dc.html`):
/// hidden, or shown but on the children's profiles. The panel slides from
/// the right when [open], once the parental code was typed; [onClose] once
/// a choice is made, or to close it without, as Back does on the screen
/// that holds it.
class AdultContentPanel extends ConsumerStatefulWidget {
  /// The panel, [open] or not.
  const new({required this.open, required this.onClose, super.key});

  /// In sight.
  final bool open;

  /// Closes it.
  final VoidCallback onClose;

  @override
  ConsumerState<AdultContentPanel> createState() => _AdultContentPanelState();
}

class _AdultContentPanelState extends ConsumerState<AdultContentPanel> {
  final _hidden = FocusNode(debugLabel: 'Hidden');
  final _shown = FocusNode(debugLabel: 'Shown');

  @override
  void initState() {
    super.initState();
    if (widget.open) _focusChoice();
  }

  @override
  void didUpdateWidget(AdultContentPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open && !oldWidget.open) _focusChoice();
  }

  @override
  void dispose() {
    _hidden.dispose();
    _shown.dispose();
    super.dispose();
  }

  /// The selection on the current choice.
  void _focusChoice() {
    final shown = ref.read(adultContentProvider).value ?? false;
    selectOnceBuilt(shown ? _shown : _hidden);
  }

  Future<void> _choose({required bool shown}) async {
    await ref.read(adultContentProvider.notifier).show(shown: shown);
    if (mounted) widget.onClose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final shown = ref.watch(adultContentProvider).value ?? false;
    return SidePanel(
      open: widget.open,
      title: text.profileAdultContent,
      choices: [
        PanelChoice(
          label: text.profileAdultHidden,
          current: !shown,
          focusNode: _hidden,
          onPressed: () => unawaited(_choose(shown: false)),
        ),
        PanelChoice(
          label: text.profileAdultShown,
          current: shown,
          focusNode: _shown,
          onPressed: () => unawaited(_choose(shown: true)),
        ),
      ],
    );
  }
}
