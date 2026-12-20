---
version: "2.0.0"
name: "App_Muscu — APPLE KINETIC"
base_reference: "getdesign:apple (https://getdesign.md/apple/design-md)"
description: "Direction artistique lumineuse, ultra-aérée, lisse et minimaliste inspirée d'Apple Health, Apple Fitness+ et Apple Watch Ultra. Studio 3D Exercice interactif (ralenti 0.5×, rotation 360°, zoom posture, vue fragmentée par phases, repères à sentir / à éviter). Zéro surcharge, zéro violet/bleu IA générique."
platform: "Flutter (iOS / Android) — Light-First, Airy One-Handed Ergonomics"

colors:
  canvas: "#F5F5F7"
  surface-card: "#FFFFFF"
  surface-studio: "#EFEFF4"
  surface-pill: "#F2F2F7"
  border-hairline: "#E5E5EA"

  ink-primary: "#1D1D1F"
  ink-secondary: "#6E6E73"
  ink-muted: "#AEAEB2"

  cta-primary: "#1D1D1F"
  on-cta-primary: "#FFFFFF"

  accent-action: "#FF5A1F"
  accent-action-soft: "#FFF1EC"

  semantic-feel: "#34C759"
  semantic-feel-soft: "#EAF9EE"
  semantic-avoid: "#FF3B30"
  semantic-avoid-soft: "#FFECEB"
  semantic-strain: "#FF9500"
  semantic-strain-soft: "#FFF5E6"
  semantic-align: "#0071E3"
  semantic-align-soft: "#EBF4FF"

  card-mythic-bg: "#1D1D1F"
  card-mythic-rim: "#D2D2D7"
  rarity-bronze: "#CD7F32"
  rarity-silver: "#CBD5E1"
  rarity-gold: "#EAB308"
  rarity-diamond: "#38BDF8"
  rarity-mythic: "#FF5A1F"

  plate-25kg: "#FF3B30"
  plate-20kg: "#0071E3"
  plate-15kg: "#FFCC00"
  plate-10kg: "#34C759"
  plate-5kg: "#FFFFFF"
  plate-2-5kg: "#FF5A1F"
  plate-1-25kg: "#AEAEB2"

typography:
  display:
    fontFamily: "Plus Jakarta Sans, SF Pro Display, Inter, sans-serif"
    weights: [600, 700]
    lineHeight: 1.12
    letterSpacing: "-0.02em"
  body:
    fontFamily: "Inter, SF Pro Text, system-ui, sans-serif"
    weights: [400, 500, 600]
    lineHeight: 1.5
    letterSpacing: "-0.01em"
  numeric:
    fontFamily: "Inter, SF Pro Text, JetBrains Mono, monospace"
    weights: [500, 600]
    fontFeatureSettings: "'tnum' 1"
    lineHeight: 1.2

spacing:
  unit: "8px"
  xxs: "4px"
  xs: "8px"
  sm: "12px"
  md: "16px"
  screen-x: "20px"
  lg: "24px"
  xl: "32px"

rounded:
  input: "12px"
  subcard: "16px"
  card: "24px"
  studio-3d: "24px"
  pill: "9999px"

elevation:
  card: "0 4px 24px rgba(0, 0, 0, 0.04)"
  floating-bar: "0 8px 32px rgba(0, 0, 0, 0.08)"
  product-3d: "0 12px 36px rgba(0, 0, 0, 0.10)"

touchTargets:
  minimum: "48px"
  primaryCta: "54px"
---

# App_Muscu — Direction Artistique V2 « APPLE KINETIC »

## 1. Philosophie Visuelle : Aéré, Lisse, Libre & Minimaliste

Inspirée de la sobriété de **`getdesign:apple`**, d'**Apple Health**, d'**Apple Fitness** et de l'énergie maîtrisée d'**Apple Watch Ultra**. L'interface s'efface au profit de la clarté, du geste et de l'apprentissage biomécanique en 3D.

