// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'developer_screen_page_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DeveloperScreenPageState {

 String get appMode; String get apiBaseUrl; String get authRedirectUri; DeveloperStorageSnapshot get storageSnapshot; String? get currentUserId; String? get currentUserAvatarUrl; bool get isSaving; String? get saveErrorMessage;
/// Create a copy of DeveloperScreenPageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DeveloperScreenPageStateCopyWith<DeveloperScreenPageState> get copyWith => _$DeveloperScreenPageStateCopyWithImpl<DeveloperScreenPageState>(this as DeveloperScreenPageState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DeveloperScreenPageState&&(identical(other.appMode, appMode) || other.appMode == appMode)&&(identical(other.apiBaseUrl, apiBaseUrl) || other.apiBaseUrl == apiBaseUrl)&&(identical(other.authRedirectUri, authRedirectUri) || other.authRedirectUri == authRedirectUri)&&(identical(other.storageSnapshot, storageSnapshot) || other.storageSnapshot == storageSnapshot)&&(identical(other.currentUserId, currentUserId) || other.currentUserId == currentUserId)&&(identical(other.currentUserAvatarUrl, currentUserAvatarUrl) || other.currentUserAvatarUrl == currentUserAvatarUrl)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.saveErrorMessage, saveErrorMessage) || other.saveErrorMessage == saveErrorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,appMode,apiBaseUrl,authRedirectUri,storageSnapshot,currentUserId,currentUserAvatarUrl,isSaving,saveErrorMessage);

@override
String toString() {
  return 'DeveloperScreenPageState(appMode: $appMode, apiBaseUrl: $apiBaseUrl, authRedirectUri: $authRedirectUri, storageSnapshot: $storageSnapshot, currentUserId: $currentUserId, currentUserAvatarUrl: $currentUserAvatarUrl, isSaving: $isSaving, saveErrorMessage: $saveErrorMessage)';
}


}

