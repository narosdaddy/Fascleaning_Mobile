import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_constants.dart';
import 'package:url_launcher/url_launcher.dart';

class ClientAideScreen extends StatefulWidget {
  const ClientAideScreen({Key? key}) : super(key: key);

  @override
  State<ClientAideScreen> createState() => _ClientAideScreenState();
}

class _ClientAideScreenState extends State<ClientAideScreen> {
  final List<Map<String, dynamic>> _faqItems = [
    {
      'question': 'Comment signaler un problème ?',
      'answer': 'Allez dans l\'onglet "Signalements" et utilisez le formulaire pour décrire votre problème. L\'équipe vous répondra dans les plus brefs délais.',
      'icon': Icons.report,
      'color': Colors.orange,
    },
    {
      'question': 'Comment consulter mes collectes ?',
      'answer': 'Accédez à l\'onglet "Collectes" pour voir toutes vos collectes planifiées, en cours et terminées. Vous pouvez filtrer par statut.',
      'icon': Icons.schedule,
      'color': Colors.blue,
    },
    {
      'question': 'Comment utiliser la carte ?',
      'answer': 'La carte vous permet de localiser les points de collecte près de chez vous. Cliquez sur un marqueur pour voir les détails du point.',
      'icon': Icons.map,
      'color': Colors.green,
    },
    {
      'question': 'Que faire en cas de retard ?',
      'answer': 'Vous recevrez automatiquement une notification en cas de retard. Vous pouvez également contacter le support via les signalements.',
      'icon': Icons.access_time,
      'color': Colors.red,
    },
    {
      'question': 'Comment participer aux campagnes ?',
      'answer': 'Rendez-vous dans l\'onglet "Éducation" pour découvrir les campagnes en cours et y participer. C\'est gratuit et ouvert à tous !',
      'icon': Icons.eco,
      'color': Colors.teal,
    },
  ];

  final List<Map<String, dynamic>> _contactOptions = [
    {
      'title': 'Support technique',
      'subtitle': 'Problèmes techniques',
      'icon': Icons.phone,
      'color': Colors.blue,
      'action': 'tel:+33123456789',
    },
    {
      'title': 'Email support',
      'subtitle': 'support@fastcleaning.fr',
      'icon': Icons.email,
      'color': Colors.green,
      'action': 'mailto:support@fastcleaning.fr',
    },
    {
      'title': 'Chat en ligne',
      'subtitle': 'Disponible 24h/24',
      'icon': Icons.chat,
      'color': Colors.orange,
      'action': 'https://support.fastcleaning.fr',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Aide & Support', style: GoogleFonts.poppins()),
        backgroundColor: Color(AppConstants.primaryColor),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    colors: [Color(AppConstants.primaryColor), Color(AppConstants.secondaryColor)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(Icons.help_outline, size: 48, color: Colors.white),
                    const SizedBox(height: 12),
                    Text(
                      'Besoin d\'aide ?',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Nous sommes là pour vous aider',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.white70,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // FAQ
            Text(
              'Questions fréquentes',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ..._faqItems.map((item) => _buildFAQItem(item)),
            const SizedBox(height: 32),

            // Contact
            Text(
              'Nous contacter',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            ..._contactOptions.map((option) => _buildContactOption(option)),
            const SizedBox(height: 32),

            // Informations légales
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Informations légales',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildLegalLink('Politique de confidentialité', () {}),
                    _buildLegalLink('Conditions d\'utilisation', () {}),
                    _buildLegalLink('Mentions légales', () {}),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),

            // Version de l'app
            Center(
              child: Text(
                'Version 1.0.0',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFAQItem(Map<String, dynamic> item) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ExpansionTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: item['color'].withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(item['icon'], color: item['color']),
        ),
        title: Text(
          item['question'],
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Text(
              item['answer'],
              style: GoogleFonts.poppins(
                fontSize: 13,
                color: Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactOption(Map<String, dynamic> option) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: option['color'].withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(option['icon'], color: option['color']),
        ),
        title: Text(
          option['title'],
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          option['subtitle'],
          style: GoogleFonts.poppins(fontSize: 12),
        ),
        trailing: Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => _launchUrl(option['action']),
      ),
    );
  }

  Widget _buildLegalLink(String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Row(
            children: [
              Icon(Icons.description, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 13,
                  color: Colors.grey[700],
                ),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_ios, size: 12, color: Colors.grey[600]),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Impossible d\'ouvrir le lien')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }
} 