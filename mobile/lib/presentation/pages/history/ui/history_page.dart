import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/history_summary.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_divider.dart';
import 'package:meshica_mobile_app/presentation/pages/history/extension/history_ui_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/history/state/history_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/history/ui/components/history_cell.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

/// マッチ履歴画面全体のレイアウトを構成するページです。
class HistoryPage extends ConsumerWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final historyState = ref.watch(historyPageControllerProvider);

    return Scaffold(
      body: MeshicaGradientBackground(
        topColor: colors.backgroundTop,
        middleColor: colors.backgroundBase,
        bottomColor: colors.backgroundBase,
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 672),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          context.t.history.title,
                          style: theme.textTheme.headlineLarge?.copyWith(
                            color: colors.heading,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          context.t.history.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.heading.withValues(alpha: 0.8),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _HistoryPageContent(
                      state: historyState,
                      onRetry: () => ref
                          .read(historyPageControllerProvider.notifier)
                          .refresh(),
                      onPullToRefresh: () =>
                          ref.refresh(historyPageControllerProvider.future),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryPageContent extends StatelessWidget {
  const _HistoryPageContent({
    required this.state,
    required this.onRetry,
    required this.onPullToRefresh,
  });

  final AsyncValue<List<HistorySummary>> state;
  final VoidCallback onRetry;
  final RefreshCallback onPullToRefresh;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        return state.when(
          loading: () => _HistoryStateScrollView(
            constraints: constraints,
            child: const _HistoryPageStateInset(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            ),
          ),
          error: (error, _) => _HistoryStateScrollView(
            constraints: constraints,
            child: _HistoryPageStateInset(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: AlertDialogSheet.error(
                    title: context.t.common.errorTitle,
                    message: resolveErrorMessage(error),
                    actionLabel: context.t.common.retry,
                    onActionPressed: onRetry,
                  ),
                ),
              ),
            ),
          ),
          data: (value) {
            if (value.isEmpty) {
              return RefreshIndicator(
                onRefresh: onPullToRefresh,
                child: _HistoryStateScrollView(
                  constraints: constraints,
                  child: _HistoryPageStateInset(
                    child: Center(
                      child: Text(
                        context.t.history.empty,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: colors.heading.withValues(alpha: 0.78),
                          height: 1.6,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              );
            }

            return RefreshIndicator(
              onRefresh: onPullToRefresh,
              child: ListView.separated(
                // TODO(wataru): 無限スクロールへ移行したい。
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 24),
                itemCount: value.length,
                separatorBuilder: (_, _) => const AppDivider(),
                itemBuilder: (context, index) {
                  final item = value[index].toHistoryCellItem();
                  return HistoryCell(item: item);
                },
              ),
            );
          },
        );
      },
    );
  }
}

class _HistoryPageStateInset extends StatelessWidget {
  const _HistoryPageStateInset({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: child,
    );
  }
}

class _HistoryStateScrollView extends StatelessWidget {
  const _HistoryStateScrollView({
    required this.constraints,
    required this.child,
  });

  final BoxConstraints constraints;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: ConstrainedBox(
        constraints: BoxConstraints(minHeight: constraints.maxHeight),
        child: child,
      ),
    );
  }
}

// TODO(wataru): 以下フィルターチップ周りはUIから削除するか実装を進めるか要検討
/// 履歴画面上部のフィルターチップ列を表示します。
// class _HistoryFilterChips extends StatelessWidget {
//   const _HistoryFilterChips();

//   @override
//   Widget build(BuildContext context) {
//     return SingleChildScrollView(
//       scrollDirection: Axis.horizontal,
//       child: Row(
//         children: [
//           _HistoryFilterChip(
//             label: context.t.history.filters.recentChats,
//             isSelected: true,
//           ),
//           const SizedBox(width: 8),
//           _HistoryFilterChip(
//             label: context.t.history.filters.recentGroups,
//           ),
//         ],
//       ),
//     );
//   }
// }

// /// 履歴の表示カテゴリを表現するチップの見た目です。
// class _HistoryFilterChip extends StatelessWidget {
//   const _HistoryFilterChip({
//     required this.label,
//     this.isSelected = false,
//   });

//   final String label;
//   final bool isSelected;

//   @override
//   Widget build(BuildContext context) {
//     final colors = context.appColors;
//     final theme = Theme.of(context);

//     return DecoratedBox(
//       decoration: BoxDecoration(
//         color: isSelected
//             ? colors.brandPrimary
//             : colors.surfaceMuted.withValues(alpha: 0.92),
//         borderRadius: BorderRadius.circular(999),
//         boxShadow: [
//           BoxShadow(
//             color: colors.shadowSoft,
//             blurRadius: 4,
//             offset: const Offset(0, 1),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
//         child: Text(
//           label,
//           style: theme.textTheme.bodyLarge?.copyWith(
//             color: isSelected ? colors.onBrandPrimary : colors.heading,
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//             height: 1.4,
//           ),
//         ),
//       ),
//     );
//   }
// }
