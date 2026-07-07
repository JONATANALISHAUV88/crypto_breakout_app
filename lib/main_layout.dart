import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'alerts_screen.dart'; 
import 'settings_screen.dart'; // הייבוא החדש של מסך ההגדרות

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;

  // רשימת המסכים - עכשיו כוללת את כל המסכים שיצרנו
  final List<Widget> _screens = [
    DashboardScreen(onSimulateExpire: () {}), // מסך ראשי (אינדקס 0)
    const AlertsScreen(),                     // מסך ההתראות (אינדקס 1)
    const SettingsScreen(),                   // מסך ההגדרות (אינדקס 2)
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // בדיקה: האם אנחנו במסך רחב (מחשב/טלוויזיה)?
          if (constraints.maxWidth > 800) {
            return Row(
              children: [
                _buildNavigationRail(),
                Expanded(child: _screens[_selectedIndex]),
              ],
            );
          }
          // אם אנחנו במובייל:
          return _screens[_selectedIndex];
        },
      ),
      // תפריט תחתון יוצג רק אם המסך קטן מ-800 פיקסלים
      bottomNavigationBar: MediaQuery.of(context).size.width <= 800 
          ? _buildBottomNavBar() 
          : null,
    );
  }

  // פונקציה לעיצוב תפריט המחשב (צד)
  Widget _buildNavigationRail() {
    return NavigationRail(
      backgroundColor: const Color(0xFF0F172A),
      selectedIndex: _selectedIndex,
      onDestinationSelected: (int index) {
        setState(() => _selectedIndex = index);
      },
      selectedIconTheme: const IconThemeData(color: Colors.greenAccent),
      unselectedIconTheme: IconThemeData(color: Colors.grey[600]),
      selectedLabelTextStyle: const TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold),
      unselectedLabelTextStyle: TextStyle(color: Colors.grey[600]),
      destinations: const [
        NavigationRailDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: Text('ראשי')),
        NavigationRailDestination(icon: Icon(Icons.notifications_outlined), selectedIcon: Icon(Icons.notifications), label: Text('התראות')),
        NavigationRailDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: Text('הגדרות')),
      ],
    );
  }

  // פונקציה לעיצוב תפריט המובייל (למטה)
  Widget _buildBottomNavBar() {
    return BottomNavigationBar(
      backgroundColor: const Color(0xFF0F172A),
      currentIndex: _selectedIndex,
      onTap: (int index) {
        setState(() => _selectedIndex = index);
      },
      selectedItemColor: Colors.greenAccent,
      unselectedItemColor: Colors.grey[600],
      showUnselectedLabels: true,
      type: BottomNavigationBarType.fixed,
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), activeIcon: Icon(Icons.home), label: 'ראשי'),
        BottomNavigationBarItem(icon: Icon(Icons.notifications_outlined), activeIcon: Icon(Icons.notifications), label: 'התראות'),
        BottomNavigationBarItem(icon: Icon(Icons.settings_outlined), activeIcon: Icon(Icons.settings), label: 'הגדרות'),
      ],
    );
  }
}