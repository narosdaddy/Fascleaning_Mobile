import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'agent_dashboard_screen.dart';
import 'agent_tournees_screen.dart';
import 'agent_collectes_screen.dart';
import 'agent_profile_screen.dart';

class AgentHomeScreen extends StatefulWidget {
  const AgentHomeScreen({Key? key}) : super(key: key);

  @override
  State<AgentHomeScreen> createState() => _AgentHomeScreenState();
}

class _AgentHomeScreenState extends State<AgentHomeScreen> {
  int _selectedIndex = 0;
  final List<Widget> _screens = [
    const AgentDashboardScreen(),
    const AgentTourneesScreen(),
    const AgentCollectesScreen(),
    const AgentProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens.map((screen) {
          if (screen is AgentDashboardScreen) {
            return AgentDashboardScreenWithQuickAccess(
              onTournees: () => _onItemTapped(1),
              onCollectes: () => _onItemTapped(2),
              onProfil: () => _onItemTapped(3),
            );
          }
          return screen;
        }).toList(),
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: const Color(0xFF2ecc71),
        unselectedItemColor: Colors.grey,
        showUnselectedLabels: true,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Accueil'),
          BottomNavigationBarItem(icon: Icon(Icons.directions_bus), label: 'Tournées'),
          BottomNavigationBarItem(icon: Icon(Icons.recycling), label: 'Collectes'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}

// Widget qui wrappe le dashboard pour permettre la navigation rapide
class AgentDashboardScreenWithQuickAccess extends StatelessWidget {
  final VoidCallback onTournees;
  final VoidCallback onCollectes;
  final VoidCallback onProfil;
  const AgentDashboardScreenWithQuickAccess({
    required this.onTournees,
    required this.onCollectes,
    required this.onProfil,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return AgentDashboardScreen(
      quickAccessTournees: onTournees,
      quickAccessCollectes: onCollectes,
      quickAccessProfil: onProfil,
    );
  }
} 