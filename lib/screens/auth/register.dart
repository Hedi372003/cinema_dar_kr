import 'package:flutter/material.dart';
import '../../services/api_service.dart';

// --- Couleurs du Dark Mode (même style que LoginPage) ---
const Color _primaryColorDark = Color(0xFFBB86FC); // Violet clair
const Color _backgroundColorDark = Color(0xFF121212); // Noir profond
const Color _cardColorDark = Color(0xFF1E1E1E); // Gris foncé
const Color _onPrimaryColor = Colors.white;

class RegisterPage extends StatefulWidget {
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  bool _isLoading = false;

  void _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await ApiService.register(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (response['success'] == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Inscription réussie !")));
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? "Inscription échouée")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Erreur réseau : $e")));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // ---- Input Style ----
  InputDecoration _inputStyle(String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Colors.white70),
      filled: true,
      fillColor: _cardColorDark,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: Colors.white24),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: _primaryColorDark, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColorDark,
      body: Center(
        child: Container(
          margin: const EdgeInsets.all(24),
          padding: const EdgeInsets.all(32),
          width: 450,
          decoration: BoxDecoration(
            color: _cardColorDark,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),

          child: Form(
            key: _formKey,
            child: ListView(
              shrinkWrap: true,
              children: [
                const Text(
                  "📝 Créer un compte",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _primaryColorDark,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 30),

                // --- Nom ---
                TextFormField(
                  controller: _nameController,
                  style: const TextStyle(color: _onPrimaryColor),
                  decoration: _inputStyle("Nom"),
                  validator: (value) => value == null || value.isEmpty
                      ? "Entrez votre nom"
                      : null,
                ),

                const SizedBox(height: 20),

                // --- Email ---
                TextFormField(
                  controller: _emailController,
                  style: const TextStyle(color: _onPrimaryColor),
                  decoration: _inputStyle("Email"),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return "Entrez votre email";
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value))
                      return "Email invalide";
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // --- Mot de passe ---
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  style: const TextStyle(color: _onPrimaryColor),
                  decoration: _inputStyle("Mot de passe"),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return "Entrez un mot de passe";
                    if (value.length < 6) return "6 caractères minimum";
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // --- Confirmation ---
                TextFormField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  style: const TextStyle(color: _onPrimaryColor),
                  decoration: _inputStyle("Confirmer le mot de passe"),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return "Confirmez votre mot de passe";
                    if (value != _passwordController.text)
                      return "Les mots de passe ne correspondent pas";
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                // --- Bouton ---
                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: _primaryColorDark,
                        ),
                      )
                    : ElevatedButton(
                        onPressed: _register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColorDark,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "S'inscrire",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                const SizedBox(height: 15),

                // --- Déjà un compte ? ---
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Déjà un compte ? Se connecter",
                    style: TextStyle(color: _primaryColorDark, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }
}
