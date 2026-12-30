import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/memory_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/scrollable_center.dart';

class LexiconService {
  static Map<String, dynamic>? _cache;

  static Future<Map<String, dynamic>> load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/mots_fr.json');
    _cache = jsonDecode(raw) as Map<String, dynamic>;
    return _cache!;
  }
}

String _normalizeText(String input) {
  return input
      .toLowerCase()
      .replaceAll(RegExp(r'[àâäáã]'), 'a')
      .replaceAll(RegExp(r'[éèêë]'), 'e')
      .replaceAll(RegExp(r'[îïí]'), 'i')
      .replaceAll(RegExp(r'[ôöóõ]'), 'o')
      .replaceAll(RegExp(r'[ùûüú]'), 'u')
      .replaceAll('ç', 'c')
      .replaceAll('ñ', 'n')
      .trim();
}

// 1. Word Recall (15 words, 1.5s each, with anti-repetition rotation)
class WordRecallGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const WordRecallGame({super.key, required this.game, required this.color});

  @override
  State<WordRecallGame> createState() => _WordRecallGameState();
}

class _WordRecallGameState extends State<WordRecallGame> {
  final _controller = TextEditingController();
  List<String> _words = [];
  int _index = -1;
  String _phase = 'ready'; // ready, showing, recall, result
  int _score = 0;
  List<String> _found = [];
  Timer? _timer;
  bool _starting = false;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    final data = await LexiconService.load();
    final pool = List<String>.from(data['words'] as List);
    final recent = await StorageService.loadRecent('words');
    final recentSet = recent.toSet();

    final fresh = pool.where((w) => !recentSet.contains(w)).toList()
      ..shuffle(Random());
    final fallback = pool.where((w) => recentSet.contains(w)).toList()
      ..shuffle(Random());

    final selected = <String>[];
    for (final w in fresh) {
      if (selected.length == 15) break;
      selected.add(w);
    }
    for (final w in fallback) {
      if (selected.length == 15) break;
      selected.add(w);
    }

    await StorageService.pushRecent('words', selected, maxKeep: 90);

    _starting = false;
    if (!mounted) return;

    setState(() {
      _words = selected;
      _index = 0;
      _phase = 'showing';
      _controller.clear();
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 1500), (t) {
      if (_index + 1 >= _words.length) {
        t.cancel();
        setState(() => _phase = 'recall');
      } else {
        setState(() => _index++);
      }
    });
  }

  Future<void> _submit() async {
    final tokens = _controller.text
        .split(RegExp(r'[,;\s]+'))
        .map(_normalizeText)
        .where((e) => e.isNotEmpty)
        .toSet();
    final found = _words.where((w) => tokens.contains(_normalizeText(w))).toList();
    setState(() {
      _found = found;
      _score = found.length;
      _phase = 'result';
    });
    SoundService().play(_score >= 7 ? 'success.wav' : 'tap.wav');
    await StorageService.recordScore(widget.game.id, _score);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(
          child: _phase == 'ready'
              ? FilledButton.icon(
                  onPressed: _start,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Lancer 15 mots concrets (rotation active)'),
                )
              : _phase == 'showing'
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Mot ${_index + 1} / 15',
                            style: const TextStyle(color: Colors.white60)),
                        const SizedBox(height: 24),
                        Text(
                          _words[_index].toUpperCase(),
                          style: TextStyle(
                            fontSize: 40,
                            fontWeight: FontWeight.bold,
                            color: widget.color,
                          ),
                        ),
                      ],
                    )
                  : _phase == 'recall'
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              'Écrivez tous les mots mémorisés (espace ou virgule) :',
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _controller,
                              maxLines: 5,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                hintText: 'ex: pont, bougie, marbre, marteau...',
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _submit,
                              child: const Text('Valider la restitution'),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('Score : $_score / 15',
                                style: const TextStyle(
                                    fontSize: 28, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            Text('Retrouvés : ${_found.join(', ')}',
                                textAlign: TextAlign.center,
                                style: TextStyle(color: widget.color)),
                            const SizedBox(height: 12),
                            Text('Liste complète : ${_words.join(', ')}',
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white70)),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _start,
                              child: const Text('Nouvelle série (rotation)'),
                            ),
                          ],
                        ),
        ),
      ),
    );
  }
}

// 2. Paired Associates (dynamic rotation from JSON)
class PairedAssociatesGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const PairedAssociatesGame({super.key, required this.game, required this.color});

  @override
  State<PairedAssociatesGame> createState() => _PairedAssociatesGameState();
}

class _PairedAssociatesGameState extends State<PairedAssociatesGame> {
  List<MapEntry<String, String>> _pairs = [];
  bool _studying = true;
  int _qIndex = 0;
  int _score = 0;
  bool _done = false;
  List<String> _options = [];

  @override
  void initState() {
    super.initState();
    _loadPairs();
  }

