import 'package:flutter/material.dart';
import '../models/memory_models.dart';
import '../games/verbal_games.dart';
import '../games/numeric_games.dart';
import '../games/audio_games.dart';
import '../games/spatial_games.dart';
import '../games/executive_games.dart';
import '../games/episodic_games.dart';

Widget buildGameWidget(MemoryGameInfo game, Color color, {int gridSize = 4}) {
  switch (game.id) {
    case 'word_recall':
      return WordRecallGame(game: game, color: color);
    case 'paired_associates':
      return PairedAssociatesGame(game: game, color: color);
    case 'market_bag':
      return MarketBagGame(game: game, color: color);
    case 'digit_span':
      return DigitSpanGame(game: game, color: color);
    case 'pi_trainer':
      return PiTrainerGame(game: game, color: color);
    case 'running_span':
      return RunningSpanGame(game: game, color: color);
    case 'simon':
      return SimonGame(game: game, color: color);
    case 'memory_pairs':
      return MemoryPairsGame(game: game, color: color, gridSize: gridSize);
    case 'corsi_blocks':
      return CorsiBlocksGame(game: game, color: color, gridSize: gridSize);
    case 'visual_matrix':
      return VisualMatrixGame(game: game, color: color, gridSize: gridSize);
    case 'kim_game':
      return KimGame(game: game, color: color);
    case 'n_back':
      return NBackGame(game: game, color: color);
    case 'stroop':
      return StroopGame(game: game, color: color);
    case 'faces_names':
      return FacesNamesGame(game: game, color: color);
    case 'playing_cards':
      return PlayingCardsGame(game: game, color: color);
    case 'chess_memory':
      return ChessMemoryGame(game: game, color: color, gridSize: gridSize);
    default:
      return Scaffold(
        appBar: AppBar(title: Text(game.title)),
        body: const Center(child: Text('Jeu indisponible')),
      );
  }
}
