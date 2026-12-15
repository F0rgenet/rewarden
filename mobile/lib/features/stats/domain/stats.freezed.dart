// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$StreakInfo {

 int get currentStreak; int get longestStreak;
/// Create a copy of StreakInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StreakInfoCopyWith<StreakInfo> get copyWith => _$StreakInfoCopyWithImpl<StreakInfo>(this as StreakInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StreakInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StreakInfo&&(identical(other.currentStreak, _this.currentStreak) || other.currentStreak == _this.currentStreak)&&(identical(other.longestStreak, _this.longestStreak) || other.longestStreak == _this.longestStreak));
}


@override
int get hashCode {
  final _this = this as StreakInfo;
  return Object.hash(runtimeType,_this.currentStreak,_this.longestStreak);
}

@override
String toString() {
  final _this = this as StreakInfo;
  return 'StreakInfo(currentStreak: ${_this.currentStreak}, longestStreak: ${_this.longestStreak})';
}


}

/// @nodoc
abstract mixin class $StreakInfoCopyWith<$Res>  {
  factory $StreakInfoCopyWith(StreakInfo value, $Res Function(StreakInfo) _then) = _$StreakInfoCopyWithImpl;
@useResult
$Res call({
 int currentStreak, int longestStreak
});




}
/// @nodoc
class _$StreakInfoCopyWithImpl<$Res>
    implements $StreakInfoCopyWith<$Res> {
  _$StreakInfoCopyWithImpl(this._self, this._then);

  final StreakInfo _self;
  final $Res Function(StreakInfo) _then;

/// Create a copy of StreakInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? currentStreak = null,Object? longestStreak = null,}) {
  return _then(StreakInfo(
currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [StreakInfo].
extension StreakInfoPatterns on StreakInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StreakInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StreakInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StreakInfo value)  $default,){
final _that = this;
switch (_that) {
case _StreakInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StreakInfo value)?  $default,){
final _that = this;
switch (_that) {
case _StreakInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int currentStreak,  int longestStreak)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StreakInfo() when $default != null:
return $default(_that.currentStreak,_that.longestStreak);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int currentStreak,  int longestStreak)  $default,) {final _that = this;
switch (_that) {
case _StreakInfo():
return $default(_that.currentStreak,_that.longestStreak);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int currentStreak,  int longestStreak)?  $default,) {final _that = this;
switch (_that) {
case _StreakInfo() when $default != null:
return $default(_that.currentStreak,_that.longestStreak);case _:
  return null;

}
}

}

/// @nodoc


class _StreakInfo extends StreakInfo {
  const _StreakInfo({required this.currentStreak, required this.longestStreak}): super._();
  

@override final  int currentStreak;
@override final  int longestStreak;

/// Create a copy of StreakInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StreakInfoCopyWith<_StreakInfo> get copyWith => __$StreakInfoCopyWithImpl<_StreakInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StreakInfo&&(identical(other.currentStreak, currentStreak) || other.currentStreak == currentStreak)&&(identical(other.longestStreak, longestStreak) || other.longestStreak == longestStreak));
}


@override
int get hashCode {
    return Object.hash(runtimeType,currentStreak,longestStreak);
}

@override
String toString() {
    return 'StreakInfo(currentStreak: $currentStreak, longestStreak: $longestStreak)';
}


}

/// @nodoc
abstract mixin class _$StreakInfoCopyWith<$Res> implements $StreakInfoCopyWith<$Res> {
  factory _$StreakInfoCopyWith(_StreakInfo value, $Res Function(_StreakInfo) _then) = __$StreakInfoCopyWithImpl;
@override @useResult
$Res call({
 int currentStreak, int longestStreak
});




}
/// @nodoc
class __$StreakInfoCopyWithImpl<$Res>
    implements _$StreakInfoCopyWith<$Res> {
  __$StreakInfoCopyWithImpl(this._self, this._then);

  final _StreakInfo _self;
  final $Res Function(_StreakInfo) _then;

/// Create a copy of StreakInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? currentStreak = null,Object? longestStreak = null,}) {
  return _then(_StreakInfo(
currentStreak: null == currentStreak ? _self.currentStreak : currentStreak // ignore: cast_nullable_to_non_nullable
as int,longestStreak: null == longestStreak ? _self.longestStreak : longestStreak // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$DayCount {

 DateTime get date; int get count;
/// Create a copy of DayCount
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DayCountCopyWith<DayCount> get copyWith => _$DayCountCopyWithImpl<DayCount>(this as DayCount, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DayCount;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DayCount&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.count, _this.count) || other.count == _this.count));
}