### Principes Directeurs
- **Espace & Liberté :** Maximum 3 à 4 blocs calmes par écran, marges respirantes `20 dp`, surfaces blanches `#FFFFFF` posées sur un fond parchemin doux `#F5F5F7`.
- **Smoothness & Tactilité :** Coins continus très doux (`24 px` cartes & Studio 3D, `16 px` sous-cartes, `9999 px` boutons pills), zéro bordure lourde ou grille technique agressive.
- **Élévation Murmure :** Ombres ambiantes imperceptibles (`rgba(0,0,0,0.04)`), barre de navigation flottante translucide façon iOS 26.
- **Anti-Générique :** **Zéro** dégradé violet/indigo IA générique, **zéro** glassmorphisme criard, **zéro** typographie tout-en-majuscules oppressante.

---

## 2. Palette de Couleurs Exacte (Light-First Apple Minimalist)

### Surfaces & Encres
| Rôle | Token | Hex | Usage |
| :--- | :--- | :--- | :--- |
| Canvas (Apple Off-White) | `canvas` | `#F5F5F7` | Fond principal global, doux et lumineux |
| Carte Principale | `surface-card` | `#FFFFFF` | Cartes flottantes, sheets, dock chrono |
| Cyclorama Studio 3D | `surface-studio` | `#EFEFF4` | Fond studio produit du personnage 3D |
| Pills / Inputs doux | `surface-pill` | `#F2F2F7` | Segmented controls, champs, value pills |
| Hairline Ultra-Subtil | `border-hairline` | `#E5E5EA` | Séparateurs discrets internes |
| Encre Principale | `ink-primary` | `#1D1D1F` | Titres, valeurs, texte principal (> 16:1 sur blanc) |
| Encre Secondaire | `ink-secondary` | `#6E6E73` | Sous-titres, métadonnées lisibles |
| Encre Muted | `ink-muted` | `#AEAEB2` | Icônes inactives, repères secondaires |

### Accents & Actions
| Rôle | Token | Hex | Texte / Tint | Usage |
| :--- | :--- | :--- | :--- | :--- |
| **CTA Primaire (Apple Graphite)** | `cta-primary` | `#1D1D1F` | `#FFFFFF` | Actions principales (`Démarrer`, `Valider`) |
| **Action Orange (Watch Ultra)** | `accent-action` | `#FF5A1F` | Soft `#FFF1EC` | Basic-Fit, streak, surcharge, barre de repos, MYTHIQUE |

### Sémantique Apple Health & Biomécanique 3D
| Rôle | Token | Hex | Tint doux | Usage |
| :--- | :--- | :--- | :--- | :--- |
| **À sentir / Optimal / Protéines** | `semantic-feel` | `#34C759` | `#EAF9EE` | Muscles ciblés en 3D, séries validées, protéines, prêt |
| **À éviter / Douleur / Alerte** | `semantic-avoid` | `#FF3B30` | `#FFECEB` | Zones à ne pas solliciter (ex. lombaires), alerte |
| **Modéré / Glucides / Attention** | `semantic-strain` | `#FF9500` | `#FFF5E6` | Glucides, vigilance fatigue modérée |
| **Posture / Alignement / Lipides** | `semantic-align` | `#0071E3` | `#EBF4FF` | Axe vertébral 3D, repères biomécaniques, lipides, récupération |

### Carte PR Style FIFA (Édition Apple Titanium)
- Fond principal Mythique : Graphite satin `#1D1D1F`, liseré Titanium `#D2D2D7`, accent `#FF5A1F`.
- Paliers : Bronze `#CD7F32` · Argent `#CBD5E1` · Or `#EAB308` · Diamant `#38BDF8` · Mythique `#FF5A1F`.

### Disques Olympiques (Plate Loader — Finition Mate)
- `25 kg` : `#FF3B30` · `20 kg` : `#0071E3` · `15 kg` : `#FFCC00` · `10 kg` : `#34C759` · `5 kg` : `#FFFFFF` · `2.5 kg` : `#FF5A1F` · `1.25 kg` : `#AEAEB2`.

---

## 3. Typographie (Apple Clean)

1. **Display & Titres — `Plus Jakarta Sans`** *(fallback `SF Pro Display`, `Inter`)*
   - Graisses : `600 SemiBold`, `700 Bold`, casse normale élégante (**Title Case**, pas tout en majuscules).
   - Tracking serré `-0.02em`, interlignage `1.12`.
2. **Corps & UI — `Inter`** *(fallback `SF Pro Text`, `system-ui`)*
   - Graisses : `400 Regular`, `500 Medium`, `600 SemiBold`, interlignage aéré `1.5`.
