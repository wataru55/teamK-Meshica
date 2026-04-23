// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'history_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$HistorySummary {

 String get partyId; DateTime get partyCreatedAt; HistoryLastMessage? get lastMessage;
/// Create a copy of HistorySummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistorySummaryCopyWith<HistorySummary> get copyWith => _$HistorySummaryCopyWithImpl<HistorySummary>(this as HistorySummary, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistorySummary&&(identical(other.partyId, partyId) || other.partyId == partyId)&&(identical(other.partyCreatedAt, partyCreatedAt) || other.partyCreatedAt == partyCreatedAt)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage));
}


@override
int get hashCode => Object.hash(runtimeType,partyId,partyCreatedAt,lastMessage);

@override
String toString() {
  return 'HistorySummary(partyId: $partyId, partyCreatedAt: $partyCreatedAt, lastMessage: $lastMessage)';
}


}

/// @nodoc
abstract mixin class $HistorySummaryCopyWith<$Res>  {
  factory $HistorySummaryCopyWith(HistorySummary value, $Res Function(HistorySummary) _then) = _$HistorySummaryCopyWithImpl;
@useResult
$Res call({
 String partyId, DateTime partyCreatedAt, HistoryLastMessage? lastMessage
});


$HistoryLastMessageCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class _$HistorySummaryCopyWithImpl<$Res>
    implements $HistorySummaryCopyWith<$Res> {
  _$HistorySummaryCopyWithImpl(this._self, this._then);

  final HistorySummary _self;
  final $Res Function(HistorySummary) _then;

/// Create a copy of HistorySummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? partyId = null,Object? partyCreatedAt = null,Object? lastMessage = freezed,}) {
  return _then(_self.copyWith(
partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String,partyCreatedAt: null == partyCreatedAt ? _self.partyCreatedAt : partyCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as HistoryLastMessage?,
  ));
}
/// Create a copy of HistorySummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HistoryLastMessageCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $HistoryLastMessageCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}


/// Adds pattern-matching-related methods to [HistorySummary].
extension HistorySummaryPatterns on HistorySummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistorySummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistorySummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistorySummary value)  $default,){
final _that = this;
switch (_that) {
case _HistorySummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistorySummary value)?  $default,){
final _that = this;
switch (_that) {
case _HistorySummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String partyId,  DateTime partyCreatedAt,  HistoryLastMessage? lastMessage)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistorySummary() when $default != null:
return $default(_that.partyId,_that.partyCreatedAt,_that.lastMessage);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String partyId,  DateTime partyCreatedAt,  HistoryLastMessage? lastMessage)  $default,) {final _that = this;
switch (_that) {
case _HistorySummary():
return $default(_that.partyId,_that.partyCreatedAt,_that.lastMessage);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String partyId,  DateTime partyCreatedAt,  HistoryLastMessage? lastMessage)?  $default,) {final _that = this;
switch (_that) {
case _HistorySummary() when $default != null:
return $default(_that.partyId,_that.partyCreatedAt,_that.lastMessage);case _:
  return null;

}
}

}

/// @nodoc


class _HistorySummary extends HistorySummary {
  const _HistorySummary({required this.partyId, required this.partyCreatedAt, this.lastMessage}): super._();
  

@override final  String partyId;
@override final  DateTime partyCreatedAt;
@override final  HistoryLastMessage? lastMessage;

/// Create a copy of HistorySummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistorySummaryCopyWith<_HistorySummary> get copyWith => __$HistorySummaryCopyWithImpl<_HistorySummary>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistorySummary&&(identical(other.partyId, partyId) || other.partyId == partyId)&&(identical(other.partyCreatedAt, partyCreatedAt) || other.partyCreatedAt == partyCreatedAt)&&(identical(other.lastMessage, lastMessage) || other.lastMessage == lastMessage));
}


@override
int get hashCode => Object.hash(runtimeType,partyId,partyCreatedAt,lastMessage);

@override
String toString() {
  return 'HistorySummary(partyId: $partyId, partyCreatedAt: $partyCreatedAt, lastMessage: $lastMessage)';
}


}

/// @nodoc
abstract mixin class _$HistorySummaryCopyWith<$Res> implements $HistorySummaryCopyWith<$Res> {
  factory _$HistorySummaryCopyWith(_HistorySummary value, $Res Function(_HistorySummary) _then) = __$HistorySummaryCopyWithImpl;
@override @useResult
$Res call({
 String partyId, DateTime partyCreatedAt, HistoryLastMessage? lastMessage
});


@override $HistoryLastMessageCopyWith<$Res>? get lastMessage;

}
/// @nodoc
class __$HistorySummaryCopyWithImpl<$Res>
    implements _$HistorySummaryCopyWith<$Res> {
  __$HistorySummaryCopyWithImpl(this._self, this._then);

  final _HistorySummary _self;
  final $Res Function(_HistorySummary) _then;

/// Create a copy of HistorySummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? partyId = null,Object? partyCreatedAt = null,Object? lastMessage = freezed,}) {
  return _then(_HistorySummary(
partyId: null == partyId ? _self.partyId : partyId // ignore: cast_nullable_to_non_nullable
as String,partyCreatedAt: null == partyCreatedAt ? _self.partyCreatedAt : partyCreatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastMessage: freezed == lastMessage ? _self.lastMessage : lastMessage // ignore: cast_nullable_to_non_nullable
as HistoryLastMessage?,
  ));
}