@override
int get hashCode {
  final _this = this as DayCount;
  return Object.hash(runtimeType,_this.date,_this.count);
}

@override
String toString() {
  final _this = this as DayCount;
  return 'DayCount(date: ${_this.date}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $DayCountCopyWith<$Res>  {
  factory $DayCountCopyWith(DayCount value, $Res Function(DayCount) _then) = _$DayCountCopyWithImpl;
@useResult
$Res call({
 DateTime date, int count
});




}
/// @nodoc
class _$DayCountCopyWithImpl<$Res>
    implements $DayCountCopyWith<$Res> {
  _$DayCountCopyWithImpl(this._self, this._then);

  final DayCount _self;
  final $Res Function(DayCount) _then;

/// Create a copy of DayCount
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? date = null,Object? count = null,}) {
  return _then(DayCount(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [DayCount].
extension DayCountPatterns on DayCount {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DayCount value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DayCount() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DayCount value)  $default,){
final _that = this;
switch (_that) {
case _DayCount():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DayCount value)?  $default,){
final _that = this;
switch (_that) {
case _DayCount() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime date,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DayCount() when $default != null:
return $default(_that.date,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime date,  int count)  $default,) {final _that = this;
switch (_that) {
case _DayCount():
return $default(_that.date,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime date,  int count)?  $default,) {final _that = this;
switch (_that) {
case _DayCount() when $default != null:
return $default(_that.date,_that.count);case _:
  return null;

}
}

}

/// @nodoc


class _DayCount extends DayCount {
  const _DayCount({required this.date, required this.count}): super._();
  

@override final  DateTime date;
@override final  int count;

/// Create a copy of DayCount
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DayCountCopyWith<_DayCount> get copyWith => __$DayCountCopyWithImpl<_DayCount>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DayCount&&(identical(other.date, date) || other.date == date)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,date,count);
}

@override
String toString() {
    return 'DayCount(date: $date, count: $count)';
}


}

/// @nodoc
abstract mixin class _$DayCountCopyWith<$Res> implements $DayCountCopyWith<$Res> {
  factory _$DayCountCopyWith(_DayCount value, $Res Function(_DayCount) _then) = __$DayCountCopyWithImpl;
@override @useResult
$Res call({
 DateTime date, int count
});




}
/// @nodoc
class __$DayCountCopyWithImpl<$Res>
    implements _$DayCountCopyWith<$Res> {
  __$DayCountCopyWithImpl(this._self, this._then);

  final _DayCount _self;
  final $Res Function(_DayCount) _then;

/// Create a copy of DayCount
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? date = null,Object? count = null,}) {
  return _then(_DayCount(
date: null == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$CategoryShare {

 String get category; int get count;
/// Create a copy of CategoryShare
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CategoryShareCopyWith<CategoryShare> get copyWith => _$CategoryShareCopyWithImpl<CategoryShare>(this as CategoryShare, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CategoryShare;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CategoryShare&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.count, _this.count) || other.count == _this.count));
}


@override
int get hashCode {
  final _this = this as CategoryShare;
  return Object.hash(runtimeType,_this.category,_this.count);
}

@override
String toString() {
  final _this = this as CategoryShare;
  return 'CategoryShare(category: ${_this.category}, count: ${_this.count})';
}


}

/// @nodoc
abstract mixin class $CategoryShareCopyWith<$Res>  {
  factory $CategoryShareCopyWith(CategoryShare value, $Res Function(CategoryShare) _then) = _$CategoryShareCopyWithImpl;
@useResult
$Res call({
 String category, int count
});




}
/// @nodoc
class _$CategoryShareCopyWithImpl<$Res>
    implements $CategoryShareCopyWith<$Res> {
  _$CategoryShareCopyWithImpl(this._self, this._then);

  final CategoryShare _self;
  final $Res Function(CategoryShare) _then;

/// Create a copy of CategoryShare
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = null,Object? count = null,}) {
  return _then(CategoryShare(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CategoryShare].
extension CategorySharePatterns on CategoryShare {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CategoryShare value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CategoryShare() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CategoryShare value)  $default,){
final _that = this;
switch (_that) {
case _CategoryShare():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CategoryShare value)?  $default,){
final _that = this;
switch (_that) {
case _CategoryShare() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String category,  int count)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CategoryShare() when $default != null:
return $default(_that.category,_that.count);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String category,  int count)  $default,) {final _that = this;
switch (_that) {
case _CategoryShare():
return $default(_that.category,_that.count);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String category,  int count)?  $default,) {final _that = this;
switch (_that) {
case _CategoryShare() when $default != null:
return $default(_that.category,_that.count);case _:
  return null;

}
}

}

