import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/components/app_divider.dart';
import 'package:meshica_mobile_app/presentation/pages/history/ui/components/history_cell.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

/// マッチ履歴画面全体のレイアウトを構成するページです。
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  static const _historyItems = [
    HistoryItem(
      groupId: 'group-lunch-001',
      monthLabel: '1月',
      dayLabel: '15',
      preview: 'トラットリア・ローマ良さそう！予約できそうなら見ておきます。',
      lastMessageLabel: '今日',
      lastMessageTime: '12:45',
    ),
    HistoryItem(
      groupId: 'group-lunch-002',
      monthLabel: '2月',
      dayLabel: '10',
      preview: '駅の近くの角にあるカフェで待ち合わせしましょう。',
      lastMessageLabel: '昨日',
      lastMessageTime: '15:20',
    ),
    HistoryItem(
      groupId: 'group-lunch-003',
      monthLabel: '3月',
      dayLabel: '05',
      preview: '12:30に5名で予約完了しました。',
      lastMessageLabel: '金曜日',
      lastMessageTime: '11:15',
    ),
    HistoryItem(
      groupId: 'group-lunch-004',
      monthLabel: '4月',
      dayLabel: '20',
      preview: 'ここのクロワッサンは待つ価値ありでした。',
      lastMessageLabel: '5月12日',
      lastMessageTime: '09:00',
    ),
    HistoryItem(
      groupId: 'group-lunch-005',
      monthLabel: '5月',
      dayLabel: '01',
      preview: '今日は良い交流ができました。提案もありがとうございました。',
      lastMessageLabel: '5月10日',
      lastMessageTime: '13:10',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Scaffold(
      body: MeshicaGradientBackground(
        topColor: colors.backgroundTop,
        middleColor: colors.backgroundBase,
        bottomColor: colors.backgroundBase,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 672),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'マッチ履歴',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: colors.heading,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '参加したグループチャットを確認できます',
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.heading.withValues(alpha: 0.8),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const _HistoryFilterChips(),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.separated(
                        padding: EdgeInsets.zero,
                        itemCount: _historyItems.length,
                        separatorBuilder: (context, index) {
                          return const AppDivider();
                        },
                        itemBuilder: (context, index) {
                          final item = _historyItems[index];
                          return HistoryCell(item: item);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// TODO(wataru): 以下フィルターチップ周りはUIから削除するか実装を進めるか要検討
enum _HistoryFilterType { recentChats, recentGroups }

/// 履歴画面上部のフィルターチップ列を表示します。
class _HistoryFilterChips extends HookWidget {
  const _HistoryFilterChips();

  @override
  Widget build(BuildContext context) {
    final selectedFilter = useState(_HistoryFilterType.recentChats);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _HistoryFilterChip(
            label: '最近のチャット',
            isSelected: selectedFilter.value == _HistoryFilterType.recentChats,
            onTap: () => selectedFilter.value = _HistoryFilterType.recentChats,
          ),
          const SizedBox(width: 8),
          _HistoryFilterChip(
            label: '最近のグループ',
            isSelected: selectedFilter.value == _HistoryFilterType.recentGroups,
            onTap: () => selectedFilter.value = _HistoryFilterType.recentGroups,
          ),
        ],
      ),
    );
  }
}

/// 履歴の表示カテゴリを切り替えるチップの見た目を表現します。
class _HistoryFilterChip extends StatelessWidget {
  const _HistoryFilterChip({
    required this.label,
    required this.onTap,
    this.isSelected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Material(
      color: colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: isSelected
                ? colors.brandPrimary
                : colors.surfaceMuted.withValues(alpha: 0.92),
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: colors.shadowSoft,
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: isSelected ? colors.onBrandPrimary : colors.heading,
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
