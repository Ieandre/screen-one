import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/state/live_list.dart';
import 'package:screen_one/live/state/live_programs.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

/// The programme on air on [live], as the minutes go by: null while it is
/// read, or when the guide does not know it.
TimedProgram? onAirOf(WidgetRef ref, LiveChannel live) =>
    ref.watch(liveProgramsProvider(live.channel)).value?.now;

/// The time, to the minute.
DateTime minuteOf(WidgetRef ref) =>
    ref.watch(minuteProvider).value ?? ref.read(clockProvider).now();

/// The card of the channel of [live] in a row of a showcase: the picture of
/// the programme on air, the logo of the channel, or its name, and how far
/// the programme is.
class LiveShowcaseCard extends ConsumerWidget {
  /// The card of [live], showing its pictures through [picture].
  const new({
    required this.live,
    required this.state,
    required this.picture,
    super.key,
  });

  /// The channel.
  final LiveChannel live;

  /// How it is shown.
  final ShowcaseCardState state;

  /// The picture at an address.
  final ImageProvider? Function(Uri?) picture;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final program = onAirOf(ref, live);
    return ShowcaseCard(
      live: true,
      title: live.channel.name,
      image: picture(program?.program.image),
      logo: picture(live.channel.logo),
      progress: text.progressOf(program, minuteOf(ref)),
      state: state,
    );
  }
}

/// The banner of the channel of [live] in a showcase: the programme on
/// air, the channel and when it runs, its summary, and what is left of it.
class LiveShowcaseBanner extends ConsumerWidget {
  /// The banner of [live].
  const new({required this.live, super.key});

  /// The channel.
  final LiveChannel live;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = AppLocalizations.of(context);
    final program = onAirOf(ref, live);
    final now = minuteOf(ref);
    final said = text.programOf(live.channel, program);
    final guide = program?.program;
    return ShowcaseHero(
      live: true,
      title: said.title,
      info: [live.channel.name, said.time].join(' · '),
      badges: said.badges,
      overview: guide?.description ?? said.meta,
      progress: text.progressOf(program, now),
      progressLabel: text.remainingOf(program, now),
    );
  }
}
