import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';
import '../../models/user.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../constants/app_constants.dart';
import 'client_collectes_planifiees_screen.dart';
import 'client_aide_screen.dart';
import 'client_map_screen.dart';
import 'client_signalements_screen.dart' as reclamations;
import 'client_sensibilisation_screen.dart';
import 'dart:convert';

class ClientDashboardScreen extends StatefulWidget {
  const ClientDashboardScreen({Key? key}) : super(key: key);

  @override
  State<ClientDashboardScreen> createState() => _ClientDashboardScreenState();
}

class _ClientDashboardScreenState extends State<ClientDashboardScreen> {
  final Color primaryColor = const Color(0xFF2ecc71);
  final Color secondaryColor = const Color(0xFF3498db);
  final Color backgroundColor = Colors.white;
  final Color textColor = Colors.black87;

  bool isLoading = true;
  String? error;
  Map<String, dynamic>? stats;
  List<Map<String, dynamic>> notifications = [];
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
      // Récupérer l'utilisateur depuis le storage sécurisé
      final storage = const FlutterSecureStorage();
      final userJson = await storage.read(key: AppConstants.userKey);
      if (userJson == null || userJson.isEmpty) throw Exception('Utilisateur non trouvé');
      user = User.fromJson(Map<String, dynamic>.from(jsonDecode(userJson)));
      // Statistiques personnalisées pour le client
      final statsData = await ApiService().getCollectesStatisticsClient(user!.id!);
      // Notifications récentes
      final notifData = await ApiService().getNotificationsByUser(user!.id!);
      setState(() {
        stats = statsData;
        notifications = notifData.take(3).toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
    }
  }

  void _testNotifications() async {
    // Test des différentes notifications
    await NotificationService().showCollecteRetardNotification(
      pointCollecte: 'Point de collecte Test',
      raison: 'Agent indisponible',
      datePrevue: DateTime.now().subtract(const Duration(hours: 2)),
    );

    await Future.delayed(const Duration(seconds: 2));

    await NotificationService().showReclamationUpdateNotification(
      titre: 'Problème de collecte',
      nouveauStatut: 'En cours de traitement',
      commentaire: 'Un agent va intervenir dans les prochaines heures',
    );

    await Future.delayed(const Duration(seconds: 2));

    await NotificationService().showSensibilisationNotification(
      titre: 'Conseil du jour',
      message: 'N\'oubliez pas de trier vos déchets ! Chaque geste compte pour l\'environnement.',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifications de test envoyées !'),
        backgroundColor: Colors.green,
      ),
    );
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
            const Icon(Icons.recycling, color: Colors.white),
            const SizedBox(width: 8),
            Text('FastCleaning', style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold)),
          ],
        ),
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications, color: Colors.white),
                onPressed: () {},
              ),
              if (notifications.isNotEmpty)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text('${notifications.length}', style: const TextStyle(color: Colors.white, fontSize: 10)),
                  ),
                ),
            ],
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
                            child: Text(user?.nom.substring(0, 1).toUpperCase() ?? '?', style: GoogleFonts.poppins(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 16),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Bonjour, ${user?.nom ?? ''} 👋', style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.w600, color: textColor)),
                              const SizedBox(height: 4),
                              Text('Bienvenue sur FastCleaning', style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700])),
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
                            child: _StatCard(icon: Icons.recycling, label: 'Collectes', value: '${stats?['total'] ?? '-'}', color: primaryColor),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatCard(icon: Icons.check_circle, label: 'Terminées', value: '${stats?['terminees'] ?? '-'}', color: secondaryColor),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatCard(icon: Icons.scale, label: 'kg total', value: '${stats?['quantiteTotale']?.toStringAsFixed(1) ?? '-'}', color: Colors.orange),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      // Notifications récentes
                      Text('Notifications récentes', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      if (notifications.isEmpty)
                        Text('Aucune notification récente', style: GoogleFonts.poppins(color: Colors.grey[600])),
                      ...notifications.map((notif) => _NotificationTile(
                            icon: Icons.notifications,
                            color: primaryColor,
                            text: notif['titre'] ?? notif['message'] ?? '',
                          )),
                      const SizedBox(height: 28),
                      // Accès rapides
                      Text('Accès rapides', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _QuickAccessButton(icon: Icons.map, label: 'Carte', color: primaryColor, onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ClientMapScreen(),
                              ),
                            );
                          }),
                          _QuickAccessButton(icon: Icons.schedule, label: 'Collectes', color: secondaryColor, onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ClientCollectesPlanifieesScreen(),
                              ),
                            );
                          }),
                          _QuickAccessButton(icon: Icons.report, label: 'Signaler', color: Colors.orange, onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const reclamations.ClientReclamationsScreen(),
                              ),
                            );
                          }),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _QuickAccessButton(
                            icon: Icons.eco, 
                            label: 'Éducation', 
                            color: Colors.green, 
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ClientSensibilisationScreen(),
                                ),
                              );
                            }
                          ),
                          _QuickAccessButton(
                            icon: Icons.notifications, 
                            label: 'Test Notif', 
                            color: Colors.purple, 
                            onTap: _testNotifications
                          ),
                          _QuickAccessButton(
                            icon: Icons.info, 
                            label: 'Aide', 
                            color: Colors.blue, 
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const ClientAideScreen(),
                                ),
                              );
                            }
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      // Mini-carte ou bouton
                      Container(
                        height: 120,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Center(
                          child: Text('Mini-carte (à venir)', style: GoogleFonts.poppins(color: Colors.grey[600])),
                        ),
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

class _NotificationTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;
  const _NotificationTile({required this.icon, required this.color, required this.text});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon, color: color),
        title: Text(text, style: GoogleFonts.poppins(fontSize: 14)),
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