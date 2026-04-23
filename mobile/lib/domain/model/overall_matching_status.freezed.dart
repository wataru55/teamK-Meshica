// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'overall_matching_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OverallMatchingStatus {

 int get waitingUserCount; DateTime get lastUpdatedAt;
/// Create a copy of OverallMatchingStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OverallMatchingStatusCopyWith<OverallMatchingStatus> get copyWith => _$OverallMatchingStatusCopyWithImpl<OverallMatchingStatus>(this as OverallMatchingStatus, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OverallMatchingStatus&&(identical(other.waitingUserCount, waitingUserCount) || other.waitingUserCount == waitingUserCount)&&(identical(other.lastUpdatedAt, lastUpdatedAt) || other.lastUpdatedAt == lastUpdatedAt));
}


@override
int get hashCode => Object.hash(runtimeType,waitingUserCount,lastUpdatedAt);

@override
String toString() {
  return 'OverallMatchingStatus(waitingUserCount: $waitingUserCount, lastUpdatedAt: $lastUpdatedAt)';
}


}

/// @nodoc
abstract mixin class $OverallMatchingStatusCopyWith<$Res>  {
  factory $OverallMatchingStatusCopyWith(OverallMatchingStatus value, $Res Function(OverallMatchingStatus) _then) = _$OverallMatchingStatusCopyWithImpl;
@useResult
$Res call({
 int waitingUserCount, DateTime lastUpdatedAt
});




}
/// @nodoc
class _$OverallMatchingStatusCopyWithImpl<$Res>
    implements $OverallMatchingStatusCopyWith<$Res> {
  _$OverallMatchingStatusCopyWithImpl(this._self, this._then);

  final OverallMatchingStatus _self;
  final $Res Function(OverallMatchingStatus) _then;

/// Create a copy of OverallMatchingStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? waitingUserCount = null,Object? lastUpdatedAt = null,}) {
  return _then(_self.copyWith(
waitingUserCount: null == waitingUserCount ? _self.waitingUserCount : waitingUserCount // ignore: cast_nullable_to_non_nullable
as int,lastUpdatedAt: null == lastUpdatedAt ? _self.lastUpdatedAt : lastUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [OverallMatchingStatus].
extension OverallMatchingStatusPatterns on OverallMatchingStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OverallMatchingStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OverallMatchingStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OverallMatchingStatus value)  $default,){
final _that = this;
switch (_that) {
case _OverallMatchingStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OverallMatchingStatus value)?  $default,){
final _that = this;
switch (_that) {
case _OverallMatchingStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int waitingUserCount,  DateTime lastUpdatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OverallMatchingStatus() when $default != null:
return $default(_that.waitingUserCount,_that.lastUpdatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int waitingUserCount,  DateTime lastUpdatedAt)  $default,) {final _that = this;
switch (_that) {
case _OverallMatchingStatus():
return $default(_that.waitingUserCount,_that.lastUpdatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int waitingUserCount,  DateTime lastUpdatedAt)?  $default,) {final _that = this;
switch (_that) {
case _OverallMatchingStatus() when $default != null:
return $default(_that.waitingUserCount,_that.lastUpdatedAt);case _:
  return null;

}
}

}

/// @nodoc


class _OverallMatchingStatus extends OverallMatchingStatus {
  const _OverallMatchingStatus({required this.waitingUserCount, required this.lastUpdatedAt}): super._();
  

@override final  int waitingUserCount;
@override final  DateTime lastUpdatedAt;

/// Create a copy of OverallMatchingStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OverallMatchingStatusCopyWith<_OverallMatchingStatus> get copyWith => __$OverallMatchingStatusCopyWithImpl<_OverallMatchingStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _OverallMatchingStatus&&(identical(other.waitingUserCount, waitingUserCount) || other.waitingUserCount == waitingUserCount)&&(identical(other.lastUpdatedAt, lastUpdatedAt) || other.lastUpdatedAt == lastUpdatedAt));
}


@override
int get hashCode => Object.hash(runtimeType,waitingUserCount,lastUpdatedAt);

@override
String toString() {
  return 'OverallMatchingStatus(waitingUserCount: $waitingUserCount, lastUpdatedAt: $lastUpdatedAt)';
}


}

/// @nodoc
abstract mixin class _$OverallMatchingStatusCopyWith<$Res> implements $OverallMatchingStatusCopyWith<$Res> {
  factory _$OverallMatchingStatusCopyWith(_OverallMatchingStatus value, $Res Function(_OverallMatchingStatus) _then) = __$OverallMatchingStatusCopyWithImpl;
@override @useResult
$Res call({
 int waitingUserCount, DateTime lastUpdatedAt
});




}
/// @nodoc
class __$OverallMatchingStatusCopyWithImpl<$Res>
    implements _$OverallMatchingStatusCopyWith<$Res> {
  __$OverallMatchingStatusCopyWithImpl(this._self, this._then);

  final _OverallMatchingStatus _self;
  final $Res Function(_OverallMatchingStatus) _then;

/// Create a copy of OverallMatchingStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? waitingUserCount = null,Object? lastUpdatedAt = null,}) {
  return _then(_OverallMatchingStatus(
waitingUserCount: null == waitingUserCount ? _self.waitingUserCount : waitingUserCount // ignore: cast_nullable_to_non_nullable
as int,lastUpdatedAt: null == lastUpdatedAt ? _self.lastUpdatedAt : lastUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
