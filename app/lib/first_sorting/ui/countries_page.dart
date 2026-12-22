import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/first_sorting/state/country_picker.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The second step of the first sorting, « Quels pays regardez-vous ? »
/// (`Organisation.dc.html`): the countries whose channels the genres show.
class CountriesPage extends ConsumerStatefulWidget {
  /// The screen of the countries to show, [fromSettings] or not.
  const new({this.fromSettings = false, super.key});

  /// Opened from the settings: it keeps the countries and goes back to
  /// them, with a single button.
  final bool fromSettings;

  @override
  ConsumerState<CountriesPage> createState() => _CountriesPageState();
}

class _CountriesPageState extends ConsumerState<CountriesPage> {
  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  @override
  void initState() {
    super.initState();
    final setup = ref.read(setupProvider.notifier);
    if (!widget.fromSettings) unawaited(setup.reached(SetupStep.countries));
    ref.listenManual(countryPickerProvider, (_, picking) {
      // Nothing to choose from: the page the app opens on, or back.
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

  void _say(String message) {
    setState(() {
      _message = message;
      _messageShown = true;
    });
    _hideMessage?.cancel();
    _hideMessage = Timer(ScreenOneMotion.notification, () {
      if (mounted) setState(() => _messageShown = false);
    });
  }

  void _toggle(String code, AppLocalizations text) {
    if (!ref.read(countryPickerProvider.notifier).toggle(code)) {
      _say(text.countriesAtLeastOne);
    }
  }

  /// Keeps the countries ticked, then goes to [path], or back to the
  /// settings.
  Future<void> _leave(String path) async {
    await ref.read(countryPickerProvider.notifier).save();
    if (!mounted) return;
    if (widget.fromSettings) {
      context.pop();
    } else {
      context.go(path);
    }
  }

  void _goOn() => unawaited(_leave(myChannelsPath));

  void _back() => unawaited(_leave(sortedPath));

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final picking = ref.watch(countryPickerProvider).value;
    final number = NumberFormat.decimalPattern(text.localeName);
    String channels(int count) =>
        text.countryChannels(count, number.format(count));
    final unlisted = picking?.unlisted ?? 0;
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
            child: CountriesLayout(
              title: text.countriesTitle,
              lead: text.countriesLead,
              suggestedLabel: text.countriesSuggested,
              suggested: [
                for (final (:code, channels: count)
                    in picking?.suggested ?? const <CountryOption>[])
                  CountryCard(
                    text.countryName(code),
                    code: code,
                    channels: channels(count),
                    checked: picking!.checked.contains(code),
                    onPressed: () => _toggle(code, text),
                  ),
              ],
              othersLabel: text.countriesOthers,
              others: [
                for (final (:code, channels: count)
                    in picking?.others ?? const <CountryOption>[])
                  CountryChip(
                    text.countryName(code),
                    channels: number.format(count),
                    checked: picking!.checked.contains(code),
                    onPressed: () => _toggle(code, text),
                  ),
                if (unlisted > 0)
                  CountryChip.more(
                    text.countriesUnlisted(unlisted, number.format(unlisted)),
                    onPressed: () => _say(
                      text.countriesUnlistedLater(
                        unlisted,
                        number.format(unlisted),
                      ),
                    ),
                  ),
              ],
              actions: ButtonRow(
                children: [
                  PrimaryButton(
                    label: widget.fromSettings
                        ? text.settingsDone
                        : text.countriesContinue,
                    icon: null,
                    autofocus: true,
                    onPressed: _goOn,
                  ),
                  if (!widget.fromSettings)
                    GlassButton(label: text.countriesBack, onPressed: _back),
                ],
              ),
              summary: picking == null
                  ? ''
                  : text.countriesShown(
                      [for (final code in picking.shown) text.countryName(code)]
                          .join(', '),
                      channels(picking.channels),
                    ),
              notification: NotificationToast(_message, visible: _messageShown),
            ),
          ),
        ),
      ),
    );
  }
}
