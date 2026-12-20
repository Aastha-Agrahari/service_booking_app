import 'package:flutter/material.dart';
import '../state/app_state.dart';
import 'bookings_screen.dart';
import 'catalog_screen.dart';
import 'profile_screen.dart';

/// Bottom navigation on phones, navigation rail on wide screens.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});
  final AppState state;
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      CatalogScreen(state: widget.state),
      BookingsScreen(state: widget.state),
      ProfileScreen(state: widget.state),
    ];
    const dests = [
      (Icons.storefront_outlined, Icons.storefront, 'Services'),
      (Icons.event_outlined, Icons.event, 'Bookings'),
      (Icons.person_outline, Icons.person, 'Profile'),
    ];
    return LayoutBuilder(builder: (context, c) {
      final wide = c.maxWidth >= 720;
      final body = IndexedStack(index: _index, children: pages);
      if (wide) {
        return Scaffold(
          body: Row(children: [
            NavigationRail(
              selectedIndex: _index,
              onDestinationSelected: (i) => setState(() => _index = i),
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in dests)
                  NavigationRailDestination(
                      icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: Text(d.$3)),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ]),
        );
      }
      return Scaffold(
        body: body,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            for (final d in dests)
              NavigationDestination(icon: Icon(d.$1), selectedIcon: Icon(d.$2), label: d.$3),
          ],
        ),
      );
    });
  }
}
