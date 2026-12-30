import 'package:flutter/material.dart';
import '../models/memory_models.dart';

const List<MemoryCategory> memoryCategories = [
  MemoryCategory(
    id: MemoryCategoryId.verbal,
    title: 'Mémoire verbale et lexicale',
    description: 'Rappel de listes, paires associées et jeu du sac.',
    imagePath: 'assets/images/cat_verbal.jpg',
    color: Color(0xFF10B981),
    icon: Icons.text_fields,
  ),
  MemoryCategory(
    id: MemoryCategoryId.numeric,
    title: 'Mémoire numérique et séquentielle',
    description: 'Empan de chiffres, constantes (π) et calcul en chaîne.',
    imagePath: 'assets/images/cat_numeric.jpg',
    color: Color(0xFF6366F1),
    icon: Icons.pin,
  ),
  MemoryCategory(
    id: MemoryCategoryId.audio,
    title: 'Mémoire auditive et rythmique',
    description: 'Jeu Simon (séquences lumineuses et sonores).',
    imagePath: 'assets/images/cat_audio.jpg',
    color: Color(0xFFEC4899),
    icon: Icons.graphic_eq,
  ),
  MemoryCategory(
    id: MemoryCategoryId.spatial,
    title: 'Mémoire visuo-spatiale',
    description: 'Memory, blocs de Corsi, matrices et jeu de Kim.',
    imagePath: 'assets/images/cat_spatial.jpg',
    color: Color(0xFF14B8A6),
    icon: Icons.grid_view,
  ),
  MemoryCategory(
    id: MemoryCategoryId.executive,
    title: 'Mémoire de travail et exécutif',
    description: 'N-Back (1/2/3-Back) et test de Stroop.',
    imagePath: 'assets/images/cat_executive.jpg',
    color: Color(0xFFF97316),
    icon: Icons.psychology,
  ),
  MemoryCategory(
    id: MemoryCategoryId.episodic,
    title: "Mémoire épisodique et sports de l'esprit",
    description: 'Visages et noms, cartes à jouer et échecs mémoire.',
    imagePath: 'assets/images/cat_episodic.jpg',
    color: Color(0xFFA855F7),
    icon: Icons.style,
  ),
];

