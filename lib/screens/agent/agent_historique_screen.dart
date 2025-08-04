import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';

class AgentHistoriqueScreen extends StatefulWidget {
  const AgentHistoriqueScreen({Key? key}) : super(key: key);

  @override
  State<AgentHistoriqueScreen> createState() => _AgentHistoriqueScreenState();
}

class _AgentHistoriqueScreenState extends State<AgentHistoriqueScreen> {
  bool isLoading = true;
  String? error;
  List<Map<String, dynamic>> collectes = [];
  List<Map<String, dynamic>> filteredCollectes = [];
  User? user;
  
  String selectedFilter = 'Toutes';
  final List<String> filterOptions = ['Toutes', 'Aujourd\'hui', 'Cette semaine', 'Ce mois'];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadHistorique();
    _searchController.addListener(_filterCollectes);
  }

  Future<void> _loadHistorique() async {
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
      
      final data = await ApiService().getCollectesByAgent(user!.id!);
      setState(() {
        collectes = data;
        filteredCollectes = data;
        isLoading = false;
      });
    } catch (e) {
      print('❌ Erreur dans _loadHistorique: $e');
      setState(() {
        error = 'Erreur : ${e.toString()}';
        isLoading = false;
      });
    }
  }

  void _filterCollectes() {
    String searchTerm = _searchController.text.toLowerCase();
    List<Map<String, dynamic>> filtered = collectes.where((collecte) {
      bool matchesSearch = collecte['pointCollecte']?['nom']?.toString().toLowerCase().contains(searchTerm) ?? false ||
                          collecte['commentaire']?.toString().toLowerCase().contains(searchTerm) ?? false;
      
      bool matchesFilter = true;
      if (selectedFilter != 'Toutes') {
        DateTime collecteDate = DateTime.parse(collecte['dateCollecte'] ?? DateTime.now().toIso8601String());
        DateTime now = DateTime.now();
        
        switch (selectedFilter) {
          case 'Aujourd\'hui':
            matchesFilter = collecteDate.year == now.year &&
                           collecteDate.month == now.month &&
                           collecteDate.day == now.day;
            break;
          case 'Cette semaine':
            DateTime weekStart = now.subtract(Duration(days: now.weekday - 1));
            matchesFilter = collecteDate.isAfter(weekStart.subtract(const Duration(days: 1)));
            break;
          case 'Ce mois':
            matchesFilter = collecteDate.year == now.year && collecteDate.month == now.month;
            break;
        }
      }
      
      return matchesSearch && matchesFilter;
    }).toList();
    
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

  String _formatDate(String? dateString) {
    if (dateString == null) return 'Date inconnue';
    try {
      DateTime date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} à ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Date invalide';
    }
  }

  Color _getStatusColor(String? status) {
    switch (status?.toLowerCase()) {
      case 'terminée':
        return Colors.green;
      case 'en cours':
        return Colors.orange;
      case 'annulée':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Historique des collectes', style: GoogleFonts.poppins()),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadHistorique,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filtres et recherche
          Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Barre de recherche
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Rechercher par point de collecte...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[100],
                  ),
                ),
                const SizedBox(height: 12),
                // Filtres
                DropdownButtonFormField<String>(
                  value: selectedFilter,
                  decoration: InputDecoration(
                    labelText: 'Filtrer par période',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.grey[100],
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
          
          // Statistiques rapides
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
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
                              color: Colors.blue,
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
                            '${filteredCollectes.fold(0.0, (sum, collecte) => sum + (collecte['quantiteCollectee'] ?? 0.0)).toStringAsFixed(1)}',
                            style: GoogleFonts.poppins(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                          Text(
                            'kg total',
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
          ),
          
          const SizedBox(height: 16),
          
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
                              onPressed: _loadHistorique,
                              child: Text('Réessayer'),
                            ),
                          ],
                        ),
                      )
                    : filteredCollectes.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.history, size: 64, color: Colors.grey),
                                const SizedBox(height: 16),
                                Text(
                                  'Aucune collecte trouvée',
                                  style: GoogleFonts.poppins(
                                    fontSize: 18,
                                    color: Colors.grey[600],
                                  ),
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
                                elevation: 2,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                                              color: _getStatusColor(collecte['statut']).withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              Icons.check_circle,
                                              color: _getStatusColor(collecte['statut']),
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  collecte['pointCollecte']?['nom'] ?? 'Point inconnu',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                Text(
                                                  _formatDate(collecte['dateCollecte']),
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 12,
                                                    color: Colors.grey[600],
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _getStatusColor(collecte['statut']).withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              collecte['statut'] ?? 'Inconnu',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                fontWeight: FontWeight.w500,
                                                color: _getStatusColor(collecte['statut']),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Icon(Icons.scale, size: 16, color: Colors.grey[600]),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${collecte['quantiteCollectee']?.toString() ?? '0'} kg',
                                            style: GoogleFonts.poppins(
                                              fontSize: 14,
                                              color: Colors.grey[600],
                                            ),
                                          ),
                                          const Spacer(),
                                          Icon(Icons.location_on, size: 16, color: Colors.grey[600]),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              collecte['pointCollecte']?['adresse'] ?? 'Adresse inconnue',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color: Colors.grey[600],
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (collecte['commentaire'] != null && collecte['commentaire'].toString().isNotEmpty) ...[
                                        const SizedBox(height: 8),
                                        Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: Colors.grey[100],
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            collecte['commentaire'],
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
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
} 