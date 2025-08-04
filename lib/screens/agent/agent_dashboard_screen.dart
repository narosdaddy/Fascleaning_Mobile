import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';
import '../../constants/app_constants.dart';
import 'dart:convert';

class AgentDashboardScreen extends StatefulWidget {
  final VoidCallback? quickAccessTournees;
  final VoidCallback? quickAccessCollectes;
  final VoidCallback? quickAccessProfil;
  const AgentDashboardScreen({Key? key, this.quickAccessTournees, this.quickAccessCollectes, this.quickAccessProfil}) : super(key: key);

  @override
  State<AgentDashboardScreen> createState() => _AgentDashboardScreenState();
}

class _AgentDashboardScreenState extends State<AgentDashboardScreen> {
  final Color primaryColor = const Color(0xFF2ecc71);
  final Color secondaryColor = const Color(0xFF3498db);
  final Color backgroundColor = Colors.white;
  final Color textColor = Colors.black87;

  bool isLoading = true;
  String? error;
  Map<String, dynamic>? stats;
  List<Map<String, dynamic>> tournees = [];
  User? user;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      // Utiliser le service d'authentification au lieu du stockage direct
      final authService = AuthService();
      final currentUser = authService.currentUser;
      
      if (currentUser == null) {
        throw Exception('Utilisateur non trouvé. Veuillez vous reconnecter.');
      }
      
      user = currentUser;
      print('👤 Agent chargé via AuthService: ID=${user!.id}, Email=${user!.email}');
      
      // Statistiques agent (exemple : à adapter selon API)
      final statsData = await ApiService().getCollectesStatistics();
      // Tournées assignées à l'agent
      final tourneesData = await ApiService().getTourneesByAgent(user!.id!);
      setState(() {
        stats = statsData;
        tournees = tourneesData.take(3).toList();
        isLoading = false;
      });
    } catch (e) {
      print('❌ Erreur dans _loadData: $e');
      setState(() {
        error = 'Erreur : ${e.toString()}';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 2,
        title: Row(
          children: [
            const Icon(Icons.local_shipping, color: Colors.white),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Espace Agent',
                style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.error_outline, size: 64, color: Colors.red),
                        const SizedBox(height: 16),
                        Text(
                          'Erreur : ${error?.isNotEmpty == true ? error : "Une erreur est survenue lors du chargement des données"}',
                          style: GoogleFonts.poppins(color: Colors.red, fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadData,
                          child: Text('Réessayer', style: GoogleFonts.poppins()),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header Bienvenue
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 28,
                            backgroundColor: secondaryColor,
                            child: Text(user?.nom.substring(0, 1).toUpperCase() ?? 'A', style: GoogleFonts.poppins(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Bonjour, ${user?.nom ?? ''} 👋', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: textColor)),
                              const SizedBox(height: 4),
                              Text('Agent de collecte', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      // Statistiques principales
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: _StatCard(icon: Icons.assignment, label: 'Tournées', value: '${stats?['totalTournees'] ?? '-'}', color: primaryColor),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatCard(icon: Icons.check_circle, label: 'Collectes', value: '${stats?['total'] ?? '-'}', color: secondaryColor),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatCard(icon: Icons.warning, label: 'Alertes', value: '${stats?['alertes'] ?? '-'}', color: Colors.orange),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      // Tournées à venir
                      Text('Tournées à venir', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      if (tournees.isEmpty)
                        Text('Aucune tournée à venir', style: GoogleFonts.poppins(color: Colors.grey[600])),
                      ...tournees.map((tournee) => _TourneeTile(
                            nom: tournee['nom'] ?? '',
                            date: tournee['datePlanification'] ?? '',
                            statut: tournee['statut'] ?? '',
                            color: primaryColor,
                          )),
                      const SizedBox(height: 28),
                      // Accès rapides
                      Text('Accès rapides', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _QuickAccessButton(icon: Icons.directions_bus, label: 'Tournées', color: primaryColor, onTap: widget.quickAccessTournees ?? () {}),
                          _QuickAccessButton(icon: Icons.recycling, label: 'Collectes', color: secondaryColor, onTap: widget.quickAccessCollectes ?? () {}),
                          _QuickAccessButton(icon: Icons.person, label: 'Profil', color: Colors.orange, onTap: widget.quickAccessProfil ?? () {}),
                        ],
                      ),
                    ],
                  ),
                ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 6),
            Text(
              value, 
              style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            Text(
              label, 
              style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[700]),
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _TourneeTile extends StatelessWidget {
  final String nom;
  final String date;
  final String statut;
  final Color color;
  const _TourneeTile({required this.nom, required this.date, required this.statut, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(Icons.directions_bus, color: color),
        title: Text(nom, style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        subtitle: Text(date, style: GoogleFonts.poppins(fontSize: 13)),
        trailing: Text(statut, style: GoogleFonts.poppins(color: color, fontWeight: FontWeight.w600)),
      ),
    );
  }
}

class _QuickAccessButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _QuickAccessButton({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 6),
          Text(label, style: GoogleFonts.poppins(fontSize: 12)),
        ],
      ),
    );
  }
} 