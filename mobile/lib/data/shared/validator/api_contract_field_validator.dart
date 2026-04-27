import 'package:meshica_mobile_app/core/exception/app_exception.dart';

/// API 契約モデルのフィールド条件を検証します。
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
