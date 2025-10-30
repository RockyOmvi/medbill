import 'package:flutter/material.dart';
import 'package:flutter_feather_icons/flutter_feather_icons.dart';
import 'package:go_router/go_router.dart';

class MainLayout extends StatelessWidget {
  final Widget child;

  const MainLayout({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: MediaQuery.of(context).size.width >= 1200,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(FeatherIcons.home),
                label: Text('Home'),
              ),
              NavigationRailDestination(
                icon: Icon(FeatherIcons.users),
                label: Text('Patient Bills'),
              ),
              NavigationRailDestination(
                icon: Icon(FeatherIcons.package),
                label: Text('Distributor Bills'),
              ),
              NavigationRailDestination(
                icon: Icon(FeatherIcons.camera),
                label: Text('Scanner'),
              ),
            ],
            selectedIndex: _calculateSelectedIndex(context),
            onDestinationSelected: (index) => _onItemTapped(index, context),
          ),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: Theme.of(context).dividerColor,
                    width: 1,
                  ),
                ),
              ),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  int _calculateSelectedIndex(BuildContext context) {
    final String location = GoRouterState.of(context).uri.toString();
    if (location.startsWith('/patient-bills')) return 1;
    if (location.startsWith('/distributor-bills')) return 2;
    if (location.startsWith('/scanner')) return 3;
    return 0;
  }

  void _onItemTapped(int index, BuildContext context) {
    switch (index) {
      case 0:
        context.go('/');
        break;
      case 1:
        context.go('/patient-bills');
        break;
      case 2:
        context.go('/distributor-bills');
        break;
      case 3:
        context.go('/scanner');
        break;
    }
  }
}
