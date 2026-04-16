// This is a generated file - do not edit.
//
// Generated from public/hello/v1/hello.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports
// ignore_for_file: unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use sayHelloRequestDescriptor instead')
const SayHelloRequest$json = {
  '1': 'SayHelloRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
  ],
};

/// Descriptor for `SayHelloRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sayHelloRequestDescriptor = $convert
    .base64Decode('Cg9TYXlIZWxsb1JlcXVlc3QSEgoEbmFtZRgBIAEoCVIEbmFtZQ==');

@$core.Deprecated('Use sayHelloResponseDescriptor instead')
const SayHelloResponse$json = {
  '1': 'SayHelloResponse',
  '2': [
    {'1': 'message', '3': 1, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `SayHelloResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sayHelloResponseDescriptor = $convert.base64Decode(
    'ChBTYXlIZWxsb1Jlc3BvbnNlEhgKB21lc3NhZ2UYASABKAlSB21lc3NhZ2U=');

const $core.Map<$core.String, $core.dynamic> HelloServiceBase$json = {
  '1': 'HelloService',
  '2': [
    {
      '1': 'SayHello',
      '2': '.public.hello.v1.SayHelloRequest',
      '3': '.public.hello.v1.SayHelloResponse'
    },
  ],
};

@$core.Deprecated('Use helloServiceDescriptor instead')
const $core.Map<$core.String, $core.Map<$core.String, $core.dynamic>>
    HelloServiceBase$messageJson = {
  '.public.hello.v1.SayHelloRequest': SayHelloRequest$json,
  '.public.hello.v1.SayHelloResponse': SayHelloResponse$json,
};

/// Descriptor for `HelloService`. Decode as a `google.protobuf.ServiceDescriptorProto`.
final $typed_data.Uint8List helloServiceDescriptor = $convert.base64Decode(
    'CgxIZWxsb1NlcnZpY2USTwoIU2F5SGVsbG8SIC5wdWJsaWMuaGVsbG8udjEuU2F5SGVsbG9SZX'
    'F1ZXN0GiEucHVibGljLmhlbGxvLnYxLlNheUhlbGxvUmVzcG9uc2U=');
