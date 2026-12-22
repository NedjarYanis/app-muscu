# -*- coding: utf-8 -*-
"""Import the full 1,323-exercise ExerciseGymGifsDB@v1.1.0 catalog into
assets/data/exercises.json using a hybrid offline+CDN strategy.

- Preserves all 100 existing Basic-Fit exercises verbatim (IDs, FR names,
  biomechanical phases, alternatives, and local WebP `gifAsset` paths).
- Merges the remaining 1,223 unique exercises with:
    * Clean French names (`nameFr`) + English/slug `searchAliases`
    * Normalized Basic-Fit equipment (7 categories)
    * 100% canonical muscles recognized by `muscle_normalizer.dart`
    * Exact jsDelivr CDN `@v1.1.0` `gifUrl`
    * 4 concise posture phases + feel/avoid/alignment cues
    * 3-4 cross-equipment alternatives (preferring bundled Basic-Fit exercises)
- Verifies uniqueness, muscle coverage, zero orphan alternatives, and runs
  HTTP HEAD checks against a 25-URL stratified sample on jsDelivr CDN.
- Updates `assets/exercises_media/ATTRIBUTION.md`.
"""

from __future__ import annotations

import json
import random
import re
import sys
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from typing import Any

import requests

ROOT = Path(__file__).resolve().parent.parent
EXERCISES_JSON = ROOT / "assets" / "data" / "exercises.json"
MEDIA_DIR = ROOT / "assets" / "exercises_media"
SCRATCH_CACHE = Path(
    r"C:\Users\yanis\.gemini\antigravity\brain\2cfe7189-2314-4b1a-ad34-77d97ec29498\scratch\exercisegymgifsdb_en.json"
)
CDN_BASE = "https://cdn.jsdelivr.net/gh/JahelCuadrado/ExerciseGymGifsDB@v1.1.0"
API_URL = f"{CDN_BASE}/api/en/exercises.json"

sys.path.insert(0, str(ROOT / "scripts"))
from fetch_and_optimize_exercise_media import SOURCE_MAP  # noqa: E402

ALLOWED_EQUIPMENT = {
    "Machine Basic-Fit",
    "Poulie",
    "Haltères",
    "Barre",
    "Smith Machine",
    "Poids du corps",
    "Accessoires",
}

EQUIPMENT_MAP: dict[str, tuple[str, float]] = {
    "lever": ("Machine Basic-Fit", 0.0),
    "machine": ("Machine Basic-Fit", 0.0),
    "sled": ("Machine Basic-Fit", 0.0),
    "cable": ("Poulie", 0.0),
    "barbell": ("Barre", 20.0),
    "ez-bar": ("Barre", 10.0),
    "dumbbell": ("Haltères", 0.0),
    "smith": ("Smith Machine", 15.0),
    "bodyweight": ("Poids du corps", 0.0),
    "band": ("Accessoires", 0.0),
    "kettlebell": ("Accessoires", 0.0),
    "other": ("Accessoires", 0.0),
}

PRIMARY_MUSCLE_MAP: dict[str, list[str]] = {
    "pectorals": ["Pectoraux"],
    "lats": ["Grand dorsal"],
    "upper-back": ["Dos", "Rhomboïdes"],
    "traps": ["Trapèzes"],
    "levator-scapulae": ["Trapèzes supérieurs"],
    "serratus-anterior": ["Pectoraux", "Obliques"],
    "delts": ["Deltoïdes"],
    "biceps": ["Biceps"],
    "triceps": ["Triceps"],
    "forearms": ["Avant-bras"],
    "quads": ["Quadriceps"],
    "hamstrings": ["Ischio-jambiers"],
    "glutes": ["Fessiers"],
    "calves": ["Mollets"],
    "abs": ["Abdominaux"],
    "spine": ["Lombaires"],
    "adductors": ["Quadriceps", "Adducteurs"],
    "abductors": ["Moyen fessier", "Abducteurs"],
    "cardio": ["Quadriceps", "Gainage"],
}

