import 'package:meshica_mobile_app/core/format/use_date_format.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';

extension ChatMessageUIEx on ChatMessage {
  /// チャット本文で表示する送信時刻ラベルです。
  String get sentTimeLabel {
    final formatter = useDateFormat(AppDateFormat.hourMinute);
    return formatter.format(sentAt.toLocal());
  }
}
