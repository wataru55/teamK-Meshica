// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_authorization_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoginAuthorizationRequest {

 Uri get authorizationUrl; String get callbackUrlScheme;
/// Create a copy of LoginAuthorizationRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginAuthorizationRequestCopyWith<LoginAuthorizationRequest> get copyWith => _$LoginAuthorizationRequestCopyWithImpl<LoginAuthorizationRequest>(this as LoginAuthorizationRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginAuthorizationRequest&&(identical(other.authorizationUrl, authorizationUrl) || other.authorizationUrl == authorizationUrl)&&(identical(other.callbackUrlScheme, callbackUrlScheme) || other.callbackUrlScheme == callbackUrlScheme));
}


@override
int get hashCode => Object.hash(runtimeType,authorizationUrl,callbackUrlScheme);

@override
String toString() {
  return 'LoginAuthorizationRequest(authorizationUrl: $authorizationUrl, callbackUrlScheme: $callbackUrlScheme)';
}


}

/// @nodoc
abstract mixin class $LoginAuthorizationRequestCopyWith<$Res>  {
  factory $LoginAuthorizationRequestCopyWith(LoginAuthorizationRequest value, $Res Function(LoginAuthorizationRequest) _then) = _$LoginAuthorizationRequestCopyWithImpl;
@useResult
$Res call({
 Uri authorizationUrl, String callbackUrlScheme
});




}
/// @nodoc
class _$LoginAuthorizationRequestCopyWithImpl<$Res>
    implements $LoginAuthorizationRequestCopyWith<$Res> {
  _$LoginAuthorizationRequestCopyWithImpl(this._self, this._then);

  final LoginAuthorizationRequest _self;
  final $Res Function(LoginAuthorizationRequest) _then;

/// Create a copy of LoginAuthorizationRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? authorizationUrl = null,Object? callbackUrlScheme = null,}) {
  return _then(_self.copyWith(
authorizationUrl: null == authorizationUrl ? _self.authorizationUrl : authorizationUrl // ignore: cast_nullable_to_non_nullable
as Uri,callbackUrlScheme: null == callbackUrlScheme ? _self.callbackUrlScheme : callbackUrlScheme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LoginAuthorizationRequest].
extension LoginAuthorizationRequestPatterns on LoginAuthorizationRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginAuthorizationRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginAuthorizationRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginAuthorizationRequest value)  $default,){
final _that = this;
switch (_that) {
case _LoginAuthorizationRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginAuthorizationRequest value)?  $default,){
final _that = this;
switch (_that) {
case _LoginAuthorizationRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uri authorizationUrl,  String callbackUrlScheme)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginAuthorizationRequest() when $default != null:
return $default(_that.authorizationUrl,_that.callbackUrlScheme);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uri authorizationUrl,  String callbackUrlScheme)  $default,) {final _that = this;
switch (_that) {
case _LoginAuthorizationRequest():
return $default(_that.authorizationUrl,_that.callbackUrlScheme);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uri authorizationUrl,  String callbackUrlScheme)?  $default,) {final _that = this;
switch (_that) {
case _LoginAuthorizationRequest() when $default != null:
return $default(_that.authorizationUrl,_that.callbackUrlScheme);case _:
  return null;

}
}

}

/// @nodoc


class _LoginAuthorizationRequest extends LoginAuthorizationRequest {
  const _LoginAuthorizationRequest({required this.authorizationUrl, required this.callbackUrlScheme}): super._();
  

@override final  Uri authorizationUrl;
@override final  String callbackUrlScheme;

/// Create a copy of LoginAuthorizationRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginAuthorizationRequestCopyWith<_LoginAuthorizationRequest> get copyWith => __$LoginAuthorizationRequestCopyWithImpl<_LoginAuthorizationRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginAuthorizationRequest&&(identical(other.authorizationUrl, authorizationUrl) || other.authorizationUrl == authorizationUrl)&&(identical(other.callbackUrlScheme, callbackUrlScheme) || other.callbackUrlScheme == callbackUrlScheme));
}


@override
int get hashCode => Object.hash(runtimeType,authorizationUrl,callbackUrlScheme);

@override
String toString() {
  return 'LoginAuthorizationRequest(authorizationUrl: $authorizationUrl, callbackUrlScheme: $callbackUrlScheme)';
}


}

/// @nodoc
abstract mixin class _$LoginAuthorizationRequestCopyWith<$Res> implements $LoginAuthorizationRequestCopyWith<$Res> {
  factory _$LoginAuthorizationRequestCopyWith(_LoginAuthorizationRequest value, $Res Function(_LoginAuthorizationRequest) _then) = __$LoginAuthorizationRequestCopyWithImpl;
@override @useResult
$Res call({
 Uri authorizationUrl, String callbackUrlScheme
});




}
/// @nodoc
class __$LoginAuthorizationRequestCopyWithImpl<$Res>
    implements _$LoginAuthorizationRequestCopyWith<$Res> {
  __$LoginAuthorizationRequestCopyWithImpl(this._self, this._then);

  final _LoginAuthorizationRequest _self;
  final $Res Function(_LoginAuthorizationRequest) _then;

/// Create a copy of LoginAuthorizationRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? authorizationUrl = null,Object? callbackUrlScheme = null,}) {
  return _then(_LoginAuthorizationRequest(
authorizationUrl: null == authorizationUrl ? _self.authorizationUrl : authorizationUrl // ignore: cast_nullable_to_non_nullable
as Uri,callbackUrlScheme: null == callbackUrlScheme ? _self.callbackUrlScheme : callbackUrlScheme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