SECONDARY_MUSCLE_MAP: dict[str, list[str]] = {
    "pectorals": ["Pectoraux"],
    "lats": ["Grand dorsal"],
    "upper-back": ["Rhomboïdes"],
    "traps": ["Trapèzes"],
    "delts": ["Deltoïdes"],
    "biceps": ["Biceps"],
    "triceps": ["Triceps"],
    "forearms": ["Avant-bras"],
    "quads": ["Quadriceps"],
    "hamstrings": ["Ischio-jambiers"],
    "glutes": ["Fessiers"],
    "calves": ["Mollets"],
    "abs": ["Abdominaux"],
    "spine": ["Lombaires"],
    "adductors": ["Adducteurs"],
    "abductors": ["Abducteurs"],
}

# Canonical group mapping matching MuscleNormalizer in Dart
CANONICAL_GROUP_BY_LABEL: dict[str, str] = {
    "pectoraux": "chest",
    "pectoraux superieurs": "chest",
    "pectoraux inferieurs": "chest",
    "grand dorsal": "back",
    "dos": "back",
    "rhomboides": "back",
    "trapezes": "back",
    "trapezes superieurs": "back",
    "trapezes moyens": "back",
    "trapezes inferieurs": "back",
    "grand rond": "back",
    "quadriceps": "quads",
    "droit femoral": "quads",
    "ischio jambiers": "hamstrings",
    "fessiers": "glutes",
    "grand fessier": "glutes",
    "moyen fessier": "glutes",
    "deltoides": "shoulders",
    "deltoides anterieurs": "shoulders",
    "deltoides moyens": "shoulders",
    "deltoides posterieurs": "shoulders",
    "epaules": "shoulders",
    "coiffe des rotateurs": "shoulders",
    "biceps": "biceps",
    "biceps longue portion": "biceps",
    "brachial": "biceps",
    "triceps": "triceps",
    "triceps longue portion": "triceps",
    "mollets": "calves",
    "mollets gastrocnemiens": "calves",
    "soleaires": "calves",
    "abdominaux": "abs",
    "abdominaux grand droit": "abs",
    "obliques": "abs",
    "transverse": "abs",
    "gainage": "abs",
    "lombaires": "lowerBack",
    "avant bras": "forearms",
    "brachio radial": "forearms",
}

