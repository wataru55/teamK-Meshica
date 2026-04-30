extension StringEx on String? {
  /// 前後の空白を取り除き、空文字なら `null` を返します。
  String? get trimmedNonEmptyOrNull {
    final trimmedValue = this?.trim();
    if (trimmedValue == null || trimmedValue.isEmpty) {
      return null;
    }

    return trimmedValue;
  }
}
