# Licences & Attributions — Assets 3D (`assets/models/`)

Tous les assets 3D embarqués dans **App_Muscu** sont **100 % gratuits, hors-ligne et sous licences libres compatibles distribution mobile (0 €)**.

## 1. Maillages humains anatomiques, morphs & rig (`anatomy_*.glb`, `exercises_*.glb`)
- **Source :** [MakeHuman Community — MPFB2 v2.0.18](https://extensions.blender.org/add-ons/mpfb/) (`hm08` base mesh, targets `macrodetails/`, `breast/`, rig & weights `game_engine`).
- **Licence des données / assets :** **CC0 1.0 Universal (Public Domain Dedication)**.
  - Aucune attribution obligatoire requise ; libre modification, retopologie, coloration musculaire (`muscle_*`), animation des 26 exercices et compression Draco effectuées localement avec **Blender 5.2.3 LTS** via `scripts/build_3d_models.py`.

## 2. Décodeur Draco hors-ligne (`assets/models/draco/`)
- **Source :** [Google Draco 1.5.6](https://github.com/google/draco) (`draco_wasm_wrapper.js`, `draco_decoder.wasm`).
- **Licence :** **Apache License 2.0**.

## 3. Moteur de rendu Web/WebView (`model-viewer` & `flutter_3d_controller`)
- **Google `<model-viewer>`** (embarqué via `packages/flutter_3d_controller/assets/model_viewer.min.js`) : **Apache License 2.0**.
- **`flutter_3d_controller`** : **MIT License**.
- **Animations biomécaniques (26 exercices)** : créées de façon procédurale sur le rig CC0 dans `scripts/build_3d_models.py` (Domaine public / licence projet).
