# -*- coding: utf-8 -*-
"""Fetch 100 exercise GIFs from ExerciseGymGifsDB@v1.1.0 (jsDelivr CDN),
optimize them into lightweight animated WebP assets (<150 KB each, <15 MB total),
generate ATTRIBUTION.md, and produce 2 contact sheets for visual QA.
"""

from __future__ import annotations

import io
import json
import math
import os
import sys
import time
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
from typing import Any

import requests
from PIL import Image, ImageDraw, ImageFont, ImageSequence, ImageStat

ROOT = Path(__file__).resolve().parent.parent
EXERCISES_JSON = ROOT / "assets" / "data" / "exercises.json"
OUT_DIR = ROOT / "assets" / "exercises_media"
DOCS_DIR = ROOT / "docs"
CDN_BASE = "https://cdn.jsdelivr.net/gh/JahelCuadrado/ExerciseGymGifsDB@v1.1.0"
RAW_FALLBACK_BASE = "https://raw.githubusercontent.com/JahelCuadrado/ExerciseGymGifsDB/v1.1.0"
MAX_FILE_BYTES = 148 * 1024  # Strictly under 150 KB per exercise

# Exact 1-to-1 mapping: our exercise_id -> ExerciseGymGifsDB source_id
SOURCE_MAP: dict[str, str] = {
    # 26 original IDs
    "bench_press_barbell": "pectorals/barbell-bench-press",
    "incline_dumbbell_press": "pectorals/dumbbell-incline-bench-press",
    "converging_chest_press": "pectorals/lever-chest-press-0577",
    "cable_fly": "pectorals/cable-standing-fly",
    "chest_dips": "pectorals/chest-dip",
    "triceps_rope_pushdown": "triceps/cable-pushdown-with-rope-attachment",
    "overhead_triceps_extension": "triceps/cable-overhead-triceps-extension-rope-attachment",
    "pull_up": "lats/pull-up",
    "barbell_row": "upper-back/barbell-bent-over-row",
    "lat_pulldown": "lats/cable-pulldown",
    "seated_cable_row": "upper-back/cable-seated-row",
    "face_pull": "delts/cable-standing-rear-delt-row-with-rope",
    "barbell_curl": "biceps/barbell-curl",
    "incline_dumbbell_curl": "biceps/dumbbell-incline-biceps-curl",
    "barbell_squat": "glutes/barbell-full-squat",
    "leg_press": "glutes/sled-45-leg-press",
    "bulgarian_split_squat": "quads/dumbbell-single-leg-split-squat",
    "leg_extension": "quads/lever-leg-extension",
    "romanian_deadlift": "glutes/barbell-romanian-deadlift",
    "seated_leg_curl": "hamstrings/lever-seated-leg-curl",
    "overhead_barbell_press": "delts/barbell-standing-close-grip-military-press",
    "dumbbell_shoulder_press": "delts/dumbbell-seated-shoulder-press",
    "lateral_raise": "delts/dumbbell-lateral-raise",
    "standing_calf_raise": "calves/lever-standing-calf-raise",
    "cable_crunch": "abs/cable-kneeling-crunch",
    "plank": "abs/weighted-front-plank",
    # 74 new Basic-Fit exercises
    "incline_chest_press_machine": "pectorals/lever-incline-chest-press",
    "pec_deck_fly": "pectorals/lever-seated-fly",
    "assisted_dips_machine": "pectorals/assisted-chest-dip-kneeling",
    "incline_barbell_press": "pectorals/barbell-incline-bench-press",
    "decline_barbell_press": "pectorals/barbell-decline-bench-press",
    "smith_bench_press": "pectorals/smith-bench-press",
    "smith_incline_press": "pectorals/smith-incline-bench-press",
    "dumbbell_bench_press": "pectorals/dumbbell-bench-press",
    "cable_low_fly": "pectorals/cable-low-fly",
    "cable_high_fly": "pectorals/cable-decline-fly",
    "push_up": "pectorals/push-up",
    "lat_pulldown_close_grip": "lats/cable-lateral-pulldown-with-v-bar",
    "lat_pulldown_underhand": "lats/cable-underhand-pulldown",
    "lat_pulldown_machine": "lats/lever-front-pulldown",
    "seated_row_machine": "upper-back/lever-seated-row",
    "t_bar_row_machine": "upper-back/lever-t-bar-row",
    "assisted_pull_up_machine": "lats/assisted-pull-up",
    "back_extension_45": "spine/hyperextension",
    "cable_row_wide_grip": "upper-back/cable-seated-wide-grip-row",
    "cable_one_arm_row": "upper-back/cable-one-arm-bent-over-row",
    "cable_straight_arm_pulldown": "lats/cable-straight-arm-pulldown-with-rope",
    "dumbbell_one_arm_row": "upper-back/dumbbell-one-arm-bent-over-row",
    "chin_up": "lats/chin-up",
    "barbell_shrug": "traps/barbell-shrug",
    "dumbbell_shrug": "traps/dumbbell-shrug",
    "shoulder_press_machine": "delts/lever-shoulder-press",
    "reverse_pec_deck": "delts/lever-seated-reverse-fly",
    "lateral_raise_machine": "delts/lever-lateral-raise",
    "smith_shoulder_press": "delts/smith-seated-shoulder-press",
    "arnold_press": "delts/dumbbell-arnold-press",
    "dumbbell_front_raise": "delts/dumbbell-front-raise",
    "dumbbell_rear_delt_fly": "delts/dumbbell-reverse-fly",
    "cable_lateral_raise": "delts/cable-one-arm-lateral-raise",
    "cable_reverse_fly": "delts/cable-standing-cross-over-high-reverse-fly",
    "horizontal_leg_press": "quads/lever-alternate-leg-press",
    "hack_squat_machine": "glutes/sled-hack-squat",
    "lying_leg_curl": "hamstrings/lever-lying-leg-curl",
    "hip_thrust_machine": "glutes/lever-hip-extension-v-2",
    "hip_abduction_machine": "abductors/lever-seated-hip-abduction",
    "hip_adduction_machine": "adductors/lever-seated-hip-adduction",
    "seated_calf_raise": "calves/lever-seated-calf-raise",
    "leg_press_calf_raise": "calves/sled-calf-press-on-leg-press",
    "smith_squat": "glutes/smith-squat",
    "smith_split_squat": "quads/smith-single-leg-split-squat",
    "smith_rdl": "glutes/smith-deadlift",
    "barbell_deadlift": "glutes/barbell-deadlift",
    "sumo_deadlift": "glutes/barbell-sumo-deadlift",
    "barbell_front_squat": "glutes/barbell-front-squat",
    "barbell_hip_thrust": "glutes/barbell-glute-bridge-two-legs-on-bench-male",
    "goblet_squat": "quads/dumbbell-goblet-squat",
    "dumbbell_rdl": "glutes/dumbbell-romanian-deadlift",
    "dumbbell_lunge": "glutes/dumbbell-lunge",
    "walking_lunge": "glutes/walking-lunge",
    "cable_glute_kickback": "glutes/cable-standing-hip-extension",
    "ez_bar_curl": "biceps/ez-barbell-curl",
    "preacher_curl_machine": "biceps/lever-preacher-curl",
    "ez_bar_preacher_curl": "biceps/ez-barbell-close-grip-preacher-curl",
    "dumbbell_biceps_curl": "biceps/dumbbell-alternate-biceps-curl",
    "dumbbell_hammer_curl": "biceps/dumbbell-hammer-curl",
    "dumbbell_concentration_curl": "biceps/dumbbell-concentration-curl",
    "cable_biceps_curl": "biceps/cable-curl",
    "cable_hammer_curl": "biceps/cable-hammer-curl-with-rope",
    "triceps_bar_pushdown": "triceps/cable-pushdown",
    "triceps_vbar_pushdown": "triceps/cable-triceps-pushdown-v-bar",
    "triceps_dip_machine": "triceps/lever-seated-dip",
    "skullcrusher_barbell": "triceps/barbell-lying-triceps-extension-skull-crusher",
    "close_grip_bench_press": "triceps/barbell-close-grip-bench-press",
    "dumbbell_overhead_triceps": "triceps/dumbbell-seated-bench-extension",
    "ab_crunch_machine": "abs/lever-seated-crunch",
    "cable_woodchopper": "abs/cable-twist",
    "hanging_leg_raise": "abs/hanging-leg-raise",
    "hanging_knee_raise": "abs/captains-chair-straight-leg-raise",
    "ab_wheel_rollout": "abs/wheel-rollerout",
    "side_plank": "abs/bodyweight-incline-side-plank",
}


