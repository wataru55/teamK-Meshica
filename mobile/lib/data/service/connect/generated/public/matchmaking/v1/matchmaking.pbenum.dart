// This is a generated file - do not edit.
//
// Generated from public/matchmaking/v1/matchmaking.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, prefer_relative_imports

import 'dart:core' as $core;

import 'package:protobuf/protobuf.dart' as $pb;

class MatchmakingStatus extends $pb.ProtobufEnum {
  /// サーバーが具体的な状態を詰めずに返した場合の異常系 fallback。
  /// ユーザー向けの状態ではなく、想定外レスポンスの検知に使う。
  static const MatchmakingStatus MATCHMAKING_STATUS_UNSPECIFIED =
      MatchmakingStatus._(
          0, _omitEnumNames ? '' : 'MATCHMAKING_STATUS_UNSPECIFIED');

  /// マッチング未参加。マッチング開始画面を表示する。
  static const MatchmakingStatus MATCHMAKING_STATUS_NONE =
      MatchmakingStatus._(1, _omitEnumNames ? '' : 'MATCHMAKING_STATUS_NONE');

  /// マッチング待機中。waiting 画面を表示する。
  static const MatchmakingStatus MATCHMAKING_STATUS_WAITING =
      MatchmakingStatus._(
          2, _omitEnumNames ? '' : 'MATCHMAKING_STATUS_WAITING');

  static const $core.List<MatchmakingStatus> values = <MatchmakingStatus>[
    MATCHMAKING_STATUS_UNSPECIFIED,
    MATCHMAKING_STATUS_NONE,
    MATCHMAKING_STATUS_WAITING,
  ];

  static final $core.List<MatchmakingStatus?> _byValue =
      $pb.ProtobufEnum.$_initByValueList(values, 2);
  static MatchmakingStatus? valueOf($core.int value) =>
      value < 0 || value >= _byValue.length ? null : _byValue[value];

  const MatchmakingStatus._(super.value, super.name);
}

const $core.bool _omitEnumNames =
    $core.bool.fromEnvironment('protobuf.omit_enum_names');
