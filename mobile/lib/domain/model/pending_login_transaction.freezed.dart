// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'pending_login_transaction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PendingLoginTransaction {

 String get state; String get codeVerifier; Uri get authorizationEndpoint; Uri get tokenEndpoint; String get clientId; Uri get redirectUri;
/// Create a copy of PendingLoginTransaction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PendingLoginTransactionCopyWith<PendingLoginTransaction> get copyWith => _$PendingLoginTransactionCopyWithImpl<PendingLoginTransaction>(this as PendingLoginTransaction, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PendingLoginTransaction&&(identical(other.state, state) || other.state == state)&&(identical(other.codeVerifier, codeVerifier) || other.codeVerifier == codeVerifier)&&(identical(other.authorizationEndpoint, authorizationEndpoint) || other.authorizationEndpoint == authorizationEndpoint)&&(identical(other.tokenEndpoint, tokenEndpoint) || other.tokenEndpoint == tokenEndpoint)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.redirectUri, redirectUri) || other.redirectUri == redirectUri));
}


@override
int get hashCode => Object.hash(runtimeType,state,codeVerifier,authorizationEndpoint,tokenEndpoint,clientId,redirectUri);

@override
String toString() {
  return 'PendingLoginTransaction(state: $state, codeVerifier: $codeVerifier, authorizationEndpoint: $authorizationEndpoint, tokenEndpoint: $tokenEndpoint, clientId: $clientId, redirectUri: $redirectUri)';
}


}

/// @nodoc
abstract mixin class $PendingLoginTransactionCopyWith<$Res>  {
  factory $PendingLoginTransactionCopyWith(PendingLoginTransaction value, $Res Function(PendingLoginTransaction) _then) = _$PendingLoginTransactionCopyWithImpl;
@useResult
$Res call({
 String state, String codeVerifier, Uri authorizationEndpoint, Uri tokenEndpoint, String clientId, Uri redirectUri
});




}
/// @nodoc
class _$PendingLoginTransactionCopyWithImpl<$Res>
    implements $PendingLoginTransactionCopyWith<$Res> {
  _$PendingLoginTransactionCopyWithImpl(this._self, this._then);

  final PendingLoginTransaction _self;
  final $Res Function(PendingLoginTransaction) _then;

/// Create a copy of PendingLoginTransaction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? codeVerifier = null,Object? authorizationEndpoint = null,Object? tokenEndpoint = null,Object? clientId = null,Object? redirectUri = null,}) {
  return _then(_self.copyWith(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,codeVerifier: null == codeVerifier ? _self.codeVerifier : codeVerifier // ignore: cast_nullable_to_non_nullable
as String,authorizationEndpoint: null == authorizationEndpoint ? _self.authorizationEndpoint : authorizationEndpoint // ignore: cast_nullable_to_non_nullable
as Uri,tokenEndpoint: null == tokenEndpoint ? _self.tokenEndpoint : tokenEndpoint // ignore: cast_nullable_to_non_nullable
as Uri,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,redirectUri: null == redirectUri ? _self.redirectUri : redirectUri // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}

}


/// Adds pattern-matching-related methods to [PendingLoginTransaction].
extension PendingLoginTransactionPatterns on PendingLoginTransaction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PendingLoginTransaction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PendingLoginTransaction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PendingLoginTransaction value)  $default,){
final _that = this;
switch (_that) {
case _PendingLoginTransaction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PendingLoginTransaction value)?  $default,){
final _that = this;
switch (_that) {
case _PendingLoginTransaction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String state,  String codeVerifier,  Uri authorizationEndpoint,  Uri tokenEndpoint,  String clientId,  Uri redirectUri)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PendingLoginTransaction() when $default != null:
return $default(_that.state,_that.codeVerifier,_that.authorizationEndpoint,_that.tokenEndpoint,_that.clientId,_that.redirectUri);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String state,  String codeVerifier,  Uri authorizationEndpoint,  Uri tokenEndpoint,  String clientId,  Uri redirectUri)  $default,) {final _that = this;
switch (_that) {
case _PendingLoginTransaction():
return $default(_that.state,_that.codeVerifier,_that.authorizationEndpoint,_that.tokenEndpoint,_that.clientId,_that.redirectUri);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String state,  String codeVerifier,  Uri authorizationEndpoint,  Uri tokenEndpoint,  String clientId,  Uri redirectUri)?  $default,) {final _that = this;
switch (_that) {
case _PendingLoginTransaction() when $default != null:
return $default(_that.state,_that.codeVerifier,_that.authorizationEndpoint,_that.tokenEndpoint,_that.clientId,_that.redirectUri);case _:
  return null;

}
}

}