# Ordered phrase replacements for clean, natural French exercise titles.
FR_PHRASES: list[tuple[str, str]] = [
    ("with rope attachment", "corde"),
    ("with rope", "corde"),
    ("with v bar", "barre V"),
    ("with v-bar", "barre V"),
    ("with stability ball", "sur ballon"),
    ("on stability ball", "sur ballon"),
    ("on exercise ball", "sur ballon"),
    ("on bosu ball", "sur Bosu"),
    ("on bench", "sur banc"),
    ("incline bench press", "développé incliné"),
    ("decline bench press", "développé décliné"),
    ("close grip bench press", "développé couché prise serrée"),
    ("wide grip bench press", "développé couché prise large"),
    ("bench press", "développé couché"),
    ("incline chest press", "développé incliné poitrine"),
    ("decline chest press", "développé décliné poitrine"),
    ("chest press", "développé poitrine"),
    ("shoulder press", "développé épaules"),
    ("military press", "développé militaire"),
    ("overhead press", "développé vertical"),
    ("arnold press", "développé Arnold"),
    ("leg press", "presse à cuisses"),
    ("hack squat", "hack squat"),
    ("bulgarian split squat", "fentes bulgares"),
    ("split squat", "squat fente"),
    ("front squat", "front squat"),
    ("goblet squat", "goblet squat"),
    ("sumo squat", "squat sumo"),
    ("romanian deadlift", "soulevé de terre roumain"),
    ("stiff leg deadlift", "soulevé de terre jambes tendues"),
    ("sumo deadlift", "soulevé de terre sumo"),
    ("deadlift", "soulevé de terre"),
    ("hip thrust", "hip thrust"),
    ("glute bridge", "pont fessier"),
    ("hip abduction", "abduction hanches"),
    ("hip adduction", "adduction hanches"),
    ("hip extension", "extension hanches"),
    ("leg extension", "extension quadriceps"),
    ("leg curl", "curl ischio-jambiers"),
    ("calf raise", "extension mollets"),
    ("calf press", "presse mollets"),
    ("lat pulldown", "tirage vertical"),
    ("lateral pulldown", "tirage vertical"),
    ("straight arm pulldown", "pullover poulie haute"),
    ("pulldown", "tirage vertical"),
    ("seated row", "tirage horizontal assis"),
    ("bent over row", "rowing buste penché"),
    ("t bar row", "rowing T-bar"),
    ("t-bar row", "rowing T-bar"),
    ("upright row", "tirage menton"),
    ("rear delt row", "tirage arrière d'épaules"),
    ("lateral raise", "élévations latérales"),
    ("front raise", "élévations frontales"),
    ("rear lateral raise", "oiseau"),
    ("reverse fly", "oiseau"),
    ("chest fly", "écartés poitrine"),
    ("standing fly", "écartés debout"),
    ("incline fly", "écartés inclinés"),
    ("decline fly", "écartés déclinés"),
    ("low fly", "écartés bas"),
    ("middle fly", "écartés milieu"),
    ("pull up", "tractions pronation"),
    ("pull-up", "tractions pronation"),
    ("chin up", "tractions supination"),
    ("chin-up", "tractions supination"),
    ("push up", "pompes"),
    ("push-up", "pompes"),
    ("preacher curl", "curl pupitre"),
    ("concentration curl", "curl concentré"),
    ("hammer curl", "curl marteau"),
    ("spider curl", "curl araignée"),
    ("wrist curl", "curl poignets"),
    ("biceps curl", "curl biceps"),
    ("incline curl", "curl incliné"),
    ("skull crusher", "barre au front"),
    ("skullcrusher", "barre au front"),
    ("triceps extension", "extension triceps"),
    ("tricep extension", "extension triceps"),
    ("triceps dip", "dips triceps"),
    ("chest dip", "dips pectoraux"),
    ("triceps pushdown", "extension triceps poulie"),
    ("pushdown", "extension poulie haute"),
    ("kickback", "kickback"),
    ("pullover", "pullover"),
    ("shrug", "shrugs"),
    ("hyperextension", "extension lombaires"),
    ("back extension", "extension du dos"),
    ("good morning", "good morning"),
    ("leg raise", "relevé de jambes"),
    ("knee raise", "relevé de genoux"),
    ("russian twist", "rotation russe"),
    ("side bend", "inclinaison latérale"),
    ("woodchopper", "rotation buste"),
    ("wheel rollerout", "roue abdominale"),
    ("rollerout", "roue abdominale"),
    ("side plank", "gainage latéral"),
    ("front plank", "gainage planche"),
    ("plank", "gainage planche"),
    ("sit up", "sit-up"),
    ("sit-up", "sit-up"),
    ("crunch", "crunch"),
    ("lunge", "fentes"),
    ("step up", "step-up"),
    ("stretch", "étirement"),
    ("resistance band", "élastique"),
    ("ez barbell", "barre EZ"),
    ("ez bar", "barre EZ"),
    ("barbell", "barre"),
    ("dumbbell", "haltères"),
    ("kettlebell", "kettlebell"),
    ("smith machine", "Smith Machine"),
    ("smith", "Smith Machine"),
    ("cable", "poulie"),
    ("lever", "machine"),
    ("sled", "machine"),
    ("band", "élastique"),
    ("bodyweight", "poids du corps"),
    ("one arm", "unilatéral"),
    ("single arm", "unilatéral"),
    ("one leg", "unijambiste"),
    ("single leg", "unijambiste"),
    ("alternate", "alterné"),
    ("alternating", "alterné"),
    ("close grip", "prise serrée"),
    ("narrow grip", "prise serrée"),
    ("wide grip", "prise large"),
    ("reverse grip", "supination"),
    ("underhand", "supination"),
    ("neutral grip", "prise neutre"),
    ("parallel grip", "prise neutre"),
    ("seated", "assis"),
    ("standing", "debout"),
    ("lying", "allongé"),
    ("kneeling", "à genoux"),
    ("incline", "incliné"),
    ("decline", "décliné"),
    ("assisted", "assisté"),
    ("weighted", "lesté"),
    ("hanging", "suspendu"),
    ("walking", "marchées"),
    ("rear", "arrière"),
    ("floor", "au sol"),
    ("wall", "au mur"),
    ("male", ""),
    ("female", ""),
    ("v 2", "v2"),
    ("v-2", "v2"),
    ("v 3", "v3"),
    ("v-3", "v3"),
    ("pov", ""),
    ("back pov", ""),
    ("side pov", ""),
    ("cross over", "croisé"),
    ("crossover", "croisé"),
    ("fly", "écartés"),
    ("row", "rowing"),
    ("dip", "dips"),
]

