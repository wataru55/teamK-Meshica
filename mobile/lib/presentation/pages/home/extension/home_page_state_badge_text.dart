import 'package:meshica_mobile_app/core/format/use_date_format.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/pages/home/state/home_page_state.dart';

extension HomePageStateBadgeText on HomePageState {
  String get waitingCountText => t.home.waitingCount(count: waitingUserCount);

  String get badgeStatusText {
    final formatter = useDateFormat(AppDateFormat.monthDayHourMinute);
    final lastUpdatedText = t.home.lastUpdated(
      time: formatter.format(overallStatus.lastUpdatedAt.toLocal()),
    );
    if (!isWaitingCountReconnecting) {
      return lastUpdatedText;
    }

    return '$lastUpdatedText ・ ${t.home.reconnecting}';
  }
}
