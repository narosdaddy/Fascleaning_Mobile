import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';

class AgentTourneesScreen extends StatefulWidget {
  const AgentTourneesScreen({Key? key}) : super(key: key);

  @override
  State<AgentTourneesScreen> createState() => _AgentTourneesScreenState();
}

class _AgentTourneesScreenState extends State<AgentTourneesScreen> {
  bool isLoading = true;
  bool showMap = false;
  String? error;
  List<Map<String, dynamic>> tournees = [];
  User? user;
  MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    _loadTournees();
  }

  Future<void> _loadTournees() async {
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
      
      final data = await ApiService().getTourneesByAgent(user!.id!);
      setState(() {
        tournees = data;
        isLoading = false;
      });
    } catch (e) {
      print('❌ Erreur dans _loadTournees: $e');
      setState(() {
        error = 'Erreur : ${e.toString()}';
        isLoading = false;
      });
    }
  }

  void _toggleView() {
    setState(() {
      showMap = !showMap;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mes tournées', style: GoogleFonts.poppins()),
        actions: [
          IconButton(
            icon: Icon(showMap ? Icons.list : Icons.map),
            onPressed: _toggleView,
            tooltip: showMap ? 'Vue liste' : 'Vue carte',
          ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : error != null
              ? Center(child: Text('Erreur : $error', style: GoogleFonts.poppins(color: Colors.red)))
              : tournees.isEmpty
                  ? Center(child: Text('Aucune tournée trouvée', style: GoogleFonts.poppins()))
                  : showMap ? _buildMapView() : _buildListView(),
    );
  }

  Widget _buildMapView() {
    return FlutterMap(
      mapController: mapController,
      options: MapOptions(
        initialCenter: LatLng(48.8566, 2.3522), // Paris par défaut
        initialZoom: 10,
        minZoom: 5,
        maxZoom: 18,
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.example.fastcleaning_mobile',
        ),
        // Marqueurs pour les points de collecte
        MarkerLayer(
          markers: _buildMapMarkers(),
        ),
      ],
    );
  }

  List<Marker> _buildMapMarkers() {
    List<Marker> markers = [];
    
    for (int i = 0; i < tournees.length; i++) {
      final tournee = tournees[i];
      // Simuler des coordonnées (à remplacer par les vraies données)
      double lat = 48.8566 + (i * 0.01);
      double lng = 2.3522 + (i * 0.01);
      
      markers.add(
        Marker(
          point: LatLng(lat, lng),
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () => _showTourneeDetails(tournee),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.blue,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: Icon(
                Icons.location_on,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
      );
    }
    
    return markers;
  }

  Widget _buildListView() {
    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: tournees.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final tournee = tournees[index];
        return Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListTile(
            leading: Icon(Icons.directions_bus, color: Colors.green),
            title: Text(tournee['nom'] ?? '', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Date : ${tournee['datePlanification'] ?? '-'}', style: GoogleFonts.poppins(fontSize: 13)),
                Text('Statut : ${tournee['statut'] ?? '-'}', style: GoogleFonts.poppins(fontSize: 13)),
                Text('Points : ${tournee['nombrePoints'] ?? '0'} points', style: GoogleFonts.poppins(fontSize: 13)),
              ],
            ),
            trailing: Icon(Icons.chevron_right),
            onTap: () => _showTourneeDetails(tournee),
          ),
        );
      },
    );
  }

  void _showTourneeDetails(Map<String, dynamic> tournee) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tournee['nom'] ?? 'Tournée',
              style: GoogleFonts.poppins(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            _buildDetailRow('Date', tournee['datePlanification'] ?? '-'),
            _buildDetailRow('Statut', tournee['statut'] ?? '-'),
            _buildDetailRow('Zone', tournee['zone'] ?? '-'),
            _buildDetailRow('Points de collecte', '${tournee['nombrePoints'] ?? '0'} points'),
            SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // TODO: Démarrer la tournée
                    },
                    icon: Icon(Icons.play_arrow),
                    label: Text('Démarrer'),
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // TODO: Voir l'itinéraire
                    },
                    icon: Icon(Icons.route),
                    label: Text('Itinéraire'),
                    style: OutlinedButton.styleFrom(
                      padding: EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label :',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.poppins(),
            ),
          ),
        ],
      ),
    );
  }
} 