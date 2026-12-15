// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rewards_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(rewards)
final rewardsProvider = RewardsProvider._();

final class RewardsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Reward>>,
          List<Reward>,
          FutureOr<List<Reward>>
        >
    with $FutureModifier<List<Reward>>, $FutureProvider<List<Reward>> {
  RewardsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'rewardsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$rewardsHash();

  @$internal
  @override
  $FutureProviderElement<List<Reward>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Reward>> create(Ref ref) {
    return rewards(ref);
  }
}

String _$rewardsHash() => r'ab208b14089299100e44da0d1b542350676d8c14';
