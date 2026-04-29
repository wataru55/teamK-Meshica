import 'package:intl/intl.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// アプリ内で共通利用する日付フォーマット種別です。
enum AppDateFormat {
  monthDayHourMinute('M/d HH:mm'),
  hourMinute('HH:mm')
  ;

  const AppDateFormat(this.pattern);

  /// `intl` に渡すフォーマットパターンです。
  final String pattern;
}

/// 指定フォーマットに対応する `DateFormat` を返します。
DateFormat useDateFormat(AppDateFormat format) {
  return DateFormat(format.pattern, LocaleSettings.currentLocale.languageCode);
}
