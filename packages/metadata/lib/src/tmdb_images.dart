import 'package:screen_one_metadata/src/tmdb_json.dart';

/// The widths the pictures of TMDB are asked in: the one place to change
/// them.
///
/// Chosen for a 1080p TV screen without wasting bandwidth or memory: the app
/// never loads an original, and decodes each picture at its display size
/// (DECISIONS.md, points 5 and 9). TMDB serves each kind of picture in a few
/// widths only, given in brackets.
abstract final class TmdbImageSize {
  /// Posters, 186 pixels wide in a row and a little more when selected
  /// (w92, w154, w185, w342, w500, w780).
  static const poster = 'w342';

  /// Posters filling half a screen, for a title without a backdrop.
  static const largePoster = 'w780';

  /// Backdrops, full screen behind the pages and the banner, under veils
  /// that hide the upscaling (w300, w780, w1280).
  static const backdrop = 'w1280';

  /// Logos of titles, over the backdrop of a page
  /// (w45, w92, w154, w185, w300, w500).
  static const logo = 'w500';

  /// Photos of the cast, small and round (w45, w185, h632).
  static const profile = 'w185';

  /// Pictures of episodes, 16:9 thumbnails; the largest before the original
  /// (w92, w185, w300).
  static const still = 'w300';
}

/// The address of the TMDB picture [path] (`/abc.jpg`) in [size]; null
/// without a path.
Uri? tmdbImage(Object? path, String size) {
  final file = readText(path);
  if (file == null) return null;
  return Uri.https(_host, '/t/p/$size${file.startsWith('/') ? '' : '/'}$file');
}

/// The [poster] of a title in the size that fills half a screen, when it is
/// one of TMDB; else as it is.
Uri largePoster(Uri poster) {
  const kept = '/t/p/${TmdbImageSize.poster}/';
  return poster.host == _host && poster.path.startsWith(kept)
      ? poster.replace(
          path:
              '/t/p/${TmdbImageSize.largePoster}/'
              '${poster.path.substring(kept.length)}',
        )
      : poster;
}

const _host = 'image.tmdb.org';

/// A picture listed in the `images` of a title.
typedef _Picture = ({String path, String? language, double votes});

List<_Picture> _pictures(Object? list) => [
  for (final json in readObjects(list))
    if (readText(json['file_path']) case final path?)
      (
        path: path,
        language: readText(json['iso_639_1'])?.toLowerCase(),
        votes: readDouble(json['vote_average']) ?? 0,
      ),
];

/// The best of [pictures] in [language] (null: without text) by
/// [isBetter]; the first one on a tie.
_Picture? _best(
  Iterable<_Picture> pictures,
  String? language,
  bool Function(_Picture a, _Picture b) isBetter,
) {
  _Picture? best;
  for (final picture in pictures.where((p) => p.language == language)) {
    if (best == null || isBetter(picture, best)) best = picture;
  }
  return best;
}

bool _betterRated(_Picture a, _Picture b) => a.votes > b.votes;

bool _isPng(String path) => path.toLowerCase().endsWith('.png');

/// The logo of a title, from the `logos` of its images: in [language], else
/// in English, else without text. Within a language, a PNG first, then the
/// best rated.
///
/// Flutter cannot draw SVG: an SVG logo is asked as a PNG, which TMDB draws
/// from it.
Uri? chooseLogo(Object? logos, String language) {
  final pictures = _pictures(logos);
  for (final wanted in [language.toLowerCase(), 'en', null]) {
    final best = _best(
      pictures,
      wanted,
      (a, b) => _isPng(a.path) == _isPng(b.path)
          ? _betterRated(a, b)
          : _isPng(a.path),
    );
    if (best != null) {
      final path = best.path;
      return tmdbImage(
        path.toLowerCase().endsWith('.svg')
            ? '${path.substring(0, path.length - 4)}.png'
            : path,
        TmdbImageSize.logo,
      );
    }
  }
  return null;
}

/// The poster of a title, on its page: in [language], else without text
/// (DECISIONS.md, point 5).
///
/// [current], the one TMDB gives for the language asked, is kept when it
/// fits; else the best rated of [posters] that fits; else [current] anyway,
/// rather than none.
Uri? choosePoster(Object? current, Object? posters, String language) => _choose(
  current,
  posters,
  [language.toLowerCase(), null],
  TmdbImageSize.poster,
);

/// The backdrop of a title, on its page: without text, as the logo of the
/// title goes over it.
///
/// [current], the one TMDB gives, is kept when it has no text; else the best
/// rated of [backdrops] without text; else [current] anyway, rather than
/// none.
Uri? chooseBackdrop(Object? current, Object? backdrops) =>
    _choose(current, backdrops, const [null], TmdbImageSize.backdrop);

Uri? _choose(
  Object? current,
  Object? list,
  List<String?> languages,
  String size,
) {
  final pictures = _pictures(list);
  final path = readText(current);
  final fits = pictures.any(
    (p) => p.path == path && languages.contains(p.language),
  );
  if (!fits) {
    for (final language in languages) {
      final best = _best(pictures, language, _betterRated);
      if (best != null) return tmdbImage(best.path, size);
    }
  }
  return tmdbImage(path, size);
}