/// @nodoc


class _PendingLoginTransaction extends PendingLoginTransaction {
  const _PendingLoginTransaction({required this.state, required this.codeVerifier, required this.authorizationEndpoint, required this.tokenEndpoint, required this.clientId, required this.redirectUri}): super._();
  

@override final  String state;
@override final  String codeVerifier;
@override final  Uri authorizationEndpoint;
@override final  Uri tokenEndpoint;
@override final  String clientId;
@override final  Uri redirectUri;

/// Create a copy of PendingLoginTransaction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PendingLoginTransactionCopyWith<_PendingLoginTransaction> get copyWith => __$PendingLoginTransactionCopyWithImpl<_PendingLoginTransaction>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PendingLoginTransaction&&(identical(other.state, state) || other.state == state)&&(identical(other.codeVerifier, codeVerifier) || other.codeVerifier == codeVerifier)&&(identical(other.authorizationEndpoint, authorizationEndpoint) || other.authorizationEndpoint == authorizationEndpoint)&&(identical(other.tokenEndpoint, tokenEndpoint) || other.tokenEndpoint == tokenEndpoint)&&(identical(other.clientId, clientId) || other.clientId == clientId)&&(identical(other.redirectUri, redirectUri) || other.redirectUri == redirectUri));
}


@override
int get hashCode => Object.hash(runtimeType,state,codeVerifier,authorizationEndpoint,tokenEndpoint,clientId,redirectUri);

@override
String toString() {
  return 'PendingLoginTransaction(state: $state, codeVerifier: $codeVerifier, authorizationEndpoint: $authorizationEndpoint, tokenEndpoint: $tokenEndpoint, clientId: $clientId, redirectUri: $redirectUri)';
}


}

/// @nodoc
abstract mixin class _$PendingLoginTransactionCopyWith<$Res> implements $PendingLoginTransactionCopyWith<$Res> {
  factory _$PendingLoginTransactionCopyWith(_PendingLoginTransaction value, $Res Function(_PendingLoginTransaction) _then) = __$PendingLoginTransactionCopyWithImpl;
@override @useResult
$Res call({
 String state, String codeVerifier, Uri authorizationEndpoint, Uri tokenEndpoint, String clientId, Uri redirectUri
});




}
/// @nodoc
class __$PendingLoginTransactionCopyWithImpl<$Res>
    implements _$PendingLoginTransactionCopyWith<$Res> {
  __$PendingLoginTransactionCopyWithImpl(this._self, this._then);

  final _PendingLoginTransaction _self;
  final $Res Function(_PendingLoginTransaction) _then;

/// Create a copy of PendingLoginTransaction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? codeVerifier = null,Object? authorizationEndpoint = null,Object? tokenEndpoint = null,Object? clientId = null,Object? redirectUri = null,}) {
  return _then(_PendingLoginTransaction(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as String,codeVerifier: null == codeVerifier ? _self.codeVerifier : codeVerifier // ignore: cast_nullable_to_non_nullable
as String,authorizationEndpoint: null == authorizationEndpoint ? _self.authorizationEndpoint : authorizationEndpoint // ignore: cast_nullable_to_non_nullable
as Uri,tokenEndpoint: null == tokenEndpoint ? _self.tokenEndpoint : tokenEndpoint // ignore: cast_nullable_to_non_nullable
as Uri,clientId: null == clientId ? _self.clientId : clientId // ignore: cast_nullable_to_non_nullable
as String,redirectUri: null == redirectUri ? _self.redirectUri : redirectUri // ignore: cast_nullable_to_non_nullable
as Uri,
  ));
}


}

// dart format on