  Future<void> _loadPairs() async {
    final data = await LexiconService.load();
    final raw = List<List<dynamic>>.from(data['pairs'] as List)..shuffle(Random());
    final recent = (await StorageService.loadRecent('pairs')).toSet();
    // Les paires non vues récemment passent en premier.
    final ordered = [
      ...raw.where((e) => !recent.contains(e[0].toString())),
      ...raw.where((e) => recent.contains(e[0].toString())),
    ];
    // Deux paires d'une même série ne partagent jamais le second mot.
    final seconds = <String>{};
    final picked = <MapEntry<String, String>>[];
    for (final e in ordered) {
      if (picked.length == 6) break;
      if (seconds.add(e[1].toString())) {
        picked.add(MapEntry(e[0].toString(), e[1].toString()));
      }
    }
    await StorageService.pushRecent(
        'pairs', picked.map((e) => e.key).toList(), maxKeep: 48);
    if (mounted) {
      setState(() {
        _pairs = picked;
        _studying = true;
        _qIndex = 0;
        _score = 0;
        _done = false;
        _options = _buildOptions(0);
      });
    }
  }

  /// La bonne réponse et 3 distracteurs, dans un ordre réellement aléatoire.
  List<String> _buildOptions(int index) {
    final correct = _pairs[index].value;
    final others = _pairs.map((e) => e.value).where((v) => v != correct).toList()
      ..shuffle(Random());
    return [correct, ...others.take(3)]..shuffle(Random());
  }

  void _answer(String choice) async {
    if (_done) return;
    final correct = _pairs[_qIndex].value;
    if (choice == correct) {
      _score++;
      SoundService().play('success.wav');
    } else {
      SoundService().play('error.wav');
    }
    if (_qIndex + 1 >= _pairs.length) {
      setState(() => _done = true);
      await StorageService.recordScore(widget.game.id, _score);
    } else {
      setState(() {
        _qIndex++;
        _options = _buildOptions(_qIndex);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_pairs.isEmpty) {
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
              Text('Score : $_score / ${_pairs.length}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              FilledButton(onPressed: _loadPairs, child: const Text('Nouvelle série')),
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
              const Text('Mémorisez ces 6 paires de mots :'),
              const SizedBox(height: 16),
              ..._pairs.map((e) => Card(
                    child: ListTile(
                      title: Text('${e.key}  ↔  ${e.value}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  )),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => setState(() => _studying = false),
                child: const Text('Je suis prêt'),
              ),
            ],
          ),
        ),
      );
    }
    final current = _pairs[_qIndex];
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Paire ${_qIndex + 1} / ${_pairs.length}'),
            const SizedBox(height: 16),
            Text(current.key,
                style: TextStyle(
                    fontSize: 32, fontWeight: FontWeight.bold, color: widget.color)),
            const SizedBox(height: 24),
            ..._options.map((o) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  child: ElevatedButton(
                    onPressed: () => _answer(o),
                    child: Text(o),
                  ),
                )),
          ],
        )),
      ),
    );
  }
}

// 3. Market Bag (cumulative chain with rotated items)
class MarketBagGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const MarketBagGame({super.key, required this.game, required this.color});

  @override
  State<MarketBagGame> createState() => _MarketBagGameState();
}

class _MarketBagGameState extends State<MarketBagGame> {
  List<String> _items = [];
  final List<String> _sequence = [];
  int _step = 0;
  bool _showingNew = true;
  bool _gameOver = false;
  int _finalScore = 0;

  @override
  void initState() {
    super.initState();
    _restart();
  }

  Future<void> _restart() async {
    final data = await LexiconService.load();
    final pool = List<String>.from(data['bag_items'] as List)..shuffle(Random());
    if (!mounted) return;
    _items = pool.take(12).toList();
    _sequence.clear();
    _gameOver = false;
    _nextRound();
  }

  void _nextRound() {
    final available = _items.where((i) => !_sequence.contains(i)).toList();
    if (available.isEmpty) {
      setState(() {
        _finalScore = _sequence.length;
        _gameOver = true;
      });
      StorageService.recordScore(widget.game.id, _finalScore);
      return;
    }
    final nextItem = available[Random().nextInt(available.length)];
    setState(() {
      _sequence.add(nextItem);
      _step = 0;
      _showingNew = true;
    });
    SoundService().play('tap.wav');
  }

  void _pick(String item) async {
    if (_gameOver || _showingNew) return;
    if (_sequence[_step] == item) {
      SoundService().play('tap.wav');
      if (_step + 1 == _sequence.length) {
        SoundService().play('success.wav');
        _nextRound();
      } else {
        setState(() => _step++);
      }
    } else {
      SoundService().play('error.wav');
      setState(() {
        _finalScore = _sequence.length - 1;
        _gameOver = true;
      });
      await StorageService.recordScore(widget.game.id, _finalScore);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_items.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.game.title)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: _gameOver
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Score : $_finalScore objets',
                        style: const TextStyle(
                            fontSize: 26, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _restart, child: const Text('Rejouer')),
                  ],
                ),
              )
            : _showingNew
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Manche ${_sequence.length} — Nouvel objet :'),
                        const SizedBox(height: 20),
                        Text(
                          _sequence.last,
                          style: TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            color: widget.color,
                          ),
                        ),
                        const SizedBox(height: 28),
                        FilledButton(
                          onPressed: () => setState(() => _showingNew = false),
                          child: const Text('Reconstituer toute la liste'),
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      Text('Objet ${_step + 1} / ${_sequence.length}',
                          style: const TextStyle(fontSize: 18)),
                      const SizedBox(height: 16),
                      Expanded(
                        child: GridView.count(
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          children: _items
                              .map((it) => ElevatedButton(
                                    onPressed: () => _pick(it),
                                    child: Text(it, textAlign: TextAlign.center),
                                  ))
                              .toList(),
                        ),
                      ),
                    ],
                  ),
      ),
    );
  }
}
