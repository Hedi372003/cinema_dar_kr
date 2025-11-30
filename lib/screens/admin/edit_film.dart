import 'package:flutter/material.dart';

class EditFilmPage extends StatefulWidget {
  final Map<String, String> film;

  EditFilmPage({required this.film});

  @override
  _EditFilmPageState createState() => _EditFilmPageState();
}

class _EditFilmPageState extends State<EditFilmPage> {
  late TextEditingController _titleController;
  late TextEditingController _genreController;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.film['title']);
    _genreController = TextEditingController(text: widget.film['genre']);
  }

  void _updateFilm() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Film modifié avec succès !")));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Modifier le film")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: "Titre du film"),
            ),
            SizedBox(height: 10),
            TextField(
              controller: _genreController,
              decoration: InputDecoration(labelText: "Genre"),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _updateFilm,
              child: Text("Enregistrer les modifications"),
            ),
          ],
        ),
      ),
    );
  }
}
