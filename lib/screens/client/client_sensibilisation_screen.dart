import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../constants/app_constants.dart';
import '../../services/notification_service.dart';

class ClientSensibilisationScreen extends StatefulWidget {
  const ClientSensibilisationScreen({Key? key}) : super(key: key);

  @override
  State<ClientSensibilisationScreen> createState() => _ClientSensibilisationScreenState();
}

class _ClientSensibilisationScreenState extends State<ClientSensibilisationScreen> {
  int _currentTipIndex = 0;
  int _score = 0;
  bool _quizCompleted = false;

  final List<Map<String, dynamic>> _tips = [
    {
      'title': 'Trier ses déchets',
      'content': 'Le tri sélectif permet de recycler jusqu\'à 80% des déchets ménagers. Chaque geste compte !',
      'icon': Icons.recycling,
      'color': Colors.green,
      'category': 'Tri',
    },
    {
      'title': 'Réduire les emballages',
      'content': 'Privilégiez les produits avec moins d\'emballages et utilisez des sacs réutilisables.',
      'icon': Icons.shopping_bag,
      'color': Colors.blue,
      'category': 'Réduction',
    },
    {
      'title': 'Composter les déchets organiques',
      'content': 'Les déchets organiques représentent 30% de nos poubelles. Le compostage les transforme en engrais naturel.',
      'icon': Icons.eco,
      'color': Colors.brown,
      'category': 'Compostage',
    },
    {
      'title': 'Donner une seconde vie',
      'content': 'Avant de jeter, pensez à donner ou vendre vos objets encore utilisables.',
      'icon': Icons.favorite,
      'color': Colors.red,
      'category': 'Réemploi',
    },
    {
      'title': 'Utiliser les points de collecte',
      'content': 'Les points de collecte spécialisés permettent un meilleur recyclage. Consultez la carte pour les localiser.',
      'icon': Icons.location_on,
      'color': Colors.orange,
      'category': 'Collecte',
    },
  ];

