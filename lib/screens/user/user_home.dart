import 'package:flutter/material.dart';
import '../../widgets/film_card.dart';
import 'film_details.dart';

class UserHomePage extends StatelessWidget {
  final List<Map<String, String>> films = [
    {
      'title': 'Avatar 2',
      'image': 'https://picsum.photos/200',
      'genre': 'Sci-Fi',
    },
    {'title': 'Joker', 'image': 'https://picsum.photos/201', 'genre': 'Drama'},
    {
      'title': 'Oppenheimer',
      'image': 'https://picsum.photos/202',
      'genre': 'Biopic',
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("🎬 Cinema Dar KR")),
      body: ListView.builder(
        itemCount: films.length,
        itemBuilder: (context, index) {
          final film = films[index];
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FilmDetailsPage(film: film)),
              );
            },
            child: FilmCard(film: film),
          );
        },
      ),
    );
  }
}
