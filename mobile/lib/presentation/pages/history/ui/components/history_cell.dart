import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/components/app_chevron.dart';

/// 履歴セル描画に必要な表示用データをまとめたモデルです。
class HistoryCellItem {
  const HistoryCellItem({
    required this.partyId,
    required this.monthLabel,
    required this.dayLabel,
    required this.lastMessageContent,
    this.lastMessageTimestampLabel,
  });

  final String partyId;
  final String monthLabel;
  final String dayLabel;
  final String lastMessageContent;
  final String? lastMessageTimestampLabel;
}

/// 日付バッジと最新メッセージ概要を並べた履歴セルです。
class HistoryCell extends StatelessWidget {
  const HistoryCell({required this.item, super.key});

  final HistoryCellItem item;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Material(
      color: colors.transparent,
      child: InkWell(
        onTap: () => GroupChatRoute(groupId: item.partyId).push<void>(context),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _HistoryDateBadge(
                monthLabel: item.monthLabel,
                dayLabel: item.dayLabel,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.lastMessageContent,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.heading,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          height: 1.4,
                        ),
                      ),
                      if (item.lastMessageTimestampLabel != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          item.lastMessageTimestampLabel!,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.fieldIcon,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 0.6,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const AppChevron(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Figma の見た目に合わせた月日表示用の小さな日付バッジです。
class _HistoryDateBadge extends StatelessWidget {
  const _HistoryDateBadge({required this.monthLabel, required this.dayLabel});

  final String monthLabel;
  final String dayLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Container(
      width: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: colors.brandPrimary.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: colors.shadowSoft,
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              color: colors.brandPrimary,
              padding: const EdgeInsets.symmetric(vertical: 2),
              alignment: Alignment.center,
              child: Text(
                monthLabel,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.onBrandPrimary,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                  height: 1.5,
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: colors.backgroundTop,
              padding: const EdgeInsets.symmetric(vertical: 4),
              alignment: Alignment.center,
              child: Text(
                dayLabel,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.brandPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
