import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:screen_one/titles/data/title_matching.dart';
import 'package:screen_one/titles/state/title_services.dart';
import 'package:screen_one/titles/state/title_source.dart';
import 'package:screen_one_core/screen_one_core.dart';
import 'package:screen_one_metadata/screen_one_metadata.dart';
import 'package:screen_one_sorting/screen_one_sorting.dart';

part 'title_rows.g.dart';

/// A title in a row of the showcase: a work of the catalog, and how far it
/// was watched when the row resumes it.
@immutable
final class RowTitle {
  /// The work [title], resumed at [progress], or at the episode [next],
  /// when given.
  const new(this.title, {this.progress, this.next})
    : assert(progress == null || next == null, 'One place to resume.');

  /// The work, with what the metadata source says of it.
  final CatalogTitle title;

  /// Where it resumes: the movie, or the episode watched last.
  final WatchProgress? progress;

  /// Where a series goes on: the episode after the last one finished, not
  /// started yet.
  final WatchKey? next;

  /// The work.
  Work get work => title.work;

  /// Its name: the one of the metadata source, else the provider's.
  String get name => title.metadata?.title ?? title.work.title;

  /// Its backdrop: the one of the metadata source, else the provider's.
  Uri? get backdrop => title.metadata?.backdrop ?? title.work.backdrop;

  /// Its poster: the one of the metadata source, else the provider's.
  Uri? get poster => title.metadata?.poster ?? title.work.poster;

  /// Its poster, large enough to stand in for a backdrop on the whole
  /// screen.
  Uri? get screenPoster => switch (poster) {
    final poster? => largePoster(poster),
    null => null,
  };
}

/// The details of the title [id] of [kind] on the metadata source, through
/// the cache, for the banner of the title selected: its logo, its genres,
/// its length. Null when they cannot be had.
@riverpod
Future<TitleDetails?> showcaseDetails(Ref ref, CatalogKind kind, int id) async {
  final language = ref.watch(metadataLanguageProvider);
  final pages = await ref.watch(titlePagesProvider.future);
  return await pages.details(kind, id, language);
}

/// What the device knows of the logo of a title: `known` once its details
/// were kept, with its `logo` if it has one.
typedef KeptLogo = ({bool known, Uri? logo});

/// The logo of the title [id] of [kind], when its details were kept: the
/// cards of the rows show it without asking the network. It is read again
/// as soon as they are kept, whoever asked them.
@riverpod
Future<KeptLogo> keptLogo(Ref ref, CatalogKind kind, int id) async {
  final language = ref.watch(metadataLanguageProvider);
  final pages = await ref.watch(titlePagesProvider.future);
  if (!ref.mounted) return (known: false, logo: null);
  final kept = pages.detailsKept
      .where((title) => title == (kind, id))
      .listen((_) => ref.invalidateSelf());
  ref.onDispose(kept.cancel);
  final details = await pages.keptDetails(kind, id, language);
  return (known: details != null, logo: details?.logo);
}

/// The titles of the works [keys] of [source], in their order: those that
/// left the catalog are left out, and those not rated for [ages] when
/// given.
Future<List<CatalogTitle>> titlesInOrder(
  WorkRepository works,
  SourceId source,
  List<(CatalogKind, WorkKey)> keys, {
  required MetadataLanguage metadata,
  AgeLimit? ages,
}) async {
  final found = <(CatalogKind, WorkKey), CatalogTitle>{};
  for (final kind in CatalogKind.values) {
    final ofKind = [
      for (final (keyKind, key) in keys)
        if (keyKind == kind) key,
    ];
    if (ofKind.isEmpty) continue;
    for (final title in await works.titlesOf(
      source,
      kind,
      ofKind,
      metadata: metadata,
      ages: ages,
    )) {
      found[(kind, title.work.key)] = title;
    }
  }
  return [for (final key in keys) ?found[key]];
}

/// The titles of [kind] of [source] among [named], in their order: the
/// works the metadata source names there ([isTitle]), held by a list in one
/// of [languages] (all when empty), but [leftOut]; and those not rated for
/// [ages] when given.
Future<List<CatalogTitle>> titlesNamed(
  WorkRepository works,
  SourceId source,
  CatalogKind kind,
  List<TitleSummary> named, {
  required Set<String> languages,
  required MetadataLanguage metadata,
  Set<WorkKey> leftOut = const {},
  AgeLimit? ages,
}) async {
  if (named.isEmpty) return const [];
  final found = await works.titled(
    source,
    kind,
    {
      for (final title in named) ...[
        titleKeyOf(title.title),
        if (title.originalTitle case final original?) titleKeyOf(original),
      ],
    },
    languages: languages,
    metadata: metadata,
    ages: ages,
  );
  final shown = {...leftOut};
  return [
    for (final title in named)
      for (final candidate in found)
        if (isTitle(candidate, title) && shown.add(candidate.work.key))
          candidate.copyWith(metadata: title),
  ];
}
