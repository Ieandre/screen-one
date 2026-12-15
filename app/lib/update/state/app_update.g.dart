// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_update.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Where the app learns of its latest version. Tests give their own.

@ProviderFor(releaseFeed)
final releaseFeedProvider = ReleaseFeedProvider._();

/// Where the app learns of its latest version. Tests give their own.

final class ReleaseFeedProvider
    extends $FunctionalProvider<ReleaseFeed, ReleaseFeed, ReleaseFeed>
    with $Provider<ReleaseFeed> {
  /// Where the app learns of its latest version. Tests give their own.
  ReleaseFeedProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'releaseFeedProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$releaseFeedHash();

  @$internal
  @override
  $ProviderElement<ReleaseFeed> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ReleaseFeed create(Ref ref) {
    return releaseFeed(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReleaseFeed value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReleaseFeed>(value),
    );
  }
}

String _$releaseFeedHash() => r'd9f1773bb1ac0f5d500fe89dd3e488768246bd54';

/// Where the new versions are downloaded. Tests give their own.

@ProviderFor(updateDownloads)
final updateDownloadsProvider = UpdateDownloadsProvider._();

/// Where the new versions are downloaded. Tests give their own.

final class UpdateDownloadsProvider
    extends
        $FunctionalProvider<
          AsyncValue<UpdateDownloads>,
          UpdateDownloads,
          FutureOr<UpdateDownloads>
        >
    with $FutureModifier<UpdateDownloads>, $FutureProvider<UpdateDownloads> {
  /// Where the new versions are downloaded. Tests give their own.
  UpdateDownloadsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateDownloadsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateDownloadsHash();

  @$internal
  @override
  $FutureProviderElement<UpdateDownloads> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<UpdateDownloads> create(Ref ref) {
    return updateDownloads(ref);
  }
}

String _$updateDownloadsHash() => r'0773f5d925ac2d0b9a8467f72b1fadb1077188b9';

/// What installs the new versions. Tests give their own.

@ProviderFor(updateInstaller)
final updateInstallerProvider = UpdateInstallerProvider._();

/// What installs the new versions. Tests give their own.

final class UpdateInstallerProvider
    extends
        $FunctionalProvider<UpdateInstaller, UpdateInstaller, UpdateInstaller>
    with $Provider<UpdateInstaller> {
  /// What installs the new versions. Tests give their own.
  UpdateInstallerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'updateInstallerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$updateInstallerHash();

  @$internal
  @override
  $ProviderElement<UpdateInstaller> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  UpdateInstaller create(Ref ref) {
    return updateInstaller(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateInstaller value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateInstaller>(value),
    );
  }
}

String _$updateInstallerHash() => r'e7041a6efcbad66a1cce3c0ef0f4a81151bf1754';

/// The update of the app (DECISIONS.md, point 2): it asks GitHub for the
/// latest version, after the opening and then once a day, and when asked;
/// a newer one is downloaded, then installed by the system once the viewer
/// confirms.

@ProviderFor(AppUpdate)
final appUpdateProvider = AppUpdateProvider._();

/// The update of the app (DECISIONS.md, point 2): it asks GitHub for the
/// latest version, after the opening and then once a day, and when asked;
/// a newer one is downloaded, then installed by the system once the viewer
/// confirms.
final class AppUpdateProvider
    extends $NotifierProvider<AppUpdate, UpdateState> {
  /// The update of the app (DECISIONS.md, point 2): it asks GitHub for the
  /// latest version, after the opening and then once a day, and when asked;
  /// a newer one is downloaded, then installed by the system once the viewer
  /// confirms.
  AppUpdateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appUpdateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appUpdateHash();

  @$internal
  @override
  AppUpdate create() => AppUpdate();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(UpdateState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<UpdateState>(value),
    );
  }
}

String _$appUpdateHash() => r'2eab4e266f50a48db1a1ad42400d6e469d20a51f';

/// The update of the app (DECISIONS.md, point 2): it asks GitHub for the
/// latest version, after the opening and then once a day, and when asked;
/// a newer one is downloaded, then installed by the system once the viewer
/// confirms.

abstract class _$AppUpdate extends $Notifier<UpdateState> {
  UpdateState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<UpdateState, UpdateState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<UpdateState, UpdateState>,
              UpdateState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
