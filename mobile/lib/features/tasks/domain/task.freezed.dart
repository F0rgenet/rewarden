// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Task {

 String get id; String get title; String? get description; TaskCategory? get category; int get rewardCoins; DateTime get startDate; RecurrenceType? get recurrenceType; List<int> get recurrenceDays; DateTime? get recurrenceEndDate; bool get isActive;
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCopyWith<Task> get copyWith => _$TaskCopyWithImpl<Task>(this as Task, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Task;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Task&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.rewardCoins, _this.rewardCoins) || other.rewardCoins == _this.rewardCoins)&&(identical(other.startDate, _this.startDate) || other.startDate == _this.startDate)&&(identical(other.recurrenceType, _this.recurrenceType) || other.recurrenceType == _this.recurrenceType)&&const DeepCollectionEquality().equals(other.recurrenceDays, _this.recurrenceDays)&&(identical(other.recurrenceEndDate, _this.recurrenceEndDate) || other.recurrenceEndDate == _this.recurrenceEndDate)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive));
}


@override
int get hashCode {
  final _this = this as Task;
  return Object.hash(runtimeType,_this.id,_this.title,_this.description,_this.category,_this.rewardCoins,_this.startDate,_this.recurrenceType,const DeepCollectionEquality().hash(_this.recurrenceDays),_this.recurrenceEndDate,_this.isActive);
}

@override
String toString() {
  final _this = this as Task;
  return 'Task(id: ${_this.id}, title: ${_this.title}, description: ${_this.description}, category: ${_this.category}, rewardCoins: ${_this.rewardCoins}, startDate: ${_this.startDate}, recurrenceType: ${_this.recurrenceType}, recurrenceDays: ${_this.recurrenceDays}, recurrenceEndDate: ${_this.recurrenceEndDate}, isActive: ${_this.isActive})';
}


}

/// @nodoc
abstract mixin class $TaskCopyWith<$Res>  {
  factory $TaskCopyWith(Task value, $Res Function(Task) _then) = _$TaskCopyWithImpl;
@useResult
$Res call({
 String id, String title, String? description, TaskCategory? category, int rewardCoins, DateTime startDate, RecurrenceType? recurrenceType, List<int> recurrenceDays, DateTime? recurrenceEndDate, bool isActive
});




}
/// @nodoc
class _$TaskCopyWithImpl<$Res>
    implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._self, this._then);

  final Task _self;
  final $Res Function(Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? category = freezed,Object? rewardCoins = null,Object? startDate = null,Object? recurrenceType = freezed,Object? recurrenceDays = null,Object? recurrenceEndDate = freezed,Object? isActive = null,}) {
  return _then(Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TaskCategory?,rewardCoins: null == rewardCoins ? _self.rewardCoins : rewardCoins // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,recurrenceType: freezed == recurrenceType ? _self.recurrenceType : recurrenceType // ignore: cast_nullable_to_non_nullable
as RecurrenceType?,recurrenceDays: null == recurrenceDays ? _self.recurrenceDays : recurrenceDays // ignore: cast_nullable_to_non_nullable
as List<int>,recurrenceEndDate: freezed == recurrenceEndDate ? _self.recurrenceEndDate : recurrenceEndDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Task].
extension TaskPatterns on Task {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Task value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Task value)  $default,){
final _that = this;
switch (_that) {
case _Task():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Task value)?  $default,){
final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String title,  String? description,  TaskCategory? category,  int rewardCoins,  DateTime startDate,  RecurrenceType? recurrenceType,  List<int> recurrenceDays,  DateTime? recurrenceEndDate,  bool isActive)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.rewardCoins,_that.startDate,_that.recurrenceType,_that.recurrenceDays,_that.recurrenceEndDate,_that.isActive);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String title,  String? description,  TaskCategory? category,  int rewardCoins,  DateTime startDate,  RecurrenceType? recurrenceType,  List<int> recurrenceDays,  DateTime? recurrenceEndDate,  bool isActive)  $default,) {final _that = this;
switch (_that) {
case _Task():
return $default(_that.id,_that.title,_that.description,_that.category,_that.rewardCoins,_that.startDate,_that.recurrenceType,_that.recurrenceDays,_that.recurrenceEndDate,_that.isActive);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String title,  String? description,  TaskCategory? category,  int rewardCoins,  DateTime startDate,  RecurrenceType? recurrenceType,  List<int> recurrenceDays,  DateTime? recurrenceEndDate,  bool isActive)?  $default,) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.title,_that.description,_that.category,_that.rewardCoins,_that.startDate,_that.recurrenceType,_that.recurrenceDays,_that.recurrenceEndDate,_that.isActive);case _:
  return null;

}
}

}

