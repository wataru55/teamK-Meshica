// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'matched_party.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MatchedParty {

 String get partyId; List<MatchedPartyParticipant> get participants;
/// Create a copy of MatchedParty
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchedPartyCopyWith<MatchedParty> get copyWith => _$MatchedPartyCopyWithImpl<MatchedParty>(this as MatchedParty, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchedParty&&(identical(other.partyId, partyId) || other.partyId == partyId)&&const DeepCollectionEquality().equals(other.participants, participants));
}


@override
int get hashCode => Object.hash(runtimeType,partyId,const DeepCollectionEquality().hash(participants));

@override
String toString() {
  return 'MatchedParty(partyId: $partyId, participants: $participants)';
}


}

/// @nodoc
abstract mixin class $MatchedPartyCopyWith<$Res>  {
  factory $MatchedPartyCopyWith(MatchedParty value, $Res Function(MatchedParty) _then) = _$MatchedPartyCopyWithImpl;
@useResult
$Res call({
 String partyId, List<MatchedPartyParticipant> participants
});




}
/// @nodoc
class _$MatchedPartyCopyWithImpl<$Res>
    implements $MatchedPartyCopyWith<$Res> {
  _$MatchedPartyCopyWithImpl(this._self, this._then);

  final MatchedParty _self;
  final $Res Function(MatchedParty) _then;

/// Create a copy of MatchedParty
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? partyId = null,Object? participants = null,}) {
  return _then(_self.copyWith(
partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<MatchedPartyParticipant>,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchedParty].
extension MatchedPartyPatterns on MatchedParty {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchedParty value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchedParty() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchedParty value)  $default,){
final _that = this;
switch (_that) {
case _MatchedParty():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchedParty value)?  $default,){
final _that = this;
switch (_that) {
case _MatchedParty() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String partyId,  List<MatchedPartyParticipant> participants)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchedParty() when $default != null:
return $default(_that.partyId,_that.participants);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String partyId,  List<MatchedPartyParticipant> participants)  $default,) {final _that = this;
switch (_that) {
case _MatchedParty():
return $default(_that.partyId,_that.participants);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String partyId,  List<MatchedPartyParticipant> participants)?  $default,) {final _that = this;
switch (_that) {
case _MatchedParty() when $default != null:
return $default(_that.partyId,_that.participants);case _:
  return null;

}
}

}

/// @nodoc


class _MatchedParty extends MatchedParty {
  const _MatchedParty({required this.partyId, required final  List<MatchedPartyParticipant> participants}): _participants = participants,super._();
  

@override final  String partyId;
 final  List<MatchedPartyParticipant> _participants;
@override List<MatchedPartyParticipant> get participants {
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participants);
}


/// Create a copy of MatchedParty
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchedPartyCopyWith<_MatchedParty> get copyWith => __$MatchedPartyCopyWithImpl<_MatchedParty>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchedParty&&(identical(other.partyId, partyId) || other.partyId == partyId)&&const DeepCollectionEquality().equals(other._participants, _participants));
}


@override
int get hashCode => Object.hash(runtimeType,partyId,const DeepCollectionEquality().hash(_participants));

@override
String toString() {
  return 'MatchedParty(partyId: $partyId, participants: $participants)';
}


}

/// @nodoc
abstract mixin class _$MatchedPartyCopyWith<$Res> implements $MatchedPartyCopyWith<$Res> {
  factory _$MatchedPartyCopyWith(_MatchedParty value, $Res Function(_MatchedParty) _then) = __$MatchedPartyCopyWithImpl;
@override @useResult
$Res call({
 String partyId, List<MatchedPartyParticipant> participants
});




}
/// @nodoc
class __$MatchedPartyCopyWithImpl<$Res>
    implements _$MatchedPartyCopyWith<$Res> {
  __$MatchedPartyCopyWithImpl(this._self, this._then);

  final _MatchedParty _self;
  final $Res Function(_MatchedParty) _then;

/// Create a copy of MatchedParty
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? partyId = null,Object? participants = null,}) {
  return _then(_MatchedParty(
partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String,participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<MatchedPartyParticipant>,
  ));
}


}

