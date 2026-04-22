// This is a generated file - do not edit.
//
// Generated from public/hello/v1/hello.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names

import 'dart:async' as $async;
import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

export 'package:protobuf/protobuf.dart' show GeneratedMessageGenericExtensions;

class SayHelloRequest extends $pb.GeneratedMessage {
  factory SayHelloRequest({
    $core.String? name,
  }) {
    final result = create();
    if (name != null) result.name = name;
    return result;
  }

  SayHelloRequest._();

  factory SayHelloRequest.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SayHelloRequest.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SayHelloRequest',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.hello.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'name')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SayHelloRequest clone() => SayHelloRequest()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SayHelloRequest copyWith(void Function(SayHelloRequest) updates) =>
      super.copyWith((message) => updates(message as SayHelloRequest))
          as SayHelloRequest;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SayHelloRequest create() => SayHelloRequest._();
  @$core.override
  SayHelloRequest createEmptyInstance() => create();
  static $pb.PbList<SayHelloRequest> createRepeated() =>
      $pb.PbList<SayHelloRequest>();
  @$core.pragma('dart2js:noInline')
  static SayHelloRequest getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SayHelloRequest>(create);
  static SayHelloRequest? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get name => $_getSZ(0);
  @$pb.TagNumber(1)
  set name($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasName() => $_has(0);
  @$pb.TagNumber(1)
  void clearName() => $_clearField(1);
}

class SayHelloResponse extends $pb.GeneratedMessage {
  factory SayHelloResponse({
    $core.String? message,
  }) {
    final result = create();
    if (message != null) result.message = message;
    return result;
  }

  SayHelloResponse._();

  factory SayHelloResponse.fromBuffer($core.List<$core.int> data,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromBuffer(data, registry);
  factory SayHelloResponse.fromJson($core.String json,
          [$pb.ExtensionRegistry registry = $pb.ExtensionRegistry.EMPTY]) =>
      create()..mergeFromJson(json, registry);

  static final $pb.BuilderInfo _i = $pb.BuilderInfo(
      _omitMessageNames ? '' : 'SayHelloResponse',
      package:
          const $pb.PackageName(_omitMessageNames ? '' : 'public.hello.v1'),
      createEmptyInstance: create)
    ..aOS(1, _omitFieldNames ? '' : 'message')
    ..hasRequiredFields = false;

  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SayHelloResponse clone() => SayHelloResponse()..mergeFromMessage(this);
  @$core.Deprecated('See https://github.com/google/protobuf.dart/issues/998.')
  SayHelloResponse copyWith(void Function(SayHelloResponse) updates) =>
      super.copyWith((message) => updates(message as SayHelloResponse))
          as SayHelloResponse;

  @$core.override
  $pb.BuilderInfo get info_ => _i;

  @$core.pragma('dart2js:noInline')
  static SayHelloResponse create() => SayHelloResponse._();
  @$core.override
  SayHelloResponse createEmptyInstance() => create();
  static $pb.PbList<SayHelloResponse> createRepeated() =>
      $pb.PbList<SayHelloResponse>();
  @$core.pragma('dart2js:noInline')
  static SayHelloResponse getDefault() => _defaultInstance ??=
      $pb.GeneratedMessage.$_defaultFor<SayHelloResponse>(create);
  static SayHelloResponse? _defaultInstance;

  @$pb.TagNumber(1)
  $core.String get message => $_getSZ(0);
  @$pb.TagNumber(1)
  set message($core.String value) => $_setString(0, value);
  @$pb.TagNumber(1)
  $core.bool hasMessage() => $_has(0);
  @$pb.TagNumber(1)
  void clearMessage() => $_clearField(1);
}

class HelloServiceApi {
  final $pb.RpcClient _client;

  HelloServiceApi(this._client);

  $async.Future<SayHelloResponse> sayHello(
          $pb.ClientContext? ctx, SayHelloRequest request) =>
      _client.invoke<SayHelloResponse>(
          ctx, 'HelloService', 'SayHello', request, SayHelloResponse());
}

const $core.bool _omitFieldNames =
    $core.bool.fromEnvironment('protobuf.omit_field_names');
const $core.bool _omitMessageNames =
    $core.bool.fromEnvironment('protobuf.omit_message_names');
