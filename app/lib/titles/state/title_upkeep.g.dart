// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'title_upkeep.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How many times the movies and series were matched again while the app
/// runs: the rows read them again.

@ProviderFor(TitleRevision)
final titleRevisionProvider = TitleRevisionProvider._();

/// How many times the movies and series were matched again while the app
/// runs: the rows read them again.
final class TitleRevisionProvider
    extends $NotifierProvider<TitleRevision, int> {
  /// How many times the movies and series were matched again while the app
  /// runs: the rows read them again.
  TitleRevisionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleRevisionProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleRevisionHash();

  @$internal
  @override
  TitleRevision create() => TitleRevision();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$titleRevisionHash() => r'eb8d8088aa522cdd9b423af127ae214d11962a45';

/// How many times the movies and series were matched again while the app
/// runs: the rows read them again.

abstract class _$TitleRevision extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// How far the versions kept are grouped into works, from 0 to 1, as the
/// app opens (`TitleUpkeep`): null until the app knows whether they need
/// to be, 1 once they are, or need not be. Grouping them takes a while,
/// once, after an update of the app: the opening waits for it, and says so.

@ProviderFor(WorksGrouping)
final worksGroupingProvider = WorksGroupingProvider._();

/// How far the versions kept are grouped into works, from 0 to 1, as the
/// app opens (`TitleUpkeep`): null until the app knows whether they need
/// to be, 1 once they are, or need not be. Grouping them takes a while,
/// once, after an update of the app: the opening waits for it, and says so.
final class WorksGroupingProvider
    extends $NotifierProvider<WorksGrouping, double?> {
  /// How far the versions kept are grouped into works, from 0 to 1, as the
  /// app opens (`TitleUpkeep`): null until the app knows whether they need
  /// to be, 1 once they are, or need not be. Grouping them takes a while,
  /// once, after an update of the app: the opening waits for it, and says so.
  WorksGroupingProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'worksGroupingProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$worksGroupingHash();

  @$internal
  @override
  WorksGrouping create() => WorksGrouping();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(double? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<double?>(value),
    );
  }
}

String _$worksGroupingHash() => r'bd19bd7f780613101a1e0504d141fc0804d21ec7';

/// How far the versions kept are grouped into works, from 0 to 1, as the
/// app opens (`TitleUpkeep`): null until the app knows whether they need
/// to be, 1 once they are, or need not be. Grouping them takes a while,
/// once, after an update of the app: the opening waits for it, and says so.

