import 'package:flutter/material.dart';
import '../main.dart'; // Доступ к базе треков (tracks)

class ExploreTab extends StatefulWidget {
  final String filter;
  final Set<String> likedIds;
  final Function(Track) onTrackSelect;
  final Function(String) onLikeToggle;

  const ExploreTab({super.key, required this.filter, required this.likedIds, required this.onTrackSelect, required this.onLikeToggle});

  @override
  State<ExploreTab> createState() => _ExploreTabState();
}

class _ExploreTabState extends State<ExploreTab> {
  final PageController _pageCtrl = PageController(viewportFraction: 0.9);
  
  final banners = [
    {"title": "Христианские Хиты", "sub": "Лучшее за месяц", "c1": 0xFF1976D2, "c2": 0xFF0D47A1},
    {"title": "Утро с Богом", "sub": "Плейлист для молитвы", "c1": 0xFFD6A848, "c2": 0xFF8D6E2E},
    {"title": "Молодежное", "sub": "Энергия и вера", "c1": 0xFFE53935, "c2": 0xFFB71C1C},
  ];

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.only(bottom: 90),
      children: [
        if (widget.filter != "Все")
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text("Раздел: ${widget.filter}", style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Theme.of(context).primaryColor)),
          ),
          
        // БАННЕРЫ
        SizedBox(
          height: 180,
          child: PageView.builder(
            controller: _pageCtrl,
            itemCount: banners.length,
            itemBuilder: (ctx, i) {
              final b = banners[i];
              return Container(
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: LinearGradient(colors: [Color(b["c1"] as int), Color(b["c2"] as int)]),
                ),
                padding: const EdgeInsets.all(20),
                alignment: Alignment.bottomLeft,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(b["title"] as String, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                    Text(b["sub"] as String, style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              );
            },
          ),
        ),
        
        const SizedBox(height: 30),
        _buildSectionTitle("Слушают сейчас"),
        _buildHorizontalList(),

        const SizedBox(height: 20),
        _buildSectionTitle("Категории"),
        _buildCategories(),
      ],
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 20)),
    );
  }

  Widget _buildHorizontalList() {
    return SizedBox(
      height: 220,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        itemCount: (tracks.length / 3).ceil(),
        itemBuilder: (ctx, chunkIdx) {
          return SizedBox(
            width: MediaQuery.of(context).size.width * 0.85,
            child: Column(
              children: List.generate(3, (innerIdx) {
                int trackIdx = (chunkIdx * 3) + innerIdx;
                if (trackIdx >= tracks.length) return const SizedBox.shrink();
                final t = tracks[trackIdx];
                return ListTile(
                  leading: ClipRRect(borderRadius: BorderRadius.circular(6), child: Image.network(t.coverUrl, width: 45, height: 45, fit: BoxFit.cover)),
                  title: Text(t.title, style: Theme.of(context).textTheme.bodyLarge, overflow: TextOverflow.ellipsis),
                  subtitle: Text(t.artist, style: Theme.of(context).textTheme.bodyMedium),
                  trailing: IconButton(
                    icon: Icon(widget.likedIds.contains(t.id) ? Icons.favorite : Icons.favorite_border, 
                      color: widget.likedIds.contains(t.id) ? Theme.of(context).primaryColor : Colors.grey),
                    onPressed: () => widget.onLikeToggle(t.id),
                  ),
                  onTap: () => widget.onTrackSelect(t),
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategories() {
    final cats = [
      {"n": "Прославление", "img": "https://picsum.photos/seed/cat1/200"},
      {"n": "Акустика", "img": "https://picsum.photos/seed/cat2/200"},
      {"n": "Подкасты", "img": "https://picsum.photos/seed/cat3/200"},
      {"n": "Слово", "img": "https://picsum.photos/seed/cat4/200"},
    ];
    return SizedBox(
      height: 140,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        itemCount: cats.length,
        itemBuilder: (ctx, i) {
          return Container(
            width: 110,
            margin: const EdgeInsets.symmetric(horizontal: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(cats[i]["img"]!, width: 110, height: 110, fit: BoxFit.cover)),
                const SizedBox(height: 6),
                Text(cats[i]["n"]!, style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 13), maxLines: 1),
              ],
            ),
          );
        },
      ),
    );
  }
}