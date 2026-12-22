import 'package:screen_one/l10n/app_localizations.dart';
import 'package:screen_one/live/ui/live_text.dart';
import 'package:screen_one_core/screen_one_core.dart';

/// What the search says (`Recherche.dc.html`).
extension SearchWording on AppLocalizations {
  /// The title of the row of [group]: « Films ».
  String searchGroupTitle(SearchGroup group) => switch (group) {
    SearchGroup.films => searchFilms,
    SearchGroup.series => searchSeries,
    SearchGroup.people => searchPeople,
    SearchGroup.channels => searchChannels,
    SearchGroup.programs => searchTonight,
    SearchGroup.countries => searchCountries,
  };

  /// What a notification says of [failure], in a line.
  String voiceFailureOf(VoiceFailure failure) => switch (failure) {
    VoiceOffline() => searchVoiceOffline,
    VoiceRefused() => searchVoiceRefused,
    VoiceUnavailable() => searchVoiceUnavailable,
  };

  /// What a person of [gender] did for the titles of the catalog, in the
  /// order directing, creating, acting: « Réalisatrice et actrice ».
  String rolesOf(PersonGender gender, Set<PersonRole> roles) {
    final name = gender.name;
    final said = [
      for (final role in PersonRole.values)
        if (roles.contains(role))
          switch (role) {
            PersonRole.directing => searchDirecting(name),
            PersonRole.creating => searchCreating(name),
            PersonRole.acting => searchActing(name),
          },
    ];
    if (said.length < 2) return said.firstOrNull ?? '';
    final [first, ...others] = said;
    final rest = [for (final role in others) role.toLowerCase()];
    return searchRoles(
      [first, ...rest.take(rest.length - 1)].join(', '),
      rest.last,
    );
  }

  /// The line under the card of a programme of tonight: its channel, and
  /// « En direct » or when it starts.
  String tonightDetailOf(TonightProgram program, DateTime now) =>
      program.isLiveAt(now)
      ? searchOnAir(program.channel.name)
      : searchAt(program.channel.name, clockOf(program.start));

  /// The line under the card of [channel]: what it shows now ([showing]),
  /// after its country when it is [foreign].
  String channelDetailOf(
    SortedChannel channel,
    String? showing, {
    required bool foreign,
  }) {
    final program =
        showing ??
        channel.event?.title ??
        (channel.genre == ChannelGenre.events
            ? searchNoEventTonight
            : liveNoGuide);
    return foreign
        ? searchForeign(countryName(channel.country), program)
        : program;
  }

  /// How far a programme from [start] to [end] is at [now], from 0 to 1;
  /// null when it has no end, or runs around the clock.
  double? shareOf(DateTime start, DateTime? end, DateTime now) {
    if (end == null) return null;
    final length = end.difference(start);
    if (length > LiveWording.allDay || length <= Duration.zero) return null;
    return (now.difference(start).inSeconds / length.inSeconds).clamp(0, 1);
  }
}