/// @nodoc
mixin _$MatchedPartyParticipant {

 String get userId; String get name; String? get avatarImageUrl;
/// Create a copy of MatchedPartyParticipant
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MatchedPartyParticipantCopyWith<MatchedPartyParticipant> get copyWith => _$MatchedPartyParticipantCopyWithImpl<MatchedPartyParticipant>(this as MatchedPartyParticipant, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MatchedPartyParticipant&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarImageUrl, avatarImageUrl) || other.avatarImageUrl == avatarImageUrl));
}


@override
int get hashCode => Object.hash(runtimeType,userId,name,avatarImageUrl);

@override
String toString() {
  return 'MatchedPartyParticipant(userId: $userId, name: $name, avatarImageUrl: $avatarImageUrl)';
}


}

/// @nodoc
abstract mixin class $MatchedPartyParticipantCopyWith<$Res>  {
  factory $MatchedPartyParticipantCopyWith(MatchedPartyParticipant value, $Res Function(MatchedPartyParticipant) _then) = _$MatchedPartyParticipantCopyWithImpl;
@useResult
$Res call({
 String userId, String name, String? avatarImageUrl
});




}
/// @nodoc
class _$MatchedPartyParticipantCopyWithImpl<$Res>
    implements $MatchedPartyParticipantCopyWith<$Res> {
  _$MatchedPartyParticipantCopyWithImpl(this._self, this._then);

  final MatchedPartyParticipant _self;
  final $Res Function(MatchedPartyParticipant) _then;

/// Create a copy of MatchedPartyParticipant
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? avatarImageUrl = freezed,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,avatarImageUrl: freezed == avatarImageUrl ? _self.avatarImageUrl : avatarImageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [MatchedPartyParticipant].
extension MatchedPartyParticipantPatterns on MatchedPartyParticipant {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MatchedPartyParticipant value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MatchedPartyParticipant() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MatchedPartyParticipant value)  $default,){
final _that = this;
switch (_that) {
case _MatchedPartyParticipant():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MatchedPartyParticipant value)?  $default,){
final _that = this;
switch (_that) {
case _MatchedPartyParticipant() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  String? avatarImageUrl)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MatchedPartyParticipant() when $default != null:
return $default(_that.userId,_that.name,_that.avatarImageUrl);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  String? avatarImageUrl)  $default,) {final _that = this;
switch (_that) {
case _MatchedPartyParticipant():
return $default(_that.userId,_that.name,_that.avatarImageUrl);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  String? avatarImageUrl)?  $default,) {final _that = this;
switch (_that) {
case _MatchedPartyParticipant() when $default != null:
return $default(_that.userId,_that.name,_that.avatarImageUrl);case _:
  return null;

}
}

}

/// @nodoc


class _MatchedPartyParticipant extends MatchedPartyParticipant {
  const _MatchedPartyParticipant({required this.userId, required this.name, this.avatarImageUrl}): super._();
  

@override final  String userId;
@override final  String name;
@override final  String? avatarImageUrl;

/// Create a copy of MatchedPartyParticipant
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MatchedPartyParticipantCopyWith<_MatchedPartyParticipant> get copyWith => __$MatchedPartyParticipantCopyWithImpl<_MatchedPartyParticipant>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MatchedPartyParticipant&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.avatarImageUrl, avatarImageUrl) || other.avatarImageUrl == avatarImageUrl));
}


@override
int get hashCode => Object.hash(runtimeType,userId,name,avatarImageUrl);

@override
String toString() {
  return 'MatchedPartyParticipant(userId: $userId, name: $name, avatarImageUrl: $avatarImageUrl)';
}


}

/// @nodoc
abstract mixin class _$MatchedPartyParticipantCopyWith<$Res> implements $MatchedPartyParticipantCopyWith<$Res> {
  factory _$MatchedPartyParticipantCopyWith(_MatchedPartyParticipant value, $Res Function(_MatchedPartyParticipant) _then) = __$MatchedPartyParticipantCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, String? avatarImageUrl
});




}
/// @nodoc
class __$MatchedPartyParticipantCopyWithImpl<$Res>
    implements _$MatchedPartyParticipantCopyWith<$Res> {
  __$MatchedPartyParticipantCopyWithImpl(this._self, this._then);

  final _MatchedPartyParticipant _self;
  final $Res Function(_MatchedPartyParticipant) _then;

/// Create a copy of MatchedPartyParticipant
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? avatarImageUrl = freezed,}) {
  return _then(_MatchedPartyParticipant(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,avatarImageUrl: freezed == avatarImageUrl ? _self.avatarImageUrl : avatarImageUrl // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
