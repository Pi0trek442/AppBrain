import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/memory_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/scrollable_center.dart';

class SimonGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const SimonGame({super.key, required this.game, required this.color});

  @override
  State<SimonGame> createState() => _SimonGameState();
}

class _SimonGameState extends State<SimonGame> {
  final List<int> _sequence = [];
  int _userStep = 0;
  int _activePad = -1;
  bool _isPlayingSeq = false;
  bool _gameOver = false;

  final List<_SimonPad> _pads = const [
    _SimonPad('Vert', Color(0xFF22C55E), 'simon_green.wav'),
    _SimonPad('Rouge', Color(0xFFEF4444), 'simon_red.wav'),
    _SimonPad('Jaune', Color(0xFFEAB308), 'simon_yellow.wav'),
    _SimonPad('Bleu', Color(0xFF3B82F6), 'simon_blue.wav'),
  ];

  void _startNewGame() {
    setState(() {
      _sequence.clear();
      _gameOver = false;
    });
    _nextRound();
  }

  Future<void> _nextRound() async {
    _sequence.add(Random().nextInt(4));
    _userStep = 0;
    setState(() => _isPlayingSeq = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    for (final pad in _sequence) {
      if (!mounted) return;
      setState(() => _activePad = pad);
      SoundService().play(_pads[pad].sound);
      await Future.delayed(const Duration(milliseconds: 460));
      if (!mounted) return;
      setState(() => _activePad = -1);
      await Future.delayed(const Duration(milliseconds: 200));
    }
    if (mounted) setState(() => _isPlayingSeq = false);
  }

  Future<void> _pressPad(int idx) async {
    if (_isPlayingSeq || _gameOver || _sequence.isEmpty) return;
    // La réponse est évaluée tout de suite : des appuis rapides ne peuvent
    // plus se chevaucher ni dépasser la fin de la séquence.
    final ok = _sequence[_userStep] == idx;
    var roundDone = false;
    if (ok) {
      _userStep++;
      if (_userStep == _sequence.length) {
        roundDone = true;
        _isPlayingSeq = true;
      }
    } else {
      _gameOver = true;
    }
    setState(() => _activePad = idx);
    SoundService().play(_pads[idx].sound);
    await Future.delayed(const Duration(milliseconds: 200));
    if (!mounted) return;
    setState(() => _activePad = -1);

    if (!ok) {
      SoundService().play('error.wav');
      await StorageService.recordScore(
          widget.game.id, max(0, _sequence.length - 1));
    } else if (roundDone) {
      // Warm chime only on full round completion
      SoundService().play('success.wav');
      await Future.delayed(const Duration(milliseconds: 480));
      if (mounted) _nextRound();
    }
  }

  @override
  Widget build(BuildContext context) {
    final score = max(0, _sequence.length - 1);
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _sequence.isEmpty
                  ? 'Prêt ?'
                  : _gameOver
                      ? 'Perdu ! Score : $score tours'
                      : _isPlayingSeq
                          ? 'Écoutez la séquence (${_sequence.length})...'
                          : 'À vous ($_userStep/${_sequence.length})',
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            AspectRatio(
              aspectRatio: 1,
              child: GridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                physics: const NeverScrollableScrollPhysics(),
                children: List.generate(4, (i) {
                  final pad = _pads[i];
                  final lit = _activePad == i;
                  return GestureDetector(
                    onTap: () => _pressPad(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 120),
                      decoration: BoxDecoration(
                        color: lit ? pad.color : pad.color.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(
                          color: lit ? Colors.white : pad.color,
                          width: lit ? 4 : 2,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        pad.label,
                        style: const TextStyle(
                            fontSize: 20, fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 24),
            if (_sequence.isEmpty || _gameOver)
              FilledButton(
                onPressed: _startNewGame,
                child: Text(_gameOver ? 'Rejouer' : 'Démarrer'),
              ),
          ],
        )),
      ),
    );
  }
}

class _SimonPad {
  final String label;
  final Color color;
  final String sound;
  const _SimonPad(this.label, this.color, this.sound);
}
