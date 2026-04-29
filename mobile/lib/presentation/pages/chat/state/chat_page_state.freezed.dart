// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_page_state.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatPageState {

 String get partyId; String get currentUserId; List<ChatMessage> get messages; List<ChatParticipant> get participants; bool get isSending; bool get isLoadingMore; bool get hasReachedOldest; ChatStreamStatus get streamStatus; ChatMessageListUpdateSource get messageListUpdateSource; Object? get sendError; Object? get loadMoreError;
/// Create a copy of ChatPageState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatPageStateCopyWith<ChatPageState> get copyWith => _$ChatPageStateCopyWithImpl<ChatPageState>(this as ChatPageState, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatPageState&&(identical(other.partyId, partyId) || other.partyId == partyId)&&(identical(other.currentUserId, currentUserId) || other.currentUserId == currentUserId)&&const DeepCollectionEquality().equals(other.messages, messages)&&const DeepCollectionEquality().equals(other.participants, participants)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.hasReachedOldest, hasReachedOldest) || other.hasReachedOldest == hasReachedOldest)&&(identical(other.streamStatus, streamStatus) || other.streamStatus == streamStatus)&&(identical(other.messageListUpdateSource, messageListUpdateSource) || other.messageListUpdateSource == messageListUpdateSource)&&const DeepCollectionEquality().equals(other.sendError, sendError)&&const DeepCollectionEquality().equals(other.loadMoreError, loadMoreError));
}


@override
int get hashCode => Object.hash(runtimeType,partyId,currentUserId,const DeepCollectionEquality().hash(messages),const DeepCollectionEquality().hash(participants),isSending,isLoadingMore,hasReachedOldest,streamStatus,messageListUpdateSource,const DeepCollectionEquality().hash(sendError),const DeepCollectionEquality().hash(loadMoreError));

@override
String toString() {
  return 'ChatPageState(partyId: $partyId, currentUserId: $currentUserId, messages: $messages, participants: $participants, isSending: $isSending, isLoadingMore: $isLoadingMore, hasReachedOldest: $hasReachedOldest, streamStatus: $streamStatus, messageListUpdateSource: $messageListUpdateSource, sendError: $sendError, loadMoreError: $loadMoreError)';
}


}

