// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'agent_repository.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(agentRepository)
final agentRepositoryProvider = AgentRepositoryProvider._();

final class AgentRepositoryProvider
    extends
        $FunctionalProvider<AgentRepository, AgentRepository, AgentRepository>
    with $Provider<AgentRepository> {
  AgentRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agentRepositoryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agentRepositoryHash();

  @$internal
  @override
  $ProviderElement<AgentRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AgentRepository create(Ref ref) {
    return agentRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AgentRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AgentRepository>(value),
    );
  }
}

String _$agentRepositoryHash() => r'88bf67b740e9d0fc9a68e66da2355e1cfc81a99d';

@ProviderFor(agentTokens)
final agentTokensProvider = AgentTokensProvider._();

final class AgentTokensProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<AgentToken>>,
          List<AgentToken>,
          FutureOr<List<AgentToken>>
        >
    with $FutureModifier<List<AgentToken>>, $FutureProvider<List<AgentToken>> {
  AgentTokensProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'agentTokensProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$agentTokensHash();

  @$internal
  @override
  $FutureProviderElement<List<AgentToken>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<AgentToken>> create(Ref ref) {
    return agentTokens(ref);
  }
}

String _$agentTokensHash() => r'14eddcf9dc681db626d278ed403930ac141017d5';
