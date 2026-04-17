// This is a generated file - do not edit.
//
// Generated from public/auth/v1/identity.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class PkceCodeChallengeMethod extends $pb.ProtobufEnum {
  static const PkceCodeChallengeMethod PKCE_CODE_CHALLENGE_METHOD_UNSPECIFIED =
      PkceCodeChallengeMethod._(
          0, _omitEnumNames ? '' : 'PKCE_CODE_CHALLENGE_METHOD_UNSPECIFIED');
  static const PkceCodeChallengeMethod PKCE_CODE_CHALLENGE_METHOD_S256 =
      PkceCodeChallengeMethod._(
          1, _omitEnumNames ? '' : 'PKCE_CODE_CHALLENGE_METHOD_S256');

  static const $core.List<PkceCodeChallengeMethod> values =
      <PkceCodeChallengeMethod>[
    PKCE_CODE_CHALLENGE_METHOD_UNSPECIFIED,
    PKCE_CODE_CHALLENGE_METHOD_S256,
  ];

  static final $core.List<PkceCodeChallengeMethod?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 1);
  static PkceCodeChallengeMethod? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const PkceCodeChallengeMethod._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
