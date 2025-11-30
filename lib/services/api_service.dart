import 'dart:convert';
import 'package:http/http.dart' as http;
import '../globals.dart';

class ApiService {
  // -------------------------------------------------------
  // INSCRIPTION
  // -------------------------------------------------------
  static Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/register.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name, "email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data;
    } else {
      throw Exception("Erreur HTTP ${response.statusCode}: ${response.body}");
    }
  }

  // -------------------------------------------------------
  // LOGIN
  // -------------------------------------------------------
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/login.php"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      // ✅ Assurer que 'role' existe dans la réponse
      if (data["success"] == true && data.containsKey("role")) {
        return {
          "success": true,
          "role": data["role"], // rôle de l'utilisateur/admin
          "user": data["user"], // informations utilisateur
          "message": data["message"] ?? "Connexion réussie",
        };
      } else {
        return {
          "success": false,
          "message": data["message"] ?? "Connexion échouée",
        };
      }
    } else {
      throw Exception("Erreur HTTP ${response.statusCode}: ${response.body}");
    }
  }

  // -------------------------------------------------------
  // GET FILMS
  // -------------------------------------------------------
  static Future<List<dynamic>> getFilms() async {
    try {
      final response = await http.get(Uri.parse("$baseUrl/get_films.php"));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data["success"] == true) {
          return data["films"];
        } else {
          throw Exception("Erreur API: ${data["message"]}");
        }
      } else {
        throw Exception("Erreur HTTP ${response.statusCode}");
      }
    } catch (e) {
      print("Erreur lors du chargement des films: $e");
      rethrow;
    }
  }

  // -------------------------------------------------------
  // ADD FILM
  // -------------------------------------------------------
  static Future<Map<String, dynamic>> addFilm(
    String titre,
    String description,
    String prix,
    String imageBase64,
  ) async {
    final response = await http.post(
      Uri.parse("$baseUrl/add_film.php"),
      body: {
        "titre": titre,
        "description": description,
        "prix": prix,
        "image": imageBase64,
      },
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    } else {
      throw Exception("Erreur HTTP ${response.statusCode}");
    }
  }
}
