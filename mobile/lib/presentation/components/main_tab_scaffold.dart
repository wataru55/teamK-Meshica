import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

class MainTabScaffold extends StatelessWidget {
  const MainTabScaffold({
    required this.navigationShell,
    this.onProfileTabLongPress,
    super.key,
  });

  final StatefulNavigationShell navigationShell;
  final VoidCallback? onProfileTabLongPress;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: navigationShell,
      bottomNavigationBar: BottomNavigationBar(
        items: [
          BottomNavigationBarItem(
            icon: const Icon(Icons.history_rounded),
            label: context.t.tabs.history,
          ),
          BottomNavigationBarItem(
            icon: const Icon(Icons.home_rounded),
            label: context.t.tabs.home,
          ),
          BottomNavigationBarItem(
            icon: _MainTabIcon(
              icon: Icons.person_rounded,
              onLongPress: onProfileTabLongPress,
            ),
            label: context.t.tabs.profile,
          ),
        ],
        currentIndex: navigationShell.currentIndex,
        onTap: (int index) {
          navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}

class _MainTabIcon extends StatelessWidget {
  const _MainTabIcon({required this.icon, this.onLongPress});

  final IconData icon;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onLongPress: onLongPress,
      child: Icon(icon),
    );
  }
}