/// @nodoc


class _CategoryShare extends CategoryShare {
  const _CategoryShare({required this.category, required this.count}): super._();
  

@override final  String category;
@override final  int count;

/// Create a copy of CategoryShare
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CategoryShareCopyWith<_CategoryShare> get copyWith => __$CategoryShareCopyWithImpl<_CategoryShare>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CategoryShare&&(identical(other.category, category) || other.category == category)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,category,count);
}

@override
String toString() {
    return 'CategoryShare(category: $category, count: $count)';
}


}

/// @nodoc
abstract mixin class _$CategoryShareCopyWith<$Res> implements $CategoryShareCopyWith<$Res> {
  factory _$CategoryShareCopyWith(_CategoryShare value, $Res Function(_CategoryShare) _then) = __$CategoryShareCopyWithImpl;
@override @useResult
$Res call({
 String category, int count
});




}
/// @nodoc
class __$CategoryShareCopyWithImpl<$Res>
    implements _$CategoryShareCopyWith<$Res> {
  __$CategoryShareCopyWithImpl(this._self, this._then);

  final _CategoryShare _self;
  final $Res Function(_CategoryShare) _then;

/// Create a copy of CategoryShare
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = null,Object? count = null,}) {
  return _then(_CategoryShare(
category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$StatsData {

 int get totalCompleted; int get earnedCoins; int get spentCoins; List<DayCount> get dailyChart; List<CategoryShare> get byCategory;
/// Create a copy of StatsData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$StatsDataCopyWith<StatsData> get copyWith => _$StatsDataCopyWithImpl<StatsData>(this as StatsData, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as StatsData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is StatsData&&(identical(other.totalCompleted, _this.totalCompleted) || other.totalCompleted == _this.totalCompleted)&&(identical(other.earnedCoins, _this.earnedCoins) || other.earnedCoins == _this.earnedCoins)&&(identical(other.spentCoins, _this.spentCoins) || other.spentCoins == _this.spentCoins)&&const DeepCollectionEquality().equals(other.dailyChart, _this.dailyChart)&&const DeepCollectionEquality().equals(other.byCategory, _this.byCategory));
}


@override
int get hashCode {
  final _this = this as StatsData;
  return Object.hash(runtimeType,_this.totalCompleted,_this.earnedCoins,_this.spentCoins,const DeepCollectionEquality().hash(_this.dailyChart),const DeepCollectionEquality().hash(_this.byCategory));
}

@override
String toString() {
  final _this = this as StatsData;
  return 'StatsData(totalCompleted: ${_this.totalCompleted}, earnedCoins: ${_this.earnedCoins}, spentCoins: ${_this.spentCoins}, dailyChart: ${_this.dailyChart}, byCategory: ${_this.byCategory})';
}


}

/// @nodoc
abstract mixin class $StatsDataCopyWith<$Res>  {
  factory $StatsDataCopyWith(StatsData value, $Res Function(StatsData) _then) = _$StatsDataCopyWithImpl;
@useResult
$Res call({
 int totalCompleted, int earnedCoins, int spentCoins, List<DayCount> dailyChart, List<CategoryShare> byCategory
});




}
/// @nodoc
class _$StatsDataCopyWithImpl<$Res>
    implements $StatsDataCopyWith<$Res> {
  _$StatsDataCopyWithImpl(this._self, this._then);

  final StatsData _self;
  final $Res Function(StatsData) _then;

/// Create a copy of StatsData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? totalCompleted = null,Object? earnedCoins = null,Object? spentCoins = null,Object? dailyChart = null,Object? byCategory = null,}) {
  return _then(StatsData(
totalCompleted: null == totalCompleted ? _self.totalCompleted : totalCompleted // ignore: cast_nullable_to_non_nullable
as int,earnedCoins: null == earnedCoins ? _self.earnedCoins : earnedCoins // ignore: cast_nullable_to_non_nullable
as int,spentCoins: null == spentCoins ? _self.spentCoins : spentCoins // ignore: cast_nullable_to_non_nullable
as int,dailyChart: null == dailyChart ? _self.dailyChart : dailyChart // ignore: cast_nullable_to_non_nullable
as List<DayCount>,byCategory: null == byCategory ? _self.byCategory : byCategory // ignore: cast_nullable_to_non_nullable
as List<CategoryShare>,
  ));
}

}


/// Adds pattern-matching-related methods to [StatsData].
extension StatsDataPatterns on StatsData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _StatsData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _StatsData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _StatsData value)  $default,){
final _that = this;
switch (_that) {
case _StatsData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _StatsData value)?  $default,){
final _that = this;
switch (_that) {
case _StatsData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int totalCompleted,  int earnedCoins,  int spentCoins,  List<DayCount> dailyChart,  List<CategoryShare> byCategory)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _StatsData() when $default != null:
return $default(_that.totalCompleted,_that.earnedCoins,_that.spentCoins,_that.dailyChart,_that.byCategory);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int totalCompleted,  int earnedCoins,  int spentCoins,  List<DayCount> dailyChart,  List<CategoryShare> byCategory)  $default,) {final _that = this;
switch (_that) {
case _StatsData():
return $default(_that.totalCompleted,_that.earnedCoins,_that.spentCoins,_that.dailyChart,_that.byCategory);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int totalCompleted,  int earnedCoins,  int spentCoins,  List<DayCount> dailyChart,  List<CategoryShare> byCategory)?  $default,) {final _that = this;
switch (_that) {
case _StatsData() when $default != null:
return $default(_that.totalCompleted,_that.earnedCoins,_that.spentCoins,_that.dailyChart,_that.byCategory);case _:
  return null;

}
}

}

