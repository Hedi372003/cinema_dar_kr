import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'globals.dart'; // IMPORTANT : contient baseUrl
import 'screens/buy_ticket_page.dart'; // Page pour acheter un ticket
import 'screens/auth/login.dart'; // Page login

// --- COULEURS THÈME SOMBRE ---
const Color _primaryColorDark = Color(
  0xFFBB86FC,
); // Couleur principale pour le Dark Mode (Purple clair)
const Color _backgroundColorDark = Color(
  0xFF121212,
); // Arrière-plan très sombre (presque noir)
const Color _cardColorDark = Color(0xFF1E1E1E); // Couleur des cartes
const Color _onPrimaryColor =
    Colors.white; // Couleur du texte sur les éléments primaires

class HomeUserPage extends StatefulWidget {
  const HomeUserPage({Key? key}) : super(key: key);

  @override
  _HomeUserPageState createState() => _HomeUserPageState();
}

class _HomeUserPageState extends State<HomeUserPage> {
  List films = [];
  bool _isLoading = true;
  bool _hasError = false;
  int _selectedIndex = 0; // 0 = Accueil, 1 = Paramètres, 2 = Déconnexion

  @override
  void initState() {
    super.initState();
    fetchFilms();
  }

  Future<void> fetchFilms() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      final response = await http
          .get(Uri.parse("$baseUrl/get_films.php"))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          films = data['films'] ?? [];
        });
      } else {
        throw Exception("Erreur serveur : ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        _hasError = true;
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Widget pour l'image de substitution (Placeholder)
  Widget _placeholderImage({double height = 250}) {
    return Container(
      height: height,
      width: double.infinity,
      color: Colors.grey.shade800, // Couleur sombre pour le placeholder
      child: const Center(
        child: Icon(
          Icons.movie_rounded,
          size: 80,
          color: _primaryColorDark, // Utilisation de la couleur primaire claire
        ),
      ),
    );
  }

  // Bouton de la barre latérale (Sidebar Button)
  Widget _sidebarButton(
    IconData icon,
    String title,
    int index,
    VoidCallback onTap,
  ) {
    final bool isSelected = _selectedIndex == index;
    return GestureDetector(
      onTap: () {
        if (index == 2) {
          // Déconnexion
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => LoginPage()),
            (route) => false,
          );
        } else {
          setState(() {
            _selectedIndex = index;
          });
        }
        onTap();
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          // Couleur de sélection ajustée pour le Dark Mode
          color: isSelected
              ? _primaryColorDark.withOpacity(0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? _primaryColorDark : _onPrimaryColor,
            ), // Icône en blanc ou primaire
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: isSelected
                      ? _primaryColorDark
                      : _onPrimaryColor, // Texte en blanc ou primaire
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Barre latérale (Sidebar)
  Widget _buildSidebar() {
    return Container(
      width: 250,
      color:
          _cardColorDark, // Utilisation d'une couleur plus sombre pour la barre latérale
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 16.0, bottom: 20),
            child: Text(
              "🎬 CineApp",
              style: TextStyle(
                color: _primaryColorDark,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _sidebarButton(Icons.home_filled, "Accueil", 0, () {}),
          _sidebarButton(Icons.settings, "Paramètres", 1, () {}),
          const Spacer(),
          _sidebarButton(Icons.logout, "Déconnexion", 2, () {}),
        ],
      ),
    );
  }

  // ---------------- Contenu Accueil ----------------
  Widget _buildHomeContent() {
    if (_isLoading)
      return Center(child: CircularProgressIndicator(color: _primaryColorDark));
    if (_hasError)
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 80, color: Colors.redAccent),
            const SizedBox(height: 16),
            const Text(
              "Erreur de chargement",
              style: TextStyle(color: _onPrimaryColor, fontSize: 16),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: fetchFilms,
              child: const Text("Réessayer"),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColorDark,
                foregroundColor:
                    Colors.black, // Texte noir sur bouton primaire clair
              ),
            ),
          ],
        ),
      );
    if (films.isEmpty)
      return const Center(
        child: Text(
          "Aucun film disponible",
          style: TextStyle(color: Colors.grey, fontSize: 18),
        ),
      );

    // Utilisation de ListView pour une présentation en colonne pour une meilleure adaptation mobile/tablette
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: films.length,
      itemBuilder: (context, index) {
        final film = films[index];
        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => BuyTicketPage(film: film)),
            );
          },
          child: Card(
            color: _cardColorDark, // Couleur de carte sombre
            margin: const EdgeInsets.only(bottom: 20),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 8,
            child: Column(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(
                      16,
                    ), // Ajusté à 16 pour correspondre à la Card
                  ),
                  child: film['image'] != null && film['image'] != ""
                      ? Image.network(
                          "$baseUrl/images/${film['image']}",
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (c, e, s) =>
                              _placeholderImage(height: 250),
                        )
                      : _placeholderImage(height: 250),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        film['titre'] ?? "Titre inconnu",
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color:
                              _primaryColorDark, // Titre en couleur primaire claire
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        film['description'] ?? "Description non disponible.",
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade400,
                        ), // Description en gris clair
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  _primaryColorDark, // Prix en couleur primaire claire
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              "${film['prix'] ?? 'N/A'} DT",
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ), // Texte noir pour meilleur contraste
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------- Contenu Paramètres ----------------
  Widget _buildSettingsContent() {
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "⚙️ Paramètres",
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: _primaryColorDark,
            ),
          ),
          const Divider(color: Colors.grey, height: 30),
          _settingDetail("Nom d'utilisateur", "Abdelhedi Saidi"),
          _settingDetail("Email", "test@mail.com"),
          _settingDetail("Version de l'app", "1.0.0"),
        ],
      ),
    );
  }

  Widget _settingDetail(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: _onPrimaryColor,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(fontSize: 16, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeContent();
      case 1:
        return _buildSettingsContent();
      default:
        return const Center(
          child: Text(
            "Déconnexion...",
            style: TextStyle(color: _onPrimaryColor),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColorDark, // <-- Fond en noir
      body: Row(
        children: [
          _buildSidebar(),
          Expanded(
            child: Scaffold(
              backgroundColor:
                  _backgroundColorDark, // Fond du contenu principal
              appBar: AppBar(
                title: const Text(
                  "🎬 Films disponibles",
                  style: TextStyle(
                    color: _onPrimaryColor,
                  ), // Texte de l'App Bar en blanc
                ),
                backgroundColor: Colors.black, // App Bar en noir pur
                centerTitle: true,
                actions: [
                  if (_selectedIndex == 0)
                    IconButton(
                      icon: const Icon(
                        Icons.refresh,
                        color: _onPrimaryColor,
                      ), // Icône en blanc
                      onPressed: fetchFilms,
                    ),
                ],
              ),
              body: _buildContent(),
            ),
          ),
        ],
      ),
    );
  }
}
