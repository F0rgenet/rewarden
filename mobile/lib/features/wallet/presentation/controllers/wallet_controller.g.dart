// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wallet_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(wallet)
final walletProvider = WalletProvider._();

final class WalletProvider
    extends
        $FunctionalProvider<
          AsyncValue<WalletInfo>,
          WalletInfo,
          FutureOr<WalletInfo>
        >
    with $FutureModifier<WalletInfo>, $FutureProvider<WalletInfo> {
  WalletProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'walletProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$walletHash();

  @$internal
  @override
  $FutureProviderElement<WalletInfo> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<WalletInfo> create(Ref ref) {
    return wallet(ref);
  }
}

String _$walletHash() => r'8740da904774150cf5ad3438477235f5c88d8884';

@ProviderFor(operations)
final operationsProvider = OperationsFamily._();

final class OperationsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<Operation>>,
          List<Operation>,
          FutureOr<List<Operation>>
        >
    with $FutureModifier<List<Operation>>, $FutureProvider<List<Operation>> {
  OperationsProvider._({
    required OperationsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'operationsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$operationsHash();

  @override
  String toString() {
    return r'operationsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<Operation>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<Operation>> create(Ref ref) {
    final argument = this.argument as int;
    return operations(ref, limit: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is OperationsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$operationsHash() => r'c0bda0bbfaee08f24b6d3ae1f00b3555c3a89711';

final class OperationsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<Operation>>, int> {
  OperationsFamily._()
    : super(
        retry: null,
        name: r'operationsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  OperationsProvider call({int limit = 100}) =>
      OperationsProvider._(argument: limit, from: this);

  @override
  String toString() => r'operationsProvider';
}
