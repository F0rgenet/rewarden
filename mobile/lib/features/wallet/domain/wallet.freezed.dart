// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'wallet.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$WalletInfo {

 int get coinsBalance; double get moneyBalance; double get totalConverted; double get totalExpenses;
/// Create a copy of WalletInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$WalletInfoCopyWith<WalletInfo> get copyWith => _$WalletInfoCopyWithImpl<WalletInfo>(this as WalletInfo, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as WalletInfo;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is WalletInfo&&(identical(other.coinsBalance, _this.coinsBalance) || other.coinsBalance == _this.coinsBalance)&&(identical(other.moneyBalance, _this.moneyBalance) || other.moneyBalance == _this.moneyBalance)&&(identical(other.totalConverted, _this.totalConverted) || other.totalConverted == _this.totalConverted)&&(identical(other.totalExpenses, _this.totalExpenses) || other.totalExpenses == _this.totalExpenses));
}


@override
int get hashCode {
  final _this = this as WalletInfo;
  return Object.hash(runtimeType,_this.coinsBalance,_this.moneyBalance,_this.totalConverted,_this.totalExpenses);
}

@override
String toString() {
  final _this = this as WalletInfo;
  return 'WalletInfo(coinsBalance: ${_this.coinsBalance}, moneyBalance: ${_this.moneyBalance}, totalConverted: ${_this.totalConverted}, totalExpenses: ${_this.totalExpenses})';
}


}

/// @nodoc
abstract mixin class $WalletInfoCopyWith<$Res>  {
  factory $WalletInfoCopyWith(WalletInfo value, $Res Function(WalletInfo) _then) = _$WalletInfoCopyWithImpl;
@useResult
$Res call({
 int coinsBalance, double moneyBalance, double totalConverted, double totalExpenses
});




}
/// @nodoc
class _$WalletInfoCopyWithImpl<$Res>
    implements $WalletInfoCopyWith<$Res> {
  _$WalletInfoCopyWithImpl(this._self, this._then);

  final WalletInfo _self;
  final $Res Function(WalletInfo) _then;

/// Create a copy of WalletInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? coinsBalance = null,Object? moneyBalance = null,Object? totalConverted = null,Object? totalExpenses = null,}) {
  return _then(WalletInfo(
coinsBalance: null == coinsBalance ? _self.coinsBalance : coinsBalance // ignore: cast_nullable_to_non_nullable
as int,moneyBalance: null == moneyBalance ? _self.moneyBalance : moneyBalance // ignore: cast_nullable_to_non_nullable
as double,totalConverted: null == totalConverted ? _self.totalConverted : totalConverted // ignore: cast_nullable_to_non_nullable
as double,totalExpenses: null == totalExpenses ? _self.totalExpenses : totalExpenses // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [WalletInfo].
extension WalletInfoPatterns on WalletInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _WalletInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _WalletInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _WalletInfo value)  $default,){
final _that = this;
switch (_that) {
case _WalletInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _WalletInfo value)?  $default,){
final _that = this;
switch (_that) {
case _WalletInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int coinsBalance,  double moneyBalance,  double totalConverted,  double totalExpenses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _WalletInfo() when $default != null:
return $default(_that.coinsBalance,_that.moneyBalance,_that.totalConverted,_that.totalExpenses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int coinsBalance,  double moneyBalance,  double totalConverted,  double totalExpenses)  $default,) {final _that = this;
switch (_that) {
case _WalletInfo():
return $default(_that.coinsBalance,_that.moneyBalance,_that.totalConverted,_that.totalExpenses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int coinsBalance,  double moneyBalance,  double totalConverted,  double totalExpenses)?  $default,) {final _that = this;
switch (_that) {
case _WalletInfo() when $default != null:
return $default(_that.coinsBalance,_that.moneyBalance,_that.totalConverted,_that.totalExpenses);case _:
  return null;

}
}

}

/// @nodoc


class _WalletInfo extends WalletInfo {
  const _WalletInfo({required this.coinsBalance, required this.moneyBalance, required this.totalConverted, required this.totalExpenses}): super._();
  

@override final  int coinsBalance;
@override final  double moneyBalance;
@override final  double totalConverted;
@override final  double totalExpenses;

/// Create a copy of WalletInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$WalletInfoCopyWith<_WalletInfo> get copyWith => __$WalletInfoCopyWithImpl<_WalletInfo>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _WalletInfo&&(identical(other.coinsBalance, coinsBalance) || other.coinsBalance == coinsBalance)&&(identical(other.moneyBalance, moneyBalance) || other.moneyBalance == moneyBalance)&&(identical(other.totalConverted, totalConverted) || other.totalConverted == totalConverted)&&(identical(other.totalExpenses, totalExpenses) || other.totalExpenses == totalExpenses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,coinsBalance,moneyBalance,totalConverted,totalExpenses);
}

@override
String toString() {
    return 'WalletInfo(coinsBalance: $coinsBalance, moneyBalance: $moneyBalance, totalConverted: $totalConverted, totalExpenses: $totalExpenses)';
}


}

/// @nodoc
abstract mixin class _$WalletInfoCopyWith<$Res> implements $WalletInfoCopyWith<$Res> {
  factory _$WalletInfoCopyWith(_WalletInfo value, $Res Function(_WalletInfo) _then) = __$WalletInfoCopyWithImpl;
@override @useResult
$Res call({
 int coinsBalance, double moneyBalance, double totalConverted, double totalExpenses
});




}
/// @nodoc
class __$WalletInfoCopyWithImpl<$Res>
    implements _$WalletInfoCopyWith<$Res> {
  __$WalletInfoCopyWithImpl(this._self, this._then);

  final _WalletInfo _self;
  final $Res Function(_WalletInfo) _then;

/// Create a copy of WalletInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? coinsBalance = null,Object? moneyBalance = null,Object? totalConverted = null,Object? totalExpenses = null,}) {
  return _then(_WalletInfo(
coinsBalance: null == coinsBalance ? _self.coinsBalance : coinsBalance // ignore: cast_nullable_to_non_nullable
as int,moneyBalance: null == moneyBalance ? _self.moneyBalance : moneyBalance // ignore: cast_nullable_to_non_nullable
as double,totalConverted: null == totalConverted ? _self.totalConverted : totalConverted // ignore: cast_nullable_to_non_nullable
as double,totalExpenses: null == totalExpenses ? _self.totalExpenses : totalExpenses // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