# Synonym tags for popular bilingual search queries
EN_FR_SYNONYMS: dict[str, list[str]] = {
    "chest": ["pectoraux", "pecs", "chest", "bench"],
    "back": ["dos", "back", "row", "lat", "dorsaux"],
    "shoulders": ["epaules", "shoulders", "delts", "deltoides"],
    "quads": ["quadriceps", "jambes", "cuisses", "legs", "squat"],
    "hamstrings": ["ischios", "ischio-jambiers", "hamstrings", "arriere cuisse"],
    "glutes": ["fessiers", "glutes", "hip thrust"],
    "biceps": ["biceps", "bras", "arms", "curl"],
    "triceps": ["triceps", "bras", "arms", "pushdown"],
    "calves": ["mollets", "calves"],
    "abs": ["abdos", "abdominaux", "core", "abs", "gainage"],
    "lowerBack": ["lombaires", "bas du dos", "lower back"],
    "forearms": ["avant-bras", "forearms", "grip"],
}


def canon(text: str) -> str:
    s = text.lower()
    for a, b in [
        ("é", "e"), ("è", "e"), ("ê", "e"), ("ë", "e"),
        ("à", "a"), ("â", "a"), ("ä", "a"),
        ("î", "i"), ("ï", "i"),
        ("ô", "o"), ("ö", "o"),
        ("ù", "u"), ("û", "u"), ("ü", "u"),
        ("ç", "c"),
    ]:
        s = s.replace(a, b)
    return re.sub(r"\s+", " ", re.sub(r"[^a-z0-9]", " ", s)).strip()


def translate_name_fr(raw_name: str) -> str:
    s = raw_name.lower()
    # Strip trailing numeric IDs like "0577", "1680"
    s = re.sub(r"\b\d{4}\b", "", s)
    s = s.replace("v. 2", "v2").replace("v. 3", "v3")
    s = re.sub(r"\s+", " ", s).strip()

    for en, fr in FR_PHRASES:
        pattern = r"\b" + re.escape(en) + r"\b"
        s = re.sub(pattern, fr, s)

    s = re.sub(r"\s+", " ", s).strip()
    if not s:
        s = raw_name.strip()
    # Clean duplicate consecutive words (e.g., "machine machine")
    words = s.split(" ")
    dedup: list[str] = []
    for w in words:
        if w and (not dedup or dedup[-1].lower() != w.lower()):
            dedup.append(w)
    titled = " ".join(dedup)
    # Capitalize first letter while preserving acronyms
    return titled[:1].upper() + titled[1:]


def primary_canonical_group(muscles: list[str]) -> str | None:
    for m in muscles:
        g = CANONICAL_GROUP_BY_LABEL.get(canon(m))
        if g:
            return g
    return None


def map_muscles(raw_primary: str, raw_secondary: list[str]) -> tuple[list[str], list[str]]:
    primary = list(PRIMARY_MUSCLE_MAP.get(raw_primary, ["Gainage"]))
    secondary: list[str] = []
    if raw_primary == "cardio":
        secondary.extend(["Fessiers", "Mollets"])
    seen_p = {canon(x) for x in primary}
    seen_s: set[str] = set()
    for sm in raw_secondary:
        for fr in SECONDARY_MUSCLE_MAP.get(sm, []):
            ck = canon(fr)
            if ck not in seen_p and ck not in seen_s:
                seen_s.add(ck)
                secondary.append(fr)
    return primary, secondary


