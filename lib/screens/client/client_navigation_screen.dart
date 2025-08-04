import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'client_dashboard_screen.dart';
import 'client_map_screen.dart';

import 'client_signalements_screen.dart' as reclamations;
import 'client_sensibilisation_screen.dart';
import 'client_collectes_planifiees_screen.dart';
import 'client_profile_screen.dart';

class ClientNavigationScreen extends StatefulWidget {
  const ClientNavigationScreen({Key? key}) : super(key: key);

  @override
  State<ClientNavigationScreen> createState() => _ClientNavigationScreenState();
}

class _ClientNavigationScreenState extends State<ClientNavigationScreen> {
  int _currentIndex = 0;
  
  final List<Widget> _screens = [
    const ClientDashboardScreen(),
    const ClientMapScreen(),
    const ClientCollectesPlanifieesScreen(),
    const reclamations.ClientReclamationsScreen(),
    const ClientSensibilisationScreen(),
    const ClientProfileScreen(),
  ];

  final List<BottomNavigationBarItem> _bottomNavItems = [
    BottomNavigationBarItem(
      icon: Icon(Icons.dashboard),
      label: 'Tableau de bord',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.map),
      label: 'Carte',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.schedule),
      label: 'Collectes',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.report),
      label: 'Réclamations',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.eco),
      label: 'Éducation',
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
          selectedItemColor: Colors.green,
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