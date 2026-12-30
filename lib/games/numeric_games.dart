import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/memory_models.dart';
import '../services/sound_service.dart';
import '../services/storage_service.dart';
import '../widgets/scrollable_center.dart';

class DigitSpanGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const DigitSpanGame({super.key, required this.game, required this.color});

  @override
  State<DigitSpanGame> createState() => _DigitSpanGameState();
}

class _DigitSpanGameState extends State<DigitSpanGame> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _reverse = false;
  int _length = 4;
  String _sequence = '';
  int _showIndex = -1;
  String _phase = 'ready';
  bool _lastCorrect = false;
  bool _digitVisible = true;
  Timer? _timer;
  Timer? _blankTimer;

  @override
  void dispose() {
    _timer?.cancel();
    _blankTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startRound() {
    final rng = Random();
    _sequence = List.generate(_length, (_) => rng.nextInt(10).toString()).join();
    _controller.clear();
    setState(() {
      _showIndex = 0;
      _digitVisible = true;
      _phase = 'showing';
    });
    _timer?.cancel();
    _blankTimer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 900), (t) {
      if (_showIndex + 1 >= _sequence.length) {
        t.cancel();
        setState(() => _phase = 'input');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _focusNode.requestFocus();
        });
      } else {
        // Court blanc pour distinguer deux chiffres identiques (ex. « 55 »).
        setState(() => _digitVisible = false);
        _blankTimer = Timer(const Duration(milliseconds: 200), () {
          if (!mounted) return;
          setState(() {
            _showIndex++;
            _digitVisible = true;
          });
        });
      }
    });
  }

  Future<void> _check() async {
    if (_phase != 'input') return;
    final expected = _reverse ? _sequence.split('').reversed.join() : _sequence;
    final answer = _controller.text.replaceAll(RegExp(r'\s+'), '');
    final ok = answer == expected;
    setState(() {
      _lastCorrect = ok;
      _phase = 'result';
    });
    if (ok) {
      SoundService().play('success.wav');
      final reached = _length;
      setState(() => _length++);
      await StorageService.recordScore(widget.game.id, reached);
    } else {
      SoundService().play('error.wav');
      // Échec au premier niveau : aucune suite n'a été réussie.
      final score = _length > 4 ? _length - 1 : 0;
      setState(() => _length = 4);
      await StorageService.recordScore(widget.game.id, score);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(
          child: _phase == 'ready'
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Endroit')),
                        ButtonSegment(value: true, label: Text('Envers')),
                      ],
                      selected: {_reverse},
                      onSelectionChanged: (s) => setState(() => _reverse = s.first),
                    ),
                    const SizedBox(height: 24),
                    Text('Longueur actuelle : $_length chiffres',
                        style: const TextStyle(fontSize: 18)),
                    const SizedBox(height: 20),
                    FilledButton.icon(
                      onPressed: _startRound,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Afficher la suite'),
                    ),
                  ],
                )
              : _phase == 'showing'
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Chiffre ${_showIndex + 1} / $_length',
                            style: const TextStyle(color: Colors.white60)),
                        const SizedBox(height: 24),
                        Text(
                          _digitVisible ? _sequence[_showIndex] : ' ',
                          style: TextStyle(
                            fontSize: 72,
                            fontWeight: FontWeight.bold,
                            color: widget.color,
                          ),
                        ),
                      ],
                    )
                  : _phase == 'input'
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _reverse
                                  ? 'Saisissez la suite À L\'ENVERS :'
                                  : 'Saisissez la suite dans l\'ordre :',
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              autofocus: true,
                              keyboardType: TextInputType.number,
                              textInputAction: TextInputAction.done,
                              onSubmitted: (_) => _check(),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontSize: 28, letterSpacing: 4),
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                              onPressed: _check,
                              child: const Text('Valider'),
                            ),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _lastCorrect ? Icons.check_circle : Icons.cancel,
                              size: 64,
                              color: _lastCorrect
                                  ? Colors.greenAccent
                                  : Colors.redAccent,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              _lastCorrect ? 'Exact !' : 'Incorrect',
                              style: const TextStyle(
                                  fontSize: 26, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text('Suite affichée : $_sequence'),
                            if (_reverse)
                              Text(
                                  'Attendu (envers) : ${_sequence.split('').reversed.join()}'),
                            const SizedBox(height: 24),
                            FilledButton(
                              onPressed: _startRound,
                              child: Text(_lastCorrect
                                  ? 'Niveau suivant ($_length chiffres)'
                                  : 'Recommencer (4 chiffres)'),
                            ),
                          ],
                        ),
        ),
      ),
    );
  }
}

class PiTrainerGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const PiTrainerGame({super.key, required this.game, required this.color});

  @override
  State<PiTrainerGame> createState() => _PiTrainerGameState();
}

