# Brain 🧠

Application Flutter d’entraînement de la mémoire : **16 jeux** répartis en **6 familles**, avec une interface sombre et en français.

## Fonctionnement

1. Sur l’écran d’accueil, choisissez une famille de jeux.
2. Sélectionnez un jeu : l’écran des règles présente l’objectif, le meilleur score, le dernier score et le nombre de parties.
3. Pour certains jeux, choisissez la taille de la grille.
4. Touchez **Jouer**.

L’accueil affiche aussi le nombre total de parties jouées et permet de couper le son ou de réinitialiser les scores.

## Les jeux

### Mémoire verbale et lexicale
| Jeu | Principe |
|---|---|
| Rappel de liste de mots | 15 mots défilent (1,5 s chacun), puis il faut en retrouver le plus possible. |
| Paires associées | Mémoriser 6 couples de mots, puis retrouver chaque associé parmi 4 propositions. |
| Jeu du sac | Un objet s’ajoute à chaque manche (12 au maximum) ; il faut reconstituer la liste dans l’ordre. |

### Mémoire numérique et séquentielle
| Jeu | Principe |
|---|---|
| Empan de chiffres | Répéter une suite de chiffres, à l’endroit ou à l’envers. Elle s’allonge à chaque réussite. |
| Récitation de π | Mémoriser les décimales de π, puis les saisir de mémoire. |
| Calcul mental en chaîne | Suivre un nombre de départ et 5 opérations, puis donner le résultat. |

### Mémoire auditive et rythmique
| Jeu | Principe |
|---|---|
| Simon | Reproduire une séquence lumineuse et sonore de plus en plus longue. |

### Mémoire visuo-spatiale
| Jeu | Principe |
|---|---|
| Memory | Trouver les paires (4×4, 5×5 avec joker, ou 6×6). |
| Blocs de Corsi | Rejouer un chemin lumineux (de 3×3 à 6×6). |
| Matrice visuelle | Retrouver les cases illuminées (de 4×4 à 6×6). |
| Jeu de Kim | Mémoriser 9 objets, puis identifier celui qui a disparu. |

### Mémoire de travail et exécutif
| Jeu | Principe |
|---|---|
| N-Back | Signaler si la lettre est identique à celle vue 1, 2 ou 3 étapes plus tôt (14 essais). |
| Test de Stroop | Choisir la couleur de l’encre, et non le mot écrit (12 manches). |

### Mémoire épisodique et sports de l’esprit
| Jeu | Principe |
|---|---|
| Visages et noms | Associer 5 profils (métier et couleur) à leur prénom. |
| Cartes à jouer | Retrouver la carte vue à une position donnée. |
| Positions d’échecs | Retrouver les cases de 4 pièces (4×4, 6×6 ou 8×8). |

## Installation

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) 3.27 ou plus récent.

```bash
git clone https://github.com/Pi0trek442/AppBrain.git
cd AppBrain
flutter pub get
flutter run
```

Pour générer un APK Android :

```bash
flutter build apk --release
```

## Structure du projet

```
lib/
├── main.dart        # Point d’entrée et thème
├── data/            # Catalogue des familles et des jeux
├── models/          # Modèles de données
├── screens/         # Accueil, catégorie, règles
├── games/           # Les 16 jeux
├── services/        # Scores, sons, générateurs
├── theme/           # Couleurs et thème
└── widgets/         # Composants réutilisables
assets/              # Lexique français, images, sons
test/                # Tests unitaires
```

## Tests

```bash
flutter analyze
flutter test
```

## Auteur

Built by [RedPi](https://redpi.fr/) with AI.
