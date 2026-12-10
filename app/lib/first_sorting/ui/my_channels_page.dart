import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/state/my_channels_picker.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/menu_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The third step of the first sorting, « Mes chaînes, numérotées comme à
/// la télé » (`Organisation.dc.html`): the TNT under its numbers, then
/// channels to add from 26.
class MyChannelsPage extends ConsumerStatefulWidget {
  /// The screen of « Mes chaînes ».
  const new({super.key});

  @override
  ConsumerState<MyChannelsPage> createState() => _MyChannelsPageState();
}

class _MyChannelsPageState extends ConsumerState<MyChannelsPage> {
  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  @override
  void initState() {
    super.initState();
    ref.listenManual(myChannelsPickerProvider, (_, picking) {
      // Nothing to number: Home.
      if (picking case AsyncData(value: null) || AsyncError()) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) context.go(MenuPage.home.path);
        });
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _hideMessage?.cancel();
    super.dispose();
  }

  void _say(MyChannelsChange? change, AppLocalizations text) {
    if (change == null) return;
    final (:kind, :name, :number) = change;
    setState(() {
      _message = switch (kind) {
        MyChannelsChangeKind.removed => text.myChannelsRemoved(name),
        MyChannelsChangeKind.restored => text.myChannelsRestored(number, name),
        MyChannelsChangeKind.added => text.myChannelsAdded(number, name),
        MyChannelsChangeKind.missing => text.myChannelsAbsent(name, number),
      };
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  /// Keeps « Mes chaînes », then goes to [path].
  Future<void> _leave(String path) async {
    await ref.read(myChannelsPickerProvider.notifier).save();
    if (mounted) context.go(path);
  }

  // « Bonne séance » comes next: Home until then.
  void _finish() => unawaited(_leave(MenuPage.home.path));

  void _back() => unawaited(_leave(countriesPath));

  ImageProvider? _logo(SortedChannel? channel, Future<PictureCache> cache) =>
      switch (channel?.logo) {
        null => null,
        final logo => NetworkPicture(logo, cache: cache),
      };

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final picking = ref.watch(myChannelsPickerProvider).value;
    final picker = ref.read(myChannelsPickerProvider.notifier);
    final pictures = ref.watch(pictureCacheProvider.future);
    final number = NumberFormat.decimalPattern(text.localeName);
    final count = picking?.numbers.length ?? 0;
    final countText = text.myChannelsCount(count, number.format(count));
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Shortcuts(
        shortcuts: goBackKeys,
        child: Actions(
          actions: {
            GoBackIntent: CallbackAction<GoBackIntent>(
              onInvoke: (_) => _back(),
            ),
          },
          child: FirstLaunchFrame(
            logo: ScreenOneLogo.small(text.appTitle),
            child: MyChannelsLayout(
              title: text.myChannelsTitle,
              lead: text.myChannelsLead,
              tntLabel: picking == null
                  ? ''
                  : text.myChannelsTnt(picking.tntFound, picking.tnt.length),
              tnt: [
                for (final (number: tntNumber, :name, :channel)
                    in picking?.tnt ?? const <TntPlace>[])
                  ChannelTile(
                    name,
                    number: '$tntNumber',
                    state: channel == null
                        ? ChannelTileState.missing
                        : picking!.removed.contains(tntNumber)
                        ? ChannelTileState.removed
                        : ChannelTileState.numbered,
                    logo: _logo(channel, pictures),
                    missingLabel: text.myChannelsMissing,
                    onPressed: () => _say(picker.pressTnt(tntNumber), text),
                  ),
              ],
              suggestionsLabel: text.myChannelsSuggestions,
              suggestions: [
                for (final channel
                    in picking?.suggested ?? const <SortedChannel>[])
                  ChannelTile(
                    channel.name,
                    number: switch (picking!.numberOf(channel)) {
                      null => '+',
                      final added => '$added',
                    },
                    state: picking.numberOf(channel) == null
                        ? ChannelTileState.suggested
                        : ChannelTileState.numbered,
                    logo: _logo(channel, pictures),
                    onPressed: () => _say(picker.pressSuggested(channel), text),
                  ),
              ],
              actions: ButtonRow(
                children: [
                  PrimaryButton(
                    label: text.myChannelsDone,
                    icon: null,
                    autofocus: true,
                    onPressed: _finish,
                  ),
                  GlassButton(label: text.myChannelsBack, onPressed: _back),
                ],
              ),
              summary: switch (picking?.addedCount ?? 0) {
                0 => countText,
                final added => text.myChannelsCountAdded(added, countText),
              },
              notification: NotificationToast(_message, visible: _messageShown),
            ),
          ),
        ),
      ),
    );
  }
}
