// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'matchmaking_page_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchmakingPageState {

 MatchmakingPhase get phase; String? get partyId; List<MatchedPartyParticipant> get participants; String? get currentUserId; String? get currentUserAvatarUrl; bool get isCancelling; Object? get error;
/// Create a copy of MatchmakingPageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchmakingPageStateCopyWith<MatchmakingPageState> get copyWith => _$MatchmakingPageStateCopyWithImpl<MatchmakingPageState>(this as MatchmakingPageState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchmakingPageState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.partyId, partyId) || other.partyId == partyId)&&const DeepCollectionEquality().equals(other.participants, participants)&&(identical(other.currentUserId, currentUserId) || other.currentUserId == currentUserId)&&(identical(other.currentUserAvatarUrl, currentUserAvatarUrl) || other.currentUserAvatarUrl == currentUserAvatarUrl)&&(identical(other.isCancelling, isCancelling) || other.isCancelling == isCancelling)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,phase,partyId,const DeepCollectionEquality().hash(participants),currentUserId,currentUserAvatarUrl,isCancelling,const DeepCollectionEquality().hash(error));

@override
String toString() {
  return 'MatchmakingPageState(phase: $phase, partyId: $partyId, participants: $participants, currentUserId: $currentUserId, currentUserAvatarUrl: $currentUserAvatarUrl, isCancelling: $isCancelling, error: $error)';
}


}

/// @nodoc
abstract mixin class $MatchmakingPageStateCopyWith<$Res>  {
  factory $MatchmakingPageStateCopyWith(MatchmakingPageState value, $Res Function(MatchmakingPageState) _then) = _$MatchmakingPageStateCopyWithImpl;
@useResult
$Res call({
 MatchmakingPhase phase, String? partyId, List<MatchedPartyParticipant> participants, String? currentUserId, String? currentUserAvatarUrl, bool isCancelling, Object? error
});




}
/// @nodoc
class _$MatchmakingPageStateCopyWithImpl<$Res>
    implements $MatchmakingPageStateCopyWith<$Res> {
  _$MatchmakingPageStateCopyWithImpl(this._self, this._then);

  final MatchmakingPageState _self;
  final $Res Function(MatchmakingPageState) _then;

/// Create a copy of MatchmakingPageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phase = null,Object? partyId = freezed,Object? participants = null,Object? currentUserId = freezed,Object? currentUserAvatarUrl = freezed,Object? isCancelling = null,Object? error = freezed,}) {
  return _then(_self.copyWith(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as MatchmakingPhase,partyId: freezed == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String?,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<MatchedPartyParticipant>,currentUserId: freezed == currentUserId ? _self.currentUserId : currentUserId // ignore: cast_nullable_to_non_nullable
as String?,currentUserAvatarUrl: freezed == currentUserAvatarUrl ? _self.currentUserAvatarUrl : currentUserAvatarUrl // ignore: cast_nullable_to_non_nullable
as String?,isCancelling: null == isCancelling ? _self.isCancelling : isCancelling // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error ,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchmakingPageState].
extension MatchmakingPageStatePatterns on MatchmakingPageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchmakingPageState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchmakingPageState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchmakingPageState value)  $default,){
final _that = this;
switch (_that) {
case _MatchmakingPageState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchmakingPageState value)?  $default,){
final _that = this;
switch (_that) {
case _MatchmakingPageState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MatchmakingPhase phase,  String? partyId,  List<MatchedPartyParticipant> participants,  String? currentUserId,  String? currentUserAvatarUrl,  bool isCancelling,  Object? error)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchmakingPageState() when $default != null:
return $default(_that.phase,_that.partyId,_that.participants,_that.currentUserId,_that.currentUserAvatarUrl,_that.isCancelling,_that.error);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MatchmakingPhase phase,  String? partyId,  List<MatchedPartyParticipant> participants,  String? currentUserId,  String? currentUserAvatarUrl,  bool isCancelling,  Object? error)  $default,) {final _that = this;
switch (_that) {
case _MatchmakingPageState():
return $default(_that.phase,_that.partyId,_that.participants,_that.currentUserId,_that.currentUserAvatarUrl,_that.isCancelling,_that.error);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MatchmakingPhase phase,  String? partyId,  List<MatchedPartyParticipant> participants,  String? currentUserId,  String? currentUserAvatarUrl,  bool isCancelling,  Object? error)?  $default,) {final _that = this;
switch (_that) {
case _MatchmakingPageState() when $default != null:
return $default(_that.phase,_that.partyId,_that.participants,_that.currentUserId,_that.currentUserAvatarUrl,_that.isCancelling,_that.error);case _:
  return null;

}
}

}

