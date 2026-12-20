# 02 — CAHIER DES CHARGES COMPLET : APP SPORT, NUTRITION & RPG

**Prérequis :** Relire `00_r_gles_mod_les_ia_orchestration.md` + `DESIGN.md` avant chaque phase.  
**Profil `tool-scoper` :** `MUSCU_CORE_DEV` (`serena`, `context7`, `firebase`, `antigravity-codex-mcp`, `desktop-commander` + plugins `flutter`, `firebase`, `gemini-api`). *Règle ≤ 6 MCP : en Phase 2, ajoute `openfoodfacts` **OU** `sequential_thinking` (pour les deux ensemble, retire temporairement `context7` ou `desktop-commander`).*  
**Stack :** **Flutter (Dart)** + **Firebase Plan Spark (0 €)** (Auth Email/Mot de passe + Firestore Europe `eur3`/`europe-west` avec persistance hors-ligne) + **API Gemini (Google AI Studio gratuit)**.

---

## 0. ARCHITECTURE TECHNIQUE, PERFORMANCE 60/120 FPS & QUOTA SPARK (0 €)

* **Direction Artistique officielle validée (`DESIGN.md` V2 — APPLE KINETIC Light-First) :**
  * Maquettes de référence : `docs/stitch/v2_01..v2_05` (`v2_01_dashboard.png`, `v2_02_live_workout.png`, `v2_03_nutrition_scanner.png`, `v2_04_studio_3d_exercise.png`, `v2_05_profile_rpg.png`).
  * Charte : fond `#F5F5F7`, cartes `#FFFFFF` (`24 px`), Graphite `#1D1D1F` & Action Orange `#FF5A1F`, polices `Plus Jakarta Sans` + `Inter` (`tabular-nums`), barre de navigation flottante translucide 5 onglets (`Accueil`, `Séance`, `Nutrition`, `Studio 3D`, `Profil`).
  * **Barre IA contextuelle transverse** intégrée sur **Séance Live**, **Nutrition** et **Studio 3D** (pill `#F2F2F7`, bouton d'envoi circulaire `#1D1D1F`, zéro dégradé violet IA ni badge encombrant).
* **Architecture Feature-First Clean Architecture** (skill `flutter-apply-architecture-best-practices`) :
  * `lib/features/{auth,workouts,nutrition,coach_ai,stats_3d,rpg_social,integrations}` + `lib/core/{theme,router,offline,utils}`.
* **Stack Dart/Flutter recommandée** (vérifier les versions à jour via `context7`) :
  * État : **Riverpod** (code-gen).
  * Routing : **`go_router`** (skill `flutter-setup-declarative-routing`).
  * Modèles : **`freezed` + `json_serializable`** (skill `flutter-implement-json-serialization`).
  * Hors-ligne : **`drift` (SQLite local)** ou cache structuré + **Firestore Offline** (`persistenceEnabled: true`).
* **Règles de performance mobile (60 / 120 FPS constants) :**
  * Widgets `const`, `ListView.builder` / `SliverList` pour toutes les listes longues.
  * `RepaintBoundary` autour du chronomètre, des graphiques et de la carte PR/FIFA.
  * `Isolate.run` pour les calculs lourds (1RM, DOTS, EWMA, agrégations heatmap).
  * Cache disque des visuels (`cached_network_image`) + `dispose()` strict sur tous les contrôleurs/streams.
  * **Analyse statique sans faux positifs :** dans `analysis_options.yaml`, exclure impérativement le code généré (`analyzer: exclude: ["**/*.g.dart", "**/*.freezed.dart"]`) pour que `dart analyze --fatal-infos` ne bloque pas sur Riverpod/`freezed`.
  * **Sécurité clé API Gemini :** supporter le mode **BYOK** (saisie utilisateur stockée dans `flutter_secure_storage`) si les releases ou `apps.json` sont publics ; n'utiliser `--dart-define=GEMINI_API_KEY` que sur un dépôt et des releases **strictement privés**.
* **Optimisation stricte du quota Firebase Spark (50 000 lectures / 20 000 écritures par jour) :**
  * **Brouillon de séance local** persisté à chaque série (zéro perte si iOS ferme l'app en arrière-plan) et **un seul `WriteBatch` Firestore** en fin de séance.
  * **Document agrégé `users/{uid}/stats/summary`** mis à jour de façon incrémentale (évite de relire tout l'historique à l'ouverture).
  * Pagination + lecture `Source.cache` par défaut sur l'historique et le flux d'activité.

---

## PHASE 1 : Socle Cloud, Calendrier, Séances & Outils de Salle (MVP)

* **Auth & Profil :** Inscription/Connexion Email + Mot de passe (pas de compte anonyme). Profil morphologique (poids, taille, âge, sexe, taux de masse grasse optionnel, objectif : perte/prise/maintien, niveau d'activité).
* **Calendrier & Programmes :** Vue calendrier interactive (séances planifiées et passées), création/édition de programmes (PPL, Full Body, etc.). Clic sur une séance $\rightarrow$ lancement immédiat.
* **Mode Séance en direct (Live Workout) :**
  * Suivi séries, répétitions, charges (kg), notes par exercice et notes globales.
  * **Reprise automatique** d'une séance interrompue (restauration depuis le brouillon local).
  * **Confort salle « une main » :** *Progressive Overload hint* (dernière charge/reps affichée en grisé), boutons rapides `+1.25 kg` / `+2.5 kg`, séries d'échauffement & **supersets**, **RPE / RIR** optionnel.
  * **Chronomètre de repos** avec **notification locale** et vibration.
  * **Visuels d'exercices :** GIF / vidéo 3D en boucle (cache local **ExerciseDB** Jour 1 — vérifier les quotas/conditions gratuits actuels et embarquer un **miroir JSON open-source local de secours**, ex. `free-exercise-db` dans `assets/data/exercises.json`) + schéma des muscles primaires et secondaires travaillés (ex. Développé couché).
  * **Swap instantané & Barre IA contextuelle Séance Live (`v2_02_live_workout.png`) :** remplacement en 1 geste par un exercice ciblant le même muscle si la machine est prise, **+ barre IA intégrée** avec puces rapides **`Machine prise`** et **`Gêne / Douleur`** + prompt libre pour proposer immédiatement une alternative équivalente sans douleur ni attente.
  * **Calculateur de disques visuel (Plate Loader) :** Saisie de la charge cible (ex. `87.5 kg`) $\rightarrow$ affichage visuel des disques à charger de chaque côté d'une barre configurable (`20 kg` / `15 kg`, disques Basic-Fit `25` à `1.25 kg`).

---

## PHASE 2 : Nutrition, Scanner Intelligent & Algorithme Calorique Avancé

* **Interface Nutrition V2 (`v2_03_nutrition_scanner.png`) :**
  * **Bouton poids rapide en en-tête (`Poids · Modifier`) :** recalibre automatiquement l'objectif calorique de perte de poids, avec **plancher santé calculé silencieusement en interne** (aucun badge vert encombrant affiché en UI).
  * **Bilan calorique épuré :** `Consommées`, `Dépensées` (séance/activité, `#FF5A1F`), `Objectif min.` et `Restantes` + barres fines P/G/L.
  * **Carte Hydratation :** suivi quotidien de l'eau (ex. `1,8 / 2,5 L`) avec jauge `#0071E3` et bouton rapide **`+ 250 ml`**.
  * **4 onglets repas :** **`Petit-déj.`**, **`Déjeuner`**, **`Dîner`**, **`Collation`** + accès **Scanner Photo IA** et ajout manuel `+`.
  * **Barre Prompt IA Nutrition :** prompt libre (idées repas, substitutions, recalcul du dîner selon un imprévu).
* **Base alimentaire & Scanner :** API gratuite **Open Food Facts** (Carrefour, Leclerc, Lidl, Auchan...) + **scanner caméra** natif (codes-barres & QR codes). *Pendant le dev, utiliser le MCP `openfoodfacts` pour valider les vrais produits français et cas limites.*
* **Scanner Photo IA & Base communautaire :** Si un produit est absent, photo de la boîte / étiquette $\rightarrow$ **Gemini Flash / Omni Flash** (`gemini-api` plugin, skill `gemini-omni-flash-api`) avec **Structured Outputs JSON (`responseSchema`)** et compression image avant envoi $\rightarrow$ extrait automatiquement calories et macros $\rightarrow$ sauvegarde dans la collection Firestore partagée (`community_foods`) pour tous les amis. *Toujours vérifier `community_foods` avant d'appeler Gemini pour économiser le quota gratuit.*
* **Algorithme calorique scientifique & adaptatif (`sequential_thinking` + contre-expertise `codex_ask` + tests unitaires Dart) :** *(si `openfoodfacts` est aussi actif en Phase 2, retirer temporairement `context7` ou `desktop-commander` pour rester ≤ 6 MCP).*
  * Métabolisme de base (BMR) — **Mifflin-St Jeor** si taux de masse grasse ($BF\%$) inconnu :
    $$\text{BMR}_{\text{homme}} = (10 \times m) + (6.25 \times h) - (5 \times a) + 5$$
    $$\text{BMR}_{\text{femme}} = (10 \times m) + (6.25 \times h) - (5 \times a) - 161$$
  * Ou **Katch-McArdle** si $BF\%$ renseigné ($\text{LBM} = m \times (1 - \frac{BF\%}{100})$) :
    $$\text{BMR} = 370 + (21.6 \times \text{LBM})$$
  * Calcul du $\text{TDEE}$ intégrant la **dépense dynamique de la séance du jour** (durée, volume, intensité) + ajustement objectif + **recalibrage hebdomadaire automatique (style MacroFactor)** basé sur une **moyenne mobile exponentielle (EWMA) sur 7 jours** du poids de corps, avec garde-fous santé (ajustement borné à ±150–250 kcal/semaine, plancher calorique sécurisé) et répartition macros dynamique (**jours ON vs OFF**).

---

## PHASE 3 : Coach IA Connecté & Statistiques Avancées

* **Coach IA (Gemini API gratuit, docs via `gemini-api-docs`) :**
  * **Context Builder compact (RAG léger côté client) :** Agrège les 30 derniers jours (séances, PR, stagnations, fatigue musculaire et macros 7 j) en JSON compact avant chaque appel (zéro explosion de tokens).
  * **Actions structurées en 1 tap (Function Calling) :** Reformule une séance en direct si un poste est pris, analyse l'évolution, détecte les stagnations et propose des boutons directement applicables (*Swap exercice*, *Deload -15 %*, *Séance Express 35 min*).
  * **Bonus mains libres (optionnel) :** Mode Coach Vocal en séance via `gemini-live-api-dev`.
* **Statistiques & Data Viz :** Courbes de volume total (hebdo par groupe musculaire), poids de corps, détection auto de stagnation et **1RM estimé** — **Epley** par défaut, **Brzycki** en option ($r \le 10$) :
  $$1\text{RM}_{\text{Epley}} = w \times \left(1 + \frac{r}{30}\right) \qquad 1\text{RM}_{\text{Brzycki}} = w \times \frac{36}{37 - r} \;\; (r \le 10)$$
* **Studio 3D Exercice & Posture + Heatmap Corps (`v2_04_studio_3d_exercise.png`) :** onglet dédié **`Studio 3D`** avec toggle **`Exercice 3D` ↔ `Heatmap Corps`**.
  * Mode **`Exercice 3D`** : mannequin 3D **adaptable au sexe du profil**, animation au **ralenti `0,5×`**, rotation libre **`360°`**, **`Zoom 2×`**, **4 phases fragmentées** (`1. Placement`, `2. Descente`, `3. Bas`, `4. Poussée`), repères pédagogiques directement sur le corps (**À sentir** `#34C759`, **À éviter** `#FF3B30`, **Alignement** `#0071E3`), fiche posture et **barre Prompt IA**.
  * Mode **`Heatmap Corps`** : modèle anatomique `.glb` léger colorant les muscles en rouge après séance, puis orange et vert sur 48–72 h (décroissance de fatigue : muscles primaires 100 %, secondaires 50 %, pondérée par volume et RPE).

---

## PHASE 4 : Mode RPG, Podium Compétitif, Spotify & Basic-Fit

* **Système RPG :** XP par séance/record/objectif, **arbre de compétences par muscle** (ex. *Dos Niv. 14*, *Jambes Niv. 7*), **quêtes solo & de guilde** entre amis (*« Soulever 50 tonnes ensemble cette semaine »*), détection auto des **PR** (animation Rive/Lottie + **carte de stats style FIFA** rendue via `RepaintBoundary` PNG haute résolution et partageable sur WhatsApp via `share_plus`).
* **Podium Compétitif & Social :** Classement au **poids brut** + classement équitable en **Force Relative (Score DOTS)** (coefficients officiels Homme/Femme validés avec Codex + plafonds anti-triche réalistes) :
  $$\text{DOTS} = \text{Total} \times \frac{500}{a \cdot m^4 + b \cdot m^3 + c \cdot m^2 + d \cdot m + e}$$
  + statut temps réel **« À la salle en ce moment »** et fil d'actualité des records.
* **Spotify :** **Spotify Web API / SDK** (gratuit) authentifié en **OAuth PKCE** (aucun secret client exposé), widget lecteur en séance et lancement de playlists en 1 clic (Play/Pause/Suivant si Spotify Premium, sinon ouverture directe via deep link `spotify:playlist:...`).
* **Basic-Fit :** Bouton rapide **« Ouvrir Basic-Fit »** en 1 tap dans l'en-tête (deep link vers l'app officielle, le QR code dynamique ne pouvant être cloné) + suivi des visites, du streak et du temps passé en salle.
* **Prérequis iOS deep links :** déclarer **`LSApplicationQueriesSchemes`** dans `ios/Runner/Info.plist` (schéma `spotify` + schéma officiel vérifié de l'app Basic-Fit) pour que `canLaunchUrl` fonctionne sur iOS.

---

## SCHÉMA FIRESTORE & SÉCURITÉ (`firebase` MCP + AUDIT DUAL-IA)

* `users/{uid}` : profil, morphologie, objectifs, calories cibles, XP, niveau, `isAtGym`, `muscleLevels`, `muscleFatigue`, `basicFitVisits`.
* `users/{uid}/stats/summary` : compteurs agrégés mis à jour de façon incrémentale (PRs, volume total, tonnes de la semaine, streak) pour économiser les lectures Spark.
* `users/{uid}/programs/{programId}` : programmes et emploi du temps.
* `users/{uid}/workouts/{workoutId}` : séances, durée, volume, calories brûlées, notes, exercices et PR.
* `users/{uid}/nutrition_logs/{YYYY-MM-DD}` : repas par catégorie (`meals`: `breakfast`, `lunch`, `dinner`, `snack`), `waterMl`, `caloriesBurned`, `macros`, et `weightKg`.
* `community_foods/{barcodeOrId}` : produits scannés par Gemini Vision partagés entre amis (validation stricte des champs/types et bornes macros).
* `guilds/{guildId}` : membres, quêtes collectives, tonnes soulevées.
* `activity_feed/{eventId}` : flux temps réel des PR et passages de niveaux.
* **Versionnement & Audit :** Versionner `firestore.rules` et `firestore.indexes.json`. Utiliser les skills `firestore_rules_creation` + `firebase_security_rules_auditor`, puis valider avec **`codex_ask`** (aucune lecture/écriture non authentifiée, isolation stricte par `request.auth.uid == uid`, contrôle d'appartenance pour `guilds`).
  * **Règle anti-écrasement `community_foods` obligatoire :** `allow create` uniquement si le code-barres n'existe pas encore (avec `createdBy == request.auth.uid`) ; `allow update` uniquement si `resource.data.createdBy == request.auth.uid && resource.data.verified != true` ; `allow delete: if false`.