/// @nodoc


class _Task extends Task {
  const _Task({required this.id, required this.title, this.description, this.category, required this.rewardCoins, required this.startDate, this.recurrenceType,  List<int> recurrenceDays = const [], this.recurrenceEndDate, this.isActive = true}): _recurrenceDays = recurrenceDays,super._();
  

@override final  String id;
@override final  String title;
@override final  String? description;
@override final  TaskCategory? category;
@override final  int rewardCoins;
@override final  DateTime startDate;
@override final  RecurrenceType? recurrenceType;
 final  List<int> _recurrenceDays;
@override@JsonKey() List<int> get recurrenceDays {
  if (_recurrenceDays is EqualUnmodifiableListView) return _recurrenceDays;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_recurrenceDays);
}

@override final  DateTime? recurrenceEndDate;
@override@JsonKey() final  bool isActive;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskCopyWith<_Task> get copyWith => __$TaskCopyWithImpl<_Task>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Task&&(identical(other.id, id) || other.id == id)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.rewardCoins, rewardCoins) || other.rewardCoins == rewardCoins)&&(identical(other.startDate, startDate) || other.startDate == startDate)&&(identical(other.recurrenceType, recurrenceType) || other.recurrenceType == recurrenceType)&&const DeepCollectionEquality().equals(other.recurrenceDays, _recurrenceDays)&&(identical(other.recurrenceEndDate, recurrenceEndDate) || other.recurrenceEndDate == recurrenceEndDate)&&(identical(other.isActive, isActive) || other.isActive == isActive));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,title,description,category,rewardCoins,startDate,recurrenceType,const DeepCollectionEquality().hash(_recurrenceDays),recurrenceEndDate,isActive);
}

@override
String toString() {
    return 'Task(id: $id, title: $title, description: $description, category: $category, rewardCoins: $rewardCoins, startDate: $startDate, recurrenceType: $recurrenceType, recurrenceDays: $recurrenceDays, recurrenceEndDate: $recurrenceEndDate, isActive: $isActive)';
}


}

/// @nodoc
abstract mixin class _$TaskCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory _$TaskCopyWith(_Task value, $Res Function(_Task) _then) = __$TaskCopyWithImpl;
@override @useResult
$Res call({
 String id, String title, String? description, TaskCategory? category, int rewardCoins, DateTime startDate, RecurrenceType? recurrenceType, List<int> recurrenceDays, DateTime? recurrenceEndDate, bool isActive
});




}
/// @nodoc
class __$TaskCopyWithImpl<$Res>
    implements _$TaskCopyWith<$Res> {
  __$TaskCopyWithImpl(this._self, this._then);

  final _Task _self;
  final $Res Function(_Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? title = null,Object? description = freezed,Object? category = freezed,Object? rewardCoins = null,Object? startDate = null,Object? recurrenceType = freezed,Object? recurrenceDays = null,Object? recurrenceEndDate = freezed,Object? isActive = null,}) {
  return _then(_Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TaskCategory?,rewardCoins: null == rewardCoins ? _self.rewardCoins : rewardCoins // ignore: cast_nullable_to_non_nullable
as int,startDate: null == startDate ? _self.startDate : startDate // ignore: cast_nullable_to_non_nullable
as DateTime,recurrenceType: freezed == recurrenceType ? _self.recurrenceType : recurrenceType // ignore: cast_nullable_to_non_nullable
as RecurrenceType?,recurrenceDays: null == recurrenceDays ? _self._recurrenceDays : recurrenceDays // ignore: cast_nullable_to_non_nullable
as List<int>,recurrenceEndDate: freezed == recurrenceEndDate ? _self.recurrenceEndDate : recurrenceEndDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
