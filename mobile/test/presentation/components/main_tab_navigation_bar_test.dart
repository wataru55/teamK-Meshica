import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/main_tab_scaffold.dart';

import '../../test_i18n.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('正常系', () {
    testWidgets('中央ラベルのタップでマッチングタブを選択する', (tester) async {
      final selectedIndexes = <int>[];

      await tester.pumpWidget(
        buildLocalizedTestApp(
          child: Scaffold(
            bottomNavigationBar: MainTabNavigationBar(
              currentIndex: 0,
              onTap: selectedIndexes.add,
            ),
          ),
        ),
      );

      await tester.tap(find.text(t.tabs.home));

      expect(selectedIndexes, [1]);
    });

    testWidgets('画面幅に応じてサーフェスを再計算し中央ボタンの中心を縁に重ねる', (tester) async {
      _configureView(tester, const Size(320, 640));

      await tester.pumpWidget(
        buildLocalizedTestApp(
          child: Scaffold(
            bottomNavigationBar: MainTabNavigationBar(
              currentIndex: 1,
              onTap: (_) {},
            ),
          ),
        ),
      );

      final compactSurfaceSize = tester.getSize(_surfaceFinder);
      final compactButtonSize = tester.getSize(_matchingButtonFinder);
      final compactSurfaceTop = tester.getTopLeft(_surfaceFinder).dy;
      final compactButtonTop = tester.getTopLeft(_matchingButtonFinder).dy;
      final compactButtonCenter = tester.getCenter(_matchingButtonFinder).dy;
      final compactHistoryLabelTop = tester
          .getTopLeft(find.text(t.tabs.history))
          .dy;
      final compactMatchingLabelTop = tester
          .getTopLeft(find.text(t.tabs.home))
          .dy;
      final compactProfileLabelTop = tester
          .getTopLeft(find.text(t.tabs.profile))
          .dy;

      _configureView(tester, const Size(430, 640));
      await tester.pumpWidget(
        buildLocalizedTestApp(
          child: Scaffold(
            bottomNavigationBar: MainTabNavigationBar(
              currentIndex: 1,
              onTap: (_) {},
            ),
          ),
        ),
      );

      final wideSurfaceSize = tester.getSize(_surfaceFinder);
      final wideButtonSize = tester.getSize(_matchingButtonFinder);
      final wideSurfaceTop = tester.getTopLeft(_surfaceFinder).dy;
      final wideButtonTop = tester.getTopLeft(_matchingButtonFinder).dy;
      final wideButtonCenter = tester.getCenter(_matchingButtonFinder).dy;
      final wideHistoryLabelTop = tester
          .getTopLeft(find.text(t.tabs.history))
          .dy;
      final wideMatchingLabelTop = tester.getTopLeft(find.text(t.tabs.home)).dy;
      final wideProfileLabelTop = tester
          .getTopLeft(find.text(t.tabs.profile))
          .dy;

      expect(compactButtonTop, lessThan(compactSurfaceTop));
      expect(wideButtonTop, lessThan(wideSurfaceTop));
      expect(compactButtonCenter, closeTo(compactSurfaceTop, 0.01));
      expect(wideButtonCenter, closeTo(wideSurfaceTop, 0.01));
      expect(compactMatchingLabelTop, closeTo(compactHistoryLabelTop, 0.01));
      expect(compactMatchingLabelTop, closeTo(compactProfileLabelTop, 0.01));
      expect(wideMatchingLabelTop, closeTo(wideHistoryLabelTop, 0.01));
      expect(wideMatchingLabelTop, closeTo(wideProfileLabelTop, 0.01));
      expect(wideSurfaceSize.width, greaterThan(compactSurfaceSize.width));
      expect(wideButtonSize.width, compactButtonSize.width);
      expect(wideButtonSize.width, lessThan(wideSurfaceSize.width));
    });

    testWidgets('bottom safe area がない端末でもサーフェス下に余白を確保する', (tester) async {
      _configureView(tester, const Size(375, 667));

      await tester.pumpWidget(
        buildLocalizedTestApp(
          child: Scaffold(
            bottomNavigationBar: MainTabNavigationBar(
              currentIndex: 1,
              onTap: (_) {},
            ),
          ),
        ),
      );

      final navigationBottom = tester.getBottomLeft(_navigationBarFinder).dy;
      final surfaceBottom = tester.getBottomLeft(_surfaceFinder).dy;

      expect(navigationBottom - surfaceBottom, greaterThan(0));
    });
  });
}

Finder get _navigationBarFinder {
  return find.byKey(const ValueKey<String>('mainTab.navigationBar'));
}

Finder get _surfaceFinder {
  return find.byKey(const ValueKey<String>('mainTab.surface'));
}

Finder get _matchingButtonFinder {
  return find.byKey(const ValueKey<String>('mainTab.matchingButton'));
}

void _configureView(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
