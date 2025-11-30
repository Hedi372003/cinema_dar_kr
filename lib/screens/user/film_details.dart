import 'package:flutter/material.dart';

class FilmDetailsPage extends StatelessWidget {
  final Map<String, String> film;

  FilmDetailsPage({required this.film});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(film['title']!)),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(film['image']!, height: 200, fit: BoxFit.cover),
            SizedBox(height: 20),
            Text(
              film['title']!,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 10),
            Text("Genre : ${film['genre']}", style: TextStyle(fontSize: 18)),
            SizedBox(height: 30),
            Center(
              child: ElevatedButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Ticket acheté avec succès !")),
                  );
                },
                child: Text("Acheter un ticket"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
