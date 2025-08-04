import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../models/user.dart';
import '../../models/point_collecte.dart';

class AgentCollectesScreen extends StatefulWidget {
  const AgentCollectesScreen({Key? key}) : super(key: key);

  @override
  State<AgentCollectesScreen> createState() => _AgentCollectesScreenState();
}

class _AgentCollectesScreenState extends State<AgentCollectesScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _pointCollecteController = TextEditingController();
  final _quantiteController = TextEditingController();
  final _commentaireController = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  
  late TabController _tabController;
  bool isLoading = false;
  bool isLoadingPoints = false;
  String? error;
  String? success;
  User? user;
  List<File> selectedImages = [];
  String selectedStatus = 'TERMINEE';
  List<PointCollecte> pointsCollecte = [];

  final List<String> statusOptions = ['A_FAIRE', 'EN_COURS', 'TERMINEE', 'ANNULEE'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadUser();
    _loadPointsCollecte();
  }

  Future<void> _loadUser() async {
    try {
      // Utiliser le service d'authentification au lieu du stockage direct
      final authService = AuthService();
      final currentUser = authService.currentUser;
      
      if (currentUser == null) {
        throw Exception('Utilisateur non trouvé. Veuillez vous reconnecter.');
      }
      
      user = currentUser;
      print('👤 Agent chargé via AuthService: ID=${user!.id}, Email=${user!.email}');
    } catch (e) {
      print('❌ Erreur dans _loadUser: $e');
      setState(() {
        error = 'Erreur : ${e.toString()}';
      });
    }
  }

  Future<void> _loadPointsCollecte() async {
    setState(() {
      isLoadingPoints = true;
    });
    
    try {
      final data = await ApiService().getPointsCollecte();
      setState(() {
        pointsCollecte = data;
        isLoadingPoints = false;
      });
    } catch (e) {
      setState(() {
        error = 'Erreur lors du chargement des points: $e';
        isLoadingPoints = false;
      });
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? image = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 80,
      );
      
      if (image != null) {
        setState(() {
          selectedImages.add(File(image.path));
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la sélection d\'image: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      selectedImages.removeAt(index);
    });
  }

  Future<void> _validateCollecte() async {
    if (!_formKey.currentState!.validate()) return;
    if (user == null) {
      setState(() {
        error = 'Utilisateur non trouvé';
      });
      return;
    }

    setState(() {
      isLoading = true;
      error = null;
      success = null;
    });

    try {
      // Préparer les données de la collecte
      Map<String, dynamic> collecteData = {
        'pointCollecteId': int.parse(_pointCollecteController.text),
        'agentId': user!.id,
        'quantiteCollectee': double.parse(_quantiteController.text),
        'commentaire': _commentaireController.text,
        'statut': selectedStatus,
        'dateCollecte': DateTime.now().toIso8601String(),
      };

      // TODO: Ajouter l'upload des images si nécessaire
      // if (selectedImages.isNotEmpty) {
      //   collecteData['images'] = await _uploadImages(selectedImages);
      // }

      await ApiService().validateCollecte(collecteData);

      setState(() {
        success = 'Collecte validée avec succès !';
        _formKey.currentState!.reset();
        _pointCollecteController.clear();
        _quantiteController.clear();
        _commentaireController.clear();
        selectedImages.clear();
        selectedStatus = 'TERMINEE';
      });

      // Recharger les points de collecte
      _loadPointsCollecte();
    } catch (e) {
      setState(() {
        error = e.toString();
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'A_FAIRE':
        return Colors.orange;
      case 'EN_COURS':
        return Colors.blue;
      case 'TERMINEE':
        return Colors.green;
      case 'ANNULEE':
        return Colors.red;
      case 'URGENT':
        return Colors.red;
      case 'NORMAL':
        return Colors.blue;
      case 'VIDE':
        return Colors.green;
      case 'INACTIF':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Collectes', style: GoogleFonts.poppins()),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: Icon(Icons.list),
              text: 'Points de collecte',
            ),
            Tab(
              icon: Icon(Icons.add),
              text: 'Valider une collecte',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPointsCollecteTab(),
          _buildValidationTab(),
        ],
      ),
    );
  }

  Widget _buildPointsCollecteTab() {
    return isLoadingPoints
        ? Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadPointsCollecte,
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: pointsCollecte.length,
              itemBuilder: (context, index) {
                                 final point = pointsCollecte[index];
                 final status = _getPointStatus(point);
                
                return Card(
                  elevation: 2,
                  margin: EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    leading: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: _getStatusColor(status),
                        shape: BoxShape.circle,
                      ),
                    ),
                                         title: Text(
                       point.nom ?? 'Point de collecte',
                       style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
                     ),
                     subtitle: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text(point.adresse ?? '', style: GoogleFonts.poppins(fontSize: 13)),
                         Text('Statut: ${_getStatusDisplayName(status)}', style: GoogleFonts.poppins(fontSize: 13)),
                         Text('Remplissage: ${point.niveauRemplissage}%', style: GoogleFonts.poppins(fontSize: 13)),
                       ],
                     ),
                    trailing: Icon(Icons.chevron_right),
                    onTap: () {
                      // Pré-remplir le formulaire de validation
                      _tabController.animateTo(1);
                      setState(() {
                        _pointCollecteController.text = point.id.toString();
                      });
                    },
                  ),
                );
              },
            ),
          );
  }

  Widget _buildValidationTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Informations de la collecte
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informations de la collecte',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _pointCollecteController,
                      decoration: InputDecoration(
                        labelText: 'ID du point de collecte',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: Icon(Icons.location_on),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez saisir l\'ID du point de collecte';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Veuillez saisir un ID valide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _quantiteController,
                      decoration: InputDecoration(
                        labelText: 'Quantité collectée (kg)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: Icon(Icons.scale),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Veuillez saisir la quantité collectée';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Veuillez saisir une quantité valide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: InputDecoration(
                        labelText: 'Statut de la collecte',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: Icon(Icons.flag),
                      ),
                      items: statusOptions.map((String status) {
                        return DropdownMenuItem<String>(
                          value: status,
                          child: Text(_getStatusDisplayName(status)),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        setState(() {
                          selectedStatus = newValue!;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _commentaireController,
                      decoration: InputDecoration(
                        labelText: 'Commentaire (optionnel)',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        prefixIcon: Icon(Icons.comment),
                      ),
                      maxLines: 3,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Photos
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Photos de la collecte',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (selectedImages.isNotEmpty)
                      Container(
                        height: 120,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: selectedImages.length,
                          itemBuilder: (context, index) {
                            return Container(
                              margin: EdgeInsets.only(right: 8),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      selectedImages[index],
                                      width: 100,
                                      height: 120,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: GestureDetector(
                                      onTap: () => _removeImage(index),
                                      child: Container(
                                        padding: EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: Colors.red,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 16,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: Icon(Icons.camera_alt),
                            label: Text('Appareil photo'),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: Icon(Icons.photo_library),
                            label: Text('Galerie'),
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Messages d'erreur et de succès
            if (error != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red),
                ),
                child: Text(
                  error!,
                  style: GoogleFonts.poppins(color: Colors.red),
                ),
              ),
            if (success != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Text(
                  success!,
                  style: GoogleFonts.poppins(color: Colors.green),
                ),
              ),
            const SizedBox(height: 24),

            // Bouton de validation
            ElevatedButton.icon(
              onPressed: isLoading ? null : _validateCollecte,
              icon: isLoading ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
              ) : Icon(Icons.check),
              label: Text(
                isLoading ? 'Validation...' : 'Valider la collecte',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getPointStatus(PointCollecte point) {
    if (!point.actif) return 'INACTIF';
    if (point.niveauRemplissage >= 80) return 'URGENT';
    if (point.niveauRemplissage >= 60) return 'A_FAIRE';
    if (point.niveauRemplissage >= 30) return 'NORMAL';
    return 'VIDE';
  }

  String _getStatusDisplayName(String status) {
    switch (status) {
      case 'A_FAIRE':
        return 'À faire';
      case 'EN_COURS':
        return 'En cours';
      case 'TERMINEE':
        return 'Terminée';
      case 'ANNULEE':
        return 'Annulée';
      case 'URGENT':
        return 'Urgent';
      case 'NORMAL':
        return 'Normal';
      case 'VIDE':
        return 'Vide';
      case 'INACTIF':
        return 'Inactif';
      default:
        return status;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pointCollecteController.dispose();
    _quantiteController.dispose();
    _commentaireController.dispose();
    super.dispose();
  }
} 