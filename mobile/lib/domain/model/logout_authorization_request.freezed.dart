// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'logout_authorization_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LogoutAuthorizationRequest {

 Uri get logoutUrl; String get callbackUrlScheme;
/// Create a copy of LogoutAuthorizationRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LogoutAuthorizationRequestCopyWith<LogoutAuthorizationRequest> get copyWith => _$LogoutAuthorizationRequestCopyWithImpl<LogoutAuthorizationRequest>(this as LogoutAuthorizationRequest, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LogoutAuthorizationRequest&&(identical(other.logoutUrl, logoutUrl) || other.logoutUrl == logoutUrl)&&(identical(other.callbackUrlScheme, callbackUrlScheme) || other.callbackUrlScheme == callbackUrlScheme));
}


@override
int get hashCode => Object.hash(runtimeType,logoutUrl,callbackUrlScheme);

@override
String toString() {
  return 'LogoutAuthorizationRequest(logoutUrl: $logoutUrl, callbackUrlScheme: $callbackUrlScheme)';
}


}

/// @nodoc
abstract mixin class $LogoutAuthorizationRequestCopyWith<$Res>  {
  factory $LogoutAuthorizationRequestCopyWith(LogoutAuthorizationRequest value, $Res Function(LogoutAuthorizationRequest) _then) = _$LogoutAuthorizationRequestCopyWithImpl;
@useResult
$Res call({
 Uri logoutUrl, String callbackUrlScheme
});




}
/// @nodoc
class _$LogoutAuthorizationRequestCopyWithImpl<$Res>
    implements $LogoutAuthorizationRequestCopyWith<$Res> {
  _$LogoutAuthorizationRequestCopyWithImpl(this._self, this._then);

  final LogoutAuthorizationRequest _self;
  final $Res Function(LogoutAuthorizationRequest) _then;

/// Create a copy of LogoutAuthorizationRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? logoutUrl = null,Object? callbackUrlScheme = null,}) {
  return _then(_self.copyWith(
logoutUrl: null == logoutUrl ? _self.logoutUrl : logoutUrl // ignore: cast_nullable_to_non_nullable
as Uri,callbackUrlScheme: null == callbackUrlScheme ? _self.callbackUrlScheme : callbackUrlScheme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [LogoutAuthorizationRequest].
extension LogoutAuthorizationRequestPatterns on LogoutAuthorizationRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LogoutAuthorizationRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LogoutAuthorizationRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LogoutAuthorizationRequest value)  $default,){
final _that = this;
switch (_that) {
case _LogoutAuthorizationRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LogoutAuthorizationRequest value)?  $default,){
final _that = this;
switch (_that) {
case _LogoutAuthorizationRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Uri logoutUrl,  String callbackUrlScheme)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LogoutAuthorizationRequest() when $default != null:
return $default(_that.logoutUrl,_that.callbackUrlScheme);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Uri logoutUrl,  String callbackUrlScheme)  $default,) {final _that = this;
switch (_that) {
case _LogoutAuthorizationRequest():
return $default(_that.logoutUrl,_that.callbackUrlScheme);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Uri logoutUrl,  String callbackUrlScheme)?  $default,) {final _that = this;
switch (_that) {
case _LogoutAuthorizationRequest() when $default != null:
return $default(_that.logoutUrl,_that.callbackUrlScheme);case _:
  return null;

}
}

}

/// @nodoc


class _LogoutAuthorizationRequest extends LogoutAuthorizationRequest {
  const _LogoutAuthorizationRequest({required this.logoutUrl, required this.callbackUrlScheme}): super._();
  

@override final  Uri logoutUrl;
@override final  String callbackUrlScheme;

/// Create a copy of LogoutAuthorizationRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LogoutAuthorizationRequestCopyWith<_LogoutAuthorizationRequest> get copyWith => __$LogoutAuthorizationRequestCopyWithImpl<_LogoutAuthorizationRequest>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LogoutAuthorizationRequest&&(identical(other.logoutUrl, logoutUrl) || other.logoutUrl == logoutUrl)&&(identical(other.callbackUrlScheme, callbackUrlScheme) || other.callbackUrlScheme == callbackUrlScheme));
}


@override
int get hashCode => Object.hash(runtimeType,logoutUrl,callbackUrlScheme);

@override
String toString() {
  return 'LogoutAuthorizationRequest(logoutUrl: $logoutUrl, callbackUrlScheme: $callbackUrlScheme)';
}


}

/// @nodoc
abstract mixin class _$LogoutAuthorizationRequestCopyWith<$Res> implements $LogoutAuthorizationRequestCopyWith<$Res> {
  factory _$LogoutAuthorizationRequestCopyWith(_LogoutAuthorizationRequest value, $Res Function(_LogoutAuthorizationRequest) _then) = __$LogoutAuthorizationRequestCopyWithImpl;
@override @useResult
$Res call({
 Uri logoutUrl, String callbackUrlScheme
});




}
/// @nodoc
class __$LogoutAuthorizationRequestCopyWithImpl<$Res>
    implements _$LogoutAuthorizationRequestCopyWith<$Res> {
  __$LogoutAuthorizationRequestCopyWithImpl(this._self, this._then);

  final _LogoutAuthorizationRequest _self;
  final $Res Function(_LogoutAuthorizationRequest) _then;

/// Create a copy of LogoutAuthorizationRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? logoutUrl = null,Object? callbackUrlScheme = null,}) {
  return _then(_LogoutAuthorizationRequest(
logoutUrl: null == logoutUrl ? _self.logoutUrl : logoutUrl // ignore: cast_nullable_to_non_nullable
as Uri,callbackUrlScheme: null == callbackUrlScheme ? _self.callbackUrlScheme : callbackUrlScheme // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
