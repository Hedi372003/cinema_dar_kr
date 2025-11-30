import 'package:flutter/material.dart';
import '../../globals.dart';

// --- Couleurs du Dark Mode utilisées dans HomeUserPage ---
const Color _primaryColorDark = Color(0xFFBB86FC); // Violet clair
const Color _backgroundColorDark = Color(0xFF121212); // Noir profond
const Color _cardColorDark = Color(0xFF1E1E1E); // Cartes sombres
const Color _onPrimaryColor = Colors.white; // Texte blanc

class BuyTicketPage extends StatelessWidget {
  final Map film;
  const BuyTicketPage({Key? key, required this.film}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColorDark,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 6,
        centerTitle: true,
        title: Text(
          film['titre'] ?? "Film",
          style: const TextStyle(color: _onPrimaryColor),
        ),
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---- IMAGE ----
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.5),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: film['image'] != null && film['image'] != ""
                    ? Image.network(
                        "$baseUrl/images/${film['image']}",
                        height: 260,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stack) => _placeholder(),
                      )
                    : _placeholder(),
              ),
            ),

            const SizedBox(height: 25),

            // ---- TITRE ----
            Text(
              film['titre'] ?? "",
              style: const TextStyle(
                color: _primaryColorDark,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            // ---- DESCRIPTION ----
            Text(
              film['description'] ?? "Aucune description disponible.",
              style: TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Colors.grey.shade400,
              ),
            ),

            const SizedBox(height: 25),

            // ---- PRIX ----
            Container(
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
              decoration: BoxDecoration(
                color: _primaryColorDark.withOpacity(0.2),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                "🎟 Prix : ${film['prix']} DT",
                style: const TextStyle(
                  color: _primaryColorDark,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            const SizedBox(height: 35),

            // ---- BOUTON ACHETER ----
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _primaryColorDark,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      backgroundColor: Colors.black,
                      content: Text(
                        "🎉 Ticket acheté avec succès !",
                        style: TextStyle(color: _primaryColorDark),
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Acheter un ticket",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Image placeholder sombre ---
  Widget _placeholder() {
    return Container(
      height: 260,
      width: double.infinity,
      color: Colors.grey.shade900,
      child: const Center(
        child: Icon(Icons.movie, size: 80, color: _primaryColorDark),
      ),
    );
  }
}
