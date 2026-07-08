import 'package:flutter/material.dart';
import 'package:janmitra_ai/src/presentation/screens/mp/views/mp_analytics_view.dart';
import 'package:janmitra_ai/src/presentation/screens/mp/views/mp_home_view.dart';
import 'package:janmitra_ai/src/presentation/screens/mp/views/mp_map_view.dart';

class MpDashboardScreen extends StatefulWidget {
  const MpDashboardScreen({super.key});

  @override
  State<MpDashboardScreen> createState() => _MpDashboardScreenState();
}

class _MpDashboardScreenState extends State<MpDashboardScreen> {
  int _currentIndex = 0;

  final List<Widget> _views = const <Widget>[
    MpHomeView(),
    MpAnalyticsView(),
    MpMapView(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _views[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Analytics',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            selectedIcon: Icon(Icons.map),
            label: 'Map',
          ),
        ],
      ),
    );
  }
}