  final List<Map<String, dynamic>> _quiz = [
    {
      'question': 'Quel pourcentage de déchets peut-on recycler grâce au tri sélectif ?',
      'options': ['40%', '60%', '80%', '100%'],
      'correct': 2,
      'explanation': 'Le tri sélectif permet de recycler jusqu\'à 80% des déchets ménagers.',
    },
    {
      'question': 'Que faire des déchets organiques ?',
      'options': ['Les jeter dans la poubelle normale', 'Les composter', 'Les brûler', 'Les enterrer'],
      'correct': 1,
      'explanation': 'Le compostage transforme les déchets organiques en engrais naturel.',
    },
    {
      'question': 'Quel est le meilleur moyen de réduire ses déchets ?',
      'options': ['Acheter plus de produits', 'Réduire les emballages', 'Jeter plus souvent', 'Utiliser plus de sacs plastiques'],
      'correct': 1,
      'explanation': 'Réduire les emballages à la source est la meilleure solution.',
    },
    {
      'question': 'Que faire d\'un objet encore utilisable ?',
      'options': ['Le jeter directement', 'Le donner ou le vendre', 'Le casser', 'L\'oublier'],
      'correct': 1,
      'explanation': 'Donner une seconde vie aux objets réduit les déchets.',
    },
    {
      'question': 'Pourquoi utiliser les points de collecte spécialisés ?',
      'options': ['C\'est plus cher', 'C\'est plus loin', 'Meilleur recyclage', 'C\'est obligatoire'],
      'correct': 2,
      'explanation': 'Les points de collecte spécialisés permettent un meilleur recyclage.',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sensibilisation', style: GoogleFonts.poppins()),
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
                    Icon(Icons.eco, size: 48, color: Colors.white),
                    const SizedBox(height: 12),
                    Text(
                      'Éducation Environnementale',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Découvrez les bonnes pratiques pour un environnement plus propre',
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

            // Conseils du jour
            Text(
              'Conseil du jour',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildTipCard(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: _currentTipIndex > 0 ? () {
                    setState(() {
                      _currentTipIndex--;
                    });
                  } : null,
                  icon: Icon(Icons.arrow_back_ios),
                ),
                Text(
                  '${_currentTipIndex + 1} / ${_tips.length}',
                  style: GoogleFonts.poppins(fontSize: 14),
                ),
                IconButton(
                  onPressed: _currentTipIndex < _tips.length - 1 ? () {
                    setState(() {
                      _currentTipIndex++;
                    });
                  } : null,
                  icon: Icon(Icons.arrow_forward_ios),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Quiz interactif
            Text(
              'Quiz Environnemental',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildQuizSection(),
            const SizedBox(height: 32),

            // Campagnes en cours
            Text(
              'Campagnes en cours',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            _buildCampaignsSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard() {
    final tip = _tips[_currentTipIndex];
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: tip['color'].withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(tip['icon'], size: 32, color: tip['color']),
            ),
            const SizedBox(height: 16),
            Text(
              tip['title'],
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: tip['color'].withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                tip['category'],
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: tip['color'],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              tip['content'],
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[700],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuizSection() {
    if (_quizCompleted) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              Icon(
                _score >= 4 ? Icons.emoji_events : Icons.school,
                size: 48,
                color: _score >= 4 ? Colors.amber : Colors.blue,
              ),
              const SizedBox(height: 16),
              Text(
                _score >= 4 ? 'Félicitations !' : 'Bien joué !',
                style: GoogleFonts.poppins(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Votre score : $_score/${_quiz.length}',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _quizCompleted = false;
                    _score = 0;
                  });
                },
                child: Text('Recommencer'),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              'Question ${_score + 1}/${_quiz.length}',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              _quiz[_score]['question'],
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 20),
            ...List.generate(
              _quiz[_score]['options'].length,
              (index) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: ElevatedButton(
                  onPressed: () => _answerQuiz(index),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black87,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    _quiz[_score]['options'][index],
                    style: GoogleFonts.poppins(fontSize: 14),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCampaignsSection() {
    final campaigns = <Map<String, dynamic>>[
      {
        'title': 'Semaine du tri',
        'description': 'Participez à notre semaine de sensibilisation au tri sélectif',
        'icon': Icons.calendar_today,
        'color': Colors.green,
        'active': true,
      },
      {
        'title': 'Challenge zéro déchet',
        'description': 'Relevez le défi de réduire vos déchets de 50% en un mois',
        'icon': Icons.trending_up,
        'color': Colors.blue,
        'active': true,
      },
      {
        'title': 'Compostage collectif',
        'description': 'Rejoignez notre programme de compostage collectif',
        'icon': Icons.eco,
        'color': Colors.brown,
        'active': false,
      },
    ];

    return Column(
      children: campaigns.map((campaign) => Card(
        elevation: 2,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: campaign['color'].withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(campaign['icon'] as IconData, color: campaign['color'] as Color),
          ),
                      title: Text(
              campaign['title'] as String,
              style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
            ),
            subtitle: Text(
              campaign['description'] as String,
              style: GoogleFonts.poppins(fontSize: 12),
            ),
          trailing: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: (campaign['active'] as bool) ? Colors.green : Colors.grey,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              (campaign['active'] as bool) ? 'Actif' : 'Bientôt',
              style: GoogleFonts.poppins(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          onTap: (campaign['active'] as bool) ? () {
            // Action pour rejoindre la campagne
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Vous avez rejoint la campagne "${campaign['title'] as String}"')),
            );
          } : null,
        ),
      )).toList(),
    );
  }

  void _answerQuiz(int selectedAnswer) {
    final question = _quiz[_score];
    final isCorrect = selectedAnswer == question['correct'];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          isCorrect ? 'Correct !' : 'Incorrect',
          style: GoogleFonts.poppins(
            color: isCorrect ? Colors.green : Colors.red,
          ),
        ),
        content: Text(
          question['explanation'],
          style: GoogleFonts.poppins(),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              if (_score < _quiz.length - 1) {
                setState(() {
                  _score++;
                });
              } else {
                setState(() {
                  _quizCompleted = true;
                });
              }
            },
            child: Text('Continuer'),
          ),
        ],
      ),
    );
  }
} 