/// @nodoc
abstract mixin class $ChatPageStateCopyWith<$Res>  {
  factory $ChatPageStateCopyWith(ChatPageState value, $Res Function(ChatPageState) _then) = _$ChatPageStateCopyWithImpl;
@useResult
$Res call({
 String partyId, String currentUserId, List<ChatMessage> messages, List<ChatParticipant> participants, bool isSending, bool isLoadingMore, bool hasReachedOldest, ChatStreamStatus streamStatus, ChatMessageListUpdateSource messageListUpdateSource, Object? sendError, Object? loadMoreError
});




}
/// @nodoc
class _$ChatPageStateCopyWithImpl<$Res>
    implements $ChatPageStateCopyWith<$Res> {
  _$ChatPageStateCopyWithImpl(this._self, this._then);

  final ChatPageState _self;
  final $Res Function(ChatPageState) _then;

/// Create a copy of ChatPageState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? partyId = null,Object? currentUserId = null,Object? messages = null,Object? participants = null,Object? isSending = null,Object? isLoadingMore = null,Object? hasReachedOldest = null,Object? streamStatus = null,Object? messageListUpdateSource = null,Object? sendError = freezed,Object? loadMoreError = freezed,}) {
  return _then(_self.copyWith(
partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String,currentUserId: null == currentUserId ? _self.currentUserId : currentUserId // ignore: cast_nullable_to_non_nullable
as String,messages: null == messages ? _self.messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,participants: null == participants ? _self.participants : participants // ignore: cast_nullable_to_non_nullable
as List<ChatParticipant>,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,hasReachedOldest: null == hasReachedOldest ? _self.hasReachedOldest : hasReachedOldest // ignore: cast_nullable_to_non_nullable
as bool,streamStatus: null == streamStatus ? _self.streamStatus : streamStatus // ignore: cast_nullable_to_non_nullable
as ChatStreamStatus,messageListUpdateSource: null == messageListUpdateSource ? _self.messageListUpdateSource : messageListUpdateSource // ignore: cast_nullable_to_non_nullable
as ChatMessageListUpdateSource,sendError: freezed == sendError ? _self.sendError : sendError ,loadMoreError: freezed == loadMoreError ? _self.loadMoreError : loadMoreError ,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatPageState].
extension ChatPageStatePatterns on ChatPageState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatPageState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatPageState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatPageState value)  $default,){
final _that = this;
switch (_that) {
case _ChatPageState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatPageState value)?  $default,){
final _that = this;
switch (_that) {
case _ChatPageState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String partyId,  String currentUserId,  List<ChatMessage> messages,  List<ChatParticipant> participants,  bool isSending,  bool isLoadingMore,  bool hasReachedOldest,  ChatStreamStatus streamStatus,  ChatMessageListUpdateSource messageListUpdateSource,  Object? sendError,  Object? loadMoreError)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatPageState() when $default != null:
return $default(_that.partyId,_that.currentUserId,_that.messages,_that.participants,_that.isSending,_that.isLoadingMore,_that.hasReachedOldest,_that.streamStatus,_that.messageListUpdateSource,_that.sendError,_that.loadMoreError);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String partyId,  String currentUserId,  List<ChatMessage> messages,  List<ChatParticipant> participants,  bool isSending,  bool isLoadingMore,  bool hasReachedOldest,  ChatStreamStatus streamStatus,  ChatMessageListUpdateSource messageListUpdateSource,  Object? sendError,  Object? loadMoreError)  $default,) {final _that = this;
switch (_that) {
case _ChatPageState():
return $default(_that.partyId,_that.currentUserId,_that.messages,_that.participants,_that.isSending,_that.isLoadingMore,_that.hasReachedOldest,_that.streamStatus,_that.messageListUpdateSource,_that.sendError,_that.loadMoreError);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String partyId,  String currentUserId,  List<ChatMessage> messages,  List<ChatParticipant> participants,  bool isSending,  bool isLoadingMore,  bool hasReachedOldest,  ChatStreamStatus streamStatus,  ChatMessageListUpdateSource messageListUpdateSource,  Object? sendError,  Object? loadMoreError)?  $default,) {final _that = this;
switch (_that) {
case _ChatPageState() when $default != null:
return $default(_that.partyId,_that.currentUserId,_that.messages,_that.participants,_that.isSending,_that.isLoadingMore,_that.hasReachedOldest,_that.streamStatus,_that.messageListUpdateSource,_that.sendError,_that.loadMoreError);case _:
  return null;

}
}

}

/// @nodoc


class _ChatPageState extends ChatPageState {
  const _ChatPageState({required this.partyId, required this.currentUserId, final  List<ChatMessage> messages = const <ChatMessage>[], final  List<ChatParticipant> participants = const <ChatParticipant>[], this.isSending = false, this.isLoadingMore = false, this.hasReachedOldest = false, this.streamStatus = ChatStreamStatus.connecting, this.messageListUpdateSource = ChatMessageListUpdateSource.unchanged, this.sendError, this.loadMoreError}): _messages = messages,_participants = participants,super._();
  

@override final  String partyId;
@override final  String currentUserId;
 final  List<ChatMessage> _messages;
@override@JsonKey() List<ChatMessage> get messages {
  if (_messages is EqualUnmodifiableListView) return _messages;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_messages);
}

 final  List<ChatParticipant> _participants;
@override@JsonKey() List<ChatParticipant> get participants {
  if (_participants is EqualUnmodifiableListView) return _participants;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_participants);
}

@override@JsonKey() final  bool isSending;
@override@JsonKey() final  bool isLoadingMore;
@override@JsonKey() final  bool hasReachedOldest;
@override@JsonKey() final  ChatStreamStatus streamStatus;
@override@JsonKey() final  ChatMessageListUpdateSource messageListUpdateSource;
@override final  Object? sendError;
@override final  Object? loadMoreError;

