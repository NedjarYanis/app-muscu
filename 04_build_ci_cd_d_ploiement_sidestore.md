# 04 — QA AUTOMATISÉE, PROFILING 60 FPS, AUDIT SIDESTORE & CI/CD CODEMAGIC

**Prérequis :** Relire `00_r_gles_mod_les_ia_orchestration.md`.  
**Profil `tool-scoper` :** `MUSCU_QA_BUILD` (`serena`, `firebase`, `antigravity-codex-mcp`, `playwright`, `desktop-commander`, `github` + plugins `flutter`, `firebase`, `chrome-devtools-plugin`).  
**Objectif :** Valider la qualité, la sécurité et les performances (60/120 FPS), puis générer automatiquement l'app iOS (`.ipa` non signé pour **SideStore**) et Android (`.apk`) à **0 €** sans Mac local ni licence Apple.

---

## 1. BATTERIE DE TESTS AUTOMATISÉS & ANALYSE STATIQUE (AVANT BUILD)

Utilise les skills du plugin `flutter` (`dart-run-static-analysis`, `dart-add-unit-test`, `dart-collect-coverage`, `flutter-add-widget-test`, `flutter-add-integration-test`) :

1. **Analyse & Formatage stricts (0 erreur) :**
   *(Vérifier au préalable que `analysis_options.yaml` exclut `**/*.g.dart` et `**/*.freezed.dart` pour éviter tout blocage sur le code généré par Riverpod/`freezed`.)*
   ```powershell
   dart format --output=none --set-exit-if-changed .
   dart analyze --fatal-infos
   ```
2. **Tests unitaires Dart (`flutter test --coverage`) — 100 % des algorithmes critiques couverts :**
   * **Mifflin-St Jeor**, **Katch-McArdle**, **TDEE dynamique** et **EWMA MacroFactor 7 j** (avec garde-fous).
   * **1RM Epley & Brzycki ($r \le 10$)**, **Score DOTS** (Homme & Femme), **Plate Loader** (arrondis, barre 20/15 kg).
   * Progression **XP / PR**, calcul de **Heatmap de récupération** (48–72 h) et quêtes de guilde.
3. **Tests de widgets & d'intégration :**
   * Navigation complète + Live Workout (saisie rapide, swap, chrono repos).
   * Scénario **mode hors-ligne / reconnexion Firestore** (zéro perte de données).
   * Scénario **reprise automatique de séance** après fermeture forcée de l'app.

---

## 2. PROFILING PERFORMANCES 60/120 FPS, MÉMOIRE & QUOTA SPARK

Mesurer via Flutter DevTools et **`chrome-devtools-plugin`** (`memory-leak-debugging`, `debug-optimize-lcp`) :

| Indicateur | Seuil maximal obligatoire |
| :--- | :--- |
| Frame time moyen | `< 16.6 ms` (**60 FPS**) / cible `< 8.3 ms` (120 Hz) |
| Fuites mémoire | **0** (`dispose()` vérifié sur tous `StreamSubscription`, `Timer`, `AnimationController`, `CameraController`) |
| Taille des binaires | APK `< 40 MB`, IPA `< 50 MB` |
| Consommation Firestore Spark | `< 25` lectures et `< 10` écritures pour une séance complète |

> **Note QA web Windows (`MUSCU_QA_BUILD`) :** si Google Chrome n'est pas installé (`flutter doctor`), définir `CHROME_EXECUTABLE` vers Microsoft Edge (`$env:CHROME_EXECUTABLE="C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"`) avant de lancer `flutter run -d chrome`.

---

## 3. AUDIT SÉCURITÉ & GARDE-FOU « 0 € / SIDESTORE » (DUAL-IA)

1. **Script CI bloquant (`scripts/check_sidestore_compliance.sh`) :**
   * Recherche **insensible à la casse (`grep -iE`)** en **ignorant les commentaires** (`<!-- ... -->` dans `.plist`/`.entitlements`, `# ...` dans `pubspec.yaml`).
   * Fait **échouer le build** si `ios/Runner/Info.plist`, `ios/Runner/Runner.entitlements` ou `pubspec.yaml` contiennent l'une des entrées interdites : `com.apple.developer.applesignin`, `com.apple.developer.healthkit`, `com.apple.developer.icloud`, `aps-environment`, `sign_in_with_apple`, `health`, `icloud_storage`, `firebase_messaging` (iOS).
   * Vérifie aussi la présence de **`LSApplicationQueriesSchemes`** dans `ios/Runner/Info.plist` (schémas `spotify` + Basic-Fit pour les deep links iOS).
