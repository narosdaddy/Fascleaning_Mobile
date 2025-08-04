import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../services/notification_service.dart';
import '../../models/collecte.dart';
import '../../constants/app_constants.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/user.dart';
import 'dart:convert';

class ClientCollectesPlanifieesScreen extends StatefulWidget {
  const ClientCollectesPlanifieesScreen({Key? key}) : super(key: key);

  @override
  State<ClientCollectesPlanifieesScreen> createState() => _ClientCollectesPlanifieesScreenState();
}

class _ClientCollectesPlanifieesScreenState extends State<ClientCollectesPlanifieesScreen> {
  bool isLoading = true;
  String? error;
  List<Collecte> collectes = [];
  List<Collecte> filteredCollectes = [];
  User? user;
  
  String selectedFilter = 'Toutes';
  final List<String> filterOptions = ['Toutes', 'Planifiées', 'En cours', 'Terminées', 'Annulées'];

  @override
  void initState() {
    super.initState();
    _loadCollectes();
  }

  Future<void> _loadCollectes() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final storage = const FlutterSecureStorage();
      final userJson = await storage.read(key: AppConstants.userKey);
      if (userJson == null) {
        throw Exception('Utilisateur non trouvé. Veuillez vous reconnecter.');
      }
      
      final userData = Map<String, dynamic>.from(jsonDecode(userJson));
      user = User.fromJson(userData);
      
      if (user?.id == null) {
        throw Exception('ID utilisateur manquant. Veuillez vous reconnecter.');
      }
      
