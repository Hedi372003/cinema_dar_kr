import 'package:flutter/material.dart';

class FilmCard extends StatelessWidget {
  final Map<String, String> film;

  FilmCard({required this.film});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(10),
      child: ListTile(
        leading: Image.network(film['image']!, width: 60, fit: BoxFit.cover),
        title: Text(
          film['title']!,
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(film['genre']!),
      ),
    );
  }
}
