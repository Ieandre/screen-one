import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_launch/state/setup.dart';
import 'package:screen_one/first_sorting/state/sorting_overview.dart';
import 'package:screen_one/first_sorting/ui/channel_text.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/opening_page.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/subscriptions/state/catalog_import.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The first step of the first sorting, « Votre liste est rangée »
/// (`Organisation.dc.html`): what the sorting did, in figures, then on
/// examples of the provider's own list.
class SortedPage extends ConsumerStatefulWidget {
  /// The screen of what the sorting did.
  const new({super.key});

  @override
  ConsumerState<SortedPage> createState() => _SortedPageState();
}

class _SortedPageState extends ConsumerState<SortedPage> {
  /// The example shown.
  var _example = 0;

  /// How many lines of the ledger are shown: they appear one by one.
  var _lines = 0;
  Timer? _reveal;

  var _message = '';
  var _messageShown = false;
  Timer? _hideMessage;

  static const _ledgerLines = 5;

  @override
  void initState() {
    super.initState();
    ref.listenManual(sortingOverviewProvider, (_, overview) {
      if (overview case AsyncData(:final value?)) {
        _revealLedger(value);
      } else if (overview case AsyncData(value: null) || AsyncError()) {
        _leaveNothingToSort();
      }
    }, fireImmediately: true);
  }

  @override
  void dispose() {
    _reveal?.cancel();
    _hideMessage?.cancel();
    super.dispose();
  }

  void _revealLedger(SortingOverview _) {
    if (_reveal != null) return;
    _reveal = Timer.periodic(ScreenOneMotion.ledgerStep, (timer) {
      if (_lines >= _ledgerLines) {
        timer.cancel();
        return;
      }
      setState(() => _lines++);
    });
  }

  /// Without channels sorted: back to « Dernière étape » while they are on
  /// their way, or when they did not come, for it says so; else the page the
  /// app opens on.
  void _leaveNothingToSort() {
    final channels = ref
        .read(catalogImportProvider)
        ?.parts[ImportPart.channels];
    final over = channels == null || channels == PartState.ready;
    final path = over ? ref.read(openingPageProvider).path : lastStepPath;
    if (over) unawaited(ref.read(setupProvider.notifier).finish());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.go(path);
    });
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

  void _goOn() => context.go(countriesPath);

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context);
    final overview = ref.watch(sortingOverviewProvider).value;
    final pictures = ref.watch(pictureCacheProvider.future);
    final number = NumberFormat.decimalPattern(text.localeName);
    final examples = overview?.examples ?? const <SortingExample>[];
    final shownIndex = examples.isEmpty
        ? 0
        : _example.clamp(0, examples.length - 1);
    final example = examples.isEmpty ? null : examples[shownIndex];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _say(text.sortingResumeLater);
      },
      child: Shortcuts(
        shortcuts: goBackKeys,
        child: Actions(
          actions: {
            GoBackIntent: CallbackAction<GoBackIntent>(
              onInvoke: (_) => _say(text.sortingResumeLater),
            ),
          },
          child: FirstLaunchFrame(
            logo: ScreenOneLogo.small(text.appTitle),
            child: SortedLayout(
              title: text.sortedTitle,
              lead: text.sortedLead,
              figures: overview == null
                  ? const SizedBox.shrink()
                  : FigureRow([
                      (
                        value: number.format(overview.channels),
                        label: text.sortedChannels(
                          overview.channels,
                          number.format(overview.entries),
                        ),
                      ),
                      (
                        value: number.format(overview.genres),
                        label: text.sortedGenres(
                          overview.genres,
                          number.format(overview.categories),
                        ),
                      ),
                      (
                        value: number.format(overview.countries),
                        label: text.sortedCountries(overview.countries),
                      ),
                    ]),
              ledger: overview == null
                  ? const SizedBox.shrink()
                  : Ledger([
                      for (final (index, (value, label)) in [
                        (
                          overview.removed,
                          text.ledgerSeparators(overview.removed),
                        ),
                        (
                          overview.gathered,
                          text.ledgerVersions(overview.gathered),
                        ),
                        (
                          overview.eventChannels,
                          text.ledgerEvents(
                            overview.eventChannels,
                            text.ledgerMatches(
                              overview.matchesTonight,
                              number.format(overview.matchesTonight),
                            ),
                          ),
                        ),
                        (null, text.ledgerGenres),
                        (overview.adult, text.ledgerAdult(overview.adult)),
                      ].indexed)
                        LedgerLine(
                          value == null
                              ? NumberFormat.percentPattern(text.localeName)
                                    .format(overview.withGenre)
                              : number.format(value),
                          label,
                          shown: _lines > index,
                        ),
                    ]),
              beforeAfter: example == null
                  ? const SizedBox.shrink()
                  : BeforeAfter(
                      heading: text.beforeAfter,
                      tabs: [
                        for (final (index, shown) in examples.indexed)
                          ExampleTab(
                            switch (shown.kind) {
                              SortingExampleKind.versions =>
                                text.exampleVersions,
                              SortingExampleKind.backups => text.exampleBackups,
                              SortingExampleKind.matches => text.exampleMatches,
                              SortingExampleKind.decorations =>
                                text.exampleDecorations,
                            },
                            shown: index == shownIndex,
                            onPressed: () => setState(() => _example = index),
                          ),
                      ],
                      title: switch (example.kind) {
                        SortingExampleKind.versions =>
                          text.exampleVersionsTitle(example.entries.length),
                        SortingExampleKind.backups => text.exampleBackupsTitle,
                        SortingExampleKind.matches => text.exampleMatchesTitle,
                        SortingExampleKind.decorations =>
                          text.exampleDecorationsTitle,
                      },
                      beforeLabel: text.exampleBefore,
                      before: [
                        for (final entry in example.entries)
                          RawEntryLine(
                            entry.category,
                            entry.name,
                            dropped: entry.dropped,
                            droppedLabel: text.exampleDropped,
                          ),
                      ],
                      afterLabel: text.exampleAfter,
                      after: [
                        for (final channel in example.channels)
                          CleanChannelLine(
                            channel.name,
                            path: text.channelPath(channel),
                            logo: switch (channel.logo) {
                              null => null,
                              final logo => NetworkPicture(
                                logo,
                                cache: pictures,
                              ),
                            },
                            number: switch (channel.countryNumber) {
                              null => null,
                              final number => text.channelNumber(number),
                            },
                            event: text.matchOf(channel),
                            versions: channel.event == null
                                ? text.versionsOf(channel)
                                : null,
                          ),
                      ],
                    ),
              actions: ButtonRow(
                children: [
                  PrimaryButton(
                    label: text.sortedContinue,
                    icon: null,
                    autofocus: true,
                    onPressed: _goOn,
                  ),
                  GlassButton(
                    label: text.sortingSettings,
                    onPressed: () => _say(text.sortingSettingsLater),
                  ),
                ],
              ),
              notification: NotificationToast(_message, visible: _messageShown),
            ),
          ),
        ),
      ),
    );
  }
}
