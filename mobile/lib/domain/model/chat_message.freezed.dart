// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'chat_message.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ChatMessage {

 String get messageId; String get partyId; String get senderId; bool get isBot; String get content; String? get ogpImageUrl; String? get ogpImageDescription; DateTime get sentAt; DateTime get lastUpdatedAt; bool get isMine;
/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<ChatMessage> get copyWith => _$ChatMessageCopyWithImpl<ChatMessage>(this as ChatMessage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatMessage&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.partyId, partyId) || other.partyId == partyId)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.isBot, isBot) || other.isBot == isBot)&&(identical(other.content, content) || other.content == content)&&(identical(other.ogpImageUrl, ogpImageUrl) || other.ogpImageUrl == ogpImageUrl)&&(identical(other.ogpImageDescription, ogpImageDescription) || other.ogpImageDescription == ogpImageDescription)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.lastUpdatedAt, lastUpdatedAt) || other.lastUpdatedAt == lastUpdatedAt)&&(identical(other.isMine, isMine) || other.isMine == isMine));
}


@override
int get hashCode => Object.hash(runtimeType,messageId,partyId,senderId,isBot,content,ogpImageUrl,ogpImageDescription,sentAt,lastUpdatedAt,isMine);

@override
String toString() {
  return 'ChatMessage(messageId: $messageId, partyId: $partyId, senderId: $senderId, isBot: $isBot, content: $content, ogpImageUrl: $ogpImageUrl, ogpImageDescription: $ogpImageDescription, sentAt: $sentAt, lastUpdatedAt: $lastUpdatedAt, isMine: $isMine)';
}


}

/// @nodoc
abstract mixin class $ChatMessageCopyWith<$Res>  {
  factory $ChatMessageCopyWith(ChatMessage value, $Res Function(ChatMessage) _then) = _$ChatMessageCopyWithImpl;
@useResult
$Res call({
 String messageId, String partyId, String senderId, bool isBot, String content, String? ogpImageUrl, String? ogpImageDescription, DateTime sentAt, DateTime lastUpdatedAt, bool isMine
});




}
/// @nodoc
class _$ChatMessageCopyWithImpl<$Res>
    implements $ChatMessageCopyWith<$Res> {
  _$ChatMessageCopyWithImpl(this._self, this._then);

  final ChatMessage _self;
  final $Res Function(ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? messageId = null,Object? partyId = null,Object? senderId = null,Object? isBot = null,Object? content = null,Object? ogpImageUrl = freezed,Object? ogpImageDescription = freezed,Object? sentAt = null,Object? lastUpdatedAt = null,Object? isMine = null,}) {
  return _then(_self.copyWith(
messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,isBot: null == isBot ? _self.isBot : isBot // ignore: cast_nullable_to_non_nullable
as bool,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,ogpImageUrl: freezed == ogpImageUrl ? _self.ogpImageUrl : ogpImageUrl // ignore: cast_nullable_to_non_nullable
as String?,ogpImageDescription: freezed == ogpImageDescription ? _self.ogpImageDescription : ogpImageDescription // ignore: cast_nullable_to_non_nullable
as String?,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastUpdatedAt: null == lastUpdatedAt ? _self.lastUpdatedAt : lastUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ChatMessage].
extension ChatMessagePatterns on ChatMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ChatMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ChatMessage value)  $default,){
final _that = this;
switch (_that) {
case _ChatMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ChatMessage value)?  $default,){
final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String messageId,  String partyId,  String senderId,  bool isBot,  String content,  String? ogpImageUrl,  String? ogpImageDescription,  DateTime sentAt,  DateTime lastUpdatedAt,  bool isMine)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.messageId,_that.partyId,_that.senderId,_that.isBot,_that.content,_that.ogpImageUrl,_that.ogpImageDescription,_that.sentAt,_that.lastUpdatedAt,_that.isMine);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String messageId,  String partyId,  String senderId,  bool isBot,  String content,  String? ogpImageUrl,  String? ogpImageDescription,  DateTime sentAt,  DateTime lastUpdatedAt,  bool isMine)  $default,) {final _that = this;
switch (_that) {
case _ChatMessage():
return $default(_that.messageId,_that.partyId,_that.senderId,_that.isBot,_that.content,_that.ogpImageUrl,_that.ogpImageDescription,_that.sentAt,_that.lastUpdatedAt,_that.isMine);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String messageId,  String partyId,  String senderId,  bool isBot,  String content,  String? ogpImageUrl,  String? ogpImageDescription,  DateTime sentAt,  DateTime lastUpdatedAt,  bool isMine)?  $default,) {final _that = this;
switch (_that) {
case _ChatMessage() when $default != null:
return $default(_that.messageId,_that.partyId,_that.senderId,_that.isBot,_that.content,_that.ogpImageUrl,_that.ogpImageDescription,_that.sentAt,_that.lastUpdatedAt,_that.isMine);case _:
  return null;

}
}

}

