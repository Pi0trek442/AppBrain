import 'package:flutter/material.dart';
import '../models/memory_models.dart';
import '../services/storage_service.dart';
import '../games/game_router.dart';

class RulesScreen extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const RulesScreen({super.key, required this.game, required this.color});

  @override
  State<RulesScreen> createState() => _RulesScreenState();
}

class _RulesScreenState extends State<RulesScreen> {
  GameStats _stats = const GameStats();
  late int _selectedGridSize;

  @override
  void initState() {
    super.initState();
    _selectedGridSize = widget.game.defaultGridSize;
    _loadStats();
  }

  Future<void> _loadStats() async {
    final s = await StorageService.loadStats(widget.game.id);
    if (mounted) setState(() => _stats = s);
  }

  @override
  Widget build(BuildContext context) {
    final hasGridChoices = widget.game.gridSizeOptions.isNotEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 26,
                backgroundColor: widget.color.withValues(alpha: 0.2),
                child: Icon(widget.game.icon, color: widget.color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(widget.game.title,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(widget.game.subtitle,
                        style: const TextStyle(color: Colors.white60)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _StatBox(
                      label: 'Meilleur',
                      value: '${_stats.bestScore} ${widget.game.scoreUnit}'),
                  _StatBox(
                      label: 'Dernier',
                      value: '${_stats.lastScore} ${widget.game.scoreUnit}'),
                  _StatBox(label: 'Parties', value: '${_stats.plays}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text('Objectif',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(widget.game.objective,
              style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 16),
          const Text('Règles du jeu',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(widget.game.rules,
              style: const TextStyle(color: Colors.white70, height: 1.45)),
          if (hasGridChoices) ...[
            const SizedBox(height: 22),
            const Text('Complexité (taille de grille)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            SegmentedButton<int>(
              segments: widget.game.gridSizeOptions
                  .map((sz) => ButtonSegment(value: sz, label: Text('${sz}×$sz')))
                  .toList(),
              selected: {_selectedGridSize},
              onSelectionChanged: (s) =>
                  setState(() => _selectedGridSize = s.first),
            ),
          ],
          const SizedBox(height: 28),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: widget.color,
              foregroundColor: Colors.black,
              minimumSize: const Size.fromHeight(52),
            ),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => buildGameWidget(
                    widget.game,
                    widget.color,
                    gridSize: _selectedGridSize,
                  ),
                ),
              );
              _loadStats();
            },
            icon: const Icon(Icons.play_arrow),
            label: const Text('Jouer',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  const _StatBox({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.white60)),
      ],
    );
  }
}
