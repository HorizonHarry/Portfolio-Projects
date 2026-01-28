import 'package:flutter/material.dart';
import 'dashboard_page.dart';
import 'all_coins_page.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final List<Widget> _pages = [const DashboardPage(), const AllCoinsPage()];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.star), label: 'Tracked'),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: 'All Coins',
          ),
        ],
      ),
    );
  }
}