3. **Chiffres Tabulaires — `Inter` `tabular-nums`** *(ou `JetBrains Mono` `500` pour chronos)*
   - Garantit la stabilité parfaite des poids (`82,5 kg`), chronos (`01:24`), macros et scores `DOTS`.

---

## 4. Spécification du « Studio 3D Exercice & Posture » (Cœur Pédagogique)

Le visualiseur 3D n'est pas un simple schéma de fatigue : c'est un **laboratoire biomécanique interactif** conçu pour comprendre parfaitement chaque mouvement :
- **Scène Cyclorama Lumineuse :** `#EFEFF4` façon studio produit Apple, ombre douce au sol.
- **Personnage 3D Sculptural :** Mannequin athlétique en finition porcelaine/albâtre mate, animé en boucle au **ralenti (`0.5×`)**.
- **Contrôles Libres Flottants (Frosted White) :**
  - Rotation libre **`360°`** par glissement.
  - **`Zoom 2×`** pour inspecter une articulation ou le placement du dos.
  - Lecture / Pause + vitesse **`0.5× Ralenti` / `1×`**.
  - **Vue Fragmentée par Phases** (stepper en 4 pills) : `1. Placement` → `2. Descente` → `3. Bas` → `4. Poussée`.
- **Codes Couleurs Pédagogiques Sur le Corps 3D :**
  - 🟢 **À sentir (`#34C759`)** : surbrillance douce sur les muscles moteurs ciblés (ex. quadriceps & fessiers au squat).
  - 🔴 **À éviter (`#FF3B30`)** : zone d'alerte si mauvaise exécution (ex. lombaires / bas du dos).
  - 🔵 **Alignement (`#0071E3`)** : ligne fine d'axe neutre (colonne vertébrale, genoux/orteils).
- **Bascule Intégrée (Segmented Control iOS) :** `Exercice 3D` ↔ `Heatmap Corps` (récupération globale par muscle).

---

## 5. Spécification du Module Nutrition (4 Repas, Hydratation & Objectif Dynamique)

- **Objectif calorique dynamique sécurisé (Calcul interne silencieux) :** calculé automatiquement selon le poids actuel (modifiable en 1 tap via `Poids · Modifier`), en garantissant en interne un déficit sain sans afficher de badge superflu en interface.
- **Bilan calorique épuré :** `Consommées`, `Dépensées` (séance/activité, `#FF5A1F`), `Objectif` et lecture directe `kcal restantes`.
- **Hydratation quotidienne :** carte dédiée affichant le volume bu vs objectif (ex. `1,8 / 2,5 L`), jauge arrondie `#0071E3` et bouton rapide `+ 250 ml`.
- **Découpage en 4 onglets repas :** `Petit-déj.`, `Déjeuner`, `Dîner`, `Collation` (sans troncature), avec accès rapide **Scanner Photo IA** / **Code-barres** et ajout manuel `+`.

---

## 6. Barre Prompt IA Contextuelle (Transverse)
Présente sur **Séance Live**, **Nutrition** et **Studio 3D** — pill minimaliste (`#F2F2F7`, rayon `9999 px`, hauteur `48 dp`, bouton d'envoi circulaire `#1D1D1F`, **zéro** dégradé violet IA) :
- **Séance Live :** puces rapides **`Machine prise`** et **`Gêne / Douleur`** + prompt libre pour remplacer instantanément un exercice occupé ou éviter une douleur tout en ciblant le même muscle.
- **Nutrition :** ajustement des repas, substitutions d'ingrédients, recalcul du dîner selon un imprévu.
- **Studio 3D :** explication posture, amplitude et sensations.

---

## 7. Ergonomie & Composants Clés
- **Bottom Navigation Bar Flottante (5 onglets)** : capsule blanche translucide (`rgba(255,255,255,0.88)`, blur, ombre douce), icônes fines : `Accueil`, `Séance`, `Nutrition`, `Studio 3D`, `Profil`.
- **Zones tactiles :** minimum **`48 × 48 dp`**, CTA principaux en pill **`54 dp`**.
- **Cartes :** `24 px` rayon continu, padding interne `20–24 px`, pas de bordures épaisses.
