import 'package:flutter/material.dart';
import '../main.dart'; // Доступ к базе треков (tracks)

class MyTracksScreen extends StatelessWidget {
  final Set<String> likedIds;
  final Function(String) onLikeToggle;
  final Function(int, List<Track>) onTrackSelect;

  const MyTracksScreen({
    super.key,
    required this.likedIds,
    required this.onLikeToggle,
    required this.onTrackSelect,
  });

  @override
  Widget build(BuildContext context) {
    final list = tracks.where((t) => likedIds.contains(t.id)).toList();
    if (list.isEmpty) {
      return Center(child: Text("Нет сохраненных треков 🕊️", style: Theme.of(context).textTheme.bodyLarge));
    }
    return ListView.builder(
      padding: const EdgeInsets.only(top: 10, bottom: 90),
      itemCount: list.length,
      itemBuilder: (_, i) {
        final t = list[i];
        return ListTile(
          leading: ClipRRect(
            borderRadius: BorderRadius.circular(8), 
            child: Image.network(t.coverUrl, width: 50, height: 50, fit: BoxFit.cover)
          ),
          title: Text(t.title, style: Theme.of(context).textTheme.bodyLarge),
          subtitle: Text(t.artist, style: Theme.of(context).textTheme.bodyMedium),
          trailing: IconButton(
            icon: Icon(Icons.favorite, color: Theme.of(context).primaryColor),
            onPressed: () => onLikeToggle(t.id),
          ),
          onTap: () {
            onTrackSelect(i, list);
          },
        );
      },
    );
  }
}