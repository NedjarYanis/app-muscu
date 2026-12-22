# Attribution — Catalogue Hybride Exercices (`assets/exercises_media/` & CDN)

L'application utilise une **architecture média hybride** pour garantir zéro lag et
un binaire léger (`APK < 40 Mo` / `IPA < 50 Mo`) tout en donnant accès aux **1 323 exercices** :

- **Source unique & homogène :** [`JahelCuadrado/ExerciseGymGifsDB`](https://github.com/JahelCuadrado/ExerciseGymGifsDB) (tag **`v1.1.0`**)
- **CDN jsDelivr :** `https://cdn.jsdelivr.net/gh/JahelCuadrado/ExerciseGymGifsDB@v1.1.0`
- **Origine des illustrations :** Jeu de données communautaire ExerciseDB v1 (illustrations anatomiques 360×360 sur fond blanc)
- **Total exercices intégrés :** **1323**
  - **100 exercices Basic-Fit embarqués 100 % hors-ligne** (`assets/exercises_media/*.webp`, **8.29 Mo**)
  - **1223 exercices distants** chargés via CDN jsDelivr `@v1.1.0` et mis en **cache disque persistant** (90 j / 400 objets, préchargement auto des séances)

## Répartition par équipement normalisé

- **Poids du corps** : 455
- **Haltères** : 287
- **Barre** : 171
- **Poulie** : 156
- **Accessoires** : 106
- **Machine Basic-Fit** : 100
- **Smith Machine** : 48

## Les 100 exercices WebP embarqués localement

| # | ID App_Muscu | Nom FR | Équipement | Source ID (`ExerciseGymGifsDB@v1.1.0`) | Taille |
| ---: | :--- | :--- | :--- | :--- | ---: |
| 1 | `bench_press_barbell` | Développé Couché Barre | Barre | `pectorals/barbell-bench-press` | 103.2 Ko |
| 2 | `incline_dumbbell_press` | Développé Incliné Haltères | Haltères | `pectorals/dumbbell-incline-bench-press` | 72.8 Ko |
| 3 | `converging_chest_press` | Développé Machine Convergente | Machine Basic-Fit | `pectorals/lever-chest-press-0577` | 112.5 Ko |
| 4 | `cable_fly` | Écartés Poulie Vis-à-Vis | Poulie | `pectorals/cable-standing-fly` | 82.9 Ko |
| 5 | `chest_dips` | Dips Pectoraux | Poids du corps | `pectorals/chest-dip` | 66.5 Ko |
| 6 | `triceps_rope_pushdown` | Extension Triceps Corde Poulie | Poulie | `triceps/cable-pushdown-with-rope-attachment` | 59.7 Ko |
| 7 | `overhead_triceps_extension` | Extension Triceps au-dessus de la Tête | Poulie | `triceps/cable-overhead-triceps-extension-rope-attachment` | 58.0 Ko |
| 8 | `pull_up` | Tractions Pronation | Poids du corps | `lats/pull-up` | 52.0 Ko |
| 9 | `barbell_row` | Rowing Barre Busté Penché | Barre | `upper-back/barbell-bent-over-row` | 89.3 Ko |
| 10 | `lat_pulldown` | Tirage Vertical Poulie Haute | Poulie | `lats/cable-pulldown` | 82.6 Ko |
| 11 | `seated_cable_row` | Rowing Assis Poulie Basse | Poulie | `upper-back/cable-seated-row` | 91.4 Ko |
| 12 | `face_pull` | Face Pull Corde Poulie | Poulie | `delts/cable-standing-rear-delt-row-with-rope` | 93.2 Ko |
| 13 | `barbell_curl` | Curl Barre Debout | Barre | `biceps/barbell-curl` | 84.4 Ko |
| 14 | `incline_dumbbell_curl` | Curl Incliné Haltères | Haltères | `biceps/dumbbell-incline-biceps-curl` | 113.6 Ko |
| 15 | `barbell_squat` | Squat Barre Arrière | Barre | `glutes/barbell-full-squat` | 83.8 Ko |
| 16 | `leg_press` | Presse à Cuisses Inclinée 45° | Machine Basic-Fit | `glutes/sled-45-leg-press` | 98.3 Ko |
| 17 | `bulgarian_split_squat` | Fentes Bulgares Haltères | Haltères | `quads/dumbbell-single-leg-split-squat` | 84.4 Ko |
| 18 | `leg_extension` | Leg Extension Machine | Machine Basic-Fit | `quads/lever-leg-extension` | 92.7 Ko |
| 19 | `romanian_deadlift` | Soulevé de Terre Roumain Barre | Barre | `glutes/barbell-romanian-deadlift` | 78.4 Ko |
| 20 | `seated_leg_curl` | Leg Curl Assis Machine | Machine Basic-Fit | `hamstrings/lever-seated-leg-curl` | 124.4 Ko |
| 21 | `overhead_barbell_press` | Développé Militaire Barre | Barre | `delts/barbell-standing-close-grip-military-press` | 66.8 Ko |
| 22 | `dumbbell_shoulder_press` | Développé Épaules Haltères | Haltères | `delts/dumbbell-seated-shoulder-press` | 77.5 Ko |
| 23 | `lateral_raise` | Élévations Latérales Haltères | Haltères | `delts/dumbbell-lateral-raise` | 73.7 Ko |
| 24 | `standing_calf_raise` | Mollets Debout Machine | Machine Basic-Fit | `calves/lever-standing-calf-raise` | 84.9 Ko |
| 25 | `cable_crunch` | Crunch à la Poulie Haute | Poulie | `abs/cable-kneeling-crunch` | 76.7 Ko |
| 26 | `plank` | Gainage Planche | Poids du corps | `abs/weighted-front-plank` | 56.2 Ko |
| 27 | `incline_chest_press_machine` | Développé Incliné Machine | Machine Basic-Fit | `pectorals/lever-incline-chest-press` | 112.6 Ko |
| 28 | `pec_deck_fly` | Pec Deck / Butterfly Machine | Machine Basic-Fit | `pectorals/lever-seated-fly` | 96.1 Ko |
| 29 | `assisted_dips_machine` | Dips Assistés Machine | Machine Basic-Fit | `pectorals/assisted-chest-dip-kneeling` | 60.1 Ko |
| 30 | `incline_barbell_press` | Développé Incliné Barre | Barre | `pectorals/barbell-incline-bench-press` | 98.9 Ko |
| 31 | `decline_barbell_press` | Développé Décliné Barre | Barre | `pectorals/barbell-decline-bench-press` | 105.3 Ko |
| 32 | `smith_bench_press` | Développé Couché Smith Machine | Smith Machine | `pectorals/smith-bench-press` | 87.6 Ko |
| 33 | `smith_incline_press` | Développé Incliné Smith Machine | Smith Machine | `pectorals/smith-incline-bench-press` | 106.7 Ko |
| 34 | `dumbbell_bench_press` | Développé Couché Haltères | Haltères | `pectorals/dumbbell-bench-press` | 98.5 Ko |
| 35 | `cable_low_fly` | Écartés Poulie Basse | Poulie | `pectorals/cable-low-fly` | 88.5 Ko |
| 36 | `cable_high_fly` | Écartés Poulie Haute | Poulie | `pectorals/cable-decline-fly` | 76.9 Ko |
| 37 | `push_up` | Pompes Classiques | Poids du corps | `pectorals/push-up` | 80.8 Ko |
| 38 | `lat_pulldown_close_grip` | Tirage Vertical Prise Serrée | Poulie | `lats/cable-lateral-pulldown-with-v-bar` | 73.2 Ko |
| 39 | `lat_pulldown_underhand` | Tirage Vertical Supination | Poulie | `lats/cable-underhand-pulldown` | 82.9 Ko |
| 40 | `lat_pulldown_machine` | Tirage Vertical Machine Guidée | Machine Basic-Fit | `lats/lever-front-pulldown` | 106.4 Ko |
| 41 | `seated_row_machine` | Tirage Horizontal Machine Guidée | Machine Basic-Fit | `upper-back/lever-seated-row` | 122.8 Ko |
| 42 | `t_bar_row_machine` | Rowing T-Bar Appuyé Machine | Machine Basic-Fit | `upper-back/lever-t-bar-row` | 70.5 Ko |
| 43 | `assisted_pull_up_machine` | Tractions Assistées Machine | Machine Basic-Fit | `lats/assisted-pull-up` | 86.1 Ko |
| 44 | `back_extension_45` | Banc à Lombaires 45° | Machine Basic-Fit | `spine/hyperextension` | 77.9 Ko |
| 45 | `cable_row_wide_grip` | Tirage Horizontal Poulie Prise Large | Poulie | `upper-back/cable-seated-wide-grip-row` | 102.8 Ko |
| 46 | `cable_one_arm_row` | Tirage Bûcheron Poulie Unilatéral | Poulie | `upper-back/cable-one-arm-bent-over-row` | 93.8 Ko |
| 47 | `cable_straight_arm_pulldown` | Pullover Poulie Haute Corde | Poulie | `lats/cable-straight-arm-pulldown-with-rope` | 76.4 Ko |
| 48 | `dumbbell_one_arm_row` | Rowing Haltère Unilatéral | Haltères | `upper-back/dumbbell-one-arm-bent-over-row` | 94.2 Ko |
| 49 | `chin_up` | Tractions Supination | Poids du corps | `lats/chin-up` | 54.8 Ko |
| 50 | `barbell_shrug` | Shrugs Barre | Barre | `traps/barbell-shrug` | 79.6 Ko |
| 51 | `dumbbell_shrug` | Shrugs Haltères | Haltères | `traps/dumbbell-shrug` | 63.2 Ko |
| 52 | `shoulder_press_machine` | Développé Épaules Machine Guidée | Machine Basic-Fit | `delts/lever-shoulder-press` | 72.1 Ko |
| 53 | `reverse_pec_deck` | Oiseau Machine / Reverse Pec Deck | Machine Basic-Fit | `delts/lever-seated-reverse-fly` | 101.4 Ko |
| 54 | `lateral_raise_machine` | Élévations Latérales Machine | Machine Basic-Fit | `delts/lever-lateral-raise` | 112.4 Ko |
| 55 | `smith_shoulder_press` | Développé Militaire Smith Machine | Smith Machine | `delts/smith-seated-shoulder-press` | 87.6 Ko |
| 56 | `arnold_press` | Développé Arnold Haltères | Haltères | `delts/dumbbell-arnold-press` | 78.0 Ko |
| 57 | `dumbbell_front_raise` | Élévations Frontales Haltères | Haltères | `delts/dumbbell-front-raise` | 69.7 Ko |
| 58 | `dumbbell_rear_delt_fly` | Oiseau Buste Penché Haltères | Haltères | `delts/dumbbell-reverse-fly` | 98.2 Ko |
| 59 | `cable_lateral_raise` | Élévations Latérales Poulie Basse | Poulie | `delts/cable-one-arm-lateral-raise` | 82.9 Ko |
| 60 | `cable_reverse_fly` | Oiseau Poulie Vis-à-Vis | Poulie | `delts/cable-standing-cross-over-high-reverse-fly` | 55.8 Ko |
| 61 | `horizontal_leg_press` | Presse à Cuisses Horizontale | Machine Basic-Fit | `quads/lever-alternate-leg-press` | 146.9 Ko |
| 62 | `hack_squat_machine` | Hack Squat Machine | Machine Basic-Fit | `glutes/sled-hack-squat` | 94.7 Ko |
| 63 | `lying_leg_curl` | Leg Curl Allongé Machine | Machine Basic-Fit | `hamstrings/lever-lying-leg-curl` | 91.2 Ko |
| 64 | `hip_thrust_machine` | Hip Thrust Machine / Booty Builder | Machine Basic-Fit | `glutes/lever-hip-extension-v-2` | 133.9 Ko |
| 65 | `hip_abduction_machine` | Abducteurs Machine | Machine Basic-Fit | `abductors/lever-seated-hip-abduction` | 124.3 Ko |
| 66 | `hip_adduction_machine` | Adducteurs Machine | Machine Basic-Fit | `adductors/lever-seated-hip-adduction` | 84.7 Ko |
| 67 | `seated_calf_raise` | Mollets Assis Machine | Machine Basic-Fit | `calves/lever-seated-calf-raise` | 80.0 Ko |
| 68 | `leg_press_calf_raise` | Mollets à la Presse | Machine Basic-Fit | `calves/sled-calf-press-on-leg-press` | 94.5 Ko |
| 69 | `smith_squat` | Squat Smith Machine | Smith Machine | `glutes/smith-squat` | 76.6 Ko |
| 70 | `smith_split_squat` | Fentes Bulgares Smith Machine | Smith Machine | `quads/smith-single-leg-split-squat` | 86.7 Ko |
| 71 | `smith_rdl` | Soulevé de Terre Roumain Smith | Smith Machine | `glutes/smith-deadlift` | 89.4 Ko |
| 72 | `barbell_deadlift` | Soulevé de Terre Classique | Barre | `glutes/barbell-deadlift` | 71.2 Ko |
| 73 | `sumo_deadlift` | Soulevé de Terre Sumo | Barre | `glutes/barbell-sumo-deadlift` | 79.5 Ko |
| 74 | `barbell_front_squat` | Front Squat Barre | Barre | `glutes/barbell-front-squat` | 84.8 Ko |
| 75 | `barbell_hip_thrust` | Hip Thrust Barre | Barre | `glutes/barbell-glute-bridge-two-legs-on-bench-male` | 77.0 Ko |
| 76 | `goblet_squat` | Goblet Squat Haltère | Haltères | `quads/dumbbell-goblet-squat` | 69.3 Ko |
| 77 | `dumbbell_rdl` | Soulevé de Terre Roumain Haltères | Haltères | `glutes/dumbbell-romanian-deadlift` | 64.8 Ko |
| 78 | `dumbbell_lunge` | Fentes Haltères | Haltères | `glutes/dumbbell-lunge` | 60.9 Ko |
| 79 | `walking_lunge` | Fentes Marchées | Poids du corps | `glutes/walking-lunge` | 78.9 Ko |
| 80 | `cable_glute_kickback` | Kickback Fessiers Poulie Basse | Poulie | `glutes/cable-standing-hip-extension` | 62.7 Ko |
| 81 | `ez_bar_curl` | Curl Barre EZ | Barre | `biceps/ez-barbell-curl` | 66.7 Ko |
| 82 | `preacher_curl_machine` | Curl Pupitre Machine | Machine Basic-Fit | `biceps/lever-preacher-curl` | 106.8 Ko |
| 83 | `ez_bar_preacher_curl` | Curl Pupitre / Scott Barre EZ | Barre | `biceps/ez-barbell-close-grip-preacher-curl` | 102.4 Ko |
| 84 | `dumbbell_biceps_curl` | Curl Biceps Haltères | Haltères | `biceps/dumbbell-alternate-biceps-curl` | 65.7 Ko |
| 85 | `dumbbell_hammer_curl` | Curl Marteau Haltères | Haltères | `biceps/dumbbell-hammer-curl` | 68.9 Ko |
| 86 | `dumbbell_concentration_curl` | Curl Concentré Haltère | Haltères | `biceps/dumbbell-concentration-curl` | 100.1 Ko |
| 87 | `cable_biceps_curl` | Curl Biceps Poulie Basse Barre | Poulie | `biceps/cable-curl` | 71.4 Ko |
| 88 | `cable_hammer_curl` | Curl Marteau Poulie Basse Corde | Poulie | `biceps/cable-hammer-curl-with-rope` | 69.2 Ko |
| 89 | `triceps_bar_pushdown` | Extension Triceps Barre Droite Poulie | Poulie | `triceps/cable-pushdown` | 71.0 Ko |
| 90 | `triceps_vbar_pushdown` | Extension Triceps Barre V Poulie | Poulie | `triceps/cable-triceps-pushdown-v-bar` | 60.9 Ko |
| 91 | `triceps_dip_machine` | Dips Triceps Machine | Machine Basic-Fit | `triceps/lever-seated-dip` | 120.4 Ko |
| 92 | `skullcrusher_barbell` | Barre au Front / Skullcrusher | Barre | `triceps/barbell-lying-triceps-extension-skull-crusher` | 86.1 Ko |
| 93 | `close_grip_bench_press` | Développé Couché Prise Serrée | Barre | `triceps/barbell-close-grip-bench-press` | 103.8 Ko |
| 94 | `dumbbell_overhead_triceps` | Extension Triceps Haltère Nuque | Haltères | `triceps/dumbbell-seated-bench-extension` | 68.6 Ko |
| 95 | `ab_crunch_machine` | Crunch Abdominaux Machine | Machine Basic-Fit | `abs/lever-seated-crunch` | 115.2 Ko |
| 96 | `cable_woodchopper` | Rotation Buste Poulie / Woodchopper | Poulie | `abs/cable-twist` | 70.8 Ko |
| 97 | `hanging_leg_raise` | Relevé de Jambes Suspendu | Poids du corps | `abs/hanging-leg-raise` | 54.1 Ko |
| 98 | `hanging_knee_raise` | Relevé de Genoux Chaise Romaine | Poids du corps | `abs/captains-chair-straight-leg-raise` | 86.9 Ko |
| 99 | `ab_wheel_rollout` | Roue Abdominale / Ab Wheel | Poids du corps | `abs/wheel-rollerout` | 50.8 Ko |
| 100 | `side_plank` | Gainage Latéral | Poids du corps | `abs/bodyweight-incline-side-plank` | 79.0 Ko |