def download_gif(source_id: str) -> bytes:
    urls = [
        f"{CDN_BASE}/{source_id}.gif",
        f"{RAW_FALLBACK_BASE}/{source_id}.gif",
    ]
    last_err: Exception | None = None
    for attempt in range(3):
        url = urls[0] if attempt < 2 else urls[1]
        try:
            r = requests.get(url, timeout=25)
            if r.status_code == 200 and len(r.content) > 1000:
                return r.content
            last_err = RuntimeError(f"HTTP {r.status_code} ({len(r.content)} bytes) for {url}")
        except Exception as exc:  # noqa: BLE001
            last_err = exc
        time.sleep(0.5 * (attempt + 1))
    raise RuntimeError(f"Failed to download {source_id}: {last_err}")


def extract_frames_and_durations(gif_bytes: bytes) -> tuple[list[Image.Image], list[int]]:
    im = Image.open(io.BytesIO(gif_bytes))
    n_frames = getattr(im, "n_frames", 1)
    size = im.size
    canvas = Image.new("RGBA", size, (255, 255, 255, 255))
    frames: list[Image.Image] = []
    durations: list[int] = []

    for i in range(n_frames):
        im.seek(i)
        raw_dur = im.info.get("duration", 90) or 90
        # Cap long initial pauses (e.g. 1000ms) for smooth looping playback
        dur = max(70, min(260, int(raw_dur)))
        frame_rgba = im.convert("RGBA")
        # Composite onto white background to avoid black/transparent artifacts
        bg = Image.new("RGBA", size, (255, 255, 255, 255))
        composed = Image.alpha_composite(bg, frame_rgba).convert("RGB")
        # Detect empty/all-white accidental delta frames and fall back if needed
        stat = ImageStat.Stat(composed.convert("L"))
        if stat.stddev[0] < 1.0 and frames:
            composed = frames[-1].copy()
        canvas = composed.convert("RGBA")
        frames.append(composed)
        durations.append(dur)

    # Downsample if very long GIF (>20 frames)
    if len(frames) > 20:
        step = len(frames) / 16.0
        idxs = sorted({min(len(frames) - 1, int(round(k * step))) for k in range(16)})
        frames = [frames[k] for k in idxs]
        durations = [durations[k] for k in idxs]

    return frames, durations