const List<MemoryGameInfo> memoryGames = [
  // 1. Verbale
  MemoryGameInfo(
    id: 'word_recall',
    title: 'Rappel de liste de mots',
    subtitle: '15 mots affichés 1,5 s chacun',
    categoryId: MemoryCategoryId.verbal,
    icon: Icons.list_alt,
    objective: 'Restituer un maximum des 15 mots après le défilement.',
    rules:
        'Une série de 15 mots va défiler à raison de 1,5 seconde par mot. Essayez de les regrouper ou de créer une image mentale. À la fin, saisissez tous les mots dont vous vous souvenez, séparés par des espaces ou des virgules (peu importe l\'ordre).',
    scoreUnit: '/15',
  ),
  MemoryGameInfo(
    id: 'paired_associates',
    title: 'Paires associées',
    subtitle: 'Mémoriser des couples mot–mot',
    categoryId: MemoryCategoryId.verbal,
    icon: Icons.link,
    objective: 'Retrouver le second mot de chaque paire.',
    rules:
        'Observez 6 paires de mots (avec rotation anti-répétition). Ensuite, le premier mot de chaque paire vous est présenté et vous devez retrouver son associé parmi 4 propositions.',
    scoreUnit: '/6',
  ),
  MemoryGameInfo(
    id: 'market_bag',
    title: 'Jeu du sac',
    subtitle: 'Chaîne cumulative (« Je vais au marché »)',
    categoryId: MemoryCategoryId.verbal,
    icon: Icons.shopping_bag,
    objective: 'Enchaîner un maximum d\'objets dans l\'ordre exact.',
    rules:
        'À chaque manche, un nouvel objet est ajouté dans le sac. Reconstituez toute la liste depuis le début en cliquant sur les objets dans l\'ordre exact d\'apparition.',
    scoreUnit: 'obj',
  ),

  // 2. Numérique
  MemoryGameInfo(
    id: 'digit_span',
    title: 'Empan de chiffres (Digit Span)',
    subtitle: 'Mode endroit ou envers',
    categoryId: MemoryCategoryId.numeric,
    icon: Icons.dialpad,
    objective: 'Reproduire la suite de chiffres la plus longue possible.',
    rules:
        'Une suite de chiffres s\'affiche un à un. Choisissez le mode Endroit ou Envers. Le clavier numérique s\'ouvre automatiquement avec le curseur prêt.',
    scoreUnit: 'chiffres',
  ),
  MemoryGameInfo(
    id: 'pi_trainer',
    title: 'Récitation de constantes (π)',
    subtitle: 'Entraînement par blocs de chiffres',
    categoryId: MemoryCategoryId.numeric,
    icon: Icons.functions,
    objective: 'Mémoriser un maximum de décimales de Pi.',
    rules:
        'Consultez les décimales de π regroupées par blocs de 3 chiffres, puis passez en mode saisie pour les réciter de mémoire dans l\'ordre.',
    scoreUnit: 'décimales',
  ),
  MemoryGameInfo(
    id: 'running_span',
    title: 'Calcul mental en chaîne',
    subtitle: 'Opérations successives avec fondu',
    categoryId: MemoryCategoryId.numeric,
    icon: Icons.calculate,
    objective: 'Garder le résultat intermédiaire tout au long de la chaîne.',
    rules:
        'Un nombre de départ s\'affiche, suivi de 5 opérations courtes (+, -, ×) en fondu. Calculez mentalement et saisissez le résultat final.',
    scoreUnit: 'pts',
  ),

  // 3. Auditive (Simon uniquement)
  MemoryGameInfo(
    id: 'simon',
    title: 'Jeu Simon',
    subtitle: 'Séquences lumineuses et sonores',
    categoryId: MemoryCategoryId.audio,
    icon: Icons.donut_large,
    objective: 'Atteindre la plus longue séquence sans erreur.',
    rules:
        'Observez et écoutez la séquence jouée par les 4 quadrants colorés, puis reproduisez-la dans le même ordre.',
    scoreUnit: 'tours',
  ),

  // 4. Visuo-spatiale
  MemoryGameInfo(
    id: 'memory_pairs',
    title: 'Memory / Paires de cartes',
    subtitle: 'Grille 4×4, 5×5 ou 6×6',
    categoryId: MemoryCategoryId.spatial,
    icon: Icons.flip,
    objective: 'Trouver toutes les paires en un minimum de coups.',
    rules:
        'Choisissez la taille de grille (4×4, 5×5 ou 6×6), puis retournez deux cartes par tour pour trouver les paires identiques.',
    scoreUnit: 'pts',
    defaultGridSize: 4,
    gridSizeOptions: [4, 5, 6],
  ),
  MemoryGameInfo(
    id: 'corsi_blocks',
    title: 'Blocs de Corsi',
    subtitle: 'Grille 3×3 à 6×6',
    categoryId: MemoryCategoryId.spatial,
    icon: Icons.apps,
    objective: 'Reproduire l\'ordre d\'allumage des blocs.',
    rules:
        'Choisissez la taille de grille (3×3, 4×4, 5×5 ou 6×6), observez le chemin lumineux puis rejouez-le.',
    scoreUnit: 'blocs',
    defaultGridSize: 3,
    gridSizeOptions: [3, 4, 5, 6],
  ),
  MemoryGameInfo(
    id: 'visual_matrix',
    title: 'Matrice visuelle',
    subtitle: 'Grille 4×4, 5×5 ou 6×6',
    categoryId: MemoryCategoryId.spatial,
    icon: Icons.grid_on,
    objective: 'Retrouver toutes les cases illuminées.',
    rules:
        'Choisissez la taille de grille (4×4, 5×5 ou 6×6), mémorisez les cases après le flash puis cliquez dessus.',
    scoreUnit: 'niveaux',
    defaultGridSize: 4,
    gridSizeOptions: [4, 5, 6],
  ),
  MemoryGameInfo(
    id: 'kim_game',
    title: 'Jeu de Kim',
    subtitle: 'Rotation d\'icônes et distracteurs',
    categoryId: MemoryCategoryId.spatial,
    icon: Icons.visibility,
    objective: 'Identifier quel symbole a été retiré.',
    rules:
        'Mémorisez les objets affichés, puis retrouvez l\'objet disparu parmi un choix élargi et mélangé de distracteurs.',
    scoreUnit: 'pts',
  ),

  // 5. Exécutive
  MemoryGameInfo(
    id: 'n_back',
    title: 'N-Back (1/2/3-Back)',
    subtitle: 'Transition animée en fondu',
    categoryId: MemoryCategoryId.executive,
    icon: Icons.replay,
    objective: 'Détecter les correspondances N étapes en arrière.',
    rules:
        'Chaque lettre apparaît avec un fondu pour distinguer les répétitions consécutives. Appuyez sur « Identique » si elle correspond à N étapes plus tôt.',
    scoreUnit: '%',
  ),
  MemoryGameInfo(
    id: 'stroop',
    title: 'Test de Stroop',
    subtitle: '8 couleurs + chronomètre 1,5 s',
    categoryId: MemoryCategoryId.executive,
    icon: Icons.color_lens,
    objective: 'Répondre à la couleur de l\'encre avant disparition du mot.',
    rules:
        'Le mot disparaît après 1,5 seconde (chronomètre visible). Cliquez sur la couleur d\'affichage, pas sur le mot écrit.',
    scoreUnit: 'pts',
  ),

  // 6. Épisodique / Sports de l'esprit
  MemoryGameInfo(
    id: 'faces_names',
    title: 'Visages et noms',
    subtitle: 'Prénoms et métiers variés',
    categoryId: MemoryCategoryId.episodic,
    icon: Icons.badge,
    objective: 'Retrouver le bon prénom pour chaque profil.',
    rules:
        'Mémorisez 5 profils avec prénoms et métiers tirés aléatoirement à chaque partie, puis retrouvez le bon prénom.',
    scoreUnit: '/5',
  ),
  MemoryGameInfo(
    id: 'playing_cards',
    title: 'Cartes à jouer',
    subtitle: 'Mémoriser une série de cartes',
    categoryId: MemoryCategoryId.episodic,
    icon: Icons.casino,
    objective: 'Retrouver l\'ordre d\'une série de cartes.',
    rules:
        'Une séquence de cartes vous est montrée brièvement. Reconstituez la carte demandée à une position précise.',
    scoreUnit: 'pts',
  ),
  MemoryGameInfo(
    id: 'chess_memory',
    title: 'Positions d\'échecs',
    subtitle: 'Plateau 4×4 jusqu\'à 8×8',
    categoryId: MemoryCategoryId.episodic,
    icon: Icons.grid_4x4,
    objective: 'Replacer les pièces aux bonnes cases.',
    rules:
        'Choisissez la taille du plateau (4×4, 6×6 ou 8×8), observez les pièces puis replacez chaque case occupée.',
    scoreUnit: 'pts',
    defaultGridSize: 4,
    gridSizeOptions: [4, 6, 8],
  ),
];

MemoryCategory getCategoryById(MemoryCategoryId id) {
  return memoryCategories.firstWhere((c) => c.id == id);
}

List<MemoryGameInfo> getGamesForCategory(MemoryCategoryId id) {
  return memoryGames.where((g) => g.categoryId == id).toList();
}
