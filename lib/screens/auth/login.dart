import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../home_page.dart';
import '../../home_user_page.dart';
import 'register.dart';

// --- Couleurs du Dark Mode (comme HomeUserPage) ---
const Color _primaryColorDark = Color(0xFFBB86FC); // Violet clair
const Color _backgroundColorDark = Color(0xFF121212); // Noir profond
const Color _cardColorDark = Color(0xFF1E1E1E); // Gris foncé
const Color _onPrimaryColor = Colors.white;

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final response = await ApiService.login(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      if (response['success'] == true) {
        String role = response['role'];

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Connexion réussie ! Bienvenue (${role.toUpperCase()})",
            ),
          ),
        );

        if (role == "admin") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomePage()),
          );
        } else if (role == "user") {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => HomeUserPage()),
          );
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response['message'] ?? "Connexion échouée")),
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
          width: 420,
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
                  "🎬 Connexion - Cinema Dar KR",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: _primaryColorDark,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),

                // Email
                TextFormField(
                  controller: _emailController,
                  style: const TextStyle(color: _onPrimaryColor),
                  decoration: _inputStyle("Email"),
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return "Entrez votre email";
                    if (!RegExp(r'^[^@]+@[^@]+\.[^@]+').hasMatch(value)) {
                      return "Email invalide";
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // Password
                TextFormField(
                  controller: _passwordController,
                  style: const TextStyle(color: _onPrimaryColor),
                  decoration: _inputStyle("Mot de passe"),
                  obscureText: true,
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return "Entrez votre mot de passe";
                    if (value.length < 6) return "6 caractères minimum";
                    return null;
                  },
                ),

                const SizedBox(height: 30),

                // Button
                _isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: _primaryColorDark,
                        ),
                      )
                    : ElevatedButton(
                        onPressed: _login,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColorDark,
                          foregroundColor: Colors.black,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        child: const Text(
                          "Se connecter",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),

                const SizedBox(height: 20),

                // Register
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => RegisterPage()),
                  ),
                  child: const Text(
                    "Créer un compte",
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
}
