# 03 — DIRECTION ARTISTIQUE, PIPELINE 2D/3D & FERME COLAB GPU G4 (0 €)

**Prérequis :** Relire `00_r_gles_mod_les_ia_orchestration.md`.  
**Profil `tool-scoper` :** `MUSCU_DESIGN_3D` (`getdesign`, `stitch`, `blender`, `colab-mcp`, `desktop-commander` + plugins `gdrive`, `flutter`).  
**Destinataires :** Agent UI/Design et Agent 3D/Assets.

---

## 1. DIRECTION ARTISTIQUE ANTI-GÉNÉRIQUE (`getdesign` $\rightarrow$ `stitch`)

1. Appelle **`getdesign`** (`recommend_designs` / `search_designs` $\rightarrow$ `get_design` $\rightarrow$ `export_tokens`) pour générer **`DESIGN.md`** à la racine du projet (ex. *Tactique Sombre / Néon Chirurgical* façon Whoop & RPG, ou *Brutaliste Suisse Ultra-Contrasté* noir, blanc cassé et orange vif).
2. **Interdiction absolue** des thèmes génériques IA (dégradés violets/bleus basiques).
3. Envoie `DESIGN.md` dans **`stitch`** (`create_project` $\rightarrow$ `upload_design_md` $\rightarrow$ `create_design_system_from_design_md` $\rightarrow$ `generate_screen_from_text` $\rightarrow$ `download_assets`) pour produire les 5 écrans clés :
   * Dashboard / Calendrier & Statut Basic-Fit.
   * Live Workout (séries, chrono repos, **Plate Loader** visuel).
   * Nutrition & Scanner Photo IA (macros + caméra).
   * Coach IA & Corps **Heatmap 3D**.
   * Profil RPG, Arbre de compétences & **Carte PR style FIFA**.
4. **Audit Visuel & Accessibilité Double Couche (aligné sur les profils `tool-scoper`) :**
   * **Pendant le dev (`MUSCU_CORE_DEV`) :** contrôle continu à chaque écran via **`dart-mcp-server`**, l'agent **`a11y_agent`** (plugin `flutter`) et **`flutter test`** (conformité à `DESIGN.md`, contrastes WCAG AA, zones tactiles **$\ge$ 48×48 dp**).
   * **Audit navigateur complet (fin de phase, profil `MUSCU_QA_BUILD`) :** passe visuelle & accessibilité via **`playwright`** (`browser_navigate`, `browser_take_screenshot`, `browser_console_messages`) et **`chrome-devtools-plugin`** (`a11y-debugging`, `debug-optimize-lcp`, 0 erreur console).

---

## 2. PIPELINE 2D / UI 100 % `getdesign` + `stitch` + `image-generator` (0 € / 0 VRAM LOCALE)

Tous les assets générés doivent respecter **exactement** la palette, typographie et couleur d'accent de `DESIGN.md`.

1. **`getdesign` + `stitch` (Design System & Écrans haute fidélité) :**
   * Utiliser `DESIGN.md` pour créer le design system Stitch (`create_design_system_from_design_md`), générer tous les écrans (`generate_screen_from_text`), itérer via `edit_screens` / `generate_variants` et exporter directement les assets UI (`download_assets`).
2. **`image-generator` natif (Nano Banana) — badges, cartes & visuels héros :**
   * Icônes de l'arbre de compétences par muscle, badges RPG / guilde.
   * Cadres de **cartes PR / FIFA** (Bronze, Argent, Or, Diamant, Mythique).
   * Icône officielle de l'app (`1024×1024`), splash screens, visuels promotionnels GitHub / SideStore.
   * Post-traitement Python si nécessaire (détourage, redimensionnement et compression **WebP**).
3. **Interdiction :** Ne pas activer ForgeUI / `image-gen-mcp` sur `App_Muscu` (réservé au projet Roblox).

---

## 3. VISUELS D'EXERCICES & FERME 3D PILOTÉE PAR `colab-mcp` (GPU L4 & G4 RTX PRO 6000)

Avec l'abonnement **Google Pro (200 CCU/mois)**, l'interface Colab donne accès à **T4, L4, A100 et G4 (NVIDIA RTX PRO 6000 Blackwell — 96 Go VRAM)** *(H100 réservé Ultra)*.

1. **Couverture Jour 1 :** Connecte l'API gratuite **ExerciseDB** (1 000+ exercices, mis en cache localement) après avoir vérifié ses **conditions et quotas gratuits actuels**. Prévoir impérativement un **miroir JSON open-source embarqué de secours** (ex. `free-exercise-db` dans `assets/data/exercises.json`) pour ne jamais bloquer l'app en cas de changement d'API ou hors-ligne.
2. **Préparation locale (`blender` MCP + Mixamo + plugin `gdrive`) :**
   * **Animations :** Télécharger les mouvements sur **Mixamo** (100 % gratuit).
   * **Scène locale :** Utiliser `blender` (`get_addon_status`, `search_assets`, `import_asset`, `execute_blender_code`, `look`) pour habiller le perso, régler la caméra et aligner les lumières sur `DESIGN.md`.
   * **Synchronisation :** Déposer les `.blend` et récupérer les rendus sur **Google Drive** via le plugin **`gdrive`**.
3. **Ferme de rendu & génération 3D pilotée en direct via `colab-mcp` (`open_colab_browser_connection`) :**
   * **Stratégie GPU pour préserver les 200 CCU/mois :**
     * **GPU L4 (par défaut) :** Rendus batch Blender Cycles + OptiX des boucles d'exercices (meilleur ratio vitesse / CCU).
     * **GPU G4 (RTX PRO 6000 — 96 Go VRAM) :** Rendus lourds haute résolution, multi-angles du corps Heatmap 3D, et exécution directe de **Hunyuan3D-2 / TripoSG** en 96 Go VRAM (trophées, haltères, avatar `.glb` sans file d'attente ZeroGPU).
   * **Livrable obligatoire (`scripts/colab_blender_render.ipynb` et `.py`) :**
     * Monte **Google Drive** (jamais `/content` seul, car éphémère).
     * Installe Blender en mode headless (jamais de remote desktop, interdit par Colab).
     * Auto-détecte le GPU (`nvidia-smi`) $\rightarrow$ active **OptiX** sur **L4 / G4 / A100** et exporte les boucles compressées (MP4 H.264 / WebP ou PNG transparents).
     * Exécute impérativement **`runtime.unassign()` dans un bloc `try...finally`** pour ne jamais gaspiller les CCU même en cas d'erreur.
   * **GPU gratuits de secours :** **Kaggle Notebooks** (30 h/semaine sur 2× T4), **Hugging Face Spaces ZeroGPU**, **Lightning AI Studios** (ComfyUI).

---

## 4. BUDGETS DE PERFORMANCE MOBILE & MICRO-ANIMATIONS (0 LAG)

* **Corps anatomique Heatmap 3D (`.glb` compressé Draco) :**
  * `< 15 000` triangles, `< 3 MB`.
  * Matériaux nommés individuellement par groupe musculaire (`muscle_chest`, `muscle_back`, `muscle_quads`, `muscle_shoulders`, etc.) pour colorer dynamiquement la fatigue à **60 fps** sans recharger le modèle.
* **Boucles d'exercices :** MP4 H.264 ou WebP animé `720×720`, 30 fps, `< 400 KB` par exercice (cache disque local).
* **Micro-animations UI :** **Rive** `.riv` (flammes de streak, anneaux d'objectifs, chrono 60 fps) et **LottieFiles** `.json` (confettis PR, validations).
