import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:screen_one/account/state/device_account.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/first_sorting/state/my_channels_picker.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/pictures/data/picture_cache.dart';
import 'package:screen_one/settings/state/app_settings.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The third step of the first sorting, « Mes chaînes, numérotées comme à
/// la télé » (`Organisation.dc.html`): the main channels of a country under
/// their numbers, the TNT in France, then channels to add after them.
class MyChannelsPage extends ConsumerStatefulWidget {
  /// The screen of « Mes chaînes », [fromSettings] or not.
  const new({this.fromSettings = false, super.key});

  /// Opened from the settings: it keeps « Mes chaînes » and goes back to
  /// them, with a single button.
  final bool fromSettings;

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
    final setup = ref.read(setupProvider.notifier);
    if (!widget.fromSettings) unawaited(setup.reached(SetupStep.channels));
    ref.listenManual(myChannelsPickerProvider, (_, picking) {
      // Nothing to number: the page the app opens on, or back.
      if (picking case AsyncData(value: null) || AsyncError()) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          if (widget.fromSettings) {
            context.pop();
          } else {
            if (!picking.hasError) unawaited(setup.finish());
            context.go(ref.read(openingPageProvider).path);
          }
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

  /// Keeps « Mes chaînes », then goes to [path], or back to the settings.
  Future<void> _leave(String path) async {
    await ref.read(myChannelsPickerProvider.notifier).save();
    if (!mounted) return;
    // « Mes chaînes » is set: nothing is left to go on with.
    if (widget.fromSettings || path == goodShowPath) {
      unawaited(ref.read(setupProvider.notifier).finish());
    }
    if (widget.fromSettings) {
      context.pop();
    } else {
      context.go(path == goodShowPath ? await _afterChannels() : path);
    }
  }

  /// « Bonne séance », after the account, offered once.
  Future<String> _afterChannels() async {
    final settings = await ref.read(appSettingsProvider.future);
    final account = await ref.read(deviceAccountProvider.future);
    return settings.accountOffered || account != null
        ? goodShowPath
        : accountLocation(AccountFrom.setup, create: true);
  }

  void _finish() => unawaited(_leave(goodShowPath));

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
              lead: switch (picking) {
                null => '',
                MyChannelsPicking(country: null) => text.myChannelsLeadFree,
                MyChannelsPicking(country: 'FR') => text.myChannelsLead,
                MyChannelsPicking(:final firstAdded) =>
                  text.myChannelsLeadCountry(firstAdded),
              },
              numberedLabel: switch (picking) {
                MyChannelsPicking(
                  country: final country?,
                  :final numberedFound,
                  :final numbered,
                ) =>
                  country == 'FR'
                      ? text.myChannelsTnt(numberedFound, numbered.length)
                      : text.myChannelsNumbered(
                          text.countryName(country),
                          numberedFound,
                          numbered.length,
                        ),
                _ => '',
              },
              numbered: [
                for (final (:number, :name, :channel)
                    in picking?.numbered ?? const <NumberedPlace>[])
                  ChannelTile(
                    name,
                    number: '$number',
                    state: channel == null
                        ? ChannelTileState.missing
                        : picking!.removed.contains(number)
                        ? ChannelTileState.removed
                        : ChannelTileState.numbered,
                    logo: _logo(channel, pictures),
                    missingLabel: text.myChannelsMissing,
                    onPressed: () => _say(picker.pressNumbered(number), text),
                  ),
              ],
              suggestionsLabel: picking?.country == null
                  ? text.myChannelsGeneral
                  : text.myChannelsSuggestions,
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
                    label: widget.fromSettings
                        ? text.settingsDone
                        : text.myChannelsDone,
                    icon: null,
                    autofocus: true,
                    onPressed: _finish,
                  ),
                  if (!widget.fromSettings)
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
