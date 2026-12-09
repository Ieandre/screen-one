import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_database/src/catalog/rows.dart';
import 'package:screen_one_database/src/database.dart';

/// The columns of a staged program, in the order of [stagedProgram].
const programColumns =
    'channel, starts_at, ends_at, title, subtitle, description, categories, '
    'season, episode, year, rating, is_new, image';

/// Guide identifiers are compared without case: the key of [channelId].
String channelKey(String channelId) => channelId.toLowerCase();

/// Genres are stored one per line.
const _separator = '\n';

/// The values of a staged channel: key, identifier, names, logo.
List<Object?> stagedChannel(GuideChannel channel) => [
  channelKey(channel.id),
  channel.id,
  channel.names.join(_separator),
  channel.logo?.toString(),
];

/// The values of a staged program, in the order of [programColumns].
List<Object?> stagedProgram(GuideProgram program) => [
  channelKey(program.channelId),
  toSeconds(program.start),
  toSeconds(program.end),
  program.title,
  program.subtitle,
  program.description,
  if (program.categories.isEmpty) null else program.categories.join(_separator),
  program.season,
  program.episode,
  program.year,
  program.rating,
  if (program.isNew) 1 else 0,
  program.image?.toString(),
];

/// The program stored in [row], on the channel named [channelId].
GuideProgram programOf(GuideProgramRow row, String channelId) => GuideProgram(
  channelId: channelId,
  start: fromSeconds(row.startsAt)!,
  end: fromSeconds(row.endsAt),
  title: row.title,
  subtitle: row.subtitle,
  description: row.description,
  categories: row.categories?.split(_separator) ?? const [],
  season: row.season,
  episode: row.episode,
  year: row.year,
  rating: row.rating,
  isNew: row.isNew,
  image: uriOf(row.image),
);
