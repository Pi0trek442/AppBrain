import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/memory_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/scrollable_center.dart';

const List<IconData> _richIconPool = [
  Icons.star, Icons.favorite, Icons.bolt, Icons.cloud,
  Icons.music_note, Icons.pets, Icons.park, Icons.cake,
  Icons.anchor, Icons.flight, Icons.pedal_bike, Icons.camera,
  Icons.diamond, Icons.eco, Icons.flashlight_on, Icons.key,
  Icons.lock, Icons.rocket_launch, Icons.wb_sunny, Icons.ac_unit,
  Icons.directions_boat, Icons.headphones, Icons.palette, Icons.shield,
  Icons.sports_esports, Icons.watch, Icons.wifi, Icons.extension,
  Icons.local_cafe, Icons.spa, Icons.public, Icons.auto_awesome,
  Icons.compass_calibration, Icons.explore, Icons.flag, Icons.hourglass_bottom,
];

class MemoryPairsGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  final int gridSize;
  const MemoryPairsGame({
    super.key,
    required this.game,
    required this.color,
    this.gridSize = 4,
  });

  @override
  State<MemoryPairsGame> createState() => _MemoryPairsGameState();
}

class _MemoryPairsGameState extends State<MemoryPairsGame> {
  late List<IconData> _cards;
  final Set<int> _matched = {};
  final List<int> _flipped = [];
  int _moves = 0;
  bool _busy = false;
  int _game = 0; // change à chaque nouvelle partie
  late int _pairCount;

  @override
  void initState() {
    super.initState();
    _initBoard();
  }

  void _initBoard() {
    _game++;
    final totalCells = widget.gridSize * widget.gridSize;
    _pairCount = totalCells ~/ 2;
    // L'icône joker ne doit jamais servir aussi d'icône de paire.
    final chosen = _richIconPool.where((i) => i != Icons.auto_awesome).toList()
      ..shuffle(Random());
    final picked = chosen.take(_pairCount).toList();
    final deck = <IconData>[...picked, ...picked];
    if (totalCells.isOdd) {
      deck.add(Icons.auto_awesome); // Joker tile for 5x5 (25 cells)
    }
    deck.shuffle(Random());
    _cards = deck;
    _matched.clear();
    _flipped.clear();
    _moves = 0;
    _busy = false;
    setState(() {});
  }

  Future<void> _tap(int idx) async {
    if (_busy || _matched.contains(idx) || _flipped.contains(idx)) return;
    if (_cards[idx] == Icons.auto_awesome) {
      setState(() => _matched.add(idx));
      await _checkWin();
      return;
    }
    setState(() => _flipped.add(idx));
    if (_flipped.length == 2) {
      _moves++;
      _busy = true;
      final game = _game;
      await Future.delayed(const Duration(milliseconds: 550));
      if (!mounted || game != _game) return;
      final a = _flipped[0], b = _flipped[1];
      final match = _cards[a] == _cards[b];
      if (match) _matched.addAll([a, b]);
      _flipped.clear();
      _busy = false;
      setState(() {});
      if (match) await _checkWin();
    }
  }

  Future<void> _checkWin() async {
    if (_matched.length < _cards.length) return;
    SoundService().play('success.wav');
    final score = max(10, 150 - (_moves - _pairCount) * 4);
    await StorageService.recordScore(widget.game.id, score);
  }

  @override
  Widget build(BuildContext context) {
    final won = _matched.length >= _cards.length;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.game.title} (${widget.gridSize}×${widget.gridSize})')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text('Coups : $_moves  •  Paires : ${_matched.length ~/ 2} / $_pairCount',
                style: const TextStyle(fontSize: 15)),
            const SizedBox(height: 14),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: widget.gridSize,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                ),
                itemCount: _cards.length,
                itemBuilder: (ctx, i) {
                  final show = _matched.contains(i) || _flipped.contains(i);
                  return GestureDetector(
                    onTap: () => _tap(i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: show
                            ? widget.color.withValues(alpha: 0.25)
                            : const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: show ? widget.color : Colors.white24),
                      ),
                      child: show
                          ? Icon(_cards[i],
                              color: widget.color,
                              size: widget.gridSize >= 6 ? 20 : 30)
                          : const Icon(Icons.help_outline,
                              color: Colors.white30),
                    ),
                  );
                },
              ),
            ),
            if (won) ...[
              Text('Terminé en $_moves coups !',
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
            ],
            FilledButton(
                onPressed: _initBoard, child: const Text('Nouvelle partie')),
          ],
        ),
      ),
    );
  }
}

class CorsiBlocksGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  final int gridSize;
  const CorsiBlocksGame({
    super.key,
    required this.game,
    required this.color,
    this.gridSize = 3,
  });

  @override
  State<CorsiBlocksGame> createState() => _CorsiBlocksGameState();
}

class _CorsiBlocksGameState extends State<CorsiBlocksGame> {
  final List<int> _seq = [];
  int _step = 0;
  int _lit = -1;
  int _userFlash = -1;
  bool _userFlashOk = true;
  bool _showing = false;
  bool _gameOver = false;

  void _start() {
    setState(() {
      _seq.clear();
      _gameOver = false;
    });
    _nextRound();
  }

  Future<void> _nextRound() async {
    final total = widget.gridSize * widget.gridSize;
    _seq.add(Random().nextInt(total));
    _step = 0;
    setState(() => _showing = true);
    await Future.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    for (final b in _seq) {
      if (!mounted) return;
      setState(() => _lit = b);
      await Future.delayed(const Duration(milliseconds: 420));
      if (!mounted) return;
      setState(() => _lit = -1);
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (mounted) setState(() => _showing = false);
  }

  Future<void> _tap(int idx) async {
    if (_showing || _gameOver || _seq.isEmpty) return;
    final ok = _seq[_step] == idx;
    var roundDone = false;
    // Progression mise à jour avant toute attente (appuis rapides).
    if (ok) {
      _step++;
      if (_step == _seq.length) {
        roundDone = true;
        _showing = true;
      }
    } else {
      _gameOver = true;
    }
    setState(() {
      _userFlash = idx;
      _userFlashOk = ok;
    });
    SoundService().play(ok ? 'tap.wav' : 'error.wav');
    await Future.delayed(const Duration(milliseconds: 180));
    if (!mounted) return;
    setState(() => _userFlash = -1);

    if (!ok) {
      await StorageService.recordScore(widget.game.id, max(0, _seq.length - 1));
    } else if (roundDone) {
      SoundService().play('success.wav');
      await Future.delayed(const Duration(milliseconds: 400));
      if (mounted) _nextRound();
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.gridSize * widget.gridSize;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.game.title} (${widget.gridSize}×${widget.gridSize})')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: ScrollableCenter(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _seq.isEmpty
                  ? 'Prêt pour les blocs de Corsi ?'
                  : _gameOver
                      ? 'Score : ${max(0, _seq.length - 1)} blocs'
                      : _showing
                          ? 'Observez le chemin (${_seq.length})...'
                          : 'Rejouez ($_step/${_seq.length})',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            AspectRatio(
              aspectRatio: 1,
              child: GridView.count(
                crossAxisCount: widget.gridSize,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(total, (i) {
                  final isSeqLit = _lit == i;
                  final isUserLit = _userFlash == i;
                  final tileColor = isSeqLit
                      ? widget.color
                      : (isUserLit
                          ? (_userFlashOk
                              ? widget.color.withValues(alpha: 0.72)
                              : Colors.redAccent)
                          : const Color(0xFF1E293B));
                  return GestureDetector(
                    onTap: () => _tap(i),
                    child: AnimatedScale(
                      scale: isUserLit ? 0.92 : 1.0,
                      duration: const Duration(milliseconds: 120),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 120),
                        decoration: BoxDecoration(
                          color: tileColor,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isUserLit
                                ? Colors.white
                                : (isSeqLit ? widget.color : Colors.white12),
                            width: isUserLit ? 2.5 : 1,
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 18),
            if (_seq.isEmpty || _gameOver)
              FilledButton(
                onPressed: _start,
                child: Text(_gameOver ? 'Rejouer' : 'Démarrer'),
              ),
          ],
        )),
      ),
    );
  }
}

class VisualMatrixGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  final int gridSize;
  const VisualMatrixGame({
    super.key,
    required this.game,
    required this.color,
    this.gridSize = 4,
  });

  @override
  State<VisualMatrixGame> createState() => _VisualMatrixGameState();
}

class _VisualMatrixGameState extends State<VisualMatrixGame> {
  int _level = 1;
  Set<int> _target = {};
  final Set<int> _selected = {};
  bool _showing = false;
  bool _gameOver = false;

  void _startLevel() {
    final total = widget.gridSize * widget.gridSize;
    final rng = Random();
    final count = min(total ~/ 2 + 2, 3 + _level);
    _target = {};
    while (_target.length < count) {
      _target.add(rng.nextInt(total));
    }
    _selected.clear();
    setState(() {
      _showing = true;
      _gameOver = false;
    });
    Future.delayed(const Duration(milliseconds: 1800), () {
      if (mounted) setState(() => _showing = false);
    });
  }