2. **Audit croisé `firestore.rules` :** Lancer le skill **`firebase_security_rules_auditor`** *(vérifier le nom exact exposé par le plugin actif)* puis une contre-expertise **`codex_ask`** (isolation `request.auth.uid`, validation de schéma sur `community_foods`, **règle anti-écrasement `createdBy == request.auth.uid && resource.data.verified != true`**, droits de guilde, zéro accès anonyme).
3. **Secrets & `GEMINI_API_KEY` (CRITIQUE — `--dart-define` est extractible du binaire) :**
   * Zéro clé API en clair dans Git. Spotify en **OAuth PKCE** pur.
   * **Mode Privé (recommandé entre amis) :** dépôt GitHub et Releases **strictement privés**, restriction de la clé Gemini, injection via `--dart-define=GEMINI_API_KEY=$GEMINI_API_KEY`.
   * **Mode Public (release publique ou `apps.json` sur GitHub Pages / Raw public) :** **NE PAS** compiler `--dart-define=GEMINI_API_KEY` dans le binaire ; utiliser le mode **BYOK** (chaque utilisateur saisit sa propre clé Gemini gratuite dans les paramètres, stockée dans `flutter_secure_storage`).

---

## 4. LIVRABLE OBLIGATOIRE : `codemagic.yaml` (PLAN GRATUIT 500 MIN/MOIS)

Écris `codemagic.yaml` à la racine du dépôt GitHub avec **caching activé** (Pub, Gradle, CocoaPods) pour économiser le quota gratuit :

1. **Étape d'injection config Firebase & qualité commune (pré-build) :**
   * **Fichiers Firebase requis (`lib/firebase_options.dart`, `ios/Runner/GoogleService-Info.plist`, `android/app/google-services.json`) :** soit versionnés dans le **dépôt GitHub privé** (protégé par `firestore.rules` strict), soit décodés en CI depuis des variables chiffrées base64 Codemagic (`FIREBASE_OPTIONS_DART_B64`, `FIREBASE_IOS_PLIST_B64`, `FIREBASE_ANDROID_JSON_B64`).
   * `flutter pub get`
   * `dart analyze --fatal-infos`
   * `flutter test`
   * `bash scripts/check_sidestore_compliance.sh`
2. **Workflow Android (`android-release`) :**
   * `flutter build apk --release` *(ajouter `--dart-define=GEMINI_API_KEY=$GEMINI_API_KEY` **uniquement** en mode Privé ; l'omettre en mode BYOK / release publique)*
   * Artefact exporté : `build/app/outputs/flutter-apk/app-release.apk`
3. **Workflow iOS sans signature (`ios-unsigned-sidestore`) :**
   * `flutter build ios --release --no-codesign` *(ajouter `--dart-define=GEMINI_API_KEY=$GEMINI_API_KEY` **uniquement** en mode Privé ; l'omettre en mode BYOK / release publique)*
   * Empaquetage automatique : créer `Payload/`, y copier `build/ios/iphoneos/Runner.app`, compresser en `SportRPG_unsigned.ipa`.
   * Artefact exporté : `SportRPG_unsigned.ipa`.

---

## 5. PUBLICATION GITHUB RELEASE & SOURCE SIDESTORE (ALTSOURCE)

1. Via le MCP **`github`** : pousser le projet, créer un tag de version (`vX.Y.Z`), déclencher le build Codemagic et attacher `SportRPG_unsigned.ipa` + `app-release.apk` à la **GitHub Release**.
2. **Option bonus pro — Source SideStore en 1 tap (`apps.json`) :**
   * Générer et maintenir un fichier `apps.json` au format **AltSource / SideStore Source** hébergé gratuitement sur **GitHub Pages / Raw**.
   * **Garde-fou sécurité :** si `apps.json` ou l'`.ipa` sont accessibles publiquement, le binaire **ne doit embarquer aucune clé API personnelle** (mode BYOK `flutter_secure_storage` obligatoire) ; sinon conserver le dépôt et les releases **strictement privés**.
   * À chaque nouvelle release, mettre à jour la version, la date, le changelog et l'URL de téléchargement de `SportRPG_unsigned.ipa` $\rightarrow$ mise à jour en **1 tap directement dans SideStore** sur iPhone.
3. Fournir à l'utilisateur : les liens directs `.ipa` et `.apk`, le rapport qualité (tests, FPS, mémoire, quota Spark) et le statut de conformité SideStore.