      final data = await ApiService().getCollectesByClient(user!.id!);
      setState(() {
        collectes = data;
        filteredCollectes = data;
        isLoading = false;
      });
      _filterCollectes();
    } catch (e) {
      setState(() {
        error = 'Erreur : ${e.toString()}';
        isLoading = false;
      });
    }
  }

  void _filterCollectes() {
    List<Collecte> filtered = collectes;
    
    switch (selectedFilter) {
      case 'Planifiées':
        filtered = collectes.where((c) => c.statut == StatutCollecte.planifiee).toList();
        break;
      case 'En cours':
        filtered = collectes.where((c) => c.statut == StatutCollecte.enCours).toList();
        break;
      case 'Terminées':
        filtered = collectes.where((c) => c.statut == StatutCollecte.terminee).toList();
        break;
      case 'Annulées':
        filtered = collectes.where((c) => c.statut == StatutCollecte.annulee).toList();
        break;
      default:
        filtered = collectes;
    }
    
    setState(() {
      filteredCollectes = filtered;
    });
  }

  void _onFilterChanged(String? newFilter) {
    if (newFilter != null) {
      setState(() {
        selectedFilter = newFilter;
      });
      _filterCollectes();
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return 'Date inconnue';
    return '${date.day}/${date.month}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  Color _getStatusColor(StatutCollecte status) {
    switch (status) {
      case StatutCollecte.planifiee:
        return Colors.blue;
      case StatutCollecte.enCours:
        return Colors.orange;
      case StatutCollecte.terminee:
        return Colors.green;
      case StatutCollecte.annulee:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(StatutCollecte status) {
    switch (status) {
      case StatutCollecte.planifiee:
        return 'Planifiée';
      case StatutCollecte.enCours:
        return 'En cours';
      case StatutCollecte.terminee:
        return 'Terminée';
      case StatutCollecte.annulee:
        return 'Annulée';
      default:
        return 'Inconnu';
    }
  }

  IconData _getStatusIcon(StatutCollecte status) {
    switch (status) {
      case StatutCollecte.planifiee:
        return Icons.schedule;
      case StatutCollecte.enCours:
        return Icons.play_circle;
      case StatutCollecte.terminee:
        return Icons.check_circle;
      case StatutCollecte.annulee:
        return Icons.cancel;
      default:
        return Icons.help;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mes Collectes', style: GoogleFonts.poppins()),
        backgroundColor: Color(AppConstants.primaryColor),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadCollectes,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Statistiques rapides
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(
                                '${filteredCollectes.length}',
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Color(AppConstants.primaryColor),
                                ),
                              ),
                              Text(
                                'Collectes',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(
                                '${filteredCollectes.where((c) => c.statut == StatutCollecte.planifiee).length}',
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                              Text(
                                'Planifiées',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            children: [
                              Text(
                                '${filteredCollectes.where((c) => c.statut == StatutCollecte.terminee).length}',
                                style: GoogleFonts.poppins(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              Text(
                                'Terminées',
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Filtre par statut
                DropdownButtonFormField<String>(
                  value: selectedFilter,
                  decoration: InputDecoration(
                    labelText: 'Filtrer par statut',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[100],
                    prefixIcon: const Icon(Icons.filter_list),
                  ),
                  items: filterOptions.map((String option) {
                    return DropdownMenuItem<String>(
                      value: option,
                      child: Text(option),
                    );
                  }).toList(),
                  onChanged: _onFilterChanged,
                ),
              ],
            ),
          ),
          
          // Liste des collectes
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.error_outline, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(
                              'Erreur : $error',
                              style: GoogleFonts.poppins(color: Colors.red),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadCollectes,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      )
                    : filteredCollectes.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.schedule, size: 64, color: Colors.grey),
                                const SizedBox(height: 16),
                                Text(
                                  'Aucune collecte trouvée',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Aucune collecte ne correspond aux critères sélectionnés',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: Colors.grey[500],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ],
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            itemCount: filteredCollectes.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (context, index) {
                              final collecte = filteredCollectes[index];
                              return Card(
                                elevation: 3,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                child: InkWell(
                                  onTap: () => _showCollecteDetails(collecte),
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Container(
                                              padding: const EdgeInsets.all(8),
                                              decoration: BoxDecoration(
                                                color: _getStatusColor(collecte.statut).withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Icon(
                                                _getStatusIcon(collecte.statut),
                                                color: _getStatusColor(collecte.statut),
                                                size: 24,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    collecte.pointCollecte?.nom ?? 'Point inconnu',
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                    ),
                                                  ),
                                                  Text(
                                                    _formatDate(collecte.dateCollecte),
                                                    style: GoogleFonts.poppins(
                                                      fontSize: 12,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            Container(
                                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                              decoration: BoxDecoration(
                                                color: _getStatusColor(collecte.statut).withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(12),
                                                border: Border.all(
                                                  color: _getStatusColor(collecte.statut).withOpacity(0.3),
                                                ),
                                              ),
                                              child: Text(
                                                _getStatusText(collecte.statut),
                                                style: GoogleFonts.poppins(
                                                  fontSize: 10,
                                                  color: _getStatusColor(collecte.statut),
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 12),
                                        Row(
                                          children: [
                                            Icon(Icons.person, size: 16, color: Colors.grey[600]),
                                            const SizedBox(width: 4),
                                            Text(
                                              'Agent: ${collecte.agent?.nom ?? 'Non assigné'}',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                            ),
                                            const Spacer(),
                                            if (collecte.quantiteCollectee != null) ...[
                                              Icon(Icons.scale, size: 16, color: Colors.grey[600]),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${collecte.quantiteCollectee!.toStringAsFixed(1)} kg',
                                                style: GoogleFonts.poppins(
                                                  fontSize: 12,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                        if (collecte.commentaire != null && collecte.commentaire!.isNotEmpty) ...[
                                          const SizedBox(height: 8),
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[100],
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(
                                              collecte.commentaire!,
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  void _showCollecteDetails(Collecte collecte) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Détails de la collecte'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildDetailRow('Point de collecte', collecte.pointCollecte?.nom ?? 'Inconnu'),
            _buildDetailRow('Date prévue', _formatDate(collecte.dateCollecte)),
            _buildDetailRow('Statut', _getStatusText(collecte.statut)),
            _buildDetailRow('Agent', collecte.agent?.nom ?? 'Non assigné'),
            if (collecte.quantiteCollectee != null)
              _buildDetailRow('Quantité collectée', '${collecte.quantiteCollectee!.toStringAsFixed(1)} kg'),
            if (collecte.commentaire != null && collecte.commentaire!.isNotEmpty)
              _buildDetailRow('Commentaire', collecte.commentaire!),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              color: Colors.grey[600],
            ),
          ),
          Text(
            value,
            style: GoogleFonts.poppins(
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
} 