/// Create a copy of ChatPageState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatPageStateCopyWith<_ChatPageState> get copyWith => __$ChatPageStateCopyWithImpl<_ChatPageState>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatPageState&&(identical(other.partyId, partyId) || other.partyId == partyId)&&(identical(other.currentUserId, currentUserId) || other.currentUserId == currentUserId)&&const DeepCollectionEquality().equals(other._messages, _messages)&&const DeepCollectionEquality().equals(other._participants, _participants)&&(identical(other.isSending, isSending) || other.isSending == isSending)&&(identical(other.isLoadingMore, isLoadingMore) || other.isLoadingMore == isLoadingMore)&&(identical(other.hasReachedOldest, hasReachedOldest) || other.hasReachedOldest == hasReachedOldest)&&(identical(other.streamStatus, streamStatus) || other.streamStatus == streamStatus)&&(identical(other.messageListUpdateSource, messageListUpdateSource) || other.messageListUpdateSource == messageListUpdateSource)&&const DeepCollectionEquality().equals(other.sendError, sendError)&&const DeepCollectionEquality().equals(other.loadMoreError, loadMoreError));
}


@override
int get hashCode => Object.hash(runtimeType,partyId,currentUserId,const DeepCollectionEquality().hash(_messages),const DeepCollectionEquality().hash(_participants),isSending,isLoadingMore,hasReachedOldest,streamStatus,messageListUpdateSource,const DeepCollectionEquality().hash(sendError),const DeepCollectionEquality().hash(loadMoreError));

@override
String toString() {
  return 'ChatPageState(partyId: $partyId, currentUserId: $currentUserId, messages: $messages, participants: $participants, isSending: $isSending, isLoadingMore: $isLoadingMore, hasReachedOldest: $hasReachedOldest, streamStatus: $streamStatus, messageListUpdateSource: $messageListUpdateSource, sendError: $sendError, loadMoreError: $loadMoreError)';
}


}

/// @nodoc
abstract mixin class _$ChatPageStateCopyWith<$Res> implements $ChatPageStateCopyWith<$Res> {
  factory _$ChatPageStateCopyWith(_ChatPageState value, $Res Function(_ChatPageState) _then) = __$ChatPageStateCopyWithImpl;
@override @useResult
$Res call({
 String partyId, String currentUserId, List<ChatMessage> messages, List<ChatParticipant> participants, bool isSending, bool isLoadingMore, bool hasReachedOldest, ChatStreamStatus streamStatus, ChatMessageListUpdateSource messageListUpdateSource, Object? sendError, Object? loadMoreError
});




}
/// @nodoc
class __$ChatPageStateCopyWithImpl<$Res>
    implements _$ChatPageStateCopyWith<$Res> {
  __$ChatPageStateCopyWithImpl(this._self, this._then);

  final _ChatPageState _self;
  final $Res Function(_ChatPageState) _then;

/// Create a copy of ChatPageState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? partyId = null,Object? currentUserId = null,Object? messages = null,Object? participants = null,Object? isSending = null,Object? isLoadingMore = null,Object? hasReachedOldest = null,Object? streamStatus = null,Object? messageListUpdateSource = null,Object? sendError = freezed,Object? loadMoreError = freezed,}) {
  return _then(_ChatPageState(
partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String,currentUserId: null == currentUserId ? _self.currentUserId : currentUserId // ignore: cast_nullable_to_non_nullable
as String,messages: null == messages ? _self._messages : messages // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,participants: null == participants ? _self._participants : participants // ignore: cast_nullable_to_non_nullable
as List<ChatParticipant>,isSending: null == isSending ? _self.isSending : isSending // ignore: cast_nullable_to_non_nullable
as bool,isLoadingMore: null == isLoadingMore ? _self.isLoadingMore : isLoadingMore // ignore: cast_nullable_to_non_nullable
as bool,hasReachedOldest: null == hasReachedOldest ? _self.hasReachedOldest : hasReachedOldest // ignore: cast_nullable_to_non_nullable
as bool,streamStatus: null == streamStatus ? _self.streamStatus : streamStatus // ignore: cast_nullable_to_non_nullable
as ChatStreamStatus,messageListUpdateSource: null == messageListUpdateSource ? _self.messageListUpdateSource : messageListUpdateSource // ignore: cast_nullable_to_non_nullable
as ChatMessageListUpdateSource,sendError: freezed == sendError ? _self.sendError : sendError ,loadMoreError: freezed == loadMoreError ? _self.loadMoreError : loadMoreError ,
  ));
}


}

// dart format on
