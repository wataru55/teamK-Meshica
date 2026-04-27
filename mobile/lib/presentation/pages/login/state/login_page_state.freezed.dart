// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'login_page_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoginPageState {

 String get email; LoginPagePhase get phase; LoginEmailValidationResult? get validationResult; Object? get failure; LoginResult? get result;
/// Create a copy of LoginPageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoginPageStateCopyWith<LoginPageState> get copyWith => _$LoginPageStateCopyWithImpl<LoginPageState>(this as LoginPageState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoginPageState&&(identical(other.email, email) || other.email == email)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.validationResult, validationResult) || other.validationResult == validationResult)&&const DeepCollectionEquality().equals(other.failure, failure)&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode => Object.hash(runtimeType,email,phase,validationResult,const DeepCollectionEquality().hash(failure),result);

@override
String toString() {
  return 'LoginPageState(email: $email, phase: $phase, validationResult: $validationResult, failure: $failure, result: $result)';
}


}

/// @nodoc
abstract mixin class $LoginPageStateCopyWith<$Res>  {
  factory $LoginPageStateCopyWith(LoginPageState value, $Res Function(LoginPageState) _then) = _$LoginPageStateCopyWithImpl;
@useResult
$Res call({
 String email, LoginPagePhase phase, LoginEmailValidationResult? validationResult, Object? failure, LoginResult? result
});


$LoginResultCopyWith<$Res>? get result;

}
/// @nodoc
class _$LoginPageStateCopyWithImpl<$Res>
    implements $LoginPageStateCopyWith<$Res> {
  _$LoginPageStateCopyWithImpl(this._self, this._then);

  final LoginPageState _self;
  final $Res Function(LoginPageState) _then;

/// Create a copy of LoginPageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? email = null,Object? phase = null,Object? validationResult = freezed,Object? failure = freezed,Object? result = freezed,}) {
  return _then(_self.copyWith(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as LoginPagePhase,validationResult: freezed == validationResult ? _self.validationResult : validationResult // ignore: cast_nullable_to_non_nullable
as LoginEmailValidationResult?,failure: freezed == failure ? _self.failure : failure ,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as LoginResult?,
  ));
}
/// Create a copy of LoginPageState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LoginResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $LoginResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}


/// Adds pattern-matching-related methods to [LoginPageState].
extension LoginPageStatePatterns on LoginPageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoginPageState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoginPageState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoginPageState value)  $default,){
final _that = this;
switch (_that) {
case _LoginPageState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoginPageState value)?  $default,){
final _that = this;
switch (_that) {
case _LoginPageState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String email,  LoginPagePhase phase,  LoginEmailValidationResult? validationResult,  Object? failure,  LoginResult? result)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoginPageState() when $default != null:
return $default(_that.email,_that.phase,_that.validationResult,_that.failure,_that.result);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String email,  LoginPagePhase phase,  LoginEmailValidationResult? validationResult,  Object? failure,  LoginResult? result)  $default,) {final _that = this;
switch (_that) {
case _LoginPageState():
return $default(_that.email,_that.phase,_that.validationResult,_that.failure,_that.result);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String email,  LoginPagePhase phase,  LoginEmailValidationResult? validationResult,  Object? failure,  LoginResult? result)?  $default,) {final _that = this;
switch (_that) {
case _LoginPageState() when $default != null:
return $default(_that.email,_that.phase,_that.validationResult,_that.failure,_that.result);case _:
  return null;

}
}

}

/// @nodoc


class _LoginPageState extends LoginPageState {
  const _LoginPageState({this.email = '', this.phase = LoginPagePhase.idle, this.validationResult, this.failure, this.result}): super._();
  

@override@JsonKey() final  String email;
@override@JsonKey() final  LoginPagePhase phase;
@override final  LoginEmailValidationResult? validationResult;
@override final  Object? failure;
@override final  LoginResult? result;

/// Create a copy of LoginPageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoginPageStateCopyWith<_LoginPageState> get copyWith => __$LoginPageStateCopyWithImpl<_LoginPageState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoginPageState&&(identical(other.email, email) || other.email == email)&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.validationResult, validationResult) || other.validationResult == validationResult)&&const DeepCollectionEquality().equals(other.failure, failure)&&(identical(other.result, result) || other.result == result));
}


@override
int get hashCode => Object.hash(runtimeType,email,phase,validationResult,const DeepCollectionEquality().hash(failure),result);

@override
String toString() {
  return 'LoginPageState(email: $email, phase: $phase, validationResult: $validationResult, failure: $failure, result: $result)';
}


}

/// @nodoc
abstract mixin class _$LoginPageStateCopyWith<$Res> implements $LoginPageStateCopyWith<$Res> {
  factory _$LoginPageStateCopyWith(_LoginPageState value, $Res Function(_LoginPageState) _then) = __$LoginPageStateCopyWithImpl;
@override @useResult
$Res call({
 String email, LoginPagePhase phase, LoginEmailValidationResult? validationResult, Object? failure, LoginResult? result
});


@override $LoginResultCopyWith<$Res>? get result;

}
/// @nodoc
class __$LoginPageStateCopyWithImpl<$Res>
    implements _$LoginPageStateCopyWith<$Res> {
  __$LoginPageStateCopyWithImpl(this._self, this._then);

  final _LoginPageState _self;
  final $Res Function(_LoginPageState) _then;

/// Create a copy of LoginPageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? email = null,Object? phase = null,Object? validationResult = freezed,Object? failure = freezed,Object? result = freezed,}) {
  return _then(_LoginPageState(
email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as LoginPagePhase,validationResult: freezed == validationResult ? _self.validationResult : validationResult // ignore: cast_nullable_to_non_nullable
as LoginEmailValidationResult?,failure: freezed == failure ? _self.failure : failure ,result: freezed == result ? _self.result : result // ignore: cast_nullable_to_non_nullable
as LoginResult?,
  ));
}

/// Create a copy of LoginPageState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LoginResultCopyWith<$Res>? get result {
    if (_self.result == null) {
    return null;
  }

  return $LoginResultCopyWith<$Res>(_self.result!, (value) {
    return _then(_self.copyWith(result: value));
  });
}
}

// dart format on
