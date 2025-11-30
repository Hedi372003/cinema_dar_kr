import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../globals.dart';

// --- COULEURS THÈME SOMBRE (identiques au HomeUserPage)
const Color _primaryColorDark = Color(0xFFBB86FC);
const Color _backgroundColorDark = Color(0xFF121212);
const Color _cardColorDark = Color(0xFF1E1E1E);
const Color _onPrimaryColor = Colors.white;

class AddFilmPage extends StatefulWidget {
  const AddFilmPage({Key? key}) : super(key: key);

  @override
  _AddFilmPageState createState() => _AddFilmPageState();
}

class _AddFilmPageState extends State<AddFilmPage> {
  final TextEditingController titreCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();
  final TextEditingController prixCtrl = TextEditingController();

  File? selectedImage;
  Uint8List? selectedImageWeb;
  String? selectedImageName;
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  // -------- Sélection Image ----------
  Future<void> pickImage() async {
    final pickedFile = await _picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (kIsWeb) {
        final bytes = await pickedFile.readAsBytes();
        setState(() {
          selectedImageWeb = bytes;
          selectedImageName = pickedFile.name;
          selectedImage = null;
        });
      } else {
        setState(() {
          selectedImage = File(pickedFile.path);
          selectedImageWeb = null;
        });
      }
    }
  }

  // -------- Prévisualisation Image ----------
  Widget _buildImagePreview() {
    if (kIsWeb && selectedImageWeb != null) {
      return Image.memory(selectedImageWeb!, fit: BoxFit.cover);
    } else if (selectedImage != null) {
      return Image.file(selectedImage!, fit: BoxFit.cover);
    } else {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.add_photo_alternate, size: 40, color: Colors.grey),
            SizedBox(height: 8),
            Text(
              "Sélectionner une image",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      );
    }
  }

  // -------- Ajouter le film ----------
  Future<void> addFilm() async {
    if (titreCtrl.text.isEmpty ||
        descCtrl.text.isEmpty ||
        prixCtrl.text.isEmpty ||
        (selectedImage == null && selectedImageWeb == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Veuillez remplir tous les champs")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      var request = http.MultipartRequest(
        "POST",
        Uri.parse("$baseUrl/add_film.php"),
      );

      request.fields["titre"] = titreCtrl.text;
      request.fields["description"] = descCtrl.text;
      request.fields["prix"] = prixCtrl.text;

      if (kIsWeb && selectedImageWeb != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            "image",
            selectedImageWeb!,
            filename: selectedImageName,
          ),
        );
      } else if (selectedImage != null) {
        request.files.add(
          await http.MultipartFile.fromPath("image", selectedImage!.path),
        );
      }

      var response = await request.send();
      var jsonResponse = jsonDecode(await response.stream.bytesToString());

      if (jsonResponse['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("✅ ${jsonResponse['message']}"),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("❌ ${jsonResponse['message']}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e"), backgroundColor: Colors.red),
      );
    }

    setState(() => _isLoading = false);
  }

  // -------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColorDark,
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "🎬 Ajouter un film",
          style: TextStyle(color: _onPrimaryColor),
        ),
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ------- Champ Titre -------
              _styledField(
                controller: titreCtrl,
                label: "Titre du film",
                icon: Icons.movie_creation,
              ),
              const SizedBox(height: 18),

              // ------- Champ Description -------
              _styledField(
                controller: descCtrl,
                label: "Description",
                icon: Icons.description,
                maxLines: 3,
              ),
              const SizedBox(height: 18),

              // ------- Champ Prix -------
              _styledField(
                controller: prixCtrl,
                label: "Prix (DT)",
                icon: Icons.monetization_on,
                isNumber: true,
              ),
              const SizedBox(height: 25),

              // ------- Conteneur Image -------
              GestureDetector(
                onTap: _isLoading ? null : pickImage,
                child: Container(
                  height: 180,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: _cardColorDark,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _primaryColorDark, width: 2),
                  ),
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: _buildImagePreview(),
                        ),
                ),
              ),
              const SizedBox(height: 30),

              // ------- Bouton Ajouter -------
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : addFilm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColorDark,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(
                          color: Colors.black,
                          strokeWidth: 2,
                        )
                      : const Text(
                          "Ajouter le film",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------- Input modernisé (style dark mode) ----------
  Widget _styledField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    bool isNumber = false,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: _onPrimaryColor),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.grey.shade400),
        prefixIcon: Icon(icon, color: _primaryColorDark),
        filled: true,
        fillColor: _cardColorDark,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: _primaryColorDark),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.grey.shade700),
          borderRadius: BorderRadius.circular(12),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: const BorderSide(color: _primaryColorDark, width: 2),
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}
