// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'today_tasks_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Задачи, развёрнутые на сегодня, с признаком выполнения.

@ProviderFor(TodayTasks)
final todayTasksProvider = TodayTasksProvider._();

/// Задачи, развёрнутые на сегодня, с признаком выполнения.
final class TodayTasksProvider
    extends $AsyncNotifierProvider<TodayTasks, List<TodayTask>> {
  /// Задачи, развёрнутые на сегодня, с признаком выполнения.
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
}

String _$todayTasksHash() => r'a8b7719cfad51b863d936e9d51199cd6e897a865';

/// Задачи, развёрнутые на сегодня, с признаком выполнения.

abstract class _$TodayTasks extends $AsyncNotifier<List<TodayTask>> {
  FutureOr<List<TodayTask>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<TodayTask>>, List<TodayTask>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<TodayTask>>, List<TodayTask>>,
              AsyncValue<List<TodayTask>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