abstract class _$WorksGrouping extends $Notifier<double?> {
  double? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<double?, double?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<double?, double?>,
              double?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// The languages whose movies and series are shown: the viewer's
/// (`viewerLanguage`), else the language of the interface, if a list of
/// the catalog is in it (DECISIONS.md, findings « Films et séries », and
/// point 8, « Paramètres »). All of them when no list is: a provider may
/// not say the language of its lists.
///
/// The sound chosen in the settings hides nothing: a title of a French
/// list often holds the original sound too, which its name does not tell.

@ProviderFor(shownLanguages)
final shownLanguagesProvider = ShownLanguagesFamily._();

/// The languages whose movies and series are shown: the viewer's
/// (`viewerLanguage`), else the language of the interface, if a list of
/// the catalog is in it (DECISIONS.md, findings « Films et séries », and
/// point 8, « Paramètres »). All of them when no list is: a provider may
/// not say the language of its lists.
///
/// The sound chosen in the settings hides nothing: a title of a French
/// list often holds the original sound too, which its name does not tell.

final class ShownLanguagesProvider
    extends
        $FunctionalProvider<
          AsyncValue<Set<String>>,
          Set<String>,
          FutureOr<Set<String>>
        >
    with $FutureModifier<Set<String>>, $FutureProvider<Set<String>> {
  /// The languages whose movies and series are shown: the viewer's
  /// (`viewerLanguage`), else the language of the interface, if a list of
  /// the catalog is in it (DECISIONS.md, findings « Films et séries », and
  /// point 8, « Paramètres »). All of them when no list is: a provider may
  /// not say the language of its lists.
  ///
  /// The sound chosen in the settings hides nothing: a title of a French
  /// list often holds the original sound too, which its name does not tell.
  ShownLanguagesProvider._({
    required ShownLanguagesFamily super.from,
    required CatalogKind super.argument,
  }) : super(
         retry: null,
         name: r'shownLanguagesProvider',
         isAutoDispose: false,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shownLanguagesHash();

  @override
  String toString() {
    return r'shownLanguagesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<Set<String>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<Set<String>> create(Ref ref) {
    final argument = this.argument as CatalogKind;
    return shownLanguages(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is ShownLanguagesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shownLanguagesHash() => r'ce88dc936b55218385f8411f5c024d08e6953dfe';

/// The languages whose movies and series are shown: the viewer's
/// (`viewerLanguage`), else the language of the interface, if a list of
/// the catalog is in it (DECISIONS.md, findings « Films et séries », and
/// point 8, « Paramètres »). All of them when no list is: a provider may
/// not say the language of its lists.
///
/// The sound chosen in the settings hides nothing: a title of a French
/// list often holds the original sound too, which its name does not tell.

final class ShownLanguagesFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<Set<String>>, CatalogKind> {
  ShownLanguagesFamily._()
    : super(
        retry: null,
        name: r'shownLanguagesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: false,
      );

  /// The languages whose movies and series are shown: the viewer's
  /// (`viewerLanguage`), else the language of the interface, if a list of
  /// the catalog is in it (DECISIONS.md, findings « Films et séries », and
  /// point 8, « Paramètres »). All of them when no list is: a provider may
  /// not say the language of its lists.
  ///
  /// The sound chosen in the settings hides nothing: a title of a French
  /// list often holds the original sound too, which its name does not tell.

  ShownLanguagesProvider call(CatalogKind kind) =>
      ShownLanguagesProvider._(argument: kind, from: this);

  @override
  String toString() => r'shownLanguagesProvider';
}

/// The matcher of the works with the metadata source.

@ProviderFor(titleMatcher)
final titleMatcherProvider = TitleMatcherProvider._();

/// The matcher of the works with the metadata source.

final class TitleMatcherProvider
    extends
        $FunctionalProvider<
          AsyncValue<TitleMatcher>,
          TitleMatcher,
          FutureOr<TitleMatcher>
        >
    with $FutureModifier<TitleMatcher>, $FutureProvider<TitleMatcher> {
  /// The matcher of the works with the metadata source.
  TitleMatcherProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleMatcherProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleMatcherHash();

  @$internal
  @override
  $FutureProviderElement<TitleMatcher> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<TitleMatcher> create(Ref ref) {
    return titleMatcher(ref);
  }
}

String _$titleMatcherHash() => r'526f8ba6c6614da543883bc8531b2996ff36ea45';

/// Keeps the movies and series ready while the app runs: their versions
/// grouped, if the catalog was imported before the works existed, then
/// matched with the metadata source, the last added first, a few each
/// second, until every one has been searched.

@ProviderFor(TitleUpkeep)
final titleUpkeepProvider = TitleUpkeepProvider._();

/// Keeps the movies and series ready while the app runs: their versions
/// grouped, if the catalog was imported before the works existed, then
/// matched with the metadata source, the last added first, a few each
/// second, until every one has been searched.
final class TitleUpkeepProvider extends $NotifierProvider<TitleUpkeep, bool> {
  /// Keeps the movies and series ready while the app runs: their versions
  /// grouped, if the catalog was imported before the works existed, then
  /// matched with the metadata source, the last added first, a few each
  /// second, until every one has been searched.
  TitleUpkeepProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'titleUpkeepProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$titleUpkeepHash();

  @$internal
  @override
  TitleUpkeep create() => TitleUpkeep();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(bool value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<bool>(value),
    );
  }
}

String _$titleUpkeepHash() => r'e6e9e86264f3949250236c4a4eb2efb9f2fad511';

/// Keeps the movies and series ready while the app runs: their versions
/// grouped, if the catalog was imported before the works existed, then
/// matched with the metadata source, the last added first, a few each
/// second, until every one has been searched.

abstract class _$TitleUpkeep extends $Notifier<bool> {
  bool build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<bool, bool>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<bool, bool>,
              bool,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
