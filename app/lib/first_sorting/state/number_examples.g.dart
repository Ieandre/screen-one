// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'number_examples.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The examples of numbers « Bonne séance » gives, from « Mes chaînes » as
/// kept for the subscription.

@ProviderFor(numberExamples)
final numberExamplesProvider = NumberExamplesProvider._();

/// The examples of numbers « Bonne séance » gives, from « Mes chaînes » as
/// kept for the subscription.

final class NumberExamplesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<NumberExample>>,
          List<NumberExample>,
          FutureOr<List<NumberExample>>
        >
    with
        $FutureModifier<List<NumberExample>>,
        $FutureProvider<List<NumberExample>> {
  /// The examples of numbers « Bonne séance » gives, from « Mes chaînes » as
  /// kept for the subscription.
  NumberExamplesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'numberExamplesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$numberExamplesHash();

  @$internal
  @override
  $FutureProviderElement<List<NumberExample>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<NumberExample>> create(Ref ref) {
    return numberExamples(ref);
  }
}

String _$numberExamplesHash() => r'cf0216824eb8a717a5b3059284b49a2406d68d7e';
