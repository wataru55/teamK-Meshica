// This is a generated file - do not edit.
//
// Generated from public/interaction/v1/interaction.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:fixnum/fixnum.dart' as $fixnum;
import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class Party extends $pb.GeneratedMessage {
  factory Party({
    $core.String? id,
    $fixnum.Int64? createdAtUnixMs,
    $fixnum.Int64? updatedAtUnixMs,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (createdAtUnixMs != null) result.createdAtUnixMs = createdAtUnixMs;
    if (updatedAtUnixMs != null) result.updatedAtUnixMs = updatedAtUnixMs;
    return result;
  }

  Party._();

  factory Party.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Party.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Party',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aInt64(2, _omitFieldNames ? '' : 'createdAtUnixMs')
    ..aInt64(3, _omitFieldNames ? '' : 'updatedAtUnixMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Party clone() => Party()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Party copyWith(void Function(Party) updates) =>
      super.copyWith((message) => updates(message as Party)) as Party;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Party create() => Party._();
  @$core.override
  Party createEmptyInstance() => create();
  static $pb.PbList<Party> createRepeated() => $pb.PbList<Party>();
  @$core.pragma('dart2js:noInline')
  static Party getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Party>(create);
  static Party? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $fixnum.Int64 get createdAtUnixMs => $_getI64(1);
  @$pb.TagNumber(2)
  set createdAtUnixMs($fixnum.Int64 value) => $_setInt64(1, value);
  @$pb.TagNumber(2)
  $core.bool hasCreatedAtUnixMs() => $_has(1);
  @$pb.TagNumber(2)
  void clearCreatedAtUnixMs() => $_clearField(2);

  @$pb.TagNumber(3)
  $fixnum.Int64 get updatedAtUnixMs => $_getI64(2);
  @$pb.TagNumber(3)
  set updatedAtUnixMs($fixnum.Int64 value) => $_setInt64(2, value);
  @$pb.TagNumber(3)
  $core.bool hasUpdatedAtUnixMs() => $_has(2);
  @$pb.TagNumber(3)
  void clearUpdatedAtUnixMs() => $_clearField(3);
}

class User extends $pb.GeneratedMessage {
  factory User({
    $core.String? id,
    $core.String? name,
    $core.String? avatarUrl,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (name != null) result.name = name;
    if (avatarUrl != null) result.avatarUrl = avatarUrl;
    return result;
  }

  User._();

  factory User.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory User.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'User',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'name')
    ..aOS(3, _omitFieldNames ? '' : 'avatarUrl')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  User clone() => User()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  User copyWith(void Function(User) updates) =>
      super.copyWith((message) => updates(message as User)) as User;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static User create() => User._();
  @$core.override
  User createEmptyInstance() => create();
  static $pb.PbList<User> createRepeated() => $pb.PbList<User>();
  @$core.pragma('dart2js:noInline')
  static User getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<User>(create);
  static User? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get name => $_getSZ(1);
  @$pb.TagNumber(2)
  set name($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasName() => $_has(1);
  @$pb.TagNumber(2)
  void clearName() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get avatarUrl => $_getSZ(2);
  @$pb.TagNumber(3)
  set avatarUrl($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasAvatarUrl() => $_has(2);
  @$pb.TagNumber(3)
  void clearAvatarUrl() => $_clearField(3);
}

/// FIXME: botのavatar_urlをbackendで指定できないのはきもい
class Message extends $pb.GeneratedMessage {
  factory Message({
    $core.String? id,
    $core.String? partyId,
    $core.String? senderId,
    $core.String? content,
    $core.bool? isBot,
    $core.String? ogpImageUrl,
    $core.String? ogpImageDescription,
    $fixnum.Int64? createdAtUnixMs,
    $fixnum.Int64? updatedAtUnixMs,
  }) {
    final result = create();
    if (id != null) result.id = id;
    if (partyId != null) result.partyId = partyId;
    if (senderId != null) result.senderId = senderId;
    if (content != null) result.content = content;
    if (isBot != null) result.isBot = isBot;
    if (ogpImageUrl != null) result.ogpImageUrl = ogpImageUrl;
    if (ogpImageDescription != null)
      result.ogpImageDescription = ogpImageDescription;
    if (createdAtUnixMs != null) result.createdAtUnixMs = createdAtUnixMs;
    if (updatedAtUnixMs != null) result.updatedAtUnixMs = updatedAtUnixMs;
    return result;
  }

  Message._();

  factory Message.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory Message.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'Message',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'id')
    ..aOS(2, _omitFieldNames ? '' : 'partyId')
    ..aOS(3, _omitFieldNames ? '' : 'senderId')
    ..aOS(4, _omitFieldNames ? '' : 'content')
    ..aOB(5, _omitFieldNames ? '' : 'isBot')
    ..aOS(6, _omitFieldNames ? '' : 'ogpImageUrl')
    ..aOS(7, _omitFieldNames ? '' : 'ogpImageDescription')
    ..aInt64(8, _omitFieldNames ? '' : 'createdAtUnixMs')
    ..aInt64(9, _omitFieldNames ? '' : 'updatedAtUnixMs')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Message clone() => Message()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  Message copyWith(void Function(Message) updates) =>
      super.copyWith((message) => updates(message as Message)) as Message;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static Message create() => Message._();
  @$core.override
  Message createEmptyInstance() => create();
  static $pb.PbList<Message> createRepeated() => $pb.PbList<Message>();
  @$core.pragma('dart2js:noInline')
  static Message getDefault() =>
      _defaultInstance ??= $pb.GeneratedMessage.$_defaultFor<Message>(create);
  static Message? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get id => $_getSZ(0);
  @$pb.TagNumber(1)
  set id($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasId() => $_has(0);
  @$pb.TagNumber(1)
  void clearId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get partyId => $_getSZ(1);
  @$pb.TagNumber(2)
  set partyId($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasPartyId() => $_has(1);
  @$pb.TagNumber(2)
  void clearPartyId() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get senderId => $_getSZ(2);
  @$pb.TagNumber(3)
  set senderId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasSenderId() => $_has(2);
  @$pb.TagNumber(3)
  void clearSenderId() => $_clearField(3);

  @$pb.TagNumber(4)
  $core.String get content => $_getSZ(3);
  @$pb.TagNumber(4)
  set content($core.String value) => $_setString(3, value);
  @$pb.TagNumber(4)
  $core.bool hasContent() => $_has(3);
  @$pb.TagNumber(4)
  void clearContent() => $_clearField(4);

  @$pb.TagNumber(5)
  $core.bool get isBot => $_getBF(4);
  @$pb.TagNumber(5)
  set isBot($core.bool value) => $_setBool(4, value);
  @$pb.TagNumber(5)
  $core.bool hasIsBot() => $_has(4);
  @$pb.TagNumber(5)
  void clearIsBot() => $_clearField(5);

  @$pb.TagNumber(6)
  $core.String get ogpImageUrl => $_getSZ(5);
  @$pb.TagNumber(6)
  set ogpImageUrl($core.String value) => $_setString(5, value);
  @$pb.TagNumber(6)
  $core.bool hasOgpImageUrl() => $_has(5);
  @$pb.TagNumber(6)
  void clearOgpImageUrl() => $_clearField(6);

  @$pb.TagNumber(7)
  $core.String get ogpImageDescription => $_getSZ(6);
  @$pb.TagNumber(7)
  set ogpImageDescription($core.String value) => $_setString(6, value);
  @$pb.TagNumber(7)
  $core.bool hasOgpImageDescription() => $_has(6);
  @$pb.TagNumber(7)
  void clearOgpImageDescription() => $_clearField(7);

  @$pb.TagNumber(8)
  $fixnum.Int64 get createdAtUnixMs => $_getI64(7);
  @$pb.TagNumber(8)
  set createdAtUnixMs($fixnum.Int64 value) => $_setInt64(7, value);
  @$pb.TagNumber(8)
  $core.bool hasCreatedAtUnixMs() => $_has(7);
  @$pb.TagNumber(8)
  void clearCreatedAtUnixMs() => $_clearField(8);

  @$pb.TagNumber(9)
  $fixnum.Int64 get updatedAtUnixMs => $_getI64(8);
  @$pb.TagNumber(9)
  set updatedAtUnixMs($fixnum.Int64 value) => $_setInt64(8, value);
  @$pb.TagNumber(9)
  $core.bool hasUpdatedAtUnixMs() => $_has(8);
  @$pb.TagNumber(9)
  void clearUpdatedAtUnixMs() => $_clearField(9);
}

class PartyMessageEvent extends $pb.GeneratedMessage {
  factory PartyMessageEvent({
    Message? message,
  }) {
    final result = create();
    if (message != null) result.message = message;
    return result;
  }

  PartyMessageEvent._();

  factory PartyMessageEvent.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PartyMessageEvent.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PartyMessageEvent',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOM<Message>(1, _omitFieldNames ? '' : 'message',
        subBuilder: Message.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PartyMessageEvent clone() => PartyMessageEvent()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PartyMessageEvent copyWith(void Function(PartyMessageEvent) updates) =>
      super.copyWith((message) => updates(message as PartyMessageEvent))
          as PartyMessageEvent;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PartyMessageEvent create() => PartyMessageEvent._();
  @$core.override
  PartyMessageEvent createEmptyInstance() => create();
  static $pb.PbList<PartyMessageEvent> createRepeated() =>
      $pb.PbList<PartyMessageEvent>();
  @$core.pragma('dart2js:noInline')
  static PartyMessageEvent getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PartyMessageEvent>(create);
  static PartyMessageEvent? _defaultInstance;

  @$pb.TagNumber(1)
  Message get message => $_getN(0);
  @$pb.TagNumber(1)
  set message(Message value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMessage() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessage() => $_clearField(1);
  @$pb.TagNumber(1)
  Message ensureMessage() => $_ensure(0);
}

class SendPartyMessageRequest extends $pb.GeneratedMessage {
  factory SendPartyMessageRequest({
    $core.String? partyId,
    $core.String? content,
  }) {
    final result = create();
    if (partyId != null) result.partyId = partyId;
    if (content != null) result.content = content;
    return result;
  }

  SendPartyMessageRequest._();

  factory SendPartyMessageRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SendPartyMessageRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendPartyMessageRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'partyId')
    ..aOS(2, _omitFieldNames ? '' : 'content')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendPartyMessageRequest clone() =>
      SendPartyMessageRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendPartyMessageRequest copyWith(
          void Function(SendPartyMessageRequest) updates) =>
      super.copyWith((message) => updates(message as SendPartyMessageRequest))
          as SendPartyMessageRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SendPartyMessageRequest create() => SendPartyMessageRequest._();
  @$core.override
  SendPartyMessageRequest createEmptyInstance() => create();
  static $pb.PbList<SendPartyMessageRequest> createRepeated() =>
      $pb.PbList<SendPartyMessageRequest>();
  @$core.pragma('dart2js:noInline')
  static SendPartyMessageRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendPartyMessageRequest>(create);
  static SendPartyMessageRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get partyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set partyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPartyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPartyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.String get content => $_getSZ(1);
  @$pb.TagNumber(2)
  set content($core.String value) => $_setString(1, value);
  @$pb.TagNumber(2)
  $core.bool hasContent() => $_has(1);
  @$pb.TagNumber(2)
  void clearContent() => $_clearField(2);
}

class SendPartyMessageResponse extends $pb.GeneratedMessage {
  factory SendPartyMessageResponse({
    Message? message,
  }) {
    final result = create();
    if (message != null) result.message = message;
    return result;
  }

  SendPartyMessageResponse._();

  factory SendPartyMessageResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SendPartyMessageResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SendPartyMessageResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOM<Message>(1, _omitFieldNames ? '' : 'message',
        subBuilder: Message.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendPartyMessageResponse clone() =>
      SendPartyMessageResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SendPartyMessageResponse copyWith(
          void Function(SendPartyMessageResponse) updates) =>
      super.copyWith((message) => updates(message as SendPartyMessageResponse))
          as SendPartyMessageResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SendPartyMessageResponse create() => SendPartyMessageResponse._();
  @$core.override
  SendPartyMessageResponse createEmptyInstance() => create();
  static $pb.PbList<SendPartyMessageResponse> createRepeated() =>
      $pb.PbList<SendPartyMessageResponse>();
  @$core.pragma('dart2js:noInline')
  static SendPartyMessageResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SendPartyMessageResponse>(create);
  static SendPartyMessageResponse? _defaultInstance;

  @$pb.TagNumber(1)
  Message get message => $_getN(0);
  @$pb.TagNumber(1)
  set message(Message value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasMessage() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessage() => $_clearField(1);
  @$pb.TagNumber(1)
  Message ensureMessage() => $_ensure(0);
}

class PartySummary extends $pb.GeneratedMessage {
  factory PartySummary({
    Party? party,
    Message? lastMessage,
  }) {
    final result = create();
    if (party != null) result.party = party;
    if (lastMessage != null) result.lastMessage = lastMessage;
    return result;
  }

  PartySummary._();

  factory PartySummary.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory PartySummary.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'PartySummary',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOM<Party>(1, _omitFieldNames ? '' : 'party', subBuilder: Party.create)
    ..aOM<Message>(2, _omitFieldNames ? '' : 'lastMessage',
        subBuilder: Message.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PartySummary clone() => PartySummary()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  PartySummary copyWith(void Function(PartySummary) updates) =>
      super.copyWith((message) => updates(message as PartySummary))
          as PartySummary;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static PartySummary create() => PartySummary._();
  @$core.override
  PartySummary createEmptyInstance() => create();
  static $pb.PbList<PartySummary> createRepeated() =>
      $pb.PbList<PartySummary>();
  @$core.pragma('dart2js:noInline')
  static PartySummary getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<PartySummary>(create);
  static PartySummary? _defaultInstance;

  @$pb.TagNumber(1)
  Party get party => $_getN(0);
  @$pb.TagNumber(1)
  set party(Party value) => $_setField(1, value);
  @$pb.TagNumber(1)
  $core.bool hasParty() => $_has(0);
  @$pb.TagNumber(1)
  void clearParty() => $_clearField(1);
  @$pb.TagNumber(1)
  Party ensureParty() => $_ensure(0);

  @$pb.TagNumber(2)
  Message get lastMessage => $_getN(1);
  @$pb.TagNumber(2)
  set lastMessage(Message value) => $_setField(2, value);
  @$pb.TagNumber(2)
  $core.bool hasLastMessage() => $_has(1);
  @$pb.TagNumber(2)
  void clearLastMessage() => $_clearField(2);
  @$pb.TagNumber(2)
  Message ensureLastMessage() => $_ensure(1);
}

class ListPartiesRequest extends $pb.GeneratedMessage {
  factory ListPartiesRequest() => create();

  ListPartiesRequest._();

  factory ListPartiesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListPartiesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPartiesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartiesRequest clone() => ListPartiesRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartiesRequest copyWith(void Function(ListPartiesRequest) updates) =>
      super.copyWith((message) => updates(message as ListPartiesRequest))
          as ListPartiesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListPartiesRequest create() => ListPartiesRequest._();
  @$core.override
  ListPartiesRequest createEmptyInstance() => create();
  static $pb.PbList<ListPartiesRequest> createRepeated() =>
      $pb.PbList<ListPartiesRequest>();
  @$core.pragma('dart2js:noInline')
  static ListPartiesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPartiesRequest>(create);
  static ListPartiesRequest? _defaultInstance;
}

class ListPartiesResponse extends $pb.GeneratedMessage {
  factory ListPartiesResponse({
    $core.Iterable<PartySummary>? parties,
  }) {
    final result = create();
    if (parties != null) result.parties.addAll(parties);
    return result;
  }

  ListPartiesResponse._();

  factory ListPartiesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListPartiesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPartiesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..pc<PartySummary>(1, _omitFieldNames ? '' : 'parties', $pb.PbFieldType.PM,
        subBuilder: PartySummary.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartiesResponse clone() => ListPartiesResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartiesResponse copyWith(void Function(ListPartiesResponse) updates) =>
      super.copyWith((message) => updates(message as ListPartiesResponse))
          as ListPartiesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListPartiesResponse create() => ListPartiesResponse._();
  @$core.override
  ListPartiesResponse createEmptyInstance() => create();
  static $pb.PbList<ListPartiesResponse> createRepeated() =>
      $pb.PbList<ListPartiesResponse>();
  @$core.pragma('dart2js:noInline')
  static ListPartiesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPartiesResponse>(create);
  static ListPartiesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<PartySummary> get parties => $_getList(0);
}

class ListPartyMessagesRequest extends $pb.GeneratedMessage {
  factory ListPartyMessagesRequest({
    $core.String? partyId,
    $core.int? limit,
    $core.String? beforeMessageId,
  }) {
    final result = create();
    if (partyId != null) result.partyId = partyId;
    if (limit != null) result.limit = limit;
    if (beforeMessageId != null) result.beforeMessageId = beforeMessageId;
    return result;
  }

  ListPartyMessagesRequest._();

  factory ListPartyMessagesRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListPartyMessagesRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPartyMessagesRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'partyId')
    ..a<$core.int>(2, _omitFieldNames ? '' : 'limit', $pb.PbFieldType.O3)
    ..aOS(3, _omitFieldNames ? '' : 'beforeMessageId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartyMessagesRequest clone() =>
      ListPartyMessagesRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartyMessagesRequest copyWith(
          void Function(ListPartyMessagesRequest) updates) =>
      super.copyWith((message) => updates(message as ListPartyMessagesRequest))
          as ListPartyMessagesRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListPartyMessagesRequest create() => ListPartyMessagesRequest._();
  @$core.override
  ListPartyMessagesRequest createEmptyInstance() => create();
  static $pb.PbList<ListPartyMessagesRequest> createRepeated() =>
      $pb.PbList<ListPartyMessagesRequest>();
  @$core.pragma('dart2js:noInline')
  static ListPartyMessagesRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPartyMessagesRequest>(create);
  static ListPartyMessagesRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get partyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set partyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPartyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPartyId() => $_clearField(1);

  @$pb.TagNumber(2)
  $core.int get limit => $_getIZ(1);
  @$pb.TagNumber(2)
  set limit($core.int value) => $_setSignedInt32(1, value);
  @$pb.TagNumber(2)
  $core.bool hasLimit() => $_has(1);
  @$pb.TagNumber(2)
  void clearLimit() => $_clearField(2);

  @$pb.TagNumber(3)
  $core.String get beforeMessageId => $_getSZ(2);
  @$pb.TagNumber(3)
  set beforeMessageId($core.String value) => $_setString(2, value);
  @$pb.TagNumber(3)
  $core.bool hasBeforeMessageId() => $_has(2);
  @$pb.TagNumber(3)
  void clearBeforeMessageId() => $_clearField(3);
}

class ListPartyMessagesResponse extends $pb.GeneratedMessage {
  factory ListPartyMessagesResponse({
    $core.Iterable<Message>? messages,
  }) {
    final result = create();
    if (messages != null) result.messages.addAll(messages);
    return result;
  }

  ListPartyMessagesResponse._();

  factory ListPartyMessagesResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListPartyMessagesResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPartyMessagesResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..pc<Message>(1, _omitFieldNames ? '' : 'messages', $pb.PbFieldType.PM,
        subBuilder: Message.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartyMessagesResponse clone() =>
      ListPartyMessagesResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartyMessagesResponse copyWith(
          void Function(ListPartyMessagesResponse) updates) =>
      super.copyWith((message) => updates(message as ListPartyMessagesResponse))
          as ListPartyMessagesResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListPartyMessagesResponse create() => ListPartyMessagesResponse._();
  @$core.override
  ListPartyMessagesResponse createEmptyInstance() => create();
  static $pb.PbList<ListPartyMessagesResponse> createRepeated() =>
      $pb.PbList<ListPartyMessagesResponse>();
  @$core.pragma('dart2js:noInline')
  static ListPartyMessagesResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPartyMessagesResponse>(create);
  static ListPartyMessagesResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<Message> get messages => $_getList(0);
}

class ListPartyParticipantsRequest extends $pb.GeneratedMessage {
  factory ListPartyParticipantsRequest({
    $core.String? partyId,
  }) {
    final result = create();
    if (partyId != null) result.partyId = partyId;
    return result;
  }

  ListPartyParticipantsRequest._();

  factory ListPartyParticipantsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListPartyParticipantsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPartyParticipantsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'partyId')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartyParticipantsRequest clone() =>
      ListPartyParticipantsRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartyParticipantsRequest copyWith(
          void Function(ListPartyParticipantsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as ListPartyParticipantsRequest))
          as ListPartyParticipantsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListPartyParticipantsRequest create() =>
      ListPartyParticipantsRequest._();
  @$core.override
  ListPartyParticipantsRequest createEmptyInstance() => create();
  static $pb.PbList<ListPartyParticipantsRequest> createRepeated() =>
      $pb.PbList<ListPartyParticipantsRequest>();
  @$core.pragma('dart2js:noInline')
  static ListPartyParticipantsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPartyParticipantsRequest>(create);
  static ListPartyParticipantsRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get partyId => $_getSZ(0);
  @$pb.TagNumber(1)
  set partyId($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasPartyId() => $_has(0);
  @$pb.TagNumber(1)
  void clearPartyId() => $_clearField(1);
}

class ListPartyParticipantsResponse extends $pb.GeneratedMessage {
  factory ListPartyParticipantsResponse({
    $core.Iterable<User>? users,
  }) {
    final result = create();
    if (users != null) result.users.addAll(users);
    return result;
  }

  ListPartyParticipantsResponse._();

  factory ListPartyParticipantsResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory ListPartyParticipantsResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'ListPartyParticipantsResponse',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..pc<User>(1, _omitFieldNames ? '' : 'users', $pb.PbFieldType.PM,
        subBuilder: User.create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartyParticipantsResponse clone() =>
      ListPartyParticipantsResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  ListPartyParticipantsResponse copyWith(
          void Function(ListPartyParticipantsResponse) updates) =>
      super.copyWith(
              (message) => updates(message as ListPartyParticipantsResponse))
          as ListPartyParticipantsResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static ListPartyParticipantsResponse create() =>
      ListPartyParticipantsResponse._();
  @$core.override
  ListPartyParticipantsResponse createEmptyInstance() => create();
  static $pb.PbList<ListPartyParticipantsResponse> createRepeated() =>
      $pb.PbList<ListPartyParticipantsResponse>();
  @$core.pragma('dart2js:noInline')
  static ListPartyParticipantsResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<ListPartyParticipantsResponse>(create);
  static ListPartyParticipantsResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $pb.PbList<User> get users => $_getList(0);
}

class SubscribeMyMessageEventsRequest extends $pb.GeneratedMessage {
  factory SubscribeMyMessageEventsRequest() => create();

  SubscribeMyMessageEventsRequest._();

  factory SubscribeMyMessageEventsRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SubscribeMyMessageEventsRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SubscribeMyMessageEventsRequest',
      package: const $pb.PackageName(
          _omitMessageNames ? '' : 'public.interaction.v1'),
      createEmptyInstance: create)
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeMyMessageEventsRequest clone() =>
      SubscribeMyMessageEventsRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SubscribeMyMessageEventsRequest copyWith(
          void Function(SubscribeMyMessageEventsRequest) updates) =>
      super.copyWith(
              (message) => updates(message as SubscribeMyMessageEventsRequest))
          as SubscribeMyMessageEventsRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SubscribeMyMessageEventsRequest create() =>
      SubscribeMyMessageEventsRequest._();
  @$core.override
  SubscribeMyMessageEventsRequest createEmptyInstance() => create();
  static $pb.PbList<SubscribeMyMessageEventsRequest> createRepeated() =>
      $pb.PbList<SubscribeMyMessageEventsRequest>();
  @$core.pragma('dart2js:noInline')
  static SubscribeMyMessageEventsRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SubscribeMyMessageEventsRequest>(
          create);
  static SubscribeMyMessageEventsRequest? _defaultInstance;
}

class InteractionServiceApi {
  final $pb.RpcClient _client;

  InteractionServiceApi(this._client);

  $async.Future<ListPartiesResponse> listParties(
          $pb.ClientContext? ctx, ListPartiesRequest request) =>
      _client.invoke<ListPartiesResponse>(ctx, 'InteractionService',
          'ListParties', request, ListPartiesResponse());
  $async.Future<SendPartyMessageResponse> sendPartyMessage(
          $pb.ClientContext? ctx, SendPartyMessageRequest request) =>
      _client.invoke<SendPartyMessageResponse>(ctx, 'InteractionService',
          'SendPartyMessage', request, SendPartyMessageResponse());
  $async.Future<ListPartyMessagesResponse> listPartyMessages(
          $pb.ClientContext? ctx, ListPartyMessagesRequest request) =>
      _client.invoke<ListPartyMessagesResponse>(ctx, 'InteractionService',
          'ListPartyMessages', request, ListPartyMessagesResponse());
  $async.Future<ListPartyParticipantsResponse> listPartyParticipants(
          $pb.ClientContext? ctx, ListPartyParticipantsRequest request) =>
      _client.invoke<ListPartyParticipantsResponse>(ctx, 'InteractionService',
          'ListPartyParticipants', request, ListPartyParticipantsResponse());
  $async.Future<PartyMessageEvent> subscribeMyMessageEvents(
          $pb.ClientContext? ctx, SubscribeMyMessageEventsRequest request) =>
      _client.invoke<PartyMessageEvent>(ctx, 'InteractionService',
          'SubscribeMyMessageEvents', request, PartyMessageEvent());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
