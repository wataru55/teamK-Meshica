import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:meshica_mobile_app/domain/model/chat_message.dart';
import 'package:meshica_mobile_app/domain/model/chat_participant.dart';

part 'chat_load_result.freezed.dart';

// TODO(wataru): 画面初期表示用の state に近いため、presentation/pages/chat/state へ移す。
/// チャット初期表示に必要な取得結果を束ねたモデルです。
@freezed
abstract class ChatLoadResult with _$ChatLoadResult {
  const ChatLoadResult._();

  /// [messages] は UI 描画用の時系列順、[participants] は参加メンバー一覧です。
  const factory ChatLoadResult({
    required List<ChatMessage> messages,
    required List<ChatParticipant> participants,
  }) = _ChatLoadResult;
}