/// @nodoc


class _StatsData extends StatsData {
  const _StatsData({required this.totalCompleted, required this.earnedCoins, required this.spentCoins, required  List<DayCount> dailyChart, required  List<CategoryShare> byCategory}): _dailyChart = dailyChart,_byCategory = byCategory,super._();
  

@override final  int totalCompleted;
@override final  int earnedCoins;
@override final  int spentCoins;
 final  List<DayCount> _dailyChart;
@override List<DayCount> get dailyChart {
  if (_dailyChart is EqualUnmodifiableListView) return _dailyChart;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_dailyChart);
}

 final  List<CategoryShare> _byCategory;
@override List<CategoryShare> get byCategory {
  if (_byCategory is EqualUnmodifiableListView) return _byCategory;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_byCategory);
}


/// Create a copy of StatsData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$StatsDataCopyWith<_StatsData> get copyWith => __$StatsDataCopyWithImpl<_StatsData>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _StatsData&&(identical(other.totalCompleted, totalCompleted) || other.totalCompleted == totalCompleted)&&(identical(other.earnedCoins, earnedCoins) || other.earnedCoins == earnedCoins)&&(identical(other.spentCoins, spentCoins) || other.spentCoins == spentCoins)&&const DeepCollectionEquality().equals(other.dailyChart, _dailyChart)&&const DeepCollectionEquality().equals(other.byCategory, _byCategory));
}


@override
int get hashCode {
    return Object.hash(runtimeType,totalCompleted,earnedCoins,spentCoins,const DeepCollectionEquality().hash(_dailyChart),const DeepCollectionEquality().hash(_byCategory));
}

@override
String toString() {
    return 'StatsData(totalCompleted: $totalCompleted, earnedCoins: $earnedCoins, spentCoins: $spentCoins, dailyChart: $dailyChart, byCategory: $byCategory)';
}


}

/// @nodoc
abstract mixin class _$StatsDataCopyWith<$Res> implements $StatsDataCopyWith<$Res> {
  factory _$StatsDataCopyWith(_StatsData value, $Res Function(_StatsData) _then) = __$StatsDataCopyWithImpl;
@override @useResult
$Res call({
 int totalCompleted, int earnedCoins, int spentCoins, List<DayCount> dailyChart, List<CategoryShare> byCategory
});




}
/// @nodoc
class __$StatsDataCopyWithImpl<$Res>
    implements _$StatsDataCopyWith<$Res> {
  __$StatsDataCopyWithImpl(this._self, this._then);

  final _StatsData _self;
  final $Res Function(_StatsData) _then;

/// Create a copy of StatsData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? totalCompleted = null,Object? earnedCoins = null,Object? spentCoins = null,Object? dailyChart = null,Object? byCategory = null,}) {
  return _then(_StatsData(
totalCompleted: null == totalCompleted ? _self.totalCompleted : totalCompleted // ignore: cast_nullable_to_non_nullable
as int,earnedCoins: null == earnedCoins ? _self.earnedCoins : earnedCoins // ignore: cast_nullable_to_non_nullable
as int,spentCoins: null == spentCoins ? _self.spentCoins : spentCoins // ignore: cast_nullable_to_non_nullable
as int,dailyChart: null == dailyChart ? _self._dailyChart : dailyChart // ignore: cast_nullable_to_non_nullable
as List<DayCount>,byCategory: null == byCategory ? _self._byCategory : byCategory // ignore: cast_nullable_to_non_nullable
as List<CategoryShare>,
  ));
}


}

// dart format on