/// @nodoc


class _ChatMessage extends ChatMessage {
  const _ChatMessage({required this.messageId, required this.partyId, required this.senderId, this.isBot = false, required this.content, this.ogpImageUrl, this.ogpImageDescription, required this.sentAt, required this.lastUpdatedAt, required this.isMine}): super._();
  

@override final  String messageId;
@override final  String partyId;
@override final  String senderId;
@override@JsonKey() final  bool isBot;
@override final  String content;
@override final  String? ogpImageUrl;
@override final  String? ogpImageDescription;
@override final  DateTime sentAt;
@override final  DateTime lastUpdatedAt;
@override final  bool isMine;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ChatMessageCopyWith<_ChatMessage> get copyWith => __$ChatMessageCopyWithImpl<_ChatMessage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _ChatMessage&&(identical(other.messageId, messageId) || other.messageId == messageId)&&(identical(other.partyId, partyId) || other.partyId == partyId)&&(identical(other.senderId, senderId) || other.senderId == senderId)&&(identical(other.isBot, isBot) || other.isBot == isBot)&&(identical(other.content, content) || other.content == content)&&(identical(other.ogpImageUrl, ogpImageUrl) || other.ogpImageUrl == ogpImageUrl)&&(identical(other.ogpImageDescription, ogpImageDescription) || other.ogpImageDescription == ogpImageDescription)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt)&&(identical(other.lastUpdatedAt, lastUpdatedAt) || other.lastUpdatedAt == lastUpdatedAt)&&(identical(other.isMine, isMine) || other.isMine == isMine));
}


@override
int get hashCode => Object.hash(runtimeType,messageId,partyId,senderId,isBot,content,ogpImageUrl,ogpImageDescription,sentAt,lastUpdatedAt,isMine);

@override
String toString() {
  return 'ChatMessage(messageId: $messageId, partyId: $partyId, senderId: $senderId, isBot: $isBot, content: $content, ogpImageUrl: $ogpImageUrl, ogpImageDescription: $ogpImageDescription, sentAt: $sentAt, lastUpdatedAt: $lastUpdatedAt, isMine: $isMine)';
}


}

/// @nodoc
abstract mixin class _$ChatMessageCopyWith<$Res> implements $ChatMessageCopyWith<$Res> {
  factory _$ChatMessageCopyWith(_ChatMessage value, $Res Function(_ChatMessage) _then) = __$ChatMessageCopyWithImpl;
@override @useResult
$Res call({
 String messageId, String partyId, String senderId, bool isBot, String content, String? ogpImageUrl, String? ogpImageDescription, DateTime sentAt, DateTime lastUpdatedAt, bool isMine
});




}
/// @nodoc
class __$ChatMessageCopyWithImpl<$Res>
    implements _$ChatMessageCopyWith<$Res> {
  __$ChatMessageCopyWithImpl(this._self, this._then);

  final _ChatMessage _self;
  final $Res Function(_ChatMessage) _then;

/// Create a copy of ChatMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? messageId = null,Object? partyId = null,Object? senderId = null,Object? isBot = null,Object? content = null,Object? ogpImageUrl = freezed,Object? ogpImageDescription = freezed,Object? sentAt = null,Object? lastUpdatedAt = null,Object? isMine = null,}) {
  return _then(_ChatMessage(
messageId: null == messageId ? _self.messageId : messageId // ignore: cast_nullable_to_non_nullable
as String,partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String,senderId: null == senderId ? _self.senderId : senderId // ignore: cast_nullable_to_non_nullable
as String,isBot: null == isBot ? _self.isBot : isBot // ignore: cast_nullable_to_non_nullable
as bool,content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,ogpImageUrl: freezed == ogpImageUrl ? _self.ogpImageUrl : ogpImageUrl // ignore: cast_nullable_to_non_nullable
as String?,ogpImageDescription: freezed == ogpImageDescription ? _self.ogpImageDescription : ogpImageDescription // ignore: cast_nullable_to_non_nullable
as String?,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastUpdatedAt: null == lastUpdatedAt ? _self.lastUpdatedAt : lastUpdatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,isMine: null == isMine ? _self.isMine : isMine // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
