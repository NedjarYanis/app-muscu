# 01 — SETUP AUTONOME COMPLET : MCP, PLUGINS, DUAL-IA, COLAB G4 & FLUTTER

**Prérequis :** Lire `00_r_gles_mod_les_ia_orchestration.md`.  
**Profil `tool-scoper` :** `MUSCU_SETUP` (`desktop-commander`, `windows-mcp`, `antigravity-codex-mcp`).  
**Objectif :** Vérifier et préparer 100 % de l'environnement gratuit (0 €) avant de démarrer le projet. **Ne code pas l'application dans cette session.**

---

## ÉTAPE 1 : Audit des MCP/Plugins existants & Installation de `colab-mcp`

1. **Vérifier le catalogue local existant** (ne pas réinstaller ce qui est déjà présent) :
   ```powershell
   python C:/Users/yanis/.gemini/config/skills/tool-scoper/scripts/scope_tools.py list
   ```
   Confirmer la présence de :
   * **MCPs :** `desktop-commander`, `windows-mcp`, `antigravity-codex-mcp`, `serena`, `context7`, `firebase`, `getdesign`, `stitch`, `blender`, `playwright`, `sequential_thinking`, `openfoodfacts`, `github`.
   * **Plugins officiels :** `flutter` (embarque `dart-mcp-server`), `firebase`, `gemini-api` (embarque `gemini-api-docs`), `chrome-devtools-plugin`, `gdrive`.

2. **Configurer `windows-mcp` en mode autonome (sans popup) :**
   Vérifier ou créer `%USERPROFILE%\.windows-mcp\config.toml` :
   ```toml
   [desktop_control]
   enabled = true
   consent_countdown_seconds = 0
   ```

3. **Ajouter le serveur officiel Google Colab (`googlecolab/colab-mcp`) :**
   Dans `C:\Users\yanis\.gemini\config\mcp_config.json` (et l'enregistrer dans le catalogue `scope-manager` pour qu'il soit pilotable par `tool-scoper`), ajouter :
   ```json
   "colab-mcp": {
     "disabled": false,
     "command": "C:\\Users\\yanis\\.local\\bin\\uvx.exe",
     "args": ["git+https://github.com/googlecolab/colab-mcp"]
   }
   ```
   *Note : `colab-mcp` se connecte à ton onglet Colab ouvert dans le navigateur via `open_colab_browser_connection` (GPU **L4** / **G4 RTX PRO 6000 96 Go** disponibles avec Google Pro).*

---

## ÉTAPE 2 : Smoke Test Dual-IA (ChatGPT Plus / OpenAI Codex CLI)

1. Vérifier `codex --version` et confirmer le mode **« Sign in with ChatGPT »** (aucune variable `OPENAI_API_KEY` payante ne doit écraser la session).
   *(Si déconnecté, lancer `codex login` et valider via `windows-mcp` avec `use_dom=True`.)*
2. Lancer un smoke test via **`antigravity-codex-mcp`** (`codex_ask`) — fallback `codex exec` via `desktop-commander` :
   * *« Réponds uniquement par : CODEX_PLUS_OK et indique ton modèle actif. »*
3. Vérifier que la réponse revient proprement sans erreur de quota ni de clé API.

---

## ÉTAPE 3 : Environnement Flutter, Firebase CLI, Blender & Git

1. Vérifier (et installer en admin uniquement ce qui manque) :
   ```powershell
   flutter doctor -v
   dart --version
   git --version
   firebase --version
   flutterfire --version
   ```
2. Vérifier **Blender** en local (`blender --version` ou `get_addon_status`).
3. **Check OneDrive obligatoire avant `git init` / `flutter create` :**
   * Vérifier si `C:\Users\yanis\Music\App_Muscu` est synchronisé par **OneDrive** (`$env:OneDrive`, attributs du dossier). Si oui, déplacer le dépôt de code Flutter **hors OneDrive** (ex. `C:\Projects\App_Muscu`) et pointer `.serena` dessus : la synchro continue de `.dart_tool/` et `build/` provoque des verrous de fichiers et ralentissements.
4. **Config Firebase pour Codemagic :**
   * Exécuter `flutterfire configure` une fois le projet Firebase créé : les fichiers générés (`lib/firebase_options.dart`, `ios/Runner/GoogleService-Info.plist`, `android/app/google-services.json`) devront être soit versionnés sur un **dépôt GitHub privé** (avec `firestore.rules` strict), soit injectés en base64 chiffré dans Codemagic (cf. `04_build_ci_cd_d_ploiement_sidestore.md`).
5. Initialiser le dépôt Git (si absent) et vérifier que le projet `.serena` **et** l'argument `--project` de `serena` dans `master_catalog.json` pointent bien sur `C:\Users\yanis\Music\App_Muscu`.

---

## ÉTAPE 4 : Application du profil `tool-scoper` & Arrêt obligatoire

1. Appliquer le profil **`MUSCU_DESIGN_3D`** pour exécuter d'abord la courte session **DA obligatoire (`03`, Section 1 : `DESIGN.md` + 5 maquettes Stitch)** — afin d'éviter de coder une UI générique à refaire en Phase 1 :
   ```powershell
   python C:/Users/yanis/.gemini/config/skills/tool-scoper/scripts/scope_tools.py apply `
     --project "app-muscu" `
     --project-dir "C:\Users\yanis\Music\App_Muscu" `
     --mcps "getdesign,stitch,blender,colab-mcp,desktop-commander" `
     --plugins "gdrive,flutter"
   ```
   *(Rappel plateforme : tout changement `tool-scoper` prend effet à la **prochaine nouvelle conversation** / après `/clear`. Une fois `DESIGN.md` et les maquettes validés, basculer sur `MUSCU_CORE_DEV` pour coder la Phase 1.)*
2. Afficher un **tableau récapitulatif** :
   * MCPs actifs vs désactivés (vérifier qu'aucun MCP Roblox ni `trainzilla_remote`/`athletedata` n'est actif).
   * Plugins officiels actifs.
   * Statut **Codex Dual-IA** (`CODEX_PLUS_OK` + modèle actif).
   * Statut **`colab-mcp`**, `flutter doctor`, `firebase`, `blender` et éventuels clics OAuth restants.
3. **Arrête-toi ici** et attends le `/clear` de l'utilisateur avant de lancer la suite.