def build_phases(
    equipment_fr: str,
    primary_muscles: list[str],
    category: str,
) -> tuple[list[dict], list[str], list[str], list[str]]:
    target = primary_muscles[0]
    if category == "stretching":
        phases = [
            {
                "step": 1,
                "title": "Placement",
                "description": f"Installe-toi confortablement et aligne la posture pour cibler {target}.",
                "feelCue": f"Ouverture progressive sur {target}.",
                "avoidCue": "Forcer brutalement dans une douleur articulaire.",
                "alignmentCue": "Colonne neutre et épaules détendues.",
            },
            {
                "step": 2,
                "title": "Descente",
                "description": "Entre lentement dans l'étirement sur une expiration calme.",
                "feelCue": "Tension douce et continue.",
                "avoidCue": "Bloquer la respiration ou rebondir.",
                "alignmentCue": "Bassin stable sans torsion parasite.",
            },
            {
                "step": 3,
                "title": "Bas",
                "description": "Maintiens la position 20 à 30 s en relâchant la zone ciblée.",
                "feelCue": "Détente progressive des fibres musculaires.",
                "avoidCue": "À-coups élastiques.",
                "alignmentCue": "Respiration lente et régulière.",
            },
            {
                "step": 4,
                "title": "Poussée",
                "description": "Reviens en douceur à la position neutre avant de changer de côté.",
                "feelCue": "Mobilité fluide sans gêne.",
                "avoidCue": "Relâcher brusquement la posture.",
                "alignmentCue": "Contrôle jusqu'au retour complet.",
            },
        ]
        return (
            phases,
            [f"Étirement progressif sur {target}", "Respiration lente"],
            ["À-coups ou rebonds", "Douleur articulaire vive"],
            ["Colonne neutre", "Transition lente"],
        )

    setup_hint = {
        "Machine Basic-Fit": "Règle le siège et la charge, puis cale fermement les appuis.",
        "Poulie": "Ajuste la hauteur de poulie et mets le câble sous tension avant la 1re rep.",
        "Barre": "Vérifie la symétrie des disques, serre les abdos et aligne les poignets.",
        "Haltères": "Contrôle la stabilité des épaules et des poignets dès la prise.",
        "Smith Machine": "Centre la posture sous le rail et vérifie les butées de sécurité.",
        "Poids du corps": "Engage la sangle abdominale et stabilise les omoplates.",
        "Accessoires": "Fixe l'accessoire en tension initiale légère et équilibre les appuis.",
    }.get(equipment_fr, "Adopte une posture stable avant d'engager la charge.")

    phases = [
        {
            "step": 1,
            "title": "Placement",
            "description": setup_hint,
            "feelCue": f"Pré-engagement contrôlé sur {target}.",
            "avoidCue": "Démarrer sans gainage ni contrôle postural.",
            "alignmentCue": "Colonne neutre, regard stable.",
        },
        {
            "step": 2,
            "title": "Descente",
            "description": "Freine la phase excentrique en 2 s sur toute l'amplitude confortable.",
            "feelCue": f"Étirement maîtrisé de {target}.",
            "avoidCue": "Laisser chuter la charge avec inertie.",
            "alignmentCue": "Trajectoire fluide et symétrique.",
        },
        {
            "step": 3,
            "title": "Bas",
            "description": "Marque un léger contrôle sans rebond ni relâchement complet.",
            "feelCue": "Tension continue dans la zone ciblée.",
            "avoidCue": "Rebondir ou perdre l'alignement lombaire.",
            "alignmentCue": "Articulations stables sous charge.",
        },
        {
            "step": 4,
            "title": "Poussée",
            "description": f"Exécute l'effort en expirant pour contracter pleinement {target}.",
            "feelCue": f"Contraction franche sur {target}.",
            "avoidCue": "Compenser par un élan du tronc ou des épaules.",
            "alignmentCue": "Retour propre en position de départ.",
        },
    ]
    return (
        phases,
        [f"Tension continue sur {target}", "Excentrique contrôlée (2 s)"],
        ["Élan du buste", "Amplitude forcée"],
        ["Colonne neutre", "Poignets et appuis alignés"],
    )