  Future<void> _tap(int idx) async {
    if (_showing || _gameOver || _target.isEmpty) return;
    if (_target.contains(idx)) {
      if (_selected.contains(idx)) return;
      setState(() => _selected.add(idx));
      if (_selected.length == _target.length) {
        SoundService().play('success.wav');
        await StorageService.recordScore(widget.game.id, _level);
        _level++;
        await Future.delayed(const Duration(milliseconds: 450));
        if (mounted) _startLevel();
      }
    } else {
      SoundService().play('error.wav');
      final score = max(0, _level - 1);
      setState(() {
        _gameOver = true;
        _level = 1;
      });
      await StorageService.recordScore(widget.game.id, score);
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.gridSize * widget.gridSize;
    return Scaffold(
      appBar: AppBar(title: Text('${widget.game.title} (${widget.gridSize}×${widget.gridSize})')),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: ScrollableCenter(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _target.isEmpty
                  ? 'Matrice ${widget.gridSize}×${widget.gridSize}'
                  : _gameOver
                      ? 'Perdu !'
                      : _showing
                          ? 'Mémorisez les cases (Niveau $_level)...'
                          : 'Retrouvez ${_target.length - _selected.length} cases',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 18),
            AspectRatio(
              aspectRatio: 1,
              child: GridView.count(
                crossAxisCount: widget.gridSize,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(total, (i) {
                  final lit =
                      (_showing && _target.contains(i)) || _selected.contains(i);
                  return GestureDetector(
                    onTap: () => _tap(i),
                    child: Container(
                      decoration: BoxDecoration(
                        color: lit ? widget.color : const Color(0xFF1E293B),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 18),
            if (_target.isEmpty || _gameOver)
              FilledButton(
                onPressed: _startLevel,
                child: Text(_gameOver ? 'Rejouer' : 'Démarrer'),
              ),
          ],
        )),
      ),
    );
  }
}

class KimGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const KimGame({super.key, required this.game, required this.color});

  @override
  State<KimGame> createState() => _KimGameState();
}

class _KimGameState extends State<KimGame> {
  List<IconData> _shown = [];
  List<IconData> _choices = [];
  List<IconData> _remaining = [];
  IconData _missing = Icons.star;
  String _phase = 'study';
  bool _ok = false;

  @override
  void initState() {
    super.initState();
    _newRound();
  }

  void _newRound() {
    final rng = Random();
    final shuffled = List<IconData>.from(_richIconPool)..shuffle(rng);
    _shown = shuffled.take(9).toList();
    _missing = _shown[rng.nextInt(_shown.length)];
    // Build 18 choices (all 9 shown + 9 distractors) shuffled
    final distractors = shuffled.skip(9).take(9).toList();
    _choices = [..._shown, ...distractors]..shuffle(rng);
    // Mélangés, pour que le « trou » ne désigne pas l'objet retiré.
    _remaining = _shown.where((i) => i != _missing).toList()..shuffle(rng);
    setState(() => _phase = 'study');
  }

  Future<void> _pick(IconData icon) async {
    final ok = icon == _missing;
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
        child: ScrollableCenter(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_phase == 'study') ...[
              const Text('Mémorisez ces 9 objets (rotation active) :'),
              const SizedBox(height: 16),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                alignment: WrapAlignment.center,
                children: _shown
                    .map((ic) => CircleAvatar(
                          radius: 28,
                          backgroundColor: const Color(0xFF1E293B),
                          child: Icon(ic, color: widget.color, size: 28),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: () => setState(() => _phase = 'guess'),
                child: const Text('Masquer et retirer 1 objet'),
              ),
            ] else if (_phase == 'guess') ...[
              const Text('Objets restants :'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: _remaining
                    .map((i) => CircleAvatar(
                          radius: 20,
                          backgroundColor: const Color(0xFF1E293B),
                          child: Icon(i, size: 20),
                        ))
                    .toList(),
              ),
              const SizedBox(height: 22),
              const Text('Retrouvez l\'objet disparu parmi 18 icônes :'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: _choices
                    .map((ic) => IconButton.filledTonal(
                          icon: Icon(ic),
                          onPressed: () => _pick(ic),
                        ))
                    .toList(),
              ),
            ] else ...[
              Icon(_ok ? Icons.check_circle : Icons.cancel,
                  size: 64,
                  color: _ok ? Colors.greenAccent : Colors.redAccent),
              const SizedBox(height: 12),
              Text(_ok ? 'Exact !' : 'Raté !'),
              const SizedBox(height: 16),
              FilledButton(onPressed: _newRound, child: const Text('Rejouer')),
            ],
          ],
        )),
      ),
    );
  }
}
