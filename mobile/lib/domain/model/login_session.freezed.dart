// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoginSession {

 String get userId; String get accessToken; String get refreshToken; DateTime get accessTokenExpiresAt; Uri get tokenEndpoint; String get clientId;
/// Create a copy of LoginSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginSessionCopyWith<LoginSession> get copyWith => _$LoginSessionCopyWithImpl<LoginSession>(this as LoginSession, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginSession&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.accessTokenExpiresAt, accessTokenExpiresAt) || other.accessTokenExpiresAt == accessTokenExpiresAt)&&(identical(other.tokenEndpoint, tokenEndpoint) || other.tokenEndpoint == tokenEndpoint)&&(identical(other.clientId, clientId) || other.clientId == clientId));
}


@override
int get hashCode => Object.hash(runtimeType,userId,accessToken,refreshToken,accessTokenExpiresAt,tokenEndpoint,clientId);

@override
String toString() {
  return 'LoginSession(userId: $userId, accessToken: $accessToken, refreshToken: $refreshToken, accessTokenExpiresAt: $accessTokenExpiresAt, tokenEndpoint: $tokenEndpoint, clientId: $clientId)';
}


}

/// @nodoc
abstract mixin class $LoginSessionCopyWith<$Res>  {
  factory $LoginSessionCopyWith(LoginSession value, $Res Function(LoginSession) _then) = _$LoginSessionCopyWithImpl;
@useResult
$Res call({
 String userId, String accessToken, String refreshToken, DateTime accessTokenExpiresAt, Uri tokenEndpoint, String clientId
});




}
/// @nodoc
class _$LoginSessionCopyWithImpl<$Res>
    implements $LoginSessionCopyWith<$Res> {
  _$LoginSessionCopyWithImpl(this._self, this._then);

  final LoginSession _self;
  final $Res Function(LoginSession) _then;

/// Create a copy of LoginSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? accessToken = null,Object? refreshToken = null,Object? accessTokenExpiresAt = null,Object? tokenEndpoint = null,Object? clientId = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,accessTokenExpiresAt: null == accessTokenExpiresAt ? _self.accessTokenExpiresAt : accessTokenExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,tokenEndpoint: null == tokenEndpoint ? _self.tokenEndpoint : tokenEndpoint // ignore: cast_nullable_to_non_nullable
as Uri,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LoginSession].
extension LoginSessionPatterns on LoginSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginSession value)  $default,){
final _that = this;
switch (_that) {
case _LoginSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginSession value)?  $default,){
final _that = this;
switch (_that) {
case _LoginSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String accessToken,  String refreshToken,  DateTime accessTokenExpiresAt,  Uri tokenEndpoint,  String clientId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginSession() when $default != null:
return $default(_that.userId,_that.accessToken,_that.refreshToken,_that.accessTokenExpiresAt,_that.tokenEndpoint,_that.clientId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String accessToken,  String refreshToken,  DateTime accessTokenExpiresAt,  Uri tokenEndpoint,  String clientId)  $default,) {final _that = this;
switch (_that) {
case _LoginSession():
return $default(_that.userId,_that.accessToken,_that.refreshToken,_that.accessTokenExpiresAt,_that.tokenEndpoint,_that.clientId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String accessToken,  String refreshToken,  DateTime accessTokenExpiresAt,  Uri tokenEndpoint,  String clientId)?  $default,) {final _that = this;
switch (_that) {
case _LoginSession() when $default != null:
return $default(_that.userId,_that.accessToken,_that.refreshToken,_that.accessTokenExpiresAt,_that.tokenEndpoint,_that.clientId);case _:
  return null;

}
}

}

/// @nodoc


class _LoginSession extends LoginSession {
  const _LoginSession({required this.userId, required this.accessToken, required this.refreshToken, required this.accessTokenExpiresAt, required this.tokenEndpoint, required this.clientId}): super._();
  

@override final  String userId;
@override final  String accessToken;
@override final  String refreshToken;
@override final  DateTime accessTokenExpiresAt;
@override final  Uri tokenEndpoint;
@override final  String clientId;

/// Create a copy of LoginSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginSessionCopyWith<_LoginSession> get copyWith => __$LoginSessionCopyWithImpl<_LoginSession>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginSession&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.accessToken, accessToken) || other.accessToken == accessToken)&&(identical(other.refreshToken, refreshToken) || other.refreshToken == refreshToken)&&(identical(other.accessTokenExpiresAt, accessTokenExpiresAt) || other.accessTokenExpiresAt == accessTokenExpiresAt)&&(identical(other.tokenEndpoint, tokenEndpoint) || other.tokenEndpoint == tokenEndpoint)&&(identical(other.clientId, clientId) || other.clientId == clientId));
}


@override
int get hashCode => Object.hash(runtimeType,userId,accessToken,refreshToken,accessTokenExpiresAt,tokenEndpoint,clientId);

@override
String toString() {
  return 'LoginSession(userId: $userId, accessToken: $accessToken, refreshToken: $refreshToken, accessTokenExpiresAt: $accessTokenExpiresAt, tokenEndpoint: $tokenEndpoint, clientId: $clientId)';
}


}

/// @nodoc
abstract mixin class _$LoginSessionCopyWith<$Res> implements $LoginSessionCopyWith<$Res> {
  factory _$LoginSessionCopyWith(_LoginSession value, $Res Function(_LoginSession) _then) = __$LoginSessionCopyWithImpl;
@override @useResult
$Res call({
 String userId, String accessToken, String refreshToken, DateTime accessTokenExpiresAt, Uri tokenEndpoint, String clientId
});




}
/// @nodoc
class __$LoginSessionCopyWithImpl<$Res>
    implements _$LoginSessionCopyWith<$Res> {
  __$LoginSessionCopyWithImpl(this._self, this._then);

  final _LoginSession _self;
  final $Res Function(_LoginSession) _then;

/// Create a copy of LoginSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? accessToken = null,Object? refreshToken = null,Object? accessTokenExpiresAt = null,Object? tokenEndpoint = null,Object? clientId = null,}) {
  return _then(_LoginSession(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,accessToken: null == accessToken ? _self.accessToken : accessToken // ignore: cast_nullable_to_non_nullable
as String,refreshToken: null == refreshToken ? _self.refreshToken : refreshToken // ignore: cast_nullable_to_non_nullable
as String,accessTokenExpiresAt: null == accessTokenExpiresAt ? _self.accessTokenExpiresAt : accessTokenExpiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,tokenEndpoint: null == tokenEndpoint ? _self.tokenEndpoint : tokenEndpoint // ignore: cast_nullable_to_non_nullable
as Uri,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