def load_source_dataset() -> list[dict[str, Any]]:
    try:
        r = requests.get(API_URL, timeout=25)
        r.raise_for_status()
        data = r.json()
        if isinstance(data, list) and len(data) >= 1300:
            print(f"Downloaded {len(data)} exercises from jsDelivr CDN.")
            return data
    except Exception as exc:  # noqa: BLE001
        print(f"CDN fetch fallback ({exc}); reading local cache...")
    data = json.loads(SCRATCH_CACHE.read_text(encoding="utf-8"))
    print(f"Loaded {len(data)} exercises from local scratch cache.")
    return data


def verify_head_sample(catalog: list[dict[str, Any]], sample_size: int = 25) -> None:
    rng = random.Random(42)
    remote = [e for e in catalog if e.get("gifAsset") is None]
    sample = rng.sample(remote, min(sample_size, len(remote)))
    ok = 0
    bad: list[tuple[str, Any]] = []

    def head(url: str) -> tuple[str, int]:
        try:
            resp = requests.head(url, timeout=15, allow_redirects=True)
            return url, resp.status_code
        except Exception as exc:  # noqa: BLE001
            return url, -1 if exc else -2

    with ThreadPoolExecutor(max_workers=8) as pool:
        futs = [pool.submit(head, e["gifUrl"]) for e in sample]
        for fut in as_completed(futs):
            url, code = fut.result()
            if code == 200:
                ok += 1
            else:
                bad.append((url, code))

    print(f"HTTP HEAD sample check: {ok}/{len(sample)} returned 200 OK.")
    if bad:
        print("Non-200 URLs:", bad)
    if len(bad) > 2:
        raise RuntimeError(f"Too many failed CDN HEAD checks: {bad}")