/// @nodoc


class _MatchmakingPageState extends MatchmakingPageState {
  const _MatchmakingPageState({this.phase = MatchmakingPhase.locationChecking, this.partyId, final  List<MatchedPartyParticipant> participants = const <MatchedPartyParticipant>[], this.currentUserId, this.currentUserAvatarUrl, this.isCancelling = false, this.error}): _participants = participants,super._();
  

@override@JsonKey() final  MatchmakingPhase phase;
@override final  String? partyId;
 final  List<MatchedPartyParticipant> _participants;
@override@JsonKey() List<MatchedPartyParticipant> get participants {
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participants);
}

@override final  String? currentUserId;
@override final  String? currentUserAvatarUrl;
@override@JsonKey() final  bool isCancelling;
@override final  Object? error;

/// Create a copy of MatchmakingPageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchmakingPageStateCopyWith<_MatchmakingPageState> get copyWith => __$MatchmakingPageStateCopyWithImpl<_MatchmakingPageState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchmakingPageState&&(identical(other.phase, phase) || other.phase == phase)&&(identical(other.partyId, partyId) || other.partyId == partyId)&&const DeepCollectionEquality().equals(other._participants, _participants)&&(identical(other.currentUserId, currentUserId) || other.currentUserId == currentUserId)&&(identical(other.currentUserAvatarUrl, currentUserAvatarUrl) || other.currentUserAvatarUrl == currentUserAvatarUrl)&&(identical(other.isCancelling, isCancelling) || other.isCancelling == isCancelling)&&const DeepCollectionEquality().equals(other.error, error));
}


@override
int get hashCode => Object.hash(runtimeType,phase,partyId,const DeepCollectionEquality().hash(_participants),currentUserId,currentUserAvatarUrl,isCancelling,const DeepCollectionEquality().hash(error));

@override
String toString() {
  return 'MatchmakingPageState(phase: $phase, partyId: $partyId, participants: $participants, currentUserId: $currentUserId, currentUserAvatarUrl: $currentUserAvatarUrl, isCancelling: $isCancelling, error: $error)';
}


}

/// @nodoc
abstract mixin class _$MatchmakingPageStateCopyWith<$Res> implements $MatchmakingPageStateCopyWith<$Res> {
  factory _$MatchmakingPageStateCopyWith(_MatchmakingPageState value, $Res Function(_MatchmakingPageState) _then) = __$MatchmakingPageStateCopyWithImpl;
@override @useResult
$Res call({
 MatchmakingPhase phase, String? partyId, List<MatchedPartyParticipant> participants, String? currentUserId, String? currentUserAvatarUrl, bool isCancelling, Object? error
});




}
/// @nodoc
class __$MatchmakingPageStateCopyWithImpl<$Res>
    implements _$MatchmakingPageStateCopyWith<$Res> {
  __$MatchmakingPageStateCopyWithImpl(this._self, this._then);

  final _MatchmakingPageState _self;
  final $Res Function(_MatchmakingPageState) _then;

/// Create a copy of MatchmakingPageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phase = null,Object? partyId = freezed,Object? participants = null,Object? currentUserId = freezed,Object? currentUserAvatarUrl = freezed,Object? isCancelling = null,Object? error = freezed,}) {
  return _then(_MatchmakingPageState(
phase: null == phase ? _self.phase : phase // ignore: cast_nullable_to_non_nullable
as MatchmakingPhase,partyId: freezed == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String?,participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<MatchedPartyParticipant>,currentUserId: freezed == currentUserId ? _self.currentUserId : currentUserId // ignore: cast_nullable_to_non_nullable
as String?,currentUserAvatarUrl: freezed == currentUserAvatarUrl ? _self.currentUserAvatarUrl : currentUserAvatarUrl // ignore: cast_nullable_to_non_nullable
as String?,isCancelling: null == isCancelling ? _self.isCancelling : isCancelling // ignore: cast_nullable_to_non_nullable
as bool,error: freezed == error ? _self.error : error ,
  ));
}


}

// dart format on
