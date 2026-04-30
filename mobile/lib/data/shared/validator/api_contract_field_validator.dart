import 'package:meshica_mobile_app/core/exception/app_exception.dart';

/// API 契約モデルのフィールド条件を検証します。
///
/// proto3 の non-optional scalar は default 値が JSON で省略され得るため、
/// `hasX()` を必須判定に使わず、値そのものの意味で検証します。
void validateApiContractField(
  bool condition, {
  required String message,
  Object? cause,
}) {
  if (condition) {
    return;
  }

  throw ValidationException(message: message, cause: cause);
}

/// message field または optional scalar の presence を検証します。
void validateApiContractFieldPresence(
  bool hasField, {
  required String fieldPath,
  Object? cause,
}) {
  validateApiContractField(
    hasField,
    message: '$fieldPath must be set',
    cause: cause,
  );
}

/// non-optional string scalar が domain 上で空文字不可であることを検証します。
void validateApiContractNonEmptyString(
  String value, {
  required String fieldPath,
  Object? cause,
}) {
  validateApiContractField(
    value.isNotEmpty,
    message: '$fieldPath must not be empty',
    cause: cause,
  );
}

/// non-optional integer scalar が domain 上で正の値であることを検証します。
void validateApiContractPositiveInt(
  int value, {
  required String fieldPath,
  Object? cause,
}) {
  validateApiContractField(
    value > 0,
    message: '$fieldPath must be positive',
    cause: cause,
  );
}