def write_attribution(catalog: list[dict[str, Any]]) -> None:
    bundled = [e for e in catalog if e.get("gifAsset")]
    remote = [e for e in catalog if not e.get("gifAsset")]
    media_bytes = sum(f.stat().st_size for f in MEDIA_DIR.glob("*.webp"))
    lines = [
        "# Attribution — Catalogue Hybride Exercices (`assets/exercises_media/` & CDN)",
        "",
        "L'application utilise une **architecture média hybride** pour garantir zéro lag et",
        "un binaire léger (`APK < 40 Mo` / `IPA < 50 Mo`) tout en donnant accès aux **1 323 exercices** :",
        "",
        f"- **Source unique & homogène :** [`JahelCuadrado/ExerciseGymGifsDB`](https://github.com/JahelCuadrado/ExerciseGymGifsDB) (tag **`v1.1.0`**)",
        f"- **CDN jsDelivr :** `{CDN_BASE}`",
        "- **Origine des illustrations :** Jeu de données communautaire ExerciseDB v1 (illustrations anatomiques 360×360 sur fond blanc)",
        f"- **Total exercices intégrés :** **{len(catalog)}**",
        f"  - **{len(bundled)} exercices Basic-Fit embarqués 100 % hors-ligne** (`assets/exercises_media/*.webp`, **{media_bytes / (1024 * 1024):.2f} Mo**)",
        f"  - **{len(remote)} exercices distants** chargés via CDN jsDelivr `@v1.1.0` et mis en **cache disque persistant** (90 j / 400 objets, préchargement auto des séances)",
        "",
        "## Répartition par équipement normalisé",
        "",
    ]
    for eq, count in Counter(e["equipment"] for e in catalog).most_common():
        lines.append(f"- **{eq}** : {count}")
    lines.extend([
        "",
        "## Les 100 exercices WebP embarqués localement",
        "",
        "| # | ID App_Muscu | Nom FR | Équipement | Source ID (`ExerciseGymGifsDB@v1.1.0`) | Taille |",
        "| ---: | :--- | :--- | :--- | :--- | ---: |",
    ])
    for idx, ex in enumerate(bundled, start=1):
        webp = MEDIA_DIR / f"{ex['id']}.webp"
        kb = webp.stat().st_size / 1024 if webp.exists() else 0.0
        src = SOURCE_MAP.get(ex["id"], "")
        lines.append(
            f"| {idx} | `{ex['id']}` | {ex['nameFr']} | {ex['equipment']} | `{src}` | {kb:.1f} Ko |"
        )
    (MEDIA_DIR / "ATTRIBUTION.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> None:
    source_data = load_source_dataset()
    source_by_id = {x["id"]: x for x in source_data}

    existing_raw = json.loads(EXERCISES_JSON.read_text(encoding="utf-8"))
    # Keep the original 100 Basic-Fit bundled exercises (idempotent on re-run)
    existing_100 = [e for e in existing_raw if e["id"] in SOURCE_MAP]
    if len(existing_100) != 100:
        raise RuntimeError(f"Expected 100 Basic-Fit exercises, found {len(existing_100)}")

    catalog: list[dict[str, Any]] = []
    used_ids: set[str] = set()
    used_source_ids: set[str] = set()

    # 1. Preserve the 100 Basic-Fit exercises intact
    for ex in existing_100:
        eid = ex["id"]
        src_id = SOURCE_MAP[eid]
        src_item = source_by_id[src_id]
        group = primary_canonical_group(ex["primaryMuscles"])
        aliases_raw = [
            src_item["name"],
            src_item["slug"].replace("-", " "),
            *(EN_FR_SYNONYMS.get(group or "", [])),
        ]
        aliases = list(dict.fromkeys(a.strip() for a in aliases_raw if a and a.strip()))

        updated = dict(ex)
        updated["gifAsset"] = f"assets/exercises_media/{eid}.webp"
        updated["gifUrl"] = f"{CDN_BASE}/{src_id}.gif"
        updated["mediaUrl"] = f"assets/exercises_media/{eid}.webp"
        updated["searchAliases"] = aliases
        catalog.append(updated)
        used_ids.add(eid)
        used_source_ids.add(src_id)

    # 2. Merge the remaining unique exercises
    for item in source_data:
        src_id = item["id"]
        if src_id in used_source_ids:
            continue

        base_id = re.sub(r"[^a-z0-9_]", "_", item["slug"].lower().replace("-", "_"))
        base_id = re.sub(r"_+", "_", base_id).strip("_")
        eid = base_id
        if eid in used_ids:
            prefix = re.sub(r"[^a-z0-9_]", "_", item["muscle"].lower().replace("-", "_"))
            eid = f"{prefix}_{base_id}"
        counter = 2
        while eid in used_ids:
            eid = f"{base_id}_{counter}"
            counter += 1

        eq_fr, bar_weight = EQUIPMENT_MAP.get(item.get("equipment", "other"), ("Accessoires", 0.0))
        primary, secondary = map_muscles(item["muscle"], item.get("secondaryMuscles") or [])
        name_fr = translate_name_fr(item["name"])
        group = primary_canonical_group(primary)

        aliases_raw = [
            item["name"],
            item["slug"].replace("-", " "),
            *(EN_FR_SYNONYMS.get(group or "", [])),
        ]
        aliases = list(dict.fromkeys(a.strip() for a in aliases_raw if a and a.strip()))

        phases, feel, avoid, align = build_phases(eq_fr, primary, item.get("category", "strength"))
        gif_url = f"{CDN_BASE}/{item['file']}"

        catalog.append(
            {
                "id": eid,
                "nameFr": name_fr,
                "equipment": eq_fr,
                "barWeightKg": bar_weight,
                "primaryMuscles": primary,
                "secondaryMuscles": secondary,
                "alternatives": [],  # Populated in pass 3
                "mediaUrl": None,
                "gifAsset": None,
                "gifUrl": gif_url,
                "searchAliases": aliases,
                "phases": phases,
                "feelCues": feel,
                "avoidCues": avoid,
                "alignmentCues": align,
            }
        )
        used_ids.add(eid)
        used_source_ids.add(src_id)

    # 3. Compute 3-4 cross-equipment alternatives for the newly added exercises
    by_group_bundled: dict[str, list[dict[str, Any]]] = defaultdict(list)
    by_group_all: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for ex in catalog:
        g = primary_canonical_group(ex["primaryMuscles"])
        if g:
            by_group_all[g].append(ex)
            if ex.get("gifAsset"):
                by_group_bundled[g].append(ex)

    for ex in catalog:
        if ex["alternatives"]:
            continue
        g = primary_canonical_group(ex["primaryMuscles"]) or "chest"
        eq = ex["equipment"]
        picked: list[str] = []
        seen = {ex["id"]}

        # Prefer bundled Basic-Fit exercises with DIFFERENT equipment first
        pools = [
            [c for c in by_group_bundled[g] if c["equipment"] != eq],
            [c for c in by_group_all[g] if c["equipment"] != eq],
            by_group_bundled[g],
            by_group_all[g],
        ]
        for pool in pools:
            for cand in pool:
                if len(picked) >= 4:
                    break
                if cand["id"] not in seen:
                    seen.add(cand["id"])
                    picked.append(cand["id"])
            if len(picked) >= 4:
                break
        ex["alternatives"] = picked

    # 4. Strict validation
    all_ids = {ex["id"] for ex in catalog}
    assert len(catalog) == len(source_data), f"Expected {len(source_data)}, got {len(catalog)}"
    assert len(all_ids) == len(catalog), "Duplicate IDs detected!"
    bundled_count = 0
    for ex in catalog:
        assert ex["equipment"] in ALLOWED_EQUIPMENT, f"Invalid equipment on {ex['id']}: {ex['equipment']}"
        assert len(ex["phases"]) == 4, f"Expected 4 phases on {ex['id']}"
        assert len(ex["alternatives"]) >= 3, f"Too few alternatives on {ex['id']}"
        assert ex["id"] not in ex["alternatives"], f"Self alternative on {ex['id']}"
        for alt in ex["alternatives"]:
            assert alt in all_ids, f"Orphan alternative {alt} on {ex['id']}"
        # Ensure at least 1 canonical group & all known labels
        assert primary_canonical_group(ex["primaryMuscles"] + ex["secondaryMuscles"]) is not None, (
            f"No canonical muscle group on {ex['id']}: {ex['primaryMuscles']} / {ex['secondaryMuscles']}"
        )
        for m in ex["primaryMuscles"] + ex["secondaryMuscles"]:
            ck = canon(m)
            assert ck in CANONICAL_GROUP_BY_LABEL or ck in {"adducteurs", "abducteurs", "flechisseurs de hanche"}, (
                f"Unknown muscle label '{m}' on {ex['id']}"
            )
        if ex.get("gifAsset"):
            bundled_count += 1
            assert (ROOT / ex["gifAsset"]).exists(), f"Missing local WebP: {ex['gifAsset']}"
        assert ex.get("gifUrl", "").startswith(CDN_BASE + "/"), f"Bad gifUrl on {ex['id']}: {ex.get('gifUrl')}"

    assert bundled_count == 100, f"Expected 100 bundled exercises, got {bundled_count}"

    # Compact single-line-per-exercise JSON for small asset size & fast Isolate parsing
    lines = ["["]
    for i, ex in enumerate(catalog):
        suffix = "," if i < len(catalog) - 1 else ""
        lines.append(json.dumps(ex, ensure_ascii=False, separators=(",", ":")) + suffix)
    lines.append("]")
    EXERCISES_JSON.write_text("\n".join(lines) + "\n", encoding="utf-8")

    size_bytes = EXERCISES_JSON.stat().st_size
    print(f"Wrote {len(catalog)} exercises to {EXERCISES_JSON}")
    print(f"exercises.json size: {size_bytes:,} bytes ({size_bytes / (1024 * 1024):.2f} Mo)")
    print(f"Bundled offline: {bundled_count} | Remote cached CDN: {len(catalog) - bundled_count}")
    print("Equipment breakdown:", dict(Counter(e["equipment"] for e in catalog)))

    write_attribution(catalog)
    verify_head_sample(catalog, sample_size=25)


if __name__ == "__main__":
    main()
