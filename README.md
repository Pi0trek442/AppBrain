# MemoLab (Flutter)

Application Flutter hors-ligne regroupant les **6 familles de jeux de mémoire** (18 jeux), avec :
- Règles détaillées avant chaque partie
- Sons `.wav` générés localement (notamment pour Simon, rythmes et feedbacks)
- Visuels `.jpg` générés pour chaque catégorie
- Sauvegarde locale des meilleurs scores, du nombre de parties et de l'état de session (`shared_preferences`)
- Réinitialisation individuelle ou globale des scores

## Intégration dans VS Code
1. Décompressez `memo_lab_flutter.zip`.
2. Ouvrez le dossier `memo_lab_flutter` dans VS Code.
3. Si les dossiers plateformes (`android/`, `ios/`, `web/`, etc.) ne sont pas encore générés, lancez dans le terminal :
   ```bash
   flutter create .
   flutter pub get
   flutter run
   ```
