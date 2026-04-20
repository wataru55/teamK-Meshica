import 'package:freezed_annotation/freezed_annotation.dart';

part 'organization_model.freezed.dart';

/// プロフィールに紐づく所属情報です。
@freezed
abstract class OrganizationModel with _$OrganizationModel {
  const OrganizationModel._();

  /// [id] は契約上の organization id、[name] は UI 表示に使う名称です。
  const factory OrganizationModel({
    required String id,
    required String name,
  }) = _OrganizationModel;
}
