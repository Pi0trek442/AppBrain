import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../data/catalog.dart';
import '../services/storage_service.dart';
import '../services/sound_service.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _totalPlays = 0;

  @override
  void initState() {
    super.initState();
    _loadSummary();
  }

  Future<void> _loadSummary() async {
    int total = 0;
    for (final g in memoryGames) {
      final s = await StorageService.loadStats(g.id);
      total += s.plays;
    }
    if (mounted) setState(() => _totalPlays = total);
  }

  Future<void> _openRedPi() async {
    final uri = Uri.parse('https://redpi.fr/');
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication) && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir https://redpi.fr/')),
      );
    }
  }

  Future<void> _confirmResetAll() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Réinitialiser tous les scores ?'),
        content: const Text(
            'Cette action effacera l\'historique et les meilleurs scores de tous les jeux.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Réinitialiser')),
        ],
      ),
    );
    if (confirm == true) {
      await StorageService.resetAll();
      await _loadSummary();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tous les scores ont été réinitialisés.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final sound = SoundService();
    final bottomInset = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Brain', style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            tooltip: sound.soundEnabled ? 'Couper le son' : 'Activer le son',
            icon: Icon(sound.soundEnabled ? Icons.volume_up : Icons.volume_off),
            onPressed: () => setState(() => sound.soundEnabled = !sound.soundEnabled),
          ),
          IconButton(
            tooltip: 'Réinitialiser tous les scores',
            icon: const Icon(Icons.delete_sweep),
            onPressed: _confirmResetAll,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadSummary,
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 28 + bottomInset),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Stack(
                children: [
                  Image.asset(
                    'assets/images/app_banner.jpg',
                    height: 150,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 150,
                      color: const Color(0xFF1E293B),
                      alignment: Alignment.center,
                      child: const Icon(Icons.psychology, size: 48, color: Color(0xFF38BDF8)),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    right: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '$_totalPlays parties jouées',
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '6 familles de jeux de mémoire',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ...memoryCategories.map((cat) {
              final count = getGamesForCategory(cat.id).length;
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CategoryScreen(category: cat),
                      ),
                    );
                    _loadSummary();
                  },
                  child: Row(
                    children: [
                      SizedBox(
                        width: 118,
                        height: 92,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              cat.imagePath,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: cat.color.withValues(alpha: 0.2),
                              ),
                            ),
                            Positioned(
                              left: 8,
                              top: 8,
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: cat.color.withValues(alpha: 0.8)),
                                ),
                                child: Icon(cat.icon, color: cat.color, size: 20),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(cat.icon, color: cat.color, size: 18),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Text(
                                      cat.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                cat.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, color: Colors.white70),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '$count jeux disponibles',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: cat.color,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(right: 10),
                        child: Icon(Icons.chevron_right, color: Colors.white54),
                      ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 14),
            Center(
              child: InkWell(
                onTap: _openRedPi,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(5),
                        child: Image.asset(
                          'assets/images/redpi.jpg',
                          width: 18,
                          height: 18,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(Icons.public, size: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'v1.2 - Built by RedPi with AI',
                        style: TextStyle(fontSize: 12, color: Colors.white60),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