def encode_animated_webp(
    frames: list[Image.Image],
    durations: list[int],
    out_path: Path,
) -> tuple[int, int, int]:
    """Try adaptive quality/resolution so every WebP is strictly < 150 KB."""
    attempts = [
        (360, 76),
        (360, 70),
        (360, 64),
        (360, 58),
        (320, 68),
        (320, 58),
        (288, 60),
    ]
    best_bytes = b""
    best_size = 360
    best_q = 76
    for target_sz, quality in attempts:
        proc = (
            frames
            if frames[0].size == (target_sz, target_sz)
            else [f.resize((target_sz, target_sz), Image.Resampling.LANCZOS) for f in frames]
        )
        buf = io.BytesIO()
        proc[0].save(
            buf,
            format="WEBP",
            save_all=True,
            append_images=proc[1:],
            duration=durations,
            loop=0,
            quality=quality,
            method=6,
        )
        data = buf.getvalue()
        best_bytes, best_size, best_q = data, target_sz, quality
        if len(data) <= MAX_FILE_BYTES:
            break

    out_path.write_bytes(best_bytes)
    return len(best_bytes), best_size, best_q


def verify_webp(path: Path) -> tuple[int, float, float]:
    im = Image.open(path)
    n_frames = getattr(im, "n_frames", 1)
    im.seek(n_frames // 2)
    gray = im.convert("L")
    stat = ImageStat.Stat(gray)
    mean_l = stat.mean[0]
    std_l = stat.stddev[0]
    if n_frames < 2:
        raise ValueError(f"{path.name}: expected animated WebP (>=2 frames), got {n_frames}")
    if mean_l < 30 or std_l < 5:
        raise ValueError(f"{path.name}: blank/dark image detected (mean={mean_l:.1f}, std={std_l:.1f})")
    return n_frames, mean_l, std_l


def process_one(idx: int, ex: dict[str, Any]) -> dict[str, Any]:
    eid = ex["id"]
    source_id = SOURCE_MAP[eid]
    out_path = OUT_DIR / f"{eid}.webp"
    gif_bytes = download_gif(source_id)
    frames, durations = extract_frames_and_durations(gif_bytes)
    size_bytes, res, q = encode_animated_webp(frames, durations, out_path)
    n_frames, mean_l, std_l = verify_webp(out_path)
    return {
        "num": idx + 1,
        "id": eid,
        "nameFr": ex["nameFr"],
        "equipment": ex["equipment"],
        "source_id": source_id,
        "bytes": size_bytes,
        "res": res,
        "quality": q,
        "frames": n_frames,
        "mean_l": round(mean_l, 1),
        "std_l": round(std_l, 1),
    }


def load_font(size: int) -> ImageFont.ImageFont:
    candidates = [
        r"C:\Windows\Fonts\segoeui.ttf",
        r"C:\Windows\Fonts\arial.ttf",
        r"C:\Windows\Fonts\calibri.ttf",
    ]
    for p in candidates:
        if os.path.exists(p):
            try:
                return ImageFont.truetype(p, size)
            except OSError:
                pass
    return ImageFont.load_default()


def build_contact_sheet(rows: list[dict[str, Any]], out_path: Path, title: str) -> None:
    cols = 5
    num_rows = math.ceil(len(rows) / cols)
    cell_w, img_h, label_h = 260, 220, 62
    pad = 12
    header_h = 56
    sheet_w = cols * cell_w + (cols + 1) * pad
    sheet_h = header_h + num_rows * (img_h + label_h) + (num_rows + 1) * pad

    sheet = Image.new("RGB", (sheet_w, sheet_h), (245, 245, 247))
    draw = ImageDraw.Draw(sheet)
    font_title = load_font(22)
    font_name = load_font(12)
    font_meta = load_font(10)

    draw.text((pad, 16), title, fill=(29, 29, 31), font=font_title)

    for i, r in enumerate(rows):
        col = i % cols
        row = i // cols
        x0 = pad + col * (cell_w + pad)
        y0 = header_h + pad + row * (img_h + label_h + pad)

        # Card background
        draw.rounded_rectangle(
            [x0, y0, x0 + cell_w, y0 + img_h + label_h],
            radius=12,
            fill=(255, 255, 255),
            outline=(229, 229, 234),
            width=1,
        )

        # Central frame of the animated WebP
        webp_path = OUT_DIR / f"{r['id']}.webp"
        im = Image.open(webp_path)
        nf = getattr(im, "n_frames", 1)
        im.seek(nf // 2)
        thumb = im.convert("RGB")
        thumb.thumbnail((img_h - 8, img_h - 8), Image.Resampling.LANCZOS)
        tx = x0 + (cell_w - thumb.width) // 2
        ty = y0 + (img_h - thumb.height) // 2
        sheet.paste(thumb, (tx, ty))

        # Subtle divider
        draw.line([(x0 + 8, y0 + img_h), (x0 + cell_w - 8, y0 + img_h)], fill=(235, 235, 240), width=1)

        # Labels
        name_line = f"#{r['num']:03d} {r['nameFr']}"
        if len(name_line) > 34:
            name_line = name_line[:33] + "…"
        id_line = f"{r['id']}"
        if len(id_line) > 38:
            id_line = id_line[:37] + "…"
        meta_line = f"{r['equipment']} · {r['bytes']/1024:.0f} Ko · {r['frames']}f"

        draw.text((x0 + 8, y0 + img_h + 6), name_line, fill=(29, 29, 31), font=font_name)
        draw.text((x0 + 8, y0 + img_h + 24), id_line, fill=(110, 110, 115), font=font_meta)
        draw.text((x0 + 8, y0 + img_h + 41), meta_line, fill=(255, 90, 31), font=font_meta)

    sheet.save(out_path, optimize=True)
    print(f"Saved contact sheet: {out_path} ({out_path.stat().st_size/1024:.0f} Ko)")


def write_attribution(results: list[dict[str, Any]]) -> None:
    total_bytes = sum(r["bytes"] for r in results)
    lines = [
        "# Attribution — Médias d'Exercices Animés (`assets/exercises_media/`)",
        "",
        "Tous les fichiers WebP animés de ce dossier sont stockés **100 % hors-ligne** dans l'application",
        "et ont été optimisés (redimensionnement, durée de boucle fluide, compression WebP adaptative < 150 Ko)",
        "à partir d'une source unique et homogène :",
        "",
        "- **Dépôt source :** [`JahelCuadrado/ExerciseGymGifsDB`](https://github.com/JahelCuadrado/ExerciseGymGifsDB) (tag `v1.1.0`)",
        "- **CDN utilisé :** `https://cdn.jsdelivr.net/gh/JahelCuadrado/ExerciseGymGifsDB@v1.1.0`",
        "- **Origine des illustrations :** Exercices/GIFs issus du jeu de données communautaire ExerciseDB v1",
        f"- **Nombre d'exercices :** {len(results)}",
        f"- **Poids total :** {total_bytes / (1024 * 1024):.2f} Mo ({total_bytes:,} octets)",
        f"- **Poids moyen :** {total_bytes / len(results) / 1024:.1f} Ko / exercice",
        f"- **Max par fichier :** {max(r['bytes'] for r in results) / 1024:.1f} Ko",
        "",
        "## Correspondance exacte (100 exercices)",
        "",
        "| # | ID App_Muscu | Nom FR | Équipement | Source ID (`ExerciseGymGifsDB@v1.1.0`) | Taille |",
        "| ---: | :--- | :--- | :--- | :--- | ---: |",
    ]
    for r in results:
        lines.append(
            f"| {r['num']} | `{r['id']}` | {r['nameFr']} | {r['equipment']} | `{r['source_id']}` | {r['bytes']/1024:.1f} Ko |"
        )
    (OUT_DIR / "ATTRIBUTION.md").write_text("\n".join(lines) + "\n", encoding="utf-8")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    DOCS_DIR.mkdir(parents=True, exist_ok=True)

    catalog = json.loads(EXERCISES_JSON.read_text(encoding="utf-8"))
    if len(catalog) != 100:
        raise RuntimeError(f"Expected 100 exercises in {EXERCISES_JSON}, found {len(catalog)}")

    missing_map = [ex["id"] for ex in catalog if ex["id"] not in SOURCE_MAP]
    if missing_map:
        raise RuntimeError(f"Missing SOURCE_MAP entries: {missing_map}")

    only_ids = set(sys.argv[1:])
    if only_ids:
        print(f"Refreshing {len(only_ids)} specific exercise(s): {sorted(only_ids)}")

    # Load existing metadata cache if doing partial refresh
    cache_path = OUT_DIR / ".manifest_tmp.json"
    existing_by_id: dict[str, dict[str, Any]] = {}
    if only_ids and cache_path.exists():
        for row in json.loads(cache_path.read_text(encoding="utf-8")):
            existing_by_id[row["id"]] = row

    tasks = []
    results_by_id: dict[str, dict[str, Any]] = {}
    with ThreadPoolExecutor(max_workers=8) as pool:
        for idx, ex in enumerate(catalog):
            eid = ex["id"]
            if only_ids and eid not in only_ids and eid in existing_by_id and (OUT_DIR / f"{eid}.webp").exists():
                results_by_id[eid] = existing_by_id[eid]
                continue
            tasks.append(pool.submit(process_one, idx, ex))

        errors = []
        done = 0
        for fut in as_completed(tasks):
            try:
                res = fut.result()
                results_by_id[res["id"]] = res
                done += 1
                if done % 10 == 0 or done == len(tasks):
                    print(f"[{done}/{len(tasks)}] {res['id']}.webp -> {res['bytes']/1024:.1f} Ko ({res['res']}px, q{res['quality']}, {res['frames']}f)")
            except Exception as exc:  # noqa: BLE001
                errors.append(str(exc))

    if errors:
        print("ERRORS:", *errors, sep="\n  - ")
        sys.exit(1)

    results = [results_by_id[ex["id"]] for ex in catalog]
    total_bytes = sum(r["bytes"] for r in results)
    max_bytes = max(r["bytes"] for r in results)
    print(f"TOTAL: {total_bytes / (1024 * 1024):.2f} Mo ({total_bytes:,} octets) | avg={total_bytes/100/1024:.1f} Ko | max={max_bytes/1024:.1f} Ko")

    write_attribution(results)
    build_contact_sheet(
        results[:50],
        DOCS_DIR / "exercises_contact_1_50.png",
        "App_Muscu — Catalogue Basic-Fit (1 à 50 / 100) · Source ExerciseGymGifsDB@v1.1.0",
    )
    build_contact_sheet(
        results[50:],
        DOCS_DIR / "exercises_contact_51_100.png",
        "App_Muscu — Catalogue Basic-Fit (51 à 100 / 100) · Source ExerciseGymGifsDB@v1.1.0",
    )
    # Remove temp manifest cache if present
    if cache_path.exists():
        cache_path.unlink()


if __name__ == "__main__":
    main()
