import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:screen_one/pictures/data/network_picture.dart';
import 'package:screen_one/titles/state/title_rows.dart';
import 'package:screen_one/titles/ui/title_backdrop.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_design_system/screen_one_design_system.dart';

import '../support/titles.dart';

void main() {
  final backdrop = Uri.parse('https://pictures.example/backdrop.jpg');
  final poster = Uri.parse('https://pictures.example/poster.jpg');
  // Never read: no picture is loaded here.
  ImageProvider? picture(Uri? url) => url == null
      ? null
      : NetworkPicture(url, cache: Future.any(const Iterable.empty()));

  test('a title shows its backdrop, else its poster, else nothing', () {
    ImageProvider? shown(Uri? backdrop, Uri? poster) =>
        backdropOf(backdrop, poster: poster, picture: picture);

    expect(shown(backdrop, poster), picture(backdrop));
    expect(shown(null, poster), PosterScene.backdrop(picture(poster)!));
    expect(shown(null, null), isNull);
  });

  test('the poster of a row fills the screen in its large size', () {
    RowTitle row(Uri? poster) =>
        RowTitle(CatalogTitle(work: voyage.copyWith(poster: poster)));

    expect(
      row(Uri.parse('https://image.tmdb.org/t/p/w342/a.jpg')).screenPoster,
      Uri.parse('https://image.tmdb.org/t/p/w780/a.jpg'),
    );
    expect(row(poster).screenPoster, poster);
    expect(row(null).screenPoster, isNull);
  });
}
