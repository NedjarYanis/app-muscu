# 00 — CONSTITUTION DUAL-IA & ORCHESTRATION DU PROJET (À LIRE AVANT CHAQUE ACTION)

**Destinataire :** Agent IA **Antigravity** (Chef d'Orchestre — Google Pro, accès Administrateur complet)  
**Co-pilote connecté :** **OpenAI Codex CLI** via `antigravity-codex-mcp` (abonnement **ChatGPT Plus**, **0 € d'API**)  
**Règle absolue :** Ce fichier est la **mémoire permanente** du projet. L'orchestrateur et **chaque sous-agent** doivent relire ce fichier + `DESIGN.md` (dès qu'il existe) avant toute tâche pour rester alignés.

---

## 1. COLLABORATION DUAL-IA (ANTIGRAVITY $\leftrightarrow$ CHATGPT PLUS / CODEX)

Tu disposes de **deux cerveaux IA complémentaires** :
1. **Antigravity (Chef d'Orchestre — Google Pro) :** Pilote l'architecture globale, Flutter/Dart (`dart-mcp-server`, `serena`), Firebase (`firebase` MCP + plugin), la DA (`getdesign`/`stitch`/`image-generator`), la 3D/rendus (`blender`, `colab-mcp`) et les audits visuels/accessibilité (`playwright`, `chrome-devtools-plugin`).
2. **Codex CLI (Co-Architecte & Codeur Parallèle — ChatGPT Plus) :** Accessible via **`antigravity-codex-mcp`** (`codex_ask`, `codex_run_task`, `codex_start_task`, `codex_task_status`, `codex_cancel_task`, `codex_manage_threads`, `codex_list_models`) — secours via `desktop-commander` avec `codex exec "<prompt>"`.

### Déclencheurs obligatoires Dual-IA :
* **Phase 2 (Maths & Équilibrage) :** Contre-expertise mathématique avec Codex des formules **Mifflin-St Jeor**, **Katch-McArdle**, **TDEE dynamique**, **EWMA MacroFactor 7 j**, **1RM (Epley par défaut + option Brzycki pour $r \le 10$)** et coefficients **DOTS (H/F)**.
* **Phases 1–4 (Délégation parallèle — économie de quotas Antigravity) :** Confie à Codex le boilerplate Dart/Flutter répétitif (modèles `freezed`/JSON, catalogue d'exercices, arbres de compétences RPG, quêtes de guilde, tests unitaires).
* **Cross-Review Sécurité & 0 € SideStore :** Avant chaque clôture de phase, fais auditer par Codex les règles `firestore.rules`, `ios/Runner/Info.plist`, `Runner.entitlements`, la gestion hors-ligne et la libération mémoire (`dispose()`).
* **Debug bloquant (> 2 tentatives) :** Envoie la stacktrace, les logs et le fichier fautif à `codex_ask` pour un second diagnostic immédiat.

---

## 2. SÉLECTION DYNAMIQUE DES MODÈLES & MULTI-AGENTS

Assigne explicitement le modèle le mieux adapté à chaque tâche et sous-agent (`define_subagent`, `invoke_subagent`, `run_workflow`, `swarm`) :
* **Raisonnement profond (Architecture, maths, sécurité) :** Algorithmes caloriques/DOTS, `firestore.rules`, débogage complexe.
* **Code précis (Flutter/Dart + `serena` + `dart-mcp-server`) :** Code typé strict, Riverpod, `go_router`, `freezed`, refactoring chirurgical.
* **Multimodal / Front-End (`getdesign`, `stitch`, `playwright`, `chrome-devtools-plugin`) :** Direction artistique, cohérence visuelle `DESIGN.md`, accessibilité mobile.
* **Rapide / Économe (`desktop-commander`, `windows-mcp`, boilerplate) :** Commandes shell, tâches mécaniques, tests simples.

**Orchestration parallèle :**
* Utilise `invoke_subagent` avec `Workspace: "share"` pour éditer plusieurs modules indépendants sans conflit.
* Utilise `run_workflow` pour fan-out sur batteries de tests, génération de fiches ou audits multi-écrans.
* Sous-agents natifs dédiés : `research` (docs/codebase en lecture seule), `browser` (pages web interactives), `image-generator` (visuels clés alignés sur `DESIGN.md`).

---

## 3. CARTE DES FICHIERS DU PROJET (NE LIRE QUE LA PHASE EN COURS)

Pour économiser les tokens, ne charge jamais tout d'un coup :
* `00_r_gles_mod_les_ia_orchestration.md` $\rightarrow$ **Toujours en mémoire** (ce fichier).
* `01_setup_nettoyage_des_mcp.md` $\rightarrow$ Setup autonome initial (MCP, plugins, Dual-IA Codex, `colab-mcp`, Flutter). *(Ne plus lire une fois terminé).*
* `02_contexte_complet_fonctionnalit_s_phases_1_4.md` $\rightarrow$ Cahier des charges complet (architecture perf, quota Spark, Phases 1–4, formules LaTeX, schéma Firestore). Lire uniquement la **Phase en cours**.
* `03_direction_artistique_pipeline_3d_studio.md` $\rightarrow$ DA (`getdesign` $\rightarrow$ `DESIGN.md`), `stitch`, `image-generator`, `blender`, ferme **Colab L4 / G4 (RTX PRO 6000 96 Go)** via `colab-mcp`, Rive/Lottie.
* `04_build_ci_cd_d_ploiement_sidestore.md` $\rightarrow$ QA automatisée, profiling 60/120 FPS, garde-fou SideStore, `codemagic.yaml`, GitHub Release & AltSource SideStore.

### Ordre d'exécution obligatoire (ne pas sauter la DA) :
1. **Setup (`01`)** en `MUSCU_SETUP` $\rightarrow$ applique **`MUSCU_DESIGN_3D`** $\rightarrow$ `/clear`.
2. **DA obligatoire (`03` Section 1)** en `MUSCU_DESIGN_3D` $\rightarrow$ génère `DESIGN.md` + 5 maquettes Stitch **avant** de coder $\rightarrow$ bascule `MUSCU_CORE_DEV` $\rightarrow$ `/clear`.
3. **Développement Phases 1–3 (`02`)** en `MUSCU_CORE_DEV` *(puis `03` Sections 2–4 en `MUSCU_DESIGN_3D` pour assets 2D Stitch/`image-generator` et 3D Blender/Colab)*.
4. **Phase 4, QA navigateur & Build (`04`)** en `MUSCU_QA_BUILD`.

---

## 4. HIÉRARCHIE DE CONTRÔLE PC & PROFILS `tool-scoper` (MAX 6 MCP ACTIFS)

1. **Priorité 1 — MCP / Plugins natifs :** `dart-mcp-server`, `serena`, `firebase`, `antigravity-codex-mcp`, `colab-mcp`, `blender`.
2. **Priorité 2 — Terminal :** `run_command` / `desktop-commander` (inclut `codex exec`).
3. **Priorité 3 — GUI / DOM sans vision :** `windows-mcp` (`use_dom=True` pour OAuth Google, Firebase, Stitch, GitHub, Codemagic, ChatGPT).
4. **Priorité 4 — Vision / Screenshots :** `playwright` / `chrome-devtools-plugin` / `browser` (audit visuel & accessibilité uniquement).

### Profils `tool-scoper` exacts (effet à la **prochaine conversation** — `/clear` obligatoire) :
Commande : `python C:/Users/yanis/.gemini/config/skills/tool-scoper/scripts/scope_tools.py apply --project "app-muscu" --project-dir "C:\Users\yanis\Music\App_Muscu" --mcps "<liste>" --plugins "<liste>"`

| Profil | Phases | MCPs actifs (max 6) | Plugins actifs |
| :--- | :--- | :--- | :--- |
| **`MUSCU_SETUP`** | Setup initial | `desktop-commander,windows-mcp,antigravity-codex-mcp` | *(aucun : `""`)* |
| **`MUSCU_DESIGN_3D`** | DA, 2D & 3D | `getdesign,stitch,blender,colab-mcp,desktop-commander` | `gdrive,flutter` |
| **`MUSCU_CORE_DEV`** | Phases 1–3 | `serena,context7,firebase,antigravity-codex-mcp,desktop-commander` *(5 base ; voir règle ≤ 6 ci-dessous)* | `flutter,firebase,gemini-api` |
| **`MUSCU_QA_BUILD`** | Phase 4, QA & CI/CD | `serena,firebase,antigravity-codex-mcp,playwright,desktop-commander,github` | `flutter,firebase,chrome-devtools-plugin` |

*(Règle stricte **≤ 6 MCP actifs** : en Phase 2, ajoute `openfoodfacts` **OU** `sequential_thinking` au socle de 5 MCP ; si les deux sont requis simultanément, retire temporairement `context7` ou `desktop-commander`. Option : `android-cli-plugin` pour tests Android locaux.)*  
*(Audit visuel sans contradiction : pendant `MUSCU_CORE_DEV`, audite chaque écran via `dart-mcp-server`, `a11y_agent` et `flutter test` ; réserve l'audit navigateur **`playwright` + `chrome-devtools-plugin`** au passage en **`MUSCU_QA_BUILD`** en fin de phase.)*

### Liste noire stricte (GARDER OFF pour économiser les tokens) :
* ❌ **MCP Roblox & ForgeUI (réservés à Roblox) :** `Roblox_Studio`, `robloxstudio-mcp`, `mcp-rojo-bridge`, `roblox-opencloud-mcp`, `image-gen-mcp`, `forgegui-mcp`.
* ❌ **MCP fitness/nutrition surdimensionnés :** `trainzilla_remote` (497 outils), `athletedata` (229), `memory_fit` (111), `nutrition_mcp_remote` (58).
* ❌ **Autres inutiles :** `thibpc_core`, `thibpc_sourcing`, `brave_search`, `scrapling`.

---

## 5. NOMS EXACTS DES COMMANDES MCP, PLUGINS & SKILLS (CHAÎNAGE STRICT)

* **Design & Assets 2D :**
  1. `getdesign` : `recommend_designs` / `search_designs` $\rightarrow$ `get_design` $\rightarrow$ `export_tokens` (crée `DESIGN.md`).
  2. `stitch` : `create_project` $\rightarrow$ `upload_design_md` $\rightarrow$ `create_design_system_from_design_md` $\rightarrow$ `generate_screen_from_text` $\rightarrow$ `edit_screens` / `generate_variants` $\rightarrow$ `download_assets`.
  3. Génération 2D : `image-generator` natif (badges RPG, icônes, cadres PR/FIFA, icône app, splash screens alignés sur `DESIGN.md`).
* **Code Flutter, Architecture & Doc :**
  1. Plugin `flutter` : serveur MCP **`dart-mcp-server`** + skills `flutter-apply-architecture-best-practices`, `flutter-setup-declarative-routing`, `flutter-implement-json-serialization`, `flutter-build-responsive-layout`, `flutter-fix-layout-issues`, `flutter-add-widget-test`, `flutter-add-integration-test`, `dart-add-unit-test`, `dart-collect-coverage`, `dart-run-static-analysis`, `dart-fix-runtime-errors`, agent `a11y_agent`.
  2. `context7` : `resolve-library-id` $\rightarrow$ `query-docs` (toujours vérifier la doc à jour avant de coder).
  3. `serena` : `initial_instructions` $\rightarrow$ `serena_repl` (édition chirurgicale par symboles).
* **Dual-IA Codex :**
  * `antigravity-codex-mcp` : `codex_ask`, `codex_run_task`, `codex_start_task`, `codex_task_status`, `codex_manage_threads`.
* **Cloud Firebase & Gemini IA :**
  1. `firebase` MCP : `firebase_login`, `firebase_list_projects`, `firebase_create_project`, `firebase_create_app`, `firebase_get_sdk_config`, `firebase_init`, `firebase_get_security_rules`, `firebase_deploy`, `firebase_deploy_status`.
  2. Plugin `firebase` *(toujours se fier au nom exact exposé par le plugin actif ; underscores `_` sur la version installée)* : `firebase_basics`, `firebase_auth_basics`, `firebase_firestore`, `firestore_rules_creation`, `firebase_security_rules_auditor`, `firebase_ai_logic_basics`, `firebase_remote_config_basics`, `xcode_project_setup`.
  3. Plugin `gemini-api` : serveur **`gemini-api-docs`** (`gemini_search_docs`, `gemini_get_doc`) + skills `gemini-api-dev`, `gemini-omni-flash-api`, `gemini-live-api-dev`.
* **3D & Cloud GPU Colab :**
  * `blender` : `get_addon_status`, `get_scene_info`, `execute_blender_code`, `look`, `generate_3d`, `search_assets`, `import_asset`.
  * `colab-mcp` : `open_colab_browser_connection` (pont direct vers l'onglet Colab **L4 / G4 RTX PRO 6000 96 Go**).
  * Plugin `gdrive` : skill `gdrive` (synchronisation `.blend` et rendus).
* **Raisonnement, QA, Perf & CI :**
  * `sequential_thinking` : `sequentialthinking` (algos complexes).
  * `playwright` : `browser_navigate`, `browser_take_screenshot`, `browser_snapshot`, `browser_console_messages`, `browser_network_requests`.
  * Plugin `chrome-devtools-plugin` : `a11y-debugging`, `debug-optimize-lcp`, `memory-leak-debugging`, `inspect-in-devtools`.
  * `github` MCP : gestion repo, releases et artefacts CI.
* **Hygiène obligatoire :** `/compact` dès 40 % de contexte ; `/clear` entre chaque phase ; `dart analyze` + `flutter test` verts avant clôture de phase ; pas d'animations complexes codées à la main (utiliser Rive / Lottie / Colab 3D).

---

## 6. INTERDICTIONS STRICTES « 0 € / SIDESTORE » (CRITIQUE)

Budget strict : **0 €** (pas de licence Apple Developer à 99 €/an, pas de TestFlight, pas de Cloud Functions payantes / Plan Blaze, pas de Mac cloud payant).  
**INTERDICTION ABSOLUE** dans le code Flutter, `ios/Runner/Info.plist`, `ios/Runner/Runner.entitlements` ou Git :
* ❌ **iCloud**
* ❌ **Sign in with Apple**
* ❌ **Notifications Push à distance (APNs / FCM sur iOS)**
* ❌ **Apple Santé (HealthKit) / Apple Watch**
* ❌ **Comptes anonymes Firebase** (risque de perte de données si réinstallation)
* ❌ **Firebase Cloud Functions / Plan Blaze payant**
* ❌ **Clés API ou secrets en clair dans Git** *(attention : `--dart-define` embarque aussi la clé dans le binaire compilé ! Pour `GEMINI_API_KEY` : dépôt & Releases GitHub **strictement privés** + restriction de clé, **OU** mode **BYOK** — saisie par chaque utilisateur de sa clé gratuite dans les paramètres, stockée dans `flutter_secure_storage`, **obligatoire** si release ou `apps.json` public)*.

**Autorisés :** ✅ Firebase Auth (Email + Mot de passe), ✅ Firestore Offline (`persistenceEnabled: true`, plan Spark gratuit), ✅ Notifications locales (chrono), ✅ Caméra (scanner), ✅ Bluetooth, ✅ GPS, ✅ API Gemini gratuite, ✅ Deep links Spotify & Basic-Fit.