/// Create a copy of HistorySummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$HistoryLastMessageCopyWith<$Res>? get lastMessage {
    if (_self.lastMessage == null) {
    return null;
  }

  return $HistoryLastMessageCopyWith<$Res>(_self.lastMessage!, (value) {
    return _then(_self.copyWith(lastMessage: value));
  });
}
}

/// @nodoc
mixin _$HistoryLastMessage {

 String get content; DateTime get sentAt;
/// Create a copy of HistoryLastMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$HistoryLastMessageCopyWith<HistoryLastMessage> get copyWith => _$HistoryLastMessageCopyWithImpl<HistoryLastMessage>(this as HistoryLastMessage, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is HistoryLastMessage&&(identical(other.content, content) || other.content == content)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt));
}


@override
int get hashCode => Object.hash(runtimeType,content,sentAt);

@override
String toString() {
  return 'HistoryLastMessage(content: $content, sentAt: $sentAt)';
}


}

/// @nodoc
abstract mixin class $HistoryLastMessageCopyWith<$Res>  {
  factory $HistoryLastMessageCopyWith(HistoryLastMessage value, $Res Function(HistoryLastMessage) _then) = _$HistoryLastMessageCopyWithImpl;
@useResult
$Res call({
 String content, DateTime sentAt
});




}
/// @nodoc
class _$HistoryLastMessageCopyWithImpl<$Res>
    implements $HistoryLastMessageCopyWith<$Res> {
  _$HistoryLastMessageCopyWithImpl(this._self, this._then);

  final HistoryLastMessage _self;
  final $Res Function(HistoryLastMessage) _then;

/// Create a copy of HistoryLastMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? content = null,Object? sentAt = null,}) {
  return _then(_self.copyWith(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [HistoryLastMessage].
extension HistoryLastMessagePatterns on HistoryLastMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _HistoryLastMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _HistoryLastMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _HistoryLastMessage value)  $default,){
final _that = this;
switch (_that) {
case _HistoryLastMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _HistoryLastMessage value)?  $default,){
final _that = this;
switch (_that) {
case _HistoryLastMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String content,  DateTime sentAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _HistoryLastMessage() when $default != null:
return $default(_that.content,_that.sentAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String content,  DateTime sentAt)  $default,) {final _that = this;
switch (_that) {
case _HistoryLastMessage():
return $default(_that.content,_that.sentAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String content,  DateTime sentAt)?  $default,) {final _that = this;
switch (_that) {
case _HistoryLastMessage() when $default != null:
return $default(_that.content,_that.sentAt);case _:
  return null;

}
}

}

/// @nodoc


class _HistoryLastMessage extends HistoryLastMessage {
  const _HistoryLastMessage({required this.content, required this.sentAt}): super._();
  

@override final  String content;
@override final  DateTime sentAt;

/// Create a copy of HistoryLastMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$HistoryLastMessageCopyWith<_HistoryLastMessage> get copyWith => __$HistoryLastMessageCopyWithImpl<_HistoryLastMessage>(this, _$identity);



@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _HistoryLastMessage&&(identical(other.content, content) || other.content == content)&&(identical(other.sentAt, sentAt) || other.sentAt == sentAt));
}


@override
int get hashCode => Object.hash(runtimeType,content,sentAt);

@override
String toString() {
  return 'HistoryLastMessage(content: $content, sentAt: $sentAt)';
}


}

/// @nodoc
abstract mixin class _$HistoryLastMessageCopyWith<$Res> implements $HistoryLastMessageCopyWith<$Res> {
  factory _$HistoryLastMessageCopyWith(_HistoryLastMessage value, $Res Function(_HistoryLastMessage) _then) = __$HistoryLastMessageCopyWithImpl;
@override @useResult
$Res call({
 String content, DateTime sentAt
});




}
/// @nodoc
class __$HistoryLastMessageCopyWithImpl<$Res>
    implements _$HistoryLastMessageCopyWith<$Res> {
  __$HistoryLastMessageCopyWithImpl(this._self, this._then);

  final _HistoryLastMessage _self;
  final $Res Function(_HistoryLastMessage) _then;

/// Create a copy of HistoryLastMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? content = null,Object? sentAt = null,}) {
  return _then(_HistoryLastMessage(
content: null == content ? _self.content : content // ignore: cast_nullable_to_non_nullable
as String,sentAt: null == sentAt ? _self.sentAt : sentAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
