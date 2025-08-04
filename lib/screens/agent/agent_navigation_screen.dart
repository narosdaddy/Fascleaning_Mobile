import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'agent_dashboard_screen.dart';
import 'agent_tournees_screen.dart';
import 'agent_collectes_screen.dart';
import 'agent_notifications_screen.dart';
import 'agent_profile_screen.dart';

class AgentNavigationScreen extends StatefulWidget {
  const AgentNavigationScreen({Key? key}) : super(key: key);

  @override
  State<AgentNavigationScreen> createState() => _AgentNavigationScreenState();
}

class _AgentNavigationScreenState extends State<AgentNavigationScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const AgentDashboardScreen(),
    const AgentTourneesScreen(),
    const AgentCollectesScreen(),
    const AgentNotificationsScreen(),
    const AgentProfileScreen(),
  ];

  final List<BottomNavigationBarItem> _bottomNavItems = [
    BottomNavigationBarItem(
      icon: Icon(Icons.dashboard),
      label: 'Tableau de bord',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.route),
      label: 'Tournées',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.work),
      label: 'Collectes',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.notifications),
      label: 'Notifications',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person),
      label: 'Profil',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: Colors.white,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey[600],
          selectedLabelStyle: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: GoogleFonts.poppins(
            fontSize: 12,
          ),
          items: _bottomNavItems,
        ),
      ),
    );
  }
} 