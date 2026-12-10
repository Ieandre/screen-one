// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_programs.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The time, at the start of each minute: what the clock and the guide
/// show follows it.

@ProviderFor(minute)
final minuteProvider = MinuteProvider._();

/// The time, at the start of each minute: what the clock and the guide
/// show follows it.

final class MinuteProvider
    extends
        $FunctionalProvider<AsyncValue<DateTime>, DateTime, Stream<DateTime>>
    with $FutureModifier<DateTime>, $StreamProvider<DateTime> {
  /// The time, at the start of each minute: what the clock and the guide
  /// show follows it.
  MinuteProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'minuteProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$minuteHash();

  @$internal
  @override
  $StreamProviderElement<DateTime> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<DateTime> create(Ref ref) {
    return minute(ref);
  }
}

String _$minuteHash() => r'736117a2b4872f056f23b8592d4566d74919b5e7';

/// What [channel] shows now, and next, as the minutes go by.

@ProviderFor(livePrograms)
final liveProgramsProvider = LiveProgramsFamily._();

/// What [channel] shows now, and next, as the minutes go by.

final class LiveProgramsProvider
    extends
        $FunctionalProvider<
          AsyncValue<LivePrograms>,
          LivePrograms,
          FutureOr<LivePrograms>
        >
    with $FutureModifier<LivePrograms>, $FutureProvider<LivePrograms> {
  /// What [channel] shows now, and next, as the minutes go by.
  LiveProgramsProvider._({
    required LiveProgramsFamily super.from,
    required SortedChannel super.argument,
  }) : super(
         retry: null,
         name: r'liveProgramsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$liveProgramsHash();

  @override
  String toString() {
    return r'liveProgramsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<LivePrograms> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<LivePrograms> create(Ref ref) {
    final argument = this.argument as SortedChannel;
    return livePrograms(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is LiveProgramsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$liveProgramsHash() => r'a3e9384b152dada477bd155440d945d3ae6a1944';

/// What [channel] shows now, and next, as the minutes go by.

final class LiveProgramsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<LivePrograms>, SortedChannel> {
  LiveProgramsFamily._()
    : super(
        retry: null,
        name: r'liveProgramsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// What [channel] shows now, and next, as the minutes go by.

  LiveProgramsProvider call(SortedChannel channel) =>
      LiveProgramsProvider._(argument: channel, from: this);

  @override
  String toString() => r'liveProgramsProvider';
}
