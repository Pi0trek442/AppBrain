import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/memory_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/scrollable_center.dart';

class NBackGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const NBackGame({super.key, required this.game, required this.color});

  @override
  State<NBackGame> createState() => _NBackGameState();
}

class _NBackGameState extends State<NBackGame> {
  final List<String> _letters = const ['A', 'B', 'C', 'D', 'E', 'H', 'K', 'L', 'M', 'R'];
  int _n = 2;
  final int _totalTrials = 14;
  List<String> _stream = [];
  int _idx = -1;
  int _hits = 0;
  int _possibleHits = 0;
  int _falseAlarms = 0;
  bool _answeredThis = false;
  bool _visibleLetter = true;
  String _phase = 'ready';
  Timer? _timer;
  Timer? _fadeTimer;

  @override
  void dispose() {
    _timer?.cancel();
    _fadeTimer?.cancel();
    super.dispose();
  }

  void _start() {
    final rng = Random();
    _stream = [];
    _possibleHits = 0;
    // Exactement 5 cibles par série, et aucune correspondance « accidentelle ».
    final positions = List<int>.generate(_totalTrials - _n, (i) => i + _n)
      ..shuffle(rng);
    final targets = positions.take(5).toSet();
    for (int i = 0; i < _totalTrials; i++) {
      if (targets.contains(i)) {
        _stream.add(_stream[i - _n]);
        _possibleHits++;
      } else {
        final pool = i >= _n
            ? _letters.where((l) => l != _stream[i - _n]).toList()
            : _letters;
        _stream.add(pool[rng.nextInt(pool.length)]);
      }
    }
    _idx = 0;
    _hits = 0;
    _falseAlarms = 0;
    _answeredThis = false;
    _visibleLetter = true;
    setState(() => _phase = 'running');
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 2050), (t) {
      if (_idx + 1 >= _totalTrials) {
        t.cancel();
        _fadeTimer?.cancel();
        _finish();
      } else {
        setState(() => _visibleLetter = false);
        _fadeTimer?.cancel();
        _fadeTimer = Timer(const Duration(milliseconds: 240), () {
          if (!mounted) return;
          setState(() {
            _idx++;
            _answeredThis = false;
            _visibleLetter = true;
          });
        });
      }
    });
  }

  void _pressMatch() {
    if (_phase != 'running' || _answeredThis || _idx < _n) return;
    _answeredThis = true;
    final isMatch = _stream[_idx] == _stream[_idx - _n];
    if (isMatch) {
      _hits++;
    } else {
      _falseAlarms++;
      SoundService().play('error.wav');
    }
    setState(() {});
  }

  Future<void> _finish() async {
    if (!mounted) return;
    setState(() => _phase = 'done');
    final denom = max(1, _possibleHits + _falseAlarms);
    final pct = ((_hits / denom) * 100).round();
    SoundService().play(pct >= 60 ? 'success.wav' : 'error.wav');
    await StorageService.recordScore(widget.game.id, pct);
  }

  @override
  Widget build(BuildContext context) {
    final denom = max(1, _possibleHits + _falseAlarms);
    final pct = ((_hits / denom) * 100).round();
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(
          child: _phase == 'ready'
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SegmentedButton<int>(
                      segments: const [
                        ButtonSegment(value: 1, label: Text('1-Back')),
                        ButtonSegment(value: 2, label: Text('2-Back')),
                        ButtonSegment(value: 3, label: Text('3-Back')),
                      ],
                      selected: {_n},
                      onSelectionChanged: (s) => setState(() => _n = s.first),
                    ),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _start,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Démarrer la série'),
                    ),
                  ],
                )
              : _phase == 'running'
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Essai ${_idx + 1} / $_totalTrials ($_n-Back)'),
                        const SizedBox(height: 28),
                        AnimatedOpacity(
                          opacity: _visibleLetter ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 240),
                          child: Text(
                            _stream[_idx],
                            style: TextStyle(
                              fontSize: 96,
                              fontWeight: FontWeight.bold,
                              color: widget.color,
                            ),
                          ),
                        ),
                        const SizedBox(height: 36),
                        FilledButton.icon(
                          onPressed: _pressMatch,
                          icon: const Icon(Icons.check),
                          label: const Text('Identique !'),
                        ),
                      ],
                    )
                  : Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Précision : $pct %',
                            style: const TextStyle(
                                fontSize: 28, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text('Bons coups : $_hits / $_possibleHits'),
                        Text('Fausses alarmes : $_falseAlarms'),
                        const SizedBox(height: 24),
                        FilledButton(
                            onPressed: _start, child: const Text('Rejouer')),
                      ],
                    ),
        ),
      ),
    );
  }
}

class StroopGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const StroopGame({super.key, required this.game, required this.color});

  @override
  State<StroopGame> createState() => _StroopGameState();
}

class _StroopGameState extends State<StroopGame> {
  final List<MapEntry<String, Color>> _palette = const [
    MapEntry('ROUGE', Color(0xFFEF4444)),
    MapEntry('BLEU', Color(0xFF3B82F6)),
    MapEntry('VERT', Color(0xFF22C55E)),
    MapEntry('JAUNE', Color(0xFFEAB308)),
    MapEntry('VIOLET', Color(0xFFA855F7)),
    MapEntry('ORANGE', Color(0xFFF97316)),
    MapEntry('ROSE', Color(0xFFEC4899)),
    MapEntry('CYAN', Color(0xFF06B6D4)),
  ];
  int _wordIdx = 0;
  int _colorIdx = 1;
  int _round = 0;
  int _score = 0;
  final int _maxRounds = 12;
  bool _done = false;
  bool _wordVisible = true;
  double _progress = 1.0;
  Timer? _countdown;

  @override
  void initState() {
    super.initState();
    _next();
  }

  @override
  void dispose() {
    _countdown?.cancel();
    super.dispose();
  }

  void _next() {
    _countdown?.cancel();
    final rng = Random();
    _wordIdx = rng.nextInt(_palette.length);
    _colorIdx = rng.nextInt(_palette.length);
    _wordVisible = true;
    _progress = 1.0;
    setState(() {});

    const totalMs = 1500;
    const tickMs = 50;
    int elapsed = 0;
    _countdown = Timer.periodic(const Duration(milliseconds: tickMs), (t) {
      elapsed += tickMs;
      if (!mounted) {
        t.cancel();
        return;
      }
      if (elapsed >= totalMs) {
        t.cancel();
        setState(() {
          _progress = 0.0;
          _wordVisible = false;
        });
      } else {
        setState(() => _progress = 1.0 - (elapsed / totalMs));
      }
    });
  }

  Future<void> _answer(int pickedIdx) async {
    if (_done) return;
    _countdown?.cancel();
    if (pickedIdx == _colorIdx) {
      _score += 10;
    } else {
      SoundService().play('error.wav');
    }
    _round++;
    if (_round >= _maxRounds) {
      setState(() => _done = true);
      SoundService().play(_score >= 70 ? 'success.wav' : 'error.wav');
      await StorageService.recordScore(widget.game.id, _score);
    } else {
      _next();
    }
  }

  void _restart() {
    setState(() {
      _round = 0;
      _score = 0;
      _done = false;
    });
    _next();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(
          child: _done
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Score : $_score / ${_maxRounds * 10}',
                        style: const TextStyle(
                            fontSize: 28, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    FilledButton(
                        onPressed: _restart, child: const Text('Rejouer')),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Manche ${_round + 1} / $_maxRounds • Score : $_score'),
                    const SizedBox(height: 10),
                    LinearProgressIndicator(value: _progress, minHeight: 8),
                    const SizedBox(height: 12),
                    const Text('Cliquez sur la COULEUR DE L\'ENCRE (1,5 s) :'),
                    const SizedBox(height: 28),
                    SizedBox(
                      height: 76,
                      child: Center(
                        child: _wordVisible
                            ? Text(
                                _palette[_wordIdx].key,
                                style: TextStyle(
                                  fontSize: 50,
                                  fontWeight: FontWeight.bold,
                                  color: _palette[_colorIdx].value,
                                ),
                              )
                            : const Text(
                                'Mot masqué — choisissez la couleur',
                                style: TextStyle(
                                    fontSize: 16, color: Colors.white54),
                              ),
                      ),
                    ),
                    const SizedBox(height: 28),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      alignment: WrapAlignment.center,
                      children: List.generate(_palette.length, (i) {
                        return ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size(140, 46),
                          ),
                          onPressed: () => _answer(i),
                          child: Text(_palette[i].key),
                        );
                      }),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
