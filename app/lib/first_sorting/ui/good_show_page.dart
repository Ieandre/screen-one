import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:screen_one/first_sorting/state/number_examples.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/navigation/go_back.dart';
import 'package:screen_one/navigation/paths.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The end of the first sorting, « Bonne séance » (`Organisation.dc.html`):
/// three tips, then the TV guide.
class GoodShowPage extends ConsumerWidget {
  /// The screen of « Bonne séance ».
  const new({super.key});

  /// The line of the tip on numbers: the [examples] of « Mes chaînes ».
  static String numberText(
    AppLocalizations text,
    List<NumberExample> examples,
  ) => switch (examples) {
    [final first, final second, ...] => text.goodShowNumberTwo(
      first.number,
      first.name,
      second.number,
      second.name,
    ),
    [final first] => text.goodShowNumberOne(first.number, first.name),
    [] => text.goodShowNumberNone,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final examples = ref.watch(numberExamplesProvider).value ?? const [];
    void back() => context.go(myChannelsPath);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: Shortcuts(
        shortcuts: goBackKeys,
        child: Actions(
          actions: {
            GoBackIntent: CallbackAction<GoBackIntent>(onInvoke: (_) => back()),
          },
          child: FirstLaunchFrame(
            logo: ScreenOneLogo.small(text.appTitle),
            child: GoodShowLayout(
              title: text.goodShowTitle,
              tips: [
                GoodShowTip(
                  text.goodShowZapKeys,
                  title: text.goodShowZapTitle,
                  text: text.goodShowZapText,
                  first: true,
                ),
                GoodShowTip(
                  text.goodShowNumberKeys,
                  title: text.goodShowNumberTitle,
                  text: numberText(text, examples),
                ),
                GoodShowTip(
                  text.goodShowSearchKeys,
                  title: text.goodShowSearchTitle,
                  text: text.goodShowSearchText,
                ),
              ],
              actions: ButtonRow(
                children: [
                  PrimaryButton(
                    label: text.goodShowGuide,
                    icon: null,
                    autofocus: true,
                    // Until the TV guide comes: « Mes chaînes », on the
                    // channel last watched.
                    onPressed: () =>
                        context.go(watchLocation(list: MineList.key)),
                  ),
                  GlassButton(
                    label: text.goodShowReview,
                    onPressed: () => context.go(sortedPath),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
