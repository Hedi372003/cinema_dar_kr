import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'add_film_page.dart';
import 'globals.dart';

// === COULEURS ===
const Color _primaryColorDark = Color(0xFFBB86FC);
const Color _backgroundColorDark = Color(0xFF121212);
const Color _cardColorDark = Color(0xFF1E1E1E);
const Color _onPrimaryColor = Colors.white;

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List films = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = "";
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchFilms();
  }

  Future<void> fetchFilms() async {
    try {
      setState(() => _isLoading = true);

      final response = await http
          .get(Uri.parse("$baseUrl/get_films.php"))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() => films = data["films"] ?? []);
      } else {
        throw Exception("Erreur serveur: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _errorMessage = e.toString();
      });
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ------------------- SIDEBAR BUTTON -------------------
  Widget _sidebarButton(IconData icon, String title, int index) {
    bool selected = _selectedIndex == index;

    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 14),
        decoration: BoxDecoration(
          color: selected
              ? _primaryColorDark.withOpacity(0.25)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? _primaryColorDark : Colors.white),
            const SizedBox(width: 14),
            Text(
              title,
              style: TextStyle(
                color: selected ? _primaryColorDark : Colors.white,
                fontSize: 16,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ------------------- SIDEBAR -------------------
  Widget _buildSidebar() {
    return Container(
      width: 230,
      color: _cardColorDark,
      padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // TITRE
          Padding(
            padding: const EdgeInsets.only(left: 10, bottom: 20),
            child: Text(
              "🎬 Admin Panel",
              style: TextStyle(
                color: _primaryColorDark,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          _sidebarButton(Icons.home, "Accueil", 0),
          _sidebarButton(Icons.settings, "Paramètres", 1),
          const Spacer(),
          _sidebarButton(Icons.logout, "Déconnexion", 2),
        ],
      ),
    );
  }

  // ---------------- IMAGE DE REMPLACEMENT ----------------
  Widget _placeholderImage() {
    return Container(
      color: Colors.grey.shade800,
      child: const Center(
        child: Icon(Icons.movie_rounded, size: 60, color: _primaryColorDark),
      ),
    );
  }

  // ------------------- ACCUEIL -------------------
  Widget _buildHomeContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _primaryColorDark),
      );
    }

    if (_hasError) {
      return Center(
        child: Column(
          children: [
            const Icon(Icons.error, color: Colors.red, size: 80),
            const SizedBox(height: 12),
            Text(_errorMessage, style: const TextStyle(color: Colors.white70)),
          ],
        ),
      );
    }

    if (films.isEmpty) {
      return const Center(
        child: Text(
          "Aucun film disponible",
          style: TextStyle(color: Colors.grey, fontSize: 18),
        ),
      );
    }

    return GridView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: films.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 18,
        mainAxisSpacing: 18,
        childAspectRatio: 0.65,
      ),
      itemBuilder: (context, index) {
        final film = films[index];

        return Card(
          color: _cardColorDark,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          elevation: 8,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 6,
                child: film['image'] != null && film['image'] != ""
                    ? Image.network(
                        "$baseUrl/images/${film['image']}",
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => _placeholderImage(),
                      )
                    : _placeholderImage(),
              ),

              Expanded(
                flex: 3,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  color: Colors.black,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        film["titre"],
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),

                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: _primaryColorDark,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              "${film['prix']} DT",
                              style: const TextStyle(
                                color: Colors.black,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _confirmDelete(film["id"]),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------- CONFIRMATION SUPPRESSION ----------------
  void _confirmDelete(int id) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: _cardColorDark,
        title: Text("Supprimer ?", style: TextStyle(color: _primaryColorDark)),
        content: const Text(
          "Voulez-vous supprimer ce film ?",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          TextButton(
            child: const Text("Annuler", style: TextStyle(color: Colors.grey)),
            onPressed: () => Navigator.pop(context),
          ),
          TextButton(
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
            onPressed: () {
              deleteFilm(id);
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  // ---------------- SUPPRESSION FILM ----------------
  Future<void> deleteFilm(int id) async {
    final response = await http.post(
      Uri.parse("$baseUrl/delete_film.php"),
      body: {"id": id.toString()},
    );
    final data = jsonDecode(response.body);

    if (data["success"] == true) {
      setState(() => films.removeWhere((x) => x["id"] == id));
    }
  }

  // ------------------- PARAMÈTRES -------------------

  Widget _settingDetail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Text(
            "$label : ",
            style: const TextStyle(color: Colors.white70, fontSize: 18),
          ),
          Text(
            value,
            style: const TextStyle(
              color: _primaryColorDark,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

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
          _settingDetail("Email", "hedi@mail.com"),
          _settingDetail("Version de l'app", "1.0.0"),
        ],
      ),
    );
  }

  // ------------------- BUILD -------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColorDark,
      body: Row(
        children: [
          _buildSidebar(),

          Expanded(
            child: Scaffold(
              backgroundColor: _backgroundColorDark,

              appBar: AppBar(
                backgroundColor: _backgroundColorDark,
                elevation: 2,
                title: Text(
                  _selectedIndex == 0 ? "🎬 Films du jour" : "⚙️ Paramètres",
                  style: const TextStyle(color: Colors.white),
                ),
                centerTitle: true,
              ),

              floatingActionButton: _selectedIndex == 0
                  ? FloatingActionButton(
                      backgroundColor: _primaryColorDark,
                      child: const Icon(Icons.add, color: Colors.black),
                      onPressed: () async {
                        final result = await Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const AddFilmPage(),
                          ),
                        );
                        if (result == true) fetchFilms();
                      },
                    )
                  : null,

              body: _selectedIndex == 0
                  ? _buildHomeContent()
                  : _buildSettingsContent(),
            ),
          ),
        ],
      ),
    );
  }
}
