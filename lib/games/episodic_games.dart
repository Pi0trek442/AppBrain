import 'dart:math';
import 'package:flutter/material.dart';
import '../models/memory_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/scrollable_center.dart';

// 1. Faces & Names (expanded names & jobs, randomly paired and shuffled each round)
class FacesNamesGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const FacesNamesGame({super.key, required this.game, required this.color});

  @override
  State<FacesNamesGame> createState() => _FacesNamesGameState();
}

class _FacesNamesGameState extends State<FacesNamesGame> {
  static const List<String> _firstNames = [
    'Claire', 'Julien', 'Nadia', 'Tomasz', 'Camille', 'Marek', 'Inès', 'Hugo',
    'Zofia', 'Benoît', 'Amélie', 'Piotr', 'Sonia', 'Bastien', 'Hélène', 'Lukasz',
    'Margaux', 'Yann', 'Karolina', 'Thibault', 'Élodie', 'Mateusz', 'Céline', 'Arthur',
    'Agnieszka', 'Quentin', 'Pauline', 'Kamil', 'Valérie', 'Nicolas', 'Marta', 'Lucas',
  ];

  static const List<String> _jobs = [
    'Architecte', 'Boulanger', 'Chimiste', 'Luthier', 'Pilote', 'Horloger',
    'Botaniste', 'Archiviste', 'Cartographe', 'Photographe', 'Ferronnier',
    'Acousticien', 'Ébéniste', 'Océanographe', 'Verrier', 'Géomètre',
    'Bibliothécaire', 'Traducteur', 'Céramiste', 'Astronome', 'Agronome',
    'Restaurateur d\'art', 'Sismologue', 'Relieur', 'Physicien', 'Sommelier',
  ];

  static const List<Color> _avatarColors = [
    Color(0xFFEC4899), Color(0xFF3B82F6), Color(0xFF10B981), Color(0xFFF59E0B),
    Color(0xFF8B5CF6), Color(0xFF06B6D4), Color(0xFFEF4444), Color(0xFF14B8A6),
  ];

  List<Map<String, dynamic>> _profiles = [];
  List<String> _optionNames = [];
  bool _studying = true;
  int _idx = 0;
  int _score = 0;
  bool _done = false;

  @override
  void initState() {
    super.initState();
    _generateRound();
  }

  void _generateRound() {
    final rng = Random();
    final names = List<String>.from(_firstNames)..shuffle(rng);
    final jobs = List<String>.from(_jobs)..shuffle(rng);
    final colors = List<Color>.from(_avatarColors)..shuffle(rng);

    _profiles = List.generate(5, (i) {
      return {
        'name': names[i],
        'job': jobs[i],
        'color': colors[i % colors.length],
      };
    });
    _optionNames = _profiles.map((e) => e['name'] as String).toList()
      ..shuffle(rng);
    _studying = true;
    _idx = 0;
    _score = 0;
    _done = false;
    setState(() {});
  }

  Future<void> _pick(String name) async {
    if (_done) return;
    if (name == _profiles[_idx]['name']) {
      _score++;
      SoundService().play('success.wav');
    } else {
      SoundService().play('error.wav');
    }
    if (_idx + 1 >= _profiles.length) {
      setState(() => _done = true);
      await StorageService.recordScore(widget.game.id, _score);
    } else {
      final rng = Random();
      setState(() {
        _idx++;
        _optionNames = _profiles.map((e) => e['name'] as String).toList()
          ..shuffle(rng);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_profiles.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.game.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_done) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.game.title)),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Score : $_score / ${_profiles.length}',
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              FilledButton(
                  onPressed: _generateRound, child: const Text('Rejouer')),
            ],
          ),
        ),
      );
    }
    if (_studying) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.game.title)),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              const Text('Mémorisez ces 5 profils (tirage aléatoire) :'),
              const SizedBox(height: 16),
              ..._profiles.map((p) => Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: p['color'] as Color,
                        child: Text(
                          (p['name'] as String).substring(0, 1),
                          style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      title: Text(p['name'] as String,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(p['job'] as String),
                    ),
                  )),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => setState(() => _studying = false),
                child: const Text('Passer au quiz'),
              ),
            ],
          ),
        ),
      );
    }
    final current = _profiles[_idx];
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Profil ${_idx + 1} / ${_profiles.length}',
                style: const TextStyle(color: Colors.white60)),
            const SizedBox(height: 12),
            CircleAvatar(
              radius: 44,
              backgroundColor: current['color'] as Color,
              child: const Icon(Icons.person, size: 48, color: Colors.white),
            ),
            const SizedBox(height: 12),
            Text(current['job'] as String,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            ..._optionNames.map((n) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ElevatedButton(
                    onPressed: () => _pick(n),
                    child: Text(n),
                  ),
                )),
          ],
        )),
      ),
    );
  }
}

// 2. Playing Cards Memory
class PlayingCardsGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const PlayingCardsGame({super.key, required this.game, required this.color});

  @override
  State<PlayingCardsGame> createState() => _PlayingCardsGameState();
}

