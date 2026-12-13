// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'balance_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(coinsBalance)
final coinsBalanceProvider = CoinsBalanceProvider._();

final class CoinsBalanceProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  CoinsBalanceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'coinsBalanceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$coinsBalanceHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return coinsBalance(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$coinsBalanceHash() => r'07683f10da5d297c18714a48deb7954910fcaefa';
