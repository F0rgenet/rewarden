// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(StatsPeriodDays)
final statsPeriodDaysProvider = StatsPeriodDaysProvider._();

final class StatsPeriodDaysProvider
    extends $NotifierProvider<StatsPeriodDays, int> {
  StatsPeriodDaysProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'statsPeriodDaysProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$statsPeriodDaysHash();

  @$internal
  @override
  StatsPeriodDays create() => StatsPeriodDays();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$statsPeriodDaysHash() => r'71dfb8f995428d956902806330064d0e4ea7ff27';

abstract class _$StatsPeriodDays extends $Notifier<int> {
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

@ProviderFor(streak)
final streakProvider = StreakProvider._();

final class StreakProvider
    extends
        $FunctionalProvider<
          AsyncValue<StreakInfo>,
          StreakInfo,
          FutureOr<StreakInfo>
        >
    with $FutureModifier<StreakInfo>, $FutureProvider<StreakInfo> {
  StreakProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'streakProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$streakHash();

  @$internal
  @override
  $FutureProviderElement<StreakInfo> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<StreakInfo> create(Ref ref) {
    return streak(ref);
  }
}

String _$streakHash() => r'178d70f25f33bbc7c7b1d546ac1690da361baec8';

@ProviderFor(stats)
final statsProvider = StatsFamily._();

final class StatsProvider
    extends
        $FunctionalProvider<
          AsyncValue<StatsData>,
          StatsData,
          FutureOr<StatsData>
        >
    with $FutureModifier<StatsData>, $FutureProvider<StatsData> {
  StatsProvider._({
    required StatsFamily super.from,
    required int super.argument,
  }) : super(
         retry: null,
         name: r'statsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$statsHash();

  @override
  String toString() {
    return r'statsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<StatsData> $createElement($ProviderPointer pointer) =>
      $FutureProviderElement(pointer);

  @override
  FutureOr<StatsData> create(Ref ref) {
    final argument = this.argument as int;
    return stats(ref, days: argument);
  }

  @override
  bool operator ==(Object other) {
    return other is StatsProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$statsHash() => r'f7640dbf261cf034b158685490164d9a21a3d498';

final class StatsFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<StatsData>, int> {
  StatsFamily._()
    : super(
        retry: null,
        name: r'statsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  StatsProvider call({required int days}) =>
      StatsProvider._(argument: days, from: this);

  @override
  String toString() => r'statsProvider';
}