class _PlayingCardsGameState extends State<PlayingCardsGame> {
  final List<String> _deck = const [
    'A♠', 'K♥', 'Q♦', 'J♣', '10♠', '9♥', '7♦', '4♣', '2♠', '8♥'
  ];
  List<String> _drawn = [];
  List<String> _choices = [];
  int _targetPos = 0;
  String _phase = 'study';
  bool _ok = false;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final copy = List<String>.from(_deck)..shuffle(Random());
    _drawn = copy.take(5).toList();
    // Ordre des réponses indépendant de l'ordre à mémoriser.
    _choices = List<String>.from(_drawn)..shuffle(Random());
    _targetPos = Random().nextInt(5);
    setState(() => _phase = 'study');
  }

  Future<void> _pick(String card) async {
    if (_phase != 'guess') return;
    final ok = card == _drawn[_targetPos];
    setState(() {
      _ok = ok;
      _phase = 'result';
    });
    SoundService().play(ok ? 'success.wav' : 'error.wav');
    await StorageService.recordScore(widget.game.id, ok ? 100 : 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(
          child: _phase == 'study'
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Mémorisez cette série de 5 cartes :'),
                    const SizedBox(height: 20),
                    Wrap(
                      spacing: 10,
                      children: _drawn
                          .map((c) => Container(
                                width: 58,
                                height: 84,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Center(
                                  child: Text(
                                    c,
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.bold,
                                      color: (c.contains('♥') || c.contains('♦'))
                                          ? Colors.red
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 28),
                    FilledButton(
                      onPressed: () => setState(() => _phase = 'guess'),
                      child: const Text('Tester ma mémoire'),
                    ),
                  ],
                )
              : _phase == 'guess'
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Quelle carte était en position ${_targetPos + 1} ?',
                            style: const TextStyle(fontSize: 20)),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          alignment: WrapAlignment.center,
                          children: _choices
                              .map((c) => ElevatedButton(
                                    onPressed: () => _pick(c),
                                    child: Text(c,
                                        style: const TextStyle(fontSize: 20)),
                                  ))
                              .toList(),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(_ok ? 'Exact !' : 'Raté !',
                            style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 10),
                        Text('Série : ${_drawn.join('  ')}'),
                        const SizedBox(height: 20),
                        FilledButton(
                            onPressed: _newRound, child: const Text('Rejouer')),
                      ],
                    ),
        ),
      ),
    );
  }
}

// 3. Chess Memory (4x4, 6x6, 8x8 boards with clear square contrast)
class ChessMemoryGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  final int gridSize;
  const ChessMemoryGame({
    super.key,
    required this.game,
    required this.color,
    this.gridSize = 4,
  });

  @override
  State<ChessMemoryGame> createState() => _ChessMemoryGameState();
}

class _ChessMemoryGameState extends State<ChessMemoryGame> {
  final List<String> _pieces = const ['♔', '♕', '♖', '♘'];
  Map<int, String> _positions = {};
  final Set<int> _found = {};
  bool _studying = true;
  bool _gameOver = false;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final rng = Random();
    final total = widget.gridSize * widget.gridSize;
    _positions = {};
    for (final p in _pieces) {
      int pos;
      do {
        pos = rng.nextInt(total);
      } while (_positions.containsKey(pos));
      _positions[pos] = p;
    }
    _found.clear();
    setState(() {
      _studying = true;
      _gameOver = false;
    });
  }

  Future<void> _tap(int idx) async {
    if (_studying || _gameOver || _found.contains(idx)) return;
    if (_positions.containsKey(idx)) {
      SoundService().play('tap.wav');
      setState(() => _found.add(idx));
      if (_found.length == _positions.length) {
        SoundService().play('success.wav');
        setState(() => _gameOver = true);
        await StorageService.recordScore(widget.game.id, 100);
      }
    } else {
      SoundService().play('error.wav');
      setState(() => _gameOver = true);
      await StorageService.recordScore(widget.game.id, _found.length * 25);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = widget.gridSize;
    final total = size * size;
    final pieceFontSize = size >= 8 ? 18.0 : (size >= 6 ? 24.0 : 34.0);
    return Scaffold(
      appBar: AppBar(title: Text('${widget.game.title} (${size}×$size)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ScrollableCenter(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _studying
                  ? 'Mémorisez la position des 4 pièces :'
                  : _gameOver
                      ? 'Terminé : ${_found.length} / 4 pièces retrouvées'
                      : 'Cliquez sur les 4 cases occupées (${_found.length}/4)',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            AspectRatio(
              aspectRatio: 1,
              child: Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F172A),
                  border: Border.all(color: Colors.white38, width: 2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: size,
                    crossAxisSpacing: size >= 8 ? 1.5 : 2,
                    mainAxisSpacing: size >= 8 ? 1.5 : 2,
                  ),
                  itemCount: total,
                  itemBuilder: (context, i) {
                    final r = i ~/ size;
                    final c = i % size;
                    final dark = (r + c) % 2 == 1;
                    final isFound = _found.contains(i);
                    final showPiece =
                        (_studying || isFound || _gameOver) &&
                            _positions.containsKey(i);
                    return GestureDetector(
                      onTap: () => _tap(i),
                      child: Container(
                        decoration: BoxDecoration(
                          color: isFound
                              ? widget.color.withValues(alpha: 0.45)
                              : (dark
                                  ? const Color(0xFF1E293B)
                                  : const Color(0xFF94A3B8)),
                          border: Border.all(
                            color: isFound ? Colors.white : Colors.black38,
                            width: isFound ? 1.5 : 0.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            showPiece ? _positions[i]! : '',
                            style: TextStyle(
                              fontSize: pieceFontSize,
                              color: dark ? Colors.white : const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 20),
            if (_studying)
              FilledButton(
                onPressed: () => setState(() => _studying = false),
                child: const Text('Masquer et jouer'),
              )
            else if (_gameOver)
              FilledButton(onPressed: _newRound, child: const Text('Rejouer')),
          ],
        )),
      ),
    );
  }
}
