import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

class MainTabScaffold extends StatelessWidget {
  const MainTabScaffold({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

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
            icon: const Icon(Icons.person_rounded),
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