/// @nodoc
abstract mixin class $DeveloperScreenPageStateCopyWith<$Res>  {
  factory $DeveloperScreenPageStateCopyWith(DeveloperScreenPageState value, $Res Function(DeveloperScreenPageState) _then) = _$DeveloperScreenPageStateCopyWithImpl;
@useResult
$Res call({
 String appMode, String apiBaseUrl, String authRedirectUri, DeveloperStorageSnapshot storageSnapshot, String? currentUserId, String? currentUserAvatarUrl, bool isSaving, String? saveErrorMessage
});


$DeveloperStorageSnapshotCopyWith<$Res> get storageSnapshot;

}
/// @nodoc
class _$DeveloperScreenPageStateCopyWithImpl<$Res>
    implements $DeveloperScreenPageStateCopyWith<$Res> {
  _$DeveloperScreenPageStateCopyWithImpl(this._self, this._then);

  final DeveloperScreenPageState _self;
  final $Res Function(DeveloperScreenPageState) _then;

/// Create a copy of DeveloperScreenPageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? appMode = null,Object? apiBaseUrl = null,Object? authRedirectUri = null,Object? storageSnapshot = null,Object? currentUserId = freezed,Object? currentUserAvatarUrl = freezed,Object? isSaving = null,Object? saveErrorMessage = freezed,}) {
  return _then(_self.copyWith(
appMode: null == appMode ? _self.appMode : appMode // ignore: cast_nullable_to_non_nullable
as String,apiBaseUrl: null == apiBaseUrl ? _self.apiBaseUrl : apiBaseUrl // ignore: cast_nullable_to_non_nullable
as String,authRedirectUri: null == authRedirectUri ? _self.authRedirectUri : authRedirectUri // ignore: cast_nullable_to_non_nullable
as String,storageSnapshot: null == storageSnapshot ? _self.storageSnapshot : storageSnapshot // ignore: cast_nullable_to_non_nullable
as DeveloperStorageSnapshot,currentUserId: freezed == currentUserId ? _self.currentUserId : currentUserId // ignore: cast_nullable_to_non_nullable
as String?,currentUserAvatarUrl: freezed == currentUserAvatarUrl ? _self.currentUserAvatarUrl : currentUserAvatarUrl // ignore: cast_nullable_to_non_nullable
as String?,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,saveErrorMessage: freezed == saveErrorMessage ? _self.saveErrorMessage : saveErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of DeveloperScreenPageState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeveloperStorageSnapshotCopyWith<$Res> get storageSnapshot {
  
  return $DeveloperStorageSnapshotCopyWith<$Res>(_self.storageSnapshot, (value) {
    return _then(_self.copyWith(storageSnapshot: value));
  });
}
}


/// Adds pattern-matching-related methods to [DeveloperScreenPageState].
extension DeveloperScreenPageStatePatterns on DeveloperScreenPageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DeveloperScreenPageState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DeveloperScreenPageState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DeveloperScreenPageState value)  $default,){
final _that = this;
switch (_that) {
case _DeveloperScreenPageState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DeveloperScreenPageState value)?  $default,){
final _that = this;
switch (_that) {
case _DeveloperScreenPageState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String appMode,  String apiBaseUrl,  String authRedirectUri,  DeveloperStorageSnapshot storageSnapshot,  String? currentUserId,  String? currentUserAvatarUrl,  bool isSaving,  String? saveErrorMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DeveloperScreenPageState() when $default != null:
return $default(_that.appMode,_that.apiBaseUrl,_that.authRedirectUri,_that.storageSnapshot,_that.currentUserId,_that.currentUserAvatarUrl,_that.isSaving,_that.saveErrorMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String appMode,  String apiBaseUrl,  String authRedirectUri,  DeveloperStorageSnapshot storageSnapshot,  String? currentUserId,  String? currentUserAvatarUrl,  bool isSaving,  String? saveErrorMessage)  $default,) {final _that = this;
switch (_that) {
case _DeveloperScreenPageState():
return $default(_that.appMode,_that.apiBaseUrl,_that.authRedirectUri,_that.storageSnapshot,_that.currentUserId,_that.currentUserAvatarUrl,_that.isSaving,_that.saveErrorMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String appMode,  String apiBaseUrl,  String authRedirectUri,  DeveloperStorageSnapshot storageSnapshot,  String? currentUserId,  String? currentUserAvatarUrl,  bool isSaving,  String? saveErrorMessage)?  $default,) {final _that = this;
switch (_that) {
case _DeveloperScreenPageState() when $default != null:
return $default(_that.appMode,_that.apiBaseUrl,_that.authRedirectUri,_that.storageSnapshot,_that.currentUserId,_that.currentUserAvatarUrl,_that.isSaving,_that.saveErrorMessage);case _:
  return null;

}
}

}

/// @nodoc


class _DeveloperScreenPageState implements DeveloperScreenPageState {
  const _DeveloperScreenPageState({required this.appMode, required this.apiBaseUrl, required this.authRedirectUri, required this.storageSnapshot, this.currentUserId, this.currentUserAvatarUrl, this.isSaving = false, this.saveErrorMessage});
  

@override final  String appMode;
@override final  String apiBaseUrl;
@override final  String authRedirectUri;
@override final  DeveloperStorageSnapshot storageSnapshot;
@override final  String? currentUserId;
@override final  String? currentUserAvatarUrl;
@override@JsonKey() final  bool isSaving;
@override final  String? saveErrorMessage;

/// Create a copy of DeveloperScreenPageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DeveloperScreenPageStateCopyWith<_DeveloperScreenPageState> get copyWith => __$DeveloperScreenPageStateCopyWithImpl<_DeveloperScreenPageState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DeveloperScreenPageState&&(identical(other.appMode, appMode) || other.appMode == appMode)&&(identical(other.apiBaseUrl, apiBaseUrl) || other.apiBaseUrl == apiBaseUrl)&&(identical(other.authRedirectUri, authRedirectUri) || other.authRedirectUri == authRedirectUri)&&(identical(other.storageSnapshot, storageSnapshot) || other.storageSnapshot == storageSnapshot)&&(identical(other.currentUserId, currentUserId) || other.currentUserId == currentUserId)&&(identical(other.currentUserAvatarUrl, currentUserAvatarUrl) || other.currentUserAvatarUrl == currentUserAvatarUrl)&&(identical(other.isSaving, isSaving) || other.isSaving == isSaving)&&(identical(other.saveErrorMessage, saveErrorMessage) || other.saveErrorMessage == saveErrorMessage));
}


@override
int get hashCode => Object.hash(runtimeType,appMode,apiBaseUrl,authRedirectUri,storageSnapshot,currentUserId,currentUserAvatarUrl,isSaving,saveErrorMessage);

@override
String toString() {
  return 'DeveloperScreenPageState(appMode: $appMode, apiBaseUrl: $apiBaseUrl, authRedirectUri: $authRedirectUri, storageSnapshot: $storageSnapshot, currentUserId: $currentUserId, currentUserAvatarUrl: $currentUserAvatarUrl, isSaving: $isSaving, saveErrorMessage: $saveErrorMessage)';
}


}

