import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/app_services.dart';
import 'package:screen_one/first_sorting/state/my_channels_picker.dart';
import 'package:screen_one/subscriptions/state/active_subscription.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

part 'number_examples.g.dart';

/// A channel of « Mes chaînes » under its number, that « Bonne séance »
/// gives as an example: « 13 pour BFMTV ».
typedef NumberExample = ({int number, String name});

/// The numbers « Bonne séance » would rather give, as the mockup does: 13
/// for BFMTV, 21 for L'Équipe.
const preferredExamples = [13, 21];

/// Two numbered channels of [country] (the TNT in France) that « Mes
/// chaînes » [kept] (numbers by channel key), by number: 13 and 21 if it
/// has them, else the next ones with two figures, else those with one.
/// None without « Mes chaînes » or without a [country].
List<NumberExample> numberExamplesOf(
  Map<String, int>? kept, {
  required String? country,
}) {
  if (kept == null || country == null) return const [];
  final numbers = kept.values.toSet();
  final numbered = [
    for (final channel in countryNumbering(country))
      if (numbers.contains(channel.number))
        (number: channel.number!, name: channel.name),
  ];
  bool preferred(NumberExample example) =>
      preferredExamples.contains(example.number);
  return [
    ...numbered.where(preferred),
    ...numbered.where((example) => !preferred(example) && example.number >= 10),
    ...numbered.where((example) => example.number < 10),
  ].take(2).toList()..sort((a, b) => a.number.compareTo(b.number));
}

/// The examples of numbers « Bonne séance » gives, from « Mes chaînes » as
/// kept for the subscription.
@riverpod
Future<List<NumberExample>> numberExamples(Ref ref) async {
  final source = (await ref.watch(activeSubscriptionProvider.future))?.id;
  if (source == null) return const [];
  final mine = await ref.watch(myChannelsRepositoryProvider.future);
  final (:numbering, shown: _) = await ref.watch(
    myChannelsCountriesProvider.future,
  );
  return numberExamplesOf(await mine.numbers(source), country: numbering);
}
