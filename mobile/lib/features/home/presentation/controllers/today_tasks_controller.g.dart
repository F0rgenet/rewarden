// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_tasks_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(TodayTasks)
final todayTasksProvider = TodayTasksProvider._();

final class TodayTasksProvider
    extends $NotifierProvider<TodayTasks, List<TaskFixture>> {
  TodayTasksProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'todayTasksProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$todayTasksHash();

  @$internal
  @override
  TodayTasks create() => TodayTasks();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<TaskFixture> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<TaskFixture>>(value),
    );
  }
}

String _$todayTasksHash() => r'5fdccc0016cea6272fd673c92a9c219e3b329c3f';

abstract class _$TodayTasks extends $Notifier<List<TaskFixture>> {
  List<TaskFixture> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<List<TaskFixture>, List<TaskFixture>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<List<TaskFixture>, List<TaskFixture>>,
              List<TaskFixture>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