/// @nodoc
abstract mixin class _$DeveloperScreenPageStateCopyWith<$Res> implements $DeveloperScreenPageStateCopyWith<$Res> {
  factory _$DeveloperScreenPageStateCopyWith(_DeveloperScreenPageState value, $Res Function(_DeveloperScreenPageState) _then) = __$DeveloperScreenPageStateCopyWithImpl;
@override @useResult
$Res call({
 String appMode, String apiBaseUrl, String authRedirectUri, DeveloperStorageSnapshot storageSnapshot, String? currentUserId, String? currentUserAvatarUrl, bool isSaving, String? saveErrorMessage
});


@override $DeveloperStorageSnapshotCopyWith<$Res> get storageSnapshot;

}
/// @nodoc
class __$DeveloperScreenPageStateCopyWithImpl<$Res>
    implements _$DeveloperScreenPageStateCopyWith<$Res> {
  __$DeveloperScreenPageStateCopyWithImpl(this._self, this._then);

  final _DeveloperScreenPageState _self;
  final $Res Function(_DeveloperScreenPageState) _then;

/// Create a copy of DeveloperScreenPageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? appMode = null,Object? apiBaseUrl = null,Object? authRedirectUri = null,Object? storageSnapshot = null,Object? currentUserId = freezed,Object? currentUserAvatarUrl = freezed,Object? isSaving = null,Object? saveErrorMessage = freezed,}) {
  return _then(_DeveloperScreenPageState(
appMode: null == appMode ? _self.appMode : appMode // ignore: cast_nullable_to_non_nullable
as String,apiBaseUrl: null == apiBaseUrl ? _self.apiBaseUrl : apiBaseUrl // ignore: cast_nullable_to_non_nullable
as String,authRedirectUri: null == authRedirectUri ? _self.authRedirectUri : authRedirectUri // ignore: cast_nullable_to_non_nullable
as String,storageSnapshot: null == storageSnapshot ? _self.storageSnapshot : storageSnapshot // ignore: cast_nullable_to_non_nullable
as DeveloperStorageSnapshot,currentUserId: freezed == currentUserId ? _self.currentUserId : currentUserId // ignore: cast_nullable_to_non_nullable
as String?,currentUserAvatarUrl: freezed == currentUserAvatarUrl ? _self.currentUserAvatarUrl : currentUserAvatarUrl // ignore: cast_nullable_to_non_nullable
as String?,isSaving: null == isSaving ? _self.isSaving : isSaving // ignore: cast_nullable_to_non_nullable
as bool,saveErrorMessage: freezed == saveErrorMessage ? _self.saveErrorMessage : saveErrorMessage // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of DeveloperScreenPageState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DeveloperStorageSnapshotCopyWith<$Res> get storageSnapshot {
  
  return $DeveloperStorageSnapshotCopyWith<$Res>(_self.storageSnapshot, (value) {
    return _then(_self.copyWith(storageSnapshot: value));
  });
}
}

// dart format on
