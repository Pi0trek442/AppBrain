import 'package:flutter/material.dart';
import '../data/catalog.dart';
import '../models/memory_models.dart';
import '../services/storage_service.dart';
import 'rules_screen.dart';

class CategoryScreen extends StatefulWidget {
  final MemoryCategory category;
  const CategoryScreen({super.key, required this.category});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final Map<String, GameStats> _stats = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final games = getGamesForCategory(widget.category.id);
    for (final g in games) {
      _stats[g.id] = await StorageService.loadStats(g.id);
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final games = getGamesForCategory(widget.category.id);
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.title)),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: games.length,
        itemBuilder: (ctx, i) {
          final g = games[i];
          final st = _stats[g.id] ?? const GameStats();
          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: ListTile(
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              leading: CircleAvatar(
                backgroundColor: widget.category.color.withValues(alpha: 0.2),
                child: Icon(g.icon, color: widget.category.color),
              ),
              title: Text(g.title,
                  style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(g.subtitle),
                  const SizedBox(height: 6),
                  Text(
                    'Meilleur : ${st.bestScore} ${g.scoreUnit} • ${st.plays} parties',
                    style: TextStyle(
                        color: widget.category.color,
                        fontSize: 12,
                        fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => RulesScreen(
                      game: g,
                      color: widget.category.color,
                    ),
                  ),
                );
                _load();
              },
            ),
          );
        },
      ),
    );
  }
}
