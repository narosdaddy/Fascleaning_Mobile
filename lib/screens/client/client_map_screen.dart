import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import '../../models/point_collecte.dart';
import '../../constants/app_constants.dart';

class ClientMapScreen extends StatefulWidget {
  const ClientMapScreen({Key? key}) : super(key: key);

  @override
  State<ClientMapScreen> createState() => _ClientMapScreenState();
}

class _ClientMapScreenState extends State<ClientMapScreen> {
  bool isLoading = true;
  String? error;
  List<PointCollecte> points = [];
  final LatLng initialPosition = LatLng(48.8566, 2.3522); // Paris par défaut
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    _loadPoints();
  }

  Future<void> _loadPoints() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final pts = await ApiService().getPointsCollecte();
      setState(() {
        points = pts;
        isLoading = false;
      });
      print('Points de collecte chargés: ${points.length}');
      
      // Si aucun point n'est chargé, ajouter des points de test
      if (points.isEmpty) {
        print('Aucun point chargé, ajout de points de test');
        setState(() {
          points = [
            PointCollecte(
              id: 1,
              nom: 'Point de collecte Test 1',
              adresse: '123 Rue de la Paix, Paris',
              latitude: 48.8566,
              longitude: 2.3522,
              typeDechet: TypeDechet.recyclage,
              capaciteMax: 1000,
              niveauRemplissage: 30,
            ),
            PointCollecte(
              id: 2,
              nom: 'Point de collecte Test 2',
              adresse: '456 Avenue des Champs, Paris',
              latitude: 48.8584,
              longitude: 2.2945,
              typeDechet: TypeDechet.verre,
              capaciteMax: 500,
              niveauRemplissage: 75,
            ),
          ];
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        isLoading = false;
      });
      print('Erreur lors du chargement des points: $e');
      
      // En cas d'erreur, ajouter des points de test
      print('Ajout de points de test en cas d\'erreur');
      setState(() {
        points = [
          PointCollecte(
            id: 1,
            nom: 'Point de collecte Test 1',
            adresse: '123 Rue de la Paix, Paris',
            latitude: 48.8566,
            longitude: 2.3522,
            typeDechet: TypeDechet.recyclage,
            capaciteMax: 1000,
            niveauRemplissage: 30,
          ),
          PointCollecte(
            id: 2,
            nom: 'Point de collecte Test 2',
            adresse: '456 Avenue des Champs, Paris',
            latitude: 48.8584,
            longitude: 2.2945,
            typeDechet: TypeDechet.verre,
            capaciteMax: 500,
            niveauRemplissage: 75,
          ),
        ];
        error = null;
        isLoading = false;
      });
    }
  }

  List<Marker> _buildMarkers() {
    return points.map((point) {
      Color color;
      if (point.niveauRemplissage >= 80) {
        color = Colors.red;
      } else if (point.niveauRemplissage >= 60) {
        color = Colors.orange;
      } else {
        color = Colors.green;
      }
      return Marker(
        width: 40,
        height: 40,
        point: LatLng(point.latitude, point.longitude),
        child: GestureDetector(
          onTap: () {
            _showPointDetails(point);
          },
          child: Tooltip(
            message: '${point.nom}\n${point.typeDechet.displayName} • Remplissage: ${point.niveauRemplissage}%',
            child: Icon(Icons.location_on, color: color, size: 36),
          ),
        ),
      );
    }).toList().cast<Marker>();
  }

  void _showPointDetails(PointCollecte point) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(point.nom),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Type: ${point.typeDechet.displayName}'),
            Text('Adresse: ${point.adresse}'),
            Text('Remplissage: ${point.niveauRemplissage}%'),
            Text('Capacité: ${point.capaciteMax} kg'),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Carte des points de collecte', style: GoogleFonts.poppins()),
        backgroundColor: Color(AppConstants.primaryColor),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPoints,
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Chargement de la carte...'),
                ],
              ),
            )
          : error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text(
                        'Erreur lors du chargement',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        error!,
                        style: GoogleFonts.poppins(color: Colors.red),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadPoints,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : Stack(
                  children: [
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      child: FlutterMap(
                        mapController: mapController,
                        options: MapOptions(
                          center: points.isNotEmpty
                              ? LatLng(points[0].latitude, points[0].longitude)
                              : initialPosition,
                          zoom: 13,
                          minZoom: 5,
                          maxZoom: 18,
                          onMapReady: () {
                            print('Carte chargée avec succès');
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.fastcleaning_mobile',
                            maxZoom: 19,
                          ),
                          MarkerLayer(markers: _buildMarkers()),
                        ],
                      ),
                    ),
                    Positioned(
                      bottom: 16,
                      left: 16,
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Légende',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Icon(Icons.location_on, color: Colors.green, size: 20),
                                  const SizedBox(width: 4),
                                  Text('Faible remplissage', style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                              Row(
                                children: [
                                  Icon(Icons.location_on, color: Colors.orange, size: 20),
                                  const SizedBox(width: 4),
                                  Text('Remplissage moyen', style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                              Row(
                                children: [
                                  Icon(Icons.location_on, color: Colors.red, size: 20),
                                  const SizedBox(width: 4),
                                  Text('Remplissage élevé', style: GoogleFonts.poppins(fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
      floatingActionButton: points.isNotEmpty
          ? FloatingActionButton(
              onPressed: () {
                if (points.isNotEmpty) {
                  mapController.move(
                    LatLng(points[0].latitude, points[0].longitude),
                    13,
                  );
                }
              },
              child: const Icon(Icons.my_location),
            )
          : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endTop,
    );
  }
} 