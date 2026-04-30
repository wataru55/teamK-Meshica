// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'user_activity_status.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$UserActivityStatus {

 MatchmakingStatus get matchmakingStatus; MyBuddy get myBuddy;
/// Create a copy of UserActivityStatus
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$UserActivityStatusCopyWith<UserActivityStatus> get copyWith => _$UserActivityStatusCopyWithImpl<UserActivityStatus>(this as UserActivityStatus, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is UserActivityStatus&&(identical(other.matchmakingStatus, matchmakingStatus) || other.matchmakingStatus == matchmakingStatus)&&(identical(other.myBuddy, myBuddy) || other.myBuddy == myBuddy));
}


@override
int get hashCode => Object.hash(runtimeType,matchmakingStatus,myBuddy);

@override
String toString() {
  return 'UserActivityStatus(matchmakingStatus: $matchmakingStatus, myBuddy: $myBuddy)';
}


}

/// @nodoc
abstract mixin class $UserActivityStatusCopyWith<$Res>  {
  factory $UserActivityStatusCopyWith(UserActivityStatus value, $Res Function(UserActivityStatus) _then) = _$UserActivityStatusCopyWithImpl;
@useResult
$Res call({
 MatchmakingStatus matchmakingStatus, MyBuddy myBuddy
});

}
/// @nodoc
class _$UserActivityStatusCopyWithImpl<$Res>
    implements $UserActivityStatusCopyWith<$Res> {
  _$UserActivityStatusCopyWithImpl(this._self, this._then);

  final UserActivityStatus _self;
  final $Res Function(UserActivityStatus) _then;

/// Create a copy of UserActivityStatus
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? matchmakingStatus = null,Object? myBuddy = null,}) {
  return _then(_self.copyWith(
matchmakingStatus: null == matchmakingStatus ? _self.matchmakingStatus : matchmakingStatus // ignore: cast_nullable_to_non_nullable
as MatchmakingStatus,myBuddy: null == myBuddy ? _self.myBuddy : myBuddy // ignore: cast_nullable_to_non_nullable
as MyBuddy,
  ));
}
}


/// Adds pattern-matching-related methods to [UserActivityStatus].
extension UserActivityStatusPatterns on UserActivityStatus {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _UserActivityStatus value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _UserActivityStatus() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _UserActivityStatus value)  $default,){
final _that = this;
switch (_that) {
case _UserActivityStatus():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _UserActivityStatus value)?  $default,){
final _that = this;
switch (_that) {
case _UserActivityStatus() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MatchmakingStatus matchmakingStatus,  MyBuddy myBuddy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _UserActivityStatus() when $default != null:
return $default(_that.matchmakingStatus,_that.myBuddy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MatchmakingStatus matchmakingStatus,  MyBuddy myBuddy)  $default,) {final _that = this;
switch (_that) {
case _UserActivityStatus():
return $default(_that.matchmakingStatus,_that.myBuddy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MatchmakingStatus matchmakingStatus,  MyBuddy myBuddy)?  $default,) {final _that = this;
switch (_that) {
case _UserActivityStatus() when $default != null:
return $default(_that.matchmakingStatus,_that.myBuddy);case _:
  return null;

}
}

}

/// @nodoc


class _UserActivityStatus extends UserActivityStatus {
  const _UserActivityStatus({required this.matchmakingStatus, this.myBuddy = const MyBuddy.none()}): super._();
  

@override final  MatchmakingStatus matchmakingStatus;
@override@JsonKey() final  MyBuddy myBuddy;

/// Create a copy of UserActivityStatus
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$UserActivityStatusCopyWith<_UserActivityStatus> get copyWith => __$UserActivityStatusCopyWithImpl<_UserActivityStatus>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _UserActivityStatus&&(identical(other.matchmakingStatus, matchmakingStatus) || other.matchmakingStatus == matchmakingStatus)&&(identical(other.myBuddy, myBuddy) || other.myBuddy == myBuddy));
}


@override
int get hashCode => Object.hash(runtimeType,matchmakingStatus,myBuddy);

@override
String toString() {
  return 'UserActivityStatus(matchmakingStatus: $matchmakingStatus, myBuddy: $myBuddy)';
}


}

/// @nodoc
abstract mixin class _$UserActivityStatusCopyWith<$Res> implements $UserActivityStatusCopyWith<$Res> {
  factory _$UserActivityStatusCopyWith(_UserActivityStatus value, $Res Function(_UserActivityStatus) _then) = __$UserActivityStatusCopyWithImpl;
@override @useResult
$Res call({
 MatchmakingStatus matchmakingStatus, MyBuddy myBuddy
});

}
/// @nodoc
class __$UserActivityStatusCopyWithImpl<$Res>
    implements _$UserActivityStatusCopyWith<$Res> {
  __$UserActivityStatusCopyWithImpl(this._self, this._then);

  final _UserActivityStatus _self;
  final $Res Function(_UserActivityStatus) _then;

/// Create a copy of UserActivityStatus
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? matchmakingStatus = null,Object? myBuddy = null,}) {
  return _then(_UserActivityStatus(
matchmakingStatus: null == matchmakingStatus ? _self.matchmakingStatus : matchmakingStatus // ignore: cast_nullable_to_non_nullable
as MatchmakingStatus,myBuddy: null == myBuddy ? _self.myBuddy : myBuddy // ignore: cast_nullable_to_non_nullable
as MyBuddy,
  ));
}
}

// dart format on