class _PiTrainerGameState extends State<PiTrainerGame> {
  static const String _piDecimals =
      '14159265358979323846264338327950288419716939937510582097494459230781640628620899';
  final _controller = TextEditingController();
  bool _studying = true;
  int _correctCount = -1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  String _chunked(String s) {
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write(' ');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  Future<void> _verify() async {
    if (_correctCount >= 0) return; // une seule validation par essai
    final input = _controller.text.replaceAll(RegExp(r'[^0-9]'), '');
    int count = 0;
    while (count < input.length &&
        count < _piDecimals.length &&
        input[count] == _piDecimals[count]) {
      count++;
    }
    setState(() => _correctCount = count);
    SoundService().play(count >= 6 ? 'success.wav' : 'error.wav');
    await StorageService.recordScore(widget.game.id, count);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.game.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: ScrollableCenter(child: _studying
            ? Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('3,', style: TextStyle(fontSize: 32)),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _chunked(_piDecimals.substring(0, 48)),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontFamily: 'monospace',
                        color: widget.color,
                        height: 1.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => setState(() => _studying = false),
                    child: const Text('Passer au test'),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text('Réciter les décimales après 3, :'),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _controller,
                    readOnly: _correctCount >= 0,
                    keyboardType: TextInputType.number,
                    maxLines: 3,
                    style: const TextStyle(fontSize: 20, letterSpacing: 2),
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                      hintText: 'Tapez les décimales',
                    ),
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                      onPressed: _correctCount >= 0 ? null : _verify,
                      child: const Text('Vérifier')),
                  if (_correctCount >= 0) ...[
                    const SizedBox(height: 20),
                    Text('$_correctCount décimales exactes consécutives !',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: widget.color)),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => setState(() {
                        _studying = true;
                        _correctCount = -1;
                        _controller.clear();
                      }),
                      child: const Text('Revoir les décimales'),
                    ),
                  ],
                ],
              )),
      ),
    );
  }
}

class RunningSpanGame extends StatefulWidget {
  final MemoryGameInfo game;
  final Color color;
  const RunningSpanGame({super.key, required this.game, required this.color});

  @override
  State<RunningSpanGame> createState() => _RunningSpanGameState();
}

class _RunningSpanGameState extends State<RunningSpanGame> {
  final _controller = TextEditingController();
  final List<String> _steps = [];
  int _expected = 0;
  int _stepIndex = -1;
  String _phase = 'ready';
  bool _ok = false;
  bool _visibleStep = true;
  Timer? _timer;
  Timer? _blinkTimer;

  @override
  void dispose() {
    _timer?.cancel();
    _blinkTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    final rng = Random();
    int val = 5 + rng.nextInt(15);
    _steps.clear();
    _steps.add('Départ : $val');
    for (int i = 0; i < 5; i++) {
      final op = rng.nextInt(3);
      if (op == 0) {
        final n = 2 + rng.nextInt(9);
        val += n;
        _steps.add('+ $n');
      } else if (op == 1) {
        final n = 1 + rng.nextInt(8);
        val -= n;
        _steps.add('- $n');
      } else {
        val *= 2;
        _steps.add('× 2');
      }
    }
    _expected = val;
    _controller.clear();
    setState(() {
      _stepIndex = 0;
      _phase = 'showing';
      _visibleStep = true;
    });
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: 1650), (t) {
      if (_stepIndex + 1 >= _steps.length) {
        t.cancel();
        _blinkTimer?.cancel();
        setState(() => _phase = 'input');
      } else {
        setState(() => _visibleStep = false);
        _blinkTimer?.cancel();
        _blinkTimer = Timer(const Duration(milliseconds: 220), () {
          if (!mounted) return;
          setState(() {
            _stepIndex++;
            _visibleStep = true;
          });
        });
      }
    });
  }

  Future<void> _submit() async {
    if (_phase != 'input') return;
    final ans = int.tryParse(_controller.text.trim());
    final ok = ans == _expected;
    setState(() {
      _ok = ok;
      _phase = 'result';
    });
    if (ok) {
      SoundService().play('success.wav');
      await StorageService.recordScore(widget.game.id, 100);
    } else {
      SoundService().play('error.wav');
      await StorageService.recordScore(widget.game.id, 0);
    }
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
                  label: const Text('Lancer une chaîne de 5 opérations'),
                )
              : _phase == 'showing'
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('Étape ${_stepIndex + 1} / ${_steps.length}',
                            style: const TextStyle(color: Colors.white60)),
                        const SizedBox(height: 20),
                        AnimatedOpacity(
                          opacity: _visibleStep ? 1.0 : 0.0,
                          duration: const Duration(milliseconds: 220),
                          child: Text(
                            _steps[_stepIndex],
                            style: TextStyle(
                              fontSize: 44,
                              fontWeight: FontWeight.bold,
                              color: widget.color,
                            ),
                          ),
                        ),
                      ],
                    )
                  : _phase == 'input'
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Quel est le résultat final ?'),
                            const SizedBox(height: 16),
                            TextField(
                              controller: _controller,
                              autofocus: true,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                      signed: true),
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontSize: 28),
                              decoration: const InputDecoration(
                                  border: OutlineInputBorder()),
                            ),
                            const SizedBox(height: 16),
                            FilledButton(
                                onPressed: _submit,
                                child: const Text('Valider')),
                          ],
                        )
                      : Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _ok ? 'Bravo !' : 'Raté...',
                              style: const TextStyle(
                                  fontSize: 28, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 10),
                            Text('Résultat attendu : $_expected',
                                style: const TextStyle(fontSize: 20)),
                            const SizedBox(height: 10),
                            Text(_steps.join('  →  '),
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.white60)),
                            const SizedBox(height: 24),
                            FilledButton(
                                onPressed: _start,
                                child: const Text('Rejouer')),
                          ],
                        ),
        ),
      ),
    );
  }
}
