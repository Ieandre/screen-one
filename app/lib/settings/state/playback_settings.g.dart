// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'playback_settings.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// How large the subtitles are drawn, on a channel and in the player.

@ProviderFor(subtitlesSize)
final subtitlesSizeProvider = SubtitlesSizeProvider._();

/// How large the subtitles are drawn, on a channel and in the player.

final class SubtitlesSizeProvider
    extends $FunctionalProvider<SubtitlesSize, SubtitlesSize, SubtitlesSize>
    with $Provider<SubtitlesSize> {
  /// How large the subtitles are drawn, on a channel and in the player.
  SubtitlesSizeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subtitlesSizeProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subtitlesSizeHash();

  @$internal
  @override
  $ProviderElement<SubtitlesSize> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SubtitlesSize create(Ref ref) {
    return subtitlesSize(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubtitlesSize value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubtitlesSize>(value),
    );
  }
}

String _$subtitlesSizeHash() => r'6225a634af237bed2830ab637102f2fe8295de17';

/// Which way ↑ zaps on a channel.

@ProviderFor(zapDirection)
final zapDirectionProvider = ZapDirectionProvider._();

/// Which way ↑ zaps on a channel.

final class ZapDirectionProvider
    extends $FunctionalProvider<ZapDirection, ZapDirection, ZapDirection>
    with $Provider<ZapDirection> {
  /// Which way ↑ zaps on a channel.
  ZapDirectionProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'zapDirectionProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$zapDirectionHash();

  @$internal
  @override
  $ProviderElement<ZapDirection> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ZapDirection create(Ref ref) {
    return zapDirection(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ZapDirection value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ZapDirection>(value),
    );
  }
}

String _$zapDirectionHash() => r'31e79ebdb026c28cede1369d9bbaffeeff11b0e8';
