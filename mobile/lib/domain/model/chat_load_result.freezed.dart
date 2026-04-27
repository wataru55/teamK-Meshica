// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_load_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatLoadResult {

 List<ChatMessage> get messages; List<ChatParticipant> get participants;
/// Create a copy of ChatLoadResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatLoadResultCopyWith<ChatLoadResult> get copyWith => _$ChatLoadResultCopyWithImpl<ChatLoadResult>(this as ChatLoadResult, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatLoadResult&&const DeepCollectionEquality().equals(other.messages, messages)&&const DeepCollectionEquality().equals(other.participants, participants));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(messages),const DeepCollectionEquality().hash(participants));

@override
String toString() {
  return 'ChatLoadResult(messages: $messages, participants: $participants)';
}


}

/// @nodoc
abstract mixin class $ChatLoadResultCopyWith<$Res>  {
  factory $ChatLoadResultCopyWith(ChatLoadResult value, $Res Function(ChatLoadResult) _then) = _$ChatLoadResultCopyWithImpl;
@useResult
$Res call({
 List<ChatMessage> messages, List<ChatParticipant> participants
});




}
/// @nodoc
class _$ChatLoadResultCopyWithImpl<$Res>
    implements $ChatLoadResultCopyWith<$Res> {
  _$ChatLoadResultCopyWithImpl(this._self, this._then);

  final ChatLoadResult _self;
  final $Res Function(ChatLoadResult) _then;

/// Create a copy of ChatLoadResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messages = null,Object? participants = null,}) {
  return _then(_self.copyWith(
messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<ChatParticipant>,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatLoadResult].
extension ChatLoadResultPatterns on ChatLoadResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatLoadResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatLoadResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatLoadResult value)  $default,){
final _that = this;
switch (_that) {
case _ChatLoadResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatLoadResult value)?  $default,){
final _that = this;
switch (_that) {
case _ChatLoadResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<ChatMessage> messages,  List<ChatParticipant> participants)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatLoadResult() when $default != null:
return $default(_that.messages,_that.participants);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<ChatMessage> messages,  List<ChatParticipant> participants)  $default,) {final _that = this;
switch (_that) {
case _ChatLoadResult():
return $default(_that.messages,_that.participants);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<ChatMessage> messages,  List<ChatParticipant> participants)?  $default,) {final _that = this;
switch (_that) {
case _ChatLoadResult() when $default != null:
return $default(_that.messages,_that.participants);case _:
  return null;

}
}

}

/// @nodoc


class _ChatLoadResult extends ChatLoadResult {
  const _ChatLoadResult({required final  List<ChatMessage> messages, required final  List<ChatParticipant> participants}): _messages = messages,_participants = participants,super._();
  

 final  List<ChatMessage> _messages;
@override List<ChatMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

 final  List<ChatParticipant> _participants;
@override List<ChatParticipant> get participants {
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participants);
}


/// Create a copy of ChatLoadResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatLoadResultCopyWith<_ChatLoadResult> get copyWith => __$ChatLoadResultCopyWithImpl<_ChatLoadResult>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatLoadResult&&const DeepCollectionEquality().equals(other._messages, _messages)&&const DeepCollectionEquality().equals(other._participants, _participants));
}


@override
int get hashCode => Object.hash(runtimeType,const DeepCollectionEquality().hash(_messages),const DeepCollectionEquality().hash(_participants));

@override
String toString() {
  return 'ChatLoadResult(messages: $messages, participants: $participants)';
}


}

/// @nodoc
abstract mixin class _$ChatLoadResultCopyWith<$Res> implements $ChatLoadResultCopyWith<$Res> {
  factory _$ChatLoadResultCopyWith(_ChatLoadResult value, $Res Function(_ChatLoadResult) _then) = __$ChatLoadResultCopyWithImpl;
@override @useResult
$Res call({
 List<ChatMessage> messages, List<ChatParticipant> participants
});




}
/// @nodoc
class __$ChatLoadResultCopyWithImpl<$Res>
    implements _$ChatLoadResultCopyWith<$Res> {
  __$ChatLoadResultCopyWithImpl(this._self, this._then);

  final _ChatLoadResult _self;
  final $Res Function(_ChatLoadResult) _then;

/// Create a copy of ChatLoadResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messages = null,Object? participants = null,}) {
  return _then(_ChatLoadResult(
messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<ChatParticipant>,
  ));
}


}

// dart format on
