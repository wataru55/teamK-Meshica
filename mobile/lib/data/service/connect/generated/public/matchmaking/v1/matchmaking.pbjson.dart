// This is a generated file - do not edit.
//
// Generated from public/matchmaking/v1/matchmaking.proto.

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

@$core.Deprecated('Use matchmakingRequestDescriptor instead')
const MatchmakingRequest$json = {
  '1': 'MatchmakingRequest',
  '2': [
    {'1': 'requester_id', '3': 1, '4': 1, '5': 9, '10': 'requesterId'},
  ],
};

/// Descriptor for `MatchmakingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List matchmakingRequestDescriptor = $convert.base64Decode(
    'ChJNYXRjaG1ha2luZ1JlcXVlc3QSIQoMcmVxdWVzdGVyX2lkGAEgASgJUgtyZXF1ZXN0ZXJJZA'
    '==');

@$core.Deprecated('Use matchmakingResultDescriptor instead')
const MatchmakingResult$json = {
  '1': 'MatchmakingResult',
  '2': [
    {'1': 'match_id', '3': 1, '4': 1, '5': 9, '10': 'matchId'},
  ],
};

/// Descriptor for `MatchmakingResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List matchmakingResultDescriptor = $convert.base64Decode(
    'ChFNYXRjaG1ha2luZ1Jlc3VsdBIZCghtYXRjaF9pZBgBIAEoCVIHbWF0Y2hJZA==');
