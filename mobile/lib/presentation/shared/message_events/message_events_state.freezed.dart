// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'message_events_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MessageEventsState {

 MessageEventsStatus get status; ChatMessage? get latestMessage; int get eventSequence;
/// Create a copy of MessageEventsState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MessageEventsStateCopyWith<MessageEventsState> get copyWith => _$MessageEventsStateCopyWithImpl<MessageEventsState>(this as MessageEventsState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MessageEventsState&&(identical(other.status, status) || other.status == status)&&(identical(other.latestMessage, latestMessage) || other.latestMessage == latestMessage)&&(identical(other.eventSequence, eventSequence) || other.eventSequence == eventSequence));
}


@override
int get hashCode => Object.hash(runtimeType,status,latestMessage,eventSequence);

@override
String toString() {
  return 'MessageEventsState(status: $status, latestMessage: $latestMessage, eventSequence: $eventSequence)';
}


}

/// @nodoc
abstract mixin class $MessageEventsStateCopyWith<$Res>  {
  factory $MessageEventsStateCopyWith(MessageEventsState value, $Res Function(MessageEventsState) _then) = _$MessageEventsStateCopyWithImpl;
@useResult
$Res call({
 MessageEventsStatus status, ChatMessage? latestMessage, int eventSequence
});


$ChatMessageCopyWith<$Res>? get latestMessage;

}
/// @nodoc
class _$MessageEventsStateCopyWithImpl<$Res>
    implements $MessageEventsStateCopyWith<$Res> {
  _$MessageEventsStateCopyWithImpl(this._self, this._then);

  final MessageEventsState _self;
  final $Res Function(MessageEventsState) _then;

/// Create a copy of MessageEventsState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? latestMessage = freezed,Object? eventSequence = null,}) {
  return _then(_self.copyWith(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MessageEventsStatus,latestMessage: freezed == latestMessage ? _self.latestMessage : latestMessage // ignore: cast_nullable_to_non_nullable
as ChatMessage?,eventSequence: null == eventSequence ? _self.eventSequence : eventSequence // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of MessageEventsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<$Res>? get latestMessage {
    if (_self.latestMessage == null) {
    return null;
  }

  return $ChatMessageCopyWith<$Res>(_self.latestMessage!, (value) {
    return _then(_self.copyWith(latestMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [MessageEventsState].
extension MessageEventsStatePatterns on MessageEventsState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MessageEventsState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MessageEventsState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MessageEventsState value)  $default,){
final _that = this;
switch (_that) {
case _MessageEventsState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MessageEventsState value)?  $default,){
final _that = this;
switch (_that) {
case _MessageEventsState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( MessageEventsStatus status,  ChatMessage? latestMessage,  int eventSequence)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MessageEventsState() when $default != null:
return $default(_that.status,_that.latestMessage,_that.eventSequence);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( MessageEventsStatus status,  ChatMessage? latestMessage,  int eventSequence)  $default,) {final _that = this;
switch (_that) {
case _MessageEventsState():
return $default(_that.status,_that.latestMessage,_that.eventSequence);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( MessageEventsStatus status,  ChatMessage? latestMessage,  int eventSequence)?  $default,) {final _that = this;
switch (_that) {
case _MessageEventsState() when $default != null:
return $default(_that.status,_that.latestMessage,_that.eventSequence);case _:
  return null;

}
}

}

/// @nodoc


class _MessageEventsState extends MessageEventsState {
  const _MessageEventsState({this.status = MessageEventsStatus.idle, this.latestMessage, this.eventSequence = 0}): super._();
  

@override@JsonKey() final  MessageEventsStatus status;
@override final  ChatMessage? latestMessage;
@override@JsonKey() final  int eventSequence;

/// Create a copy of MessageEventsState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MessageEventsStateCopyWith<_MessageEventsState> get copyWith => __$MessageEventsStateCopyWithImpl<_MessageEventsState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _MessageEventsState&&(identical(other.status, status) || other.status == status)&&(identical(other.latestMessage, latestMessage) || other.latestMessage == latestMessage)&&(identical(other.eventSequence, eventSequence) || other.eventSequence == eventSequence));
}


@override
int get hashCode => Object.hash(runtimeType,status,latestMessage,eventSequence);

@override
String toString() {
  return 'MessageEventsState(status: $status, latestMessage: $latestMessage, eventSequence: $eventSequence)';
}


}

/// @nodoc
abstract mixin class _$MessageEventsStateCopyWith<$Res> implements $MessageEventsStateCopyWith<$Res> {
  factory _$MessageEventsStateCopyWith(_MessageEventsState value, $Res Function(_MessageEventsState) _then) = __$MessageEventsStateCopyWithImpl;
@override @useResult
$Res call({
 MessageEventsStatus status, ChatMessage? latestMessage, int eventSequence
});


@override $ChatMessageCopyWith<$Res>? get latestMessage;

}
/// @nodoc
class __$MessageEventsStateCopyWithImpl<$Res>
    implements _$MessageEventsStateCopyWith<$Res> {
  __$MessageEventsStateCopyWithImpl(this._self, this._then);

  final _MessageEventsState _self;
  final $Res Function(_MessageEventsState) _then;

/// Create a copy of MessageEventsState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? latestMessage = freezed,Object? eventSequence = null,}) {
  return _then(_MessageEventsState(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as MessageEventsStatus,latestMessage: freezed == latestMessage ? _self.latestMessage : latestMessage // ignore: cast_nullable_to_non_nullable
as ChatMessage?,eventSequence: null == eventSequence ? _self.eventSequence : eventSequence // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of MessageEventsState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<$Res>? get latestMessage {
    if (_self.latestMessage == null) {
    return null;
  }

  return $ChatMessageCopyWith<$Res>(_self.latestMessage!, (value) {
    return _then(_self.copyWith(latestMessage: value));
  });
}
}

// dart format on
