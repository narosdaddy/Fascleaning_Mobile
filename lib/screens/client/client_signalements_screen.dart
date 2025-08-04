import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../services/api_service.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../models/user.dart';
import '../../constants/app_constants.dart';
import 'dart:convert';

class ClientReclamationsScreen extends StatefulWidget {
  const ClientReclamationsScreen({Key? key}) : super(key: key);

  @override
  State<ClientReclamationsScreen> createState() => _ClientReclamationsScreenState();
}

class _ClientReclamationsScreenState extends State<ClientReclamationsScreen> {
  bool isLoading = true;
  String? error;
  String? success;
  List<Map<String, dynamic>> signalements = [];
  User? user;

  final _formKey = GlobalKey<FormState>();
  final _titreController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadSignalements();
  }

  Future<void> _loadSignalements() async {
    setState(() {
      isLoading = true;
      error = null;
    });
    try {
      final storage = const FlutterSecureStorage();
      
      // Vérifier le token d'abord
      final token = await storage.read(key: AppConstants.tokenKey);
      print('🔐 Token dans _loadSignalements: ${token != null ? "PRÉSENT" : "ABSENT"}');
      
      final userJson = await storage.read(key: AppConstants.userKey);
      if (userJson == null) {
        throw Exception('Utilisateur non trouvé. Veuillez vous reconnecter.');
      }
      
      final userData = Map<String, dynamic>.from(jsonDecode(userJson));
      user = User.fromJson(userData);
      
      if (user?.id == null) {
        throw Exception('ID utilisateur manquant. Veuillez vous reconnecter.');
      }
      
      print('👤 Utilisateur chargé: ID=${user!.id}, Email=${user!.email}');
      final data = await ApiService().getSignalementsByClient(user!.id!);
      setState(() {
        signalements = data;
        isLoading = false;
      });
    } catch (e) {
      print('❌ Erreur dans _loadSignalements: $e');
      setState(() {
        error = 'Erreur : ${e.toString()}';
        isLoading = false;
      });
    }
  }

  Future<void> _ajouterSignalement() async {
    if (!_formKey.currentState!.validate()) return;
    if (user == null) {
      setState(() {
        error = 'Utilisateur non trouvé';
      });
      return;
    }
    
    // Vérification supplémentaire de l'authentification
    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: AppConstants.tokenKey);
    print('🔐 Token avant envoi: ${token != null ? "PRÉSENT" : "ABSENT"}');
    
    if (token == null) {
      setState(() {
        error = 'Session expirée. Veuillez vous reconnecter.';
      });
      return;
    }
    
    setState(() {
      isLoading = true;
      error = null;
      success = null;
    });
    try {
      await ApiService().ajouterSignalement({
        'utilisateur': {
          'id': user!.id
        },
        'titre': _titreController.text,
        'description': _descriptionController.text,
        'type': 'AUTRE',
        'priorite': 'MOYENNE'
      });
      setState(() {
        success = 'Réclamation envoyée avec succès !';
        _titreController.clear();
        _descriptionController.clear();
      });
      _loadSignalements();
    } catch (e) {
      print('❌ Erreur lors de l\'ajout de signalement: $e');
      setState(() {
        error = 'Erreur : ${e.toString()}';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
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

  Future<void> _testAuth() async {
    final storage = const FlutterSecureStorage();
    final token = await storage.read(key: AppConstants.tokenKey);
    final userJson = await storage.read(key: AppConstants.userKey);
    
    print('🔐 === TEST D\'AUTHENTIFICATION ===');
    print('Token: ${token != null ? "PRÉSENT" : "ABSENT"}');
    print('User: ${userJson != null ? "PRÉSENT" : "ABSENT"}');
    
    if (token != null) {
      print('Token value: ${token.substring(0, 20)}...');
    }
    
    if (userJson != null) {
      try {
        final userData = jsonDecode(userJson);
        print('User ID: ${userData['id']}');
        print('User Email: ${userData['email']}');
        print('User Role: ${userData['role']}');
      } catch (e) {
        print('Erreur parsing user: $e');
      }
    }
    
    // Test de connexion à l'API
    try {
      final response = await ApiService().getPointsCollecte();
      print('✅ Test API réussi: ${response.length} points de collecte trouvés');
    } catch (e) {
      print('❌ Test API échoué: $e');
    }
    
    print('🔐 === FIN DU TEST ===');
  }

  Future<void> _forceReconnect() async {
    final storage = const FlutterSecureStorage();
    await storage.delete(key: AppConstants.tokenKey);
    await storage.delete(key: AppConstants.userKey);
    await storage.delete(key: AppConstants.roleKey);
    
    setState(() {
      error = 'Session effacée. Veuillez vous reconnecter.';
      user = null;
      signalements = [];
    });
    
    print('🔐 Session effacée - reconnexion requise');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mes réclamations', style: GoogleFonts.poppins()),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _loadSignalements,
          ),
          IconButton(
            icon: Icon(Icons.security),
            onPressed: _testAuth,
            tooltip: 'Test d\'authentification',
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _forceReconnect,
            tooltip: 'Forcer la reconnexion',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Formulaire d'ajout
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Nouvelle réclamation', style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _titreController,
                        decoration: InputDecoration(
                          labelText: 'Titre',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          prefixIcon: Icon(Icons.title),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez saisir un titre';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        decoration: InputDecoration(
                          labelText: 'Description',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          prefixIcon: Icon(Icons.description),
                        ),
                        maxLines: 3,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Veuillez saisir une description';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: isLoading ? null : _ajouterSignalement,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: isLoading
                            ? CircularProgressIndicator(color: Colors.white)
                            : Text('Envoyer', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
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
            // Liste des signalements
            Text('Mes réclamations', style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            isLoading
                ? const Center(child: CircularProgressIndicator())
                : signalements.isEmpty
                    ? Center(
                        child: Column(
                          children: [
                            Icon(Icons.report, size: 64, color: Colors.grey),
                            const SizedBox(height: 16),
                            Text('Aucune réclamation trouvée', style: GoogleFonts.poppins(color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: signalements.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final signalement = signalements[index];
                          return Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              leading: Icon(Icons.report, color: Colors.orange),
                              title: Text(signalement['titre'] ?? '', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(signalement['description'] ?? '', style: GoogleFonts.poppins(fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Text(_formatDate(signalement['dateCreation']), style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey[600])),
                                ],
                              ),
                              trailing: _buildStatusChip(signalement['statut'] ?? 'EN_COURS'),
                              onTap: () {
                                _showSignalementDetails(signalement);
                              },
                            ),
                          );
                        },
                      ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    Color color;
    String text;
    IconData icon;

    switch (status.toUpperCase()) {
      case 'TRAITE':
        color = Colors.green;
        text = 'Traité';
        icon = Icons.check_circle;
        break;
      case 'EN_COURS':
        color = Colors.orange;
        text = 'En cours';
        icon = Icons.pending;
        break;
      case 'EN_ATTENTE':
        color = Colors.red;
        text = 'En attente';
        icon = Icons.schedule;
        break;
      default:
        color = Colors.grey;
        text = 'Inconnu';
        icon = Icons.help;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  void _showSignalementDetails(Map<String, dynamic> signalement) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(signalement['titre'] ?? 'Détails du signalement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Description:',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(signalement['description'] ?? ''),
            const SizedBox(height: 16),
            Text(
              'Statut:',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            _buildStatusChip(signalement['statut'] ?? 'EN_COURS'),
            const SizedBox(height: 16),
            Text(
              'Date de création:',
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(_formatDate(signalement['dateCreation'])),
            if (signalement['dateTraitement'] != null) ...[
              const SizedBox(height: 16),
              Text(
                'Date de traitement:',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Text(_formatDate(signalement['dateTraitement'])),
            ],
            if (signalement['commentaireAdmin'] != null) ...[
              const SizedBox(height: 16),
              Text(
                'Réponse de l\'administration:',
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(signalement['commentaireAdmin']),
              ),
            ],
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
  void dispose() {
    _titreController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
} 