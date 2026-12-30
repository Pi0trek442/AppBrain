import 'dart:math';

class FaceProfile {
  final String name;
  final String job;
  final int colorValue;

  const FaceProfile({
    required this.name,
    required this.job,
    required this.colorValue,
  });
}

class RoundGenerators {
  RoundGenerators._();

  static const List<String> firstNames = [
    'Claire', 'Julien', 'Nadia', 'Tomasz', 'Camille', 'Marek', 'Ines', 'Hugo',
    'Zofia', 'Benoit', 'Amelie', 'Piotr', 'Sonia', 'Bastien', 'Helene', 'Lukasz',
    'Margaux', 'Yann', 'Karolina', 'Thibault', 'Elodie', 'Mateusz', 'Celine', 'Arthur',
    'Agnieszka', 'Quentin', 'Pauline', 'Kamil', 'Valerie', 'Nicolas', 'Marta', 'Lucas',
  ];

  static const List<String> jobs = [
    'Architecte', 'Boulanger', 'Chimiste', 'Luthier', 'Pilote', 'Horloger',
    'Botaniste', 'Archiviste', 'Cartographe', 'Photographe', 'Ferronnier',
    'Acousticien', 'Ebeniste', 'Oceanographe', 'Verrier', 'Geometre',
    'Bibliothecaire', 'Traducteur', 'Ceramiste', 'Astronome', 'Agronome',
    'Restaurateur d\'art', 'Sismologue', 'Relieur', 'Physicien', 'Sommelier',
  ];

  static const List<int> avatarColorValues = [
    0xFFEC4899, 0xFF3B82F6, 0xFF10B981, 0xFFF59E0B,
    0xFF8B5CF6, 0xFF06B6D4, 0xFFEF4444, 0xFF14B8A6,
  ];

  static List<FaceProfile> generateFaceProfiles({
    int count = 5,
    Random? random,
  }) {
    final rng = random ?? Random();
    final names = List<String>.from(firstNames)..shuffle(rng);
    final rolePool = List<String>.from(jobs)..shuffle(rng);
    final palette = List<int>.from(avatarColorValues)..shuffle(rng);

    return List<FaceProfile>.generate(count, (i) {
      return FaceProfile(
        name: names[i % names.length],
        job: rolePool[i % rolePool.length],
        colorValue: palette[i % palette.length],
      );
    });
  }

  static Map<int, String> generateChessPositions({
    required int gridSize,
    List<String> pieces = const ['♔', '♕', '♖', '♘'],
    Random? random,
  }) {
    final rng = random ?? Random();
    final total = gridSize * gridSize;
    final positions = <int, String>{};
    for (final piece in pieces) {
      int pos;
      do {
        pos = rng.nextInt(total);
      } while (positions.containsKey(pos));
      positions[pos] = piece;
    }
    return positions;
  }

  static List<int> extendCorsiSequence({
    required List<int> currentSequence,
    required int gridSize,
    Random? random,
  }) {
    final rng = random ?? Random();
    final total = gridSize * gridSize;
    return <int>[...currentSequence, rng.nextInt(total)];
  }
}
