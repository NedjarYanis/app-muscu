"""
Build real anatomical CC0 3D human models (male & female) with 12 dynamic
`muscle_*` materials, matte alabaster Apple Kinetic aesthetic, matte graphite
gym props, and 26 biomechanical exercise animations exported as Draco `.glb`.

Source mesh & rig: MPFB2 v2.0.18 (`hm08` base mesh, targets, game_engine rig
and weights) — CC0 1.0 Universal (Public Domain).

Usage (Blender 5.2.3 LTS headless):
    blender --background --python scripts/build_3d_models.py -- --mode all
    blender --background --python scripts/build_3d_models.py -- --mode export
    blender --background --python scripts/build_3d_models.py -- --mode render
"""

from __future__ import annotations

import argparse
import gzip
import json
import math
import os
import struct
import sys
from pathlib import Path
from typing import Dict, List, Sequence, Tuple

import bmesh
import bpy
from mathutils import Euler, Matrix, Quaternion, Vector

# ---------------------------------------------------------------------------
# Paths
# ---------------------------------------------------------------------------
REPO_ROOT = Path(__file__).resolve().parent.parent
MPFB_DATA = REPO_ROOT / "build" / "3d_cache" / "mpfb2" / "data"
BASE_OBJ_PATH = MPFB_DATA / "3dobjs" / "base.obj"
VG_JSON_PATH = MPFB_DATA / "mesh_metadata" / "basemesh_vertex_groups.json"
RIG_JSON_PATH = MPFB_DATA / "rigs" / "standard" / "rig.game_engine.json"
WEIGHTS_JSON_PATH = MPFB_DATA / "rigs" / "standard" / "weights.game_engine.json"
TARGETS_DIR = MPFB_DATA / "targets"
EXERCISES_JSON_PATH = REPO_ROOT / "assets" / "data" / "exercises.json"

OUT_MODELS_DIR = REPO_ROOT / "assets" / "models"
OUT_PREVIEW_DIR = REPO_ROOT / "docs" / "3d_preview"

BODY_VERT_COUNT = 13380

# Exact 12 canonical material names matching `lib/features/stats_3d/domain/models/muscle_group.dart`
MUSCLE_KEYS = [
    "muscle_chest",
    "muscle_back",
    "muscle_quads",
    "muscle_hamstrings",
    "muscle_glutes",
    "muscle_shoulders",
    "muscle_biceps",
    "muscle_triceps",
    "muscle_calves",
    "muscle_abs",
    "muscle_lower_back",
    "muscle_forearms",
]

# Apple Kinetic sculptural alabaster (#E0E0E8 in sRGB — crisp studio porcelain without blowout)
ALABASTER_SRGB = (0.88, 0.88, 0.91, 1.0)
GRAPHITE_SRGB = (0.20, 0.20, 0.22, 1.0)
GRAPHITE_DARK_SRGB = (0.14, 0.14, 0.16, 1.0)

# Semantic colors for preview renders only (runtime glTF uses neutral alabaster & 3DOM tinting)
PREVIEW_COLORS = {
    "feel": (0.204, 0.780, 0.349, 1.0),       # #34C759
    "feel_soft": (0.48, 0.85, 0.56, 1.0),
    "moderate": (1.0, 0.584, 0.0, 1.0),       # #FF9500
    "avoid": (1.0, 0.231, 0.188, 1.0),        # #FF3B30
}

# Total frames per exercise loop (30 fps -> 4.00 s loop; phases at 0, 30, 60, 90)
ANIM_FPS = 30
ANIM_FRAMES = 120


def srgb_to_linear(c: float) -> float:
    if c <= 0.04045:
        return c / 12.92
    return ((c + 0.055) / 1.055) ** 2.4


def rgba_lin(srgb: Tuple[float, float, float, float]) -> Tuple[float, float, float, float]:
    return (srgb_to_linear(srgb[0]), srgb_to_linear(srgb[1]), srgb_to_linear(srgb[2]), srgb[3])


# ---------------------------------------------------------------------------
# MPFB2 CC0 mesh, target, vertex-group & rig loaders
# ---------------------------------------------------------------------------
def expand_vg_indices(entry: Sequence) -> List[int]:
    out: List[int] = []
    for item in entry:
        if isinstance(item, int):
            out.append(item)
        elif isinstance(item, (list, tuple)) and len(item) == 2:
            out.extend(range(int(item[0]), int(item[1]) + 1))
    return out


def load_base_obj(path: Path) -> Tuple[List[Vector], List[Tuple[int, ...]]]:
    verts: List[Vector] = []
    faces: List[Tuple[int, ...]] = []
    with open(path, "r", encoding="utf-8") as f:
        for line in f:
            if line.startswith("v "):
                p = line.split()
                verts.append(Vector((float(p[1]), float(p[2]), float(p[3]))))
            elif line.startswith("f "):
                toks = line.split()[1:]
                vi = tuple(int(t.split("/")[0]) - 1 for t in toks)
                if all(v < BODY_VERT_COUNT for v in vi):
                    faces.append(vi)
    return verts, faces


def apply_target(verts: List[Vector], rel_path: str, weight: float) -> None:
    target_path = TARGETS_DIR / rel_path
    if not target_path.exists():
        print(f"[WARN] Target missing: {target_path}")
        return
    with gzip.open(target_path, "rt", encoding="utf-8") as tf:
        for line in tf:
            line = line.strip()
            if not line or line.startswith("#"):
                continue
            parts = line.split()
            if len(parts) != 4:
                continue
            idx = int(parts[0])
            if idx < len(verts):
                verts[idx].x += float(parts[1]) * weight
                verts[idx].y += float(parts[2]) * weight
                verts[idx].z += float(parts[3]) * weight


def mh_to_blender(v: Vector, ground_y: float, scale_factor: float = 1.0) -> Vector:
    """Convert MakeHuman OBJ (dm, Y-up, Z-forward) to Blender (m, Z-up, -Y forward).
    glTF export then outputs standard Y-up, +Z forward matching <model-viewer>."""
    s = 0.1 * scale_factor
    return Vector((v.x * s, -v.z * s, (v.y - ground_y) * s))


def reset_scene() -> None:
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.fps = ANIM_FPS
    scene.frame_start = 0
    scene.frame_end = ANIM_FRAMES


def make_pbr_material(
    name: str,
    srgb: Tuple[float, float, float, float],
    roughness: float = 0.44,
    metallic: float = 0.0,
) -> bpy.types.Material:
    mat = bpy.data.materials.new(name=name)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf is not None:
        bsdf.inputs["Base Color"].default_value = rgba_lin(srgb)
        bsdf.inputs["Roughness"].default_value = roughness
        bsdf.inputs["Metallic"].default_value = metallic
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = 0.35
    return mat


def create_all_materials() -> Dict[str, bpy.types.Material]:
    mats: Dict[str, bpy.types.Material] = {}
    mats["body_base"] = make_pbr_material("body_base", ALABASTER_SRGB, roughness=0.42, metallic=0.0)
    for key in MUSCLE_KEYS:
        mats[key] = make_pbr_material(key, ALABASTER_SRGB, roughness=0.42, metallic=0.0)
    mats["prop_graphite"] = make_pbr_material("prop_graphite", GRAPHITE_SRGB, roughness=0.46, metallic=0.35)
    mats["prop_graphite_dark"] = make_pbr_material(
        "prop_graphite_dark", GRAPHITE_DARK_SRGB, roughness=0.52, metallic=0.25
    )
    return mats


# ---------------------------------------------------------------------------
# Anatomical face classification -> silky-smooth 12 `muscle_*` material slots
# ---------------------------------------------------------------------------
def _smooth_muscle_masks(
    mesh: bpy.types.Mesh,
    bone_pos: Dict[str, Tuple[Vector, Vector]],
    vert_dom_bone: List[Tuple[str, float]],
    is_female: bool,
) -> List[str]:
    """Computes clean, symmetrical, anatomically tapered muscle labels per polygon,
    then runs a 2-pass majority-vote border polish to eliminate jagged stair-steps."""
    # Landmark coordinates in Blender rest space (+X=Left, -Y=Front, +Y=Back, +Z=Up)
    pel_z = bone_pos["pelvis"][0].z
    sp1_z = bone_pos["spine_01"][0].z
    sp2_z = bone_pos["spine_02"][0].z
    sp3_z = bone_pos["spine_03"][0].z
    clav_z = bone_pos["clavicle_l"][0].z
    neck_z = bone_pos["neck_01"][0].z

    sh_l = bone_pos["upperarm_l"][0]
    el_l = bone_pos["lowerarm_l"][0]
    wr_l = bone_pos["hand_l"][0]
    hip_l = bone_pos["thigh_l"][0]
    kn_l = bone_pos["calf_l"][0]
    ak_l = bone_pos["foot_l"][0]

    def seg_t_sym(p: Vector, a: Vector, b: Vector) -> Tuple[float, float, Vector]:
        """Project mirrored point (|x|, y, z) onto segment a->b."""
        pm = Vector((abs(p.x), p.y, p.z))
        d = b - a
        lsq = d.length_squared
        t = 0.0 if lsq < 1e-8 else max(0.0, min(1.0, (pm - a).dot(d) / lsq))
        closest = a + d * t
        return t, (pm - closest).length, pm - closest

    # Torso half-width reference
    sh_half = abs(sh_l.x)
    hip_half = abs(hip_l.x)

    def classify_poly(poly: bpy.types.MeshPolygon) -> str:
        c = poly.center
        n = poly.normal
        cx, cy, cz = abs(c.x), c.y, c.z
        # Symmetric normal in mirrored space (+X outward)
        nx = abs(n.x) if c.x >= 0 else -abs(n.x)
        ny = n.y
        _ = nx

        # Dominant bone strictly used only to separate arms from torso & hands/feet/head
        bscores: Dict[str, float] = {}
        for vi in poly.vertices:
            bn, bw = vert_dom_bone[vi]
            bscores[bn] = bscores.get(bn, 0.0) + bw
        dom = max(bscores.items(), key=lambda kv: kv[1])[0].lower() if bscores else "root"

        if dom in ("head", "neck_01", "hand_l", "hand_r", "foot_l", "foot_r", "ball_l", "ball_r"):
            return "body_base"
        if any(f in dom for f in ("index_", "middle_", "ring_", "pinky_", "thumb_")):
            return "body_base"

        is_arm = dom in ("upperarm_l", "upperarm_r", "lowerarm_l", "lowerarm_r")
        is_leg = dom in ("thigh_l", "thigh_r", "calf_l", "calf_r")

        # --- ARMS ---
        if is_arm:
            if dom in ("lowerarm_l", "lowerarm_r"):
                t, _, _ = seg_t_sym(c, el_l, wr_l)
                return "muscle_forearms" if 0.04 <= t <= 0.88 else "body_base"
            t, _, off = seg_t_sym(c, sh_l, el_l)
            # Rounded deltoid cap on top ~34% of upper arm
            if t < 0.36:
                return "muscle_shoulders"
            if t <= 0.90:
                # Front surface (-Y) = biceps, rear (+Y) = triceps
                if off.y < -0.002 and ny < 0.25:
                    return "muscle_biceps"
                return "muscle_triceps"
            return "body_base"

        # --- LEGS ---
        if is_leg:
            # Lower leg -> gastrocnemius calves (back & lateral/medial bellies)
            if dom in ("calf_l", "calf_r") or cz < kn_l.z - 0.015:
                t, _, off = seg_t_sym(c, kn_l, ak_l)
                if 0.08 <= t <= 0.78:
                    # Slight clean front shin bone strip stays alabaster
                    if ny < -0.58 and abs(off.x) < 0.028 and t > 0.25:
                        return "body_base"
                    return "muscle_calves"
                return "body_base"
            # Upper leg -> quads (front), hamstrings (back), glutes (high rear)
            t, _, off = seg_t_sym(c, hip_l, kn_l)
            # Smooth glute boundary curve higher on outer hip, lower at gluteal fold
            glute_fold_z = pel_z - 0.055
            if cz >= glute_fold_z and ny > 0.05 and off.y > -0.01:
                return "muscle_glutes"
            if 0.05 <= t <= 0.88:
                if off.y > 0.015 and ny > -0.10:
                    return "muscle_hamstrings"
                if off.y <= 0.015 or ny < -0.15:
                    return "muscle_quads"
                return "muscle_hamstrings"
            return "body_base"

        # --- TORSO & PELVIS (purely smooth anatomical curves!) ---
        # Front (-Y)
        if ny <= 0.08:
            # Pectorals: rounded chest plates from mid-sternum up to clavicle
            pec_bot = sp2_z + (0.065 if is_female else 0.070)
            pec_top = clav_z + 0.005
            if pec_bot <= cz <= pec_top and cx <= sh_half * 0.82:
                # Taper softly near outer collarbone & lower ribcage
                u = cx / (sh_half * 0.82)
                v = (cz - pec_bot) / max(0.01, pec_top - pec_bot)
                # Slightly arched bottom edge + deltoid shoulder cutout on top-outer corner
                if v > 0.14 * (u ** 2) and not (u > 0.78 and v > 0.65):
                    return "muscle_chest"
            # Shoulders (front deltoid cap wrapping onto clavicle outer third)
            if cz >= sp3_z - 0.01 and cz <= clav_z + 0.045 and cx >= sh_half * 0.72:
                return "muscle_shoulders"
            # Abdominals: sculpted vertical 6-pack column
            abs_bot = pel_z - 0.020
            abs_top = pec_bot - 0.005
            abs_w = 0.095 if is_female else 0.108
            if abs_bot <= cz <= abs_top:
                v = (cz - abs_bot) / max(0.01, abs_top - abs_bot)
                # Gentle hourglass/V taper into lower abs
                max_w = abs_w * (0.72 + 0.28 * math.sin(math.pi * min(1.0, max(0.0, v * 0.9 + 0.1))))
                if cx <= max_w:
                    return "muscle_abs"
            # Brief upper glutes/hip sides stay neutral body_base
            return "body_base"

        # Back (+Y)
        # Rear deltoid cap
        if cz >= sp3_z + 0.01 and cz <= clav_z + 0.045 and cx >= sh_half * 0.74:
            return "muscle_shoulders"
        # Glutes (smooth double-oval buttock region — no mid-crack gap)
        glute_top = sp1_z + 0.015
        glute_bot = pel_z - 0.105
        if glute_bot <= cz <= glute_top and cx <= hip_half * 1.55:
            return "muscle_glutes"
        # Lower back / Lumbar (centered kidney-shaped zone above glutes)
        lb_top = sp2_z + 0.045
        if glute_top < cz <= lb_top and cx <= (0.108 if is_female else 0.120):
            return "muscle_lower_back"
        # Upper & Mid Back (lats + rhomboids + traps V-taper)
        back_top = neck_z + 0.018
        if lb_top < cz <= back_top:
            v = (cz - lb_top) / max(0.01, back_top - lb_top)
            # Smooth V-taper wider at lats/shoulders, narrower at traps/waist
            if v < 0.72:
                max_w = 0.11 + (sh_half * 0.80 - 0.11) * (v / 0.72)
            else:
                max_w = sh_half * 0.80 * (1.0 - 0.55 * ((v - 0.72) / 0.28))
            if cx <= max_w:
                return "muscle_back"
        return "body_base"

    labels = [classify_poly(poly) for poly in mesh.polygons]

    # 2-pass majority-vote border polish using shared edges to remove single-quad teeth
    edge_to_polys: Dict[Tuple[int, int], List[int]] = {}
    for pi, poly in enumerate(mesh.polygons):
        verts = poly.vertices
        nv = len(verts)
        for i in range(nv):
            a, b = verts[i], verts[(i + 1) % nv]
            k = (a, b) if a < b else (b, a)
            edge_to_polys.setdefault(k, []).append(pi)

    neighbors: List[List[int]] = [[] for _ in range(len(mesh.polygons))]
    for ps in edge_to_polys.values():
        if len(ps) == 2:
            neighbors[ps[0]].append(ps[1])
            neighbors[ps[1]].append(ps[0])

    for _ in range(2):
        new_labels = list(labels)
        for pi, nbs in enumerate(neighbors):
            if not nbs:
                continue
            cur = labels[pi]
            counts: Dict[str, int] = {}
            for ni in nbs:
                nl = labels[ni]
                counts[nl] = counts.get(nl, 0) + 1
            best_l, best_c = max(counts.items(), key=lambda kv: kv[1])
            if best_l != cur and best_c >= max(3, len(nbs) - 1):
                new_labels[pi] = best_l
        labels = new_labels

    return labels


# ---------------------------------------------------------------------------
# Build rigged athletic human (male or female)
# ---------------------------------------------------------------------------
def build_human(
    is_female: bool,
    mats: Dict[str, bpy.types.Material],
    decimate_ratio: float = 0.54,
) -> Tuple[bpy.types.Object, bpy.types.Object, Dict[str, Tuple[Vector, Vector]]]:
    """Builds the rigged, weighted, decimated athletic human mannequin."""
    verts_mh, faces_body = load_base_obj(BASE_OBJ_PATH)
    vg_data = json.load(open(VG_JSON_PATH, "r", encoding="utf-8"))
    rig_data = json.load(open(RIG_JSON_PATH, "r", encoding="utf-8"))
    weights_data = json.load(open(WEIGHTS_JSON_PATH, "r", encoding="utf-8"))["weights"]

    if is_female:
        # True balanced athletic female morph stack
        apply_target(verts_mh, "macrodetails/caucasian-female-young.target.gz", 0.34)
        apply_target(verts_mh, "macrodetails/african-female-young.target.gz", 0.33)
        apply_target(verts_mh, "macrodetails/asian-female-young.target.gz", 0.33)
        apply_target(verts_mh, "macrodetails/universal-female-young-maxmuscle-averageweight.target.gz", 0.68)
        apply_target(verts_mh, "macrodetails/universal-female-young-averagemuscle-averageweight.target.gz", 0.32)
        apply_target(verts_mh, "macrodetails/proportions/female-young-maxmuscle-averageweight-idealproportions.target.gz", 0.50)
        apply_target(verts_mh, "breast/female-young-maxmuscle-averageweight-averagecup-maxfirmness.target.gz", 0.55)
        target_height_m = 1.68
    else:
        # True balanced athletic male morph stack (flat sculpted pecs, broad V-taper shoulders)
        apply_target(verts_mh, "macrodetails/caucasian-male-young.target.gz", 0.34)
        apply_target(verts_mh, "macrodetails/african-male-young.target.gz", 0.33)
        apply_target(verts_mh, "macrodetails/asian-male-young.target.gz", 0.33)
        apply_target(verts_mh, "macrodetails/universal-male-young-maxmuscle-averageweight.target.gz", 0.72)
        apply_target(verts_mh, "macrodetails/universal-male-young-maxmuscle-minweight.target.gz", 0.28)
        apply_target(verts_mh, "macrodetails/proportions/male-young-maxmuscle-averageweight-idealproportions.target.gz", 0.62)
        target_height_m = 1.80

    # Measure feet & head height on body vertices (0..13379)
    body_ys = [verts_mh[i].y for i in range(BODY_VERT_COUNT)]
    ground_y = min(body_ys)
    raw_height_m = (max(body_ys) - ground_y) * 0.1
    scale_factor = target_height_m / raw_height_m

    verts_bl = [mh_to_blender(v, ground_y, scale_factor) for v in verts_mh]

    # Compute joint cube centers in Blender coords (automatically refitted to morph!)
    def resolve_point(spec: dict) -> Vector:
        strat = spec.get("strategy")
        if strat == "CUBE":
            cname = spec["cube_name"]
            idxs = expand_vg_indices(vg_data[cname])
            avg = Vector((0.0, 0.0, 0.0))
            for idx in idxs:
                avg += verts_bl[idx]
            return avg / max(1, len(idxs))
        elif strat == "MEAN":
            idxs = spec["vertex_indices"]
            avg = Vector((0.0, 0.0, 0.0))
            for idx in idxs:
                avg += verts_bl[idx]
            return avg / max(1, len(idxs))
        dp = spec["default_position"]
        return mh_to_blender(Vector((dp[0], dp[2], dp[1])), ground_y, scale_factor)

    # Create Armature
    arm_name = "Skeleton_Female" if is_female else "Skeleton_Male"
    arm_data = bpy.data.armatures.new(arm_name)
    arm_obj = bpy.data.objects.new(arm_name, arm_data)
    bpy.context.collection.objects.link(arm_obj)
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")

    bone_pos: Dict[str, Tuple[Vector, Vector]] = {}
    eb_map: Dict[str, bpy.types.EditBone] = {}

    for bname, bspec in rig_data.items():
        eb = arm_data.edit_bones.new(bname)
        head = resolve_point(bspec["head"])
        tail = resolve_point(bspec["tail"])
        if (tail - head).length < 0.005:
            tail = head + Vector((0.0, 0.0, 0.05))
        eb.head = head
        eb.tail = tail
        eb.roll = float(bspec.get("roll", 0.0))
        eb.use_connect = False
        eb.use_inherit_rotation = bool(bspec.get("use_inherit_rotation", True))
        eb.use_local_location = bool(bspec.get("use_local_location", True))
        eb_map[bname] = eb
        bone_pos[bname] = (head.copy(), tail.copy())

    for bname, bspec in rig_data.items():
        parent_name = bspec.get("parent", "")
        if parent_name and parent_name in eb_map:
            eb_map[bname].parent = eb_map[parent_name]

    bpy.ops.object.mode_set(mode="OBJECT")

    # Build Body Mesh (strictly body verts 0..13379)
    mesh_name = "Body_Female" if is_female else "Body_Male"
    mesh = bpy.data.meshes.new(mesh_name)
    body_verts_only = [(v.x, v.y, v.z) for v in verts_bl[:BODY_VERT_COUNT]]
    mesh.from_pydata(body_verts_only, [], faces_body)
    mesh.update()

    body_obj = bpy.data.objects.new(mesh_name, mesh)
    bpy.context.collection.objects.link(body_obj)

    # Smooth shading for sculptural alabaster finish
    for poly in mesh.polygons:
        poly.use_smooth = True

    # Assign exact vertex weights from MPFB2
    vert_dom_bone: List[Tuple[str, float]] = [("Root", 0.0)] * BODY_VERT_COUNT
    for bname in rig_data.keys():
        if bname not in weights_data:
            continue
        wlist = weights_data[bname]
        vgroup = body_obj.vertex_groups.new(name=bname)
        for vidx, w in wlist:
            if vidx < BODY_VERT_COUNT and w > 0.0005:
                vgroup.add([vidx], float(w), "REPLACE")
                if w > vert_dom_bone[vidx][1]:
                    vert_dom_bone[vidx] = (bname, float(w))

    # Add ordered material slots: body_base (0) + 12 muscle_* (1..12)
    mat_slot_order = ["body_base"] + MUSCLE_KEYS
    mat_to_idx: Dict[str, int] = {}
    for idx, mname in enumerate(mat_slot_order):
        body_obj.data.materials.append(mats[mname])
        mat_to_idx[mname] = idx

    # Assign silky-smooth anatomical muscle material per polygon (2-pass polished)
    poly_labels = _smooth_muscle_masks(mesh, bone_pos, vert_dom_bone, is_female)
    for poly, mname in zip(mesh.polygons, poly_labels):
        poly.material_index = mat_to_idx[mname]

    # Gentle corrective smooth on face micro-creases (eyes/mouth) for Apple mannequin look
    # Find facial front verts near nose/eyes/mouth and apply subtle smooth via bmesh
    bm = bmesh.new()
    bm.from_mesh(mesh)
    head_z = bone_pos["head"][0].z
    face_verts = [
        v for v in bm.verts
        if v.co.z > head_z + 0.02 and v.co.z < head_z + 0.14 and v.co.y < -0.055 and abs(v.co.x) < 0.065
    ]
    if face_verts:
        bmesh.ops.smooth_vert(bm, verts=face_verts, factor=0.55, use_axis_x=True, use_axis_y=True, use_axis_z=True)
        bmesh.ops.smooth_vert(bm, verts=face_verts, factor=0.45, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()

    # Decimate mesh to hit strict mobile triangle budgets (<15k anatomy, <25k exercises+props)
    bpy.ops.object.select_all(action="DESELECT")
    body_obj.select_set(True)
    bpy.context.view_layer.objects.active = body_obj
    if decimate_ratio < 0.99:
        dec = body_obj.modifiers.new(name="Decimate", type="DECIMATE")
        dec.decimate_type = "COLLAPSE"
        dec.ratio = decimate_ratio
        dec.use_collapse_triangulate = True
        bpy.ops.object.modifier_apply(modifier=dec.name)

    # Subtle weld/normal polish so surface gleams like smooth Apple porcelain
    for poly in body_obj.data.polygons:
        poly.use_smooth = True
    body_obj.data.update()

    # Bind Body Mesh to Armature
    body_obj.parent = arm_obj
    arm_mod = body_obj.modifiers.new(name="Armature", type="ARMATURE")
    arm_mod.object = arm_obj

    tri_count = sum(max(1, len(p.vertices) - 2) for p in body_obj.data.polygons)
    print(f"[BUILD] {'Female' if is_female else 'Male'} body ready: {len(body_obj.data.vertices)} verts, {tri_count} tris")
    return arm_obj, body_obj, bone_pos


# ---------------------------------------------------------------------------
# Sleek Matte Graphite Gym Props (attached to dedicated bones in Armature)
# ---------------------------------------------------------------------------
def _add_prop_mesh(
    name: str,
    bm: bmesh.types.BMesh,
    arm_obj: bpy.types.Object,
    bone_name: str,
    mat: bpy.types.Material,
) -> bpy.types.Object:
    mesh = bpy.data.meshes.new(name)
    bm.to_mesh(mesh)
    bm.free()
    for p in mesh.polygons:
        p.use_smooth = True
    mesh.materials.append(mat)
    obj = bpy.data.objects.new(name, mesh)
    bpy.context.collection.objects.link(obj)
    vg = obj.vertex_groups.new(name=bone_name)
    vg.add(list(range(len(mesh.vertices))), 1.0, "REPLACE")
    obj.parent = arm_obj
    mod = obj.modifiers.new(name="Armature", type="ARMATURE")
    mod.object = arm_obj
    return obj


def _cyl(bm: bmesh.types.BMesh, radius: float, depth: float, mat: Matrix, segs: int = 20) -> None:
    bmesh.ops.create_cone(
        bm,
        cap_ends=True,
        cap_tris=False,
        segments=segs,
        radius1=radius,
        radius2=radius,
        depth=depth,
        matrix=mat,
    )


def _box(bm: bmesh.types.BMesh, size_xyz: Tuple[float, float, float], center: Vector) -> None:
    m = Matrix.Translation(center) @ Matrix.Diagonal((size_xyz[0], size_xyz[1], size_xyz[2], 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=m)


def add_gym_props(arm_obj: bpy.types.Object, mats: Dict[str, bpy.types.Material]) -> List[str]:
    """Adds sleek matte graphite props driven by dedicated root-level bones."""
    prop_bones = [
        "prop_barbell",
        "prop_db_l",
        "prop_db_r",
        "prop_bench_flat",
        "prop_bench_incline",
        "prop_pullup_bar",
        "prop_dip_bars",
        "prop_cable_bar",
    ]
    bpy.context.view_layer.objects.active = arm_obj
    bpy.ops.object.mode_set(mode="EDIT")
    root_eb = arm_obj.data.edit_bones["Root"]
    for pb in prop_bones:
        eb = arm_obj.data.edit_bones.new(pb)
        eb.head = Vector((0.0, 0.0, 0.0))
        eb.tail = Vector((0.0, 0.0, 0.15))
        eb.parent = root_eb
        eb.use_connect = False
        eb.use_inherit_rotation = True
    bpy.ops.object.mode_set(mode="OBJECT")

    rot_x_axis = Matrix.Rotation(math.pi / 2.0, 4, "Y")  # aligns cylinder Z -> X

    # 1. Olympic Barbell + sleek 20kg plates
    bm = bmesh.new()
    _cyl(bm, 0.0145, 2.05, rot_x_axis, segs=16)
    for sx in (-1.0, 1.0):
        # Sleeve & collar
        _cyl(bm, 0.025, 0.30, Matrix.Translation((sx * 0.87, 0.0, 0.0)) @ rot_x_axis, segs=16)
        _cyl(bm, 0.036, 0.03, Matrix.Translation((sx * 0.71, 0.0, 0.0)) @ rot_x_axis, segs=16)
        # Main Olympic bumper plate
        _cyl(bm, 0.215, 0.044, Matrix.Translation((sx * 0.78, 0.0, 0.0)) @ rot_x_axis, segs=28)
        # Secondary smaller plate
        _cyl(bm, 0.165, 0.028, Matrix.Translation((sx * 0.835, 0.0, 0.0)) @ rot_x_axis, segs=24)
    _add_prop_mesh("Prop_Barbell", bm, arm_obj, "prop_barbell", mats["prop_graphite"])

    # 2. Dumbbells L & R (grip along X axis)
    for side_key, obj_name in (("prop_db_l", "Prop_DB_L"), ("prop_db_r", "Prop_DB_R")):
        bm = bmesh.new()
        _cyl(bm, 0.015, 0.18, rot_x_axis, segs=12)
        for sx in (-1.0, 1.0):
            _cyl(bm, 0.068, 0.055, Matrix.Translation((sx * 0.115, 0.0, 0.0)) @ rot_x_axis, segs=16)
        _add_prop_mesh(obj_name, bm, arm_obj, side_key, mats["prop_graphite"])

    # 3. Flat Bench (seat pad along Y axis, top surface at z = 0.44m)
    bm = bmesh.new()
    _box(bm, (0.30, 1.24, 0.065), Vector((0.0, 0.0, 0.408)))
    _box(bm, (0.06, 0.06, 0.375), Vector((0.0, -0.44, 0.188)))
    _box(bm, (0.06, 0.06, 0.375), Vector((0.0, 0.44, 0.188)))
    _box(bm, (0.38, 0.06, 0.045), Vector((0.0, -0.44, 0.0225)))
    _box(bm, (0.38, 0.06, 0.045), Vector((0.0, 0.44, 0.0225)))
    _box(bm, (0.055, 0.90, 0.05), Vector((0.0, 0.0, 0.20)))
    _add_prop_mesh("Prop_Bench_Flat", bm, arm_obj, "prop_bench_flat", mats["prop_graphite_dark"])

    # 4. Incline Bench (backrest at ~32°, seat at z = 0.44m)
    bm = bmesh.new()
    _box(bm, (0.30, 0.38, 0.06), Vector((0.0, -0.22, 0.41)))
    m_back = Matrix.Translation((0.0, 0.24, 0.66)) @ Matrix.Rotation(math.radians(-42), 4, "X") @ Matrix.Diagonal((0.30, 0.72, 0.06, 1.0))
    bmesh.ops.create_cube(bm, size=1.0, matrix=m_back)
    _box(bm, (0.06, 0.06, 0.38), Vector((0.0, -0.32, 0.19)))
    _box(bm, (0.06, 0.06, 0.56), Vector((0.0, 0.36, 0.28)))
    _box(bm, (0.40, 0.92, 0.045), Vector((0.0, 0.02, 0.0225)))
    _add_prop_mesh("Prop_Bench_Incline", bm, arm_obj, "prop_bench_incline", mats["prop_graphite_dark"])

    # 5. Overhead Pull-up Bar (at z = 2.24m)
    bm = bmesh.new()
    _cyl(bm, 0.017, 1.24, Matrix.Translation((0.0, 0.0, 2.24)) @ rot_x_axis, segs=14)
    for sx in (-0.60, 0.60):
        _cyl(bm, 0.022, 2.26, Matrix.Translation((sx, 0.0, 1.13)), segs=12)
        _box(bm, (0.08, 0.60, 0.04), Vector((sx, 0.0, 0.02)))
    _add_prop_mesh("Prop_Pullup_Bar", bm, arm_obj, "prop_pullup_bar", mats["prop_graphite_dark"])

    # 6. Parallel Dip Bars (width 0.56m, height 1.24m)
    bm = bmesh.new()
    rot_y_axis = Matrix.Rotation(math.pi / 2.0, 4, "X")
    for sx in (-0.28, 0.28):
        _cyl(bm, 0.020, 0.92, Matrix.Translation((sx, 0.0, 1.24)) @ rot_y_axis, segs=14)
        _cyl(bm, 0.022, 1.24, Matrix.Translation((sx, 0.38, 0.62)), segs=12)
        _cyl(bm, 0.022, 1.24, Matrix.Translation((sx, -0.38, 0.62)), segs=12)
        _box(bm, (0.06, 0.90, 0.04), Vector((sx, 0.0, 0.02)))
    _add_prop_mesh("Prop_Dip_Bars", bm, arm_obj, "prop_dip_bars", mats["prop_graphite_dark"])

    # 7. Cable Bar (handle width 0.80m centered at origin)
    bm = bmesh.new()
    _cyl(bm, 0.015, 0.82, rot_x_axis, segs=14)
    _cyl(bm, 0.024, 0.05, rot_x_axis, segs=12)
    _add_prop_mesh("Prop_Cable_Bar", bm, arm_obj, "prop_cable_bar", mats["prop_graphite"])

    return prop_bones


# ---------------------------------------------------------------------------
# World-space bone rotation helper (zero gimbal confusion!)
# ---------------------------------------------------------------------------
class PoseRigHelper:
    """Applies clean anatomical rotations in WORLD/ARMATURE space (+X=Left, +Y=Back, +Z=Up).

    Right-hand rule intuition in Armature space:
      - `rx > 0`: tilts +Z forward (-Y), tilts -Z backward (+Y) -> **torso bow forward**, **knee bend**, **elbow back**
      - `rx < 0`: tilts -Z forward (-Y), tilts +Z backward (+Y) -> **hip flexion (thigh forward)**, **arm raise forward**
      - `ry > 0`: tilts +Z toward +X (left), tilts -Z toward -X (right) -> **right arm abduction**
      - `ry < 0`: tilts -Z toward +X (left), tilts +Z toward -X (right) -> **left arm abduction**
      - `rz > 0`: rotates -Y (front) toward +X (left) -> **turn torso left**
    """

    def __init__(self, arm_obj: bpy.types.Object, bone_pos: Dict[str, Tuple[Vector, Vector]], prop_bones: List[str]):
        self.arm_obj = arm_obj
        self.pose_bones = arm_obj.pose.bones
        self.bone_pos = bone_pos
        self.prop_bones = prop_bones
        self.rest_mat: Dict[str, Matrix] = {b.name: b.matrix_local.copy() for b in arm_obj.data.bones}
        self.rest_q: Dict[str, Quaternion] = {n: m.to_quaternion() for n, m in self.rest_mat.items()}
        self.parent_name: Dict[str, str] = {
            b.name: (b.parent.name if b.parent else "") for b in arm_obj.data.bones
        }
        for pb in self.pose_bones:
            pb.rotation_mode = "QUATERNION"

    def reset(self) -> None:
        for pb in self.pose_bones:
            pb.location = Vector((0.0, 0.0, 0.0))
            pb.rotation_quaternion = Quaternion((1.0, 0.0, 0.0, 0.0))
            pb.scale = Vector((1.0, 1.0, 1.0))
        # Hide all props cleanly with positive tiny scale inside body center
        for pname in self.prop_bones:
            pb = self.pose_bones[pname]
            pb.location = Vector((0.0, 0.0, 0.90))
            pb.scale = Vector((0.0001, 0.0001, 0.0001))

    def _world_pose_rot(self, bone_name: str, world_rot_map: Dict[str, Quaternion]) -> Quaternion:
        if bone_name in world_rot_map:
            return world_rot_map[bone_name]
        par = self.parent_name[bone_name]
        if not par:
            return Quaternion((1.0, 0.0, 0.0, 0.0))
        return self._world_pose_rot(par, world_rot_map)

    def apply_pose(
        self,
        bone_eulers_deg: Dict[str, Tuple[float, float, float]],
        pelvis_loc: Tuple[float, float, float] = (0.0, 0.0, 0.0),
        ground_feet: bool = True,
        extra_z: float = 0.0,
        props: Dict[str, Tuple[Vector, Tuple[float, float, float], float]] | None = None,
    ) -> None:
        """Applies world-space *additional* Euler rotations (degrees) relative to rest pose.
        Propagates parent rotations properly and snaps lowest foot/toe to z=0 when `ground_feet=True`."""
        self.reset()
        # Topological order (root -> leaves)
        ordered: List[str] = []
        visited = set()

        def visit(bn: str) -> None:
            if bn in visited:
                return
            visited.add(bn)
            par = self.parent_name[bn]
            if par:
                visit(par)
            ordered.append(bn)

        for b in self.pose_bones:
            visit(b.name)

        # Accumulate delta rotations in Armature world space:
        # Each bone's entry in bone_eulers_deg is its *own* world-space orientation delta
        # applied on top of rest pose!
        desired_world_delta: Dict[str, Quaternion] = {}
        for bn in ordered:
            if bn in self.prop_bones:
                continue
            par = self.parent_name[bn]
            par_delta = desired_world_delta.get(par, Quaternion((1.0, 0.0, 0.0, 0.0)))
            if bn in bone_eulers_deg:
                rx, ry, rz = bone_eulers_deg[bn]
                # Intrinsic XYZ delta in Armature space
                own_delta = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), "XYZ").to_quaternion()
                # If user gives absolute world orientation delta for bone:
                bone_world_delta = own_delta
            else:
                bone_world_delta = par_delta
            desired_world_delta[bn] = bone_world_delta

            # Convert desired world matrix = (bone_world_delta @ rest_q[bn]) into local rotation_quaternion
            par_mat_pose = (
                (self._pose_delta_q_to_local(par, desired_world_delta, par_cache=None))
                if par
                else Quaternion((1.0, 0.0, 0.0, 0.0))
            )
            _ = par_mat_pose
            q_parent_rest = self.rest_q[par] if par else Quaternion((1.0, 0.0, 0.0, 0.0))
            q_parent_pose_world = desired_world_delta.get(par, Quaternion((1.0, 0.0, 0.0, 0.0))) @ q_parent_rest
            q_desired_world = bone_world_delta @ self.rest_q[bn]
            q_local_total = q_parent_pose_world.inverted() @ q_desired_world
            q_local_rest = q_parent_rest.inverted() @ self.rest_q[bn]
            self.pose_bones[bn].rotation_quaternion = q_local_rest.inverted() @ q_local_total

        # Set pelvis translation in Armature space.
        # NOTE: `pelvis_loc` is an ABSOLUTE desired pelvis head Z/Y/X when `ground_feet=False`,
        # so subtract `pelvis_rest_head` to prevent double-adding the standing hip height!
        pelvis_pb = self.pose_bones["pelvis"]
        pelvis_rest_rot = self.rest_q["pelvis"]
        pelvis_rest_head = self.rest_mat["pelvis"].translation
        if ground_feet:
            target_shift = Vector(pelvis_loc) + Vector((0.0, 0.0, extra_z))
            pelvis_pb.location = pelvis_rest_rot.inverted() @ target_shift
        else:
            abs_shift = Vector(pelvis_loc) - pelvis_rest_head + Vector((0.0, 0.0, extra_z))
            pelvis_pb.location = pelvis_rest_rot.inverted() @ abs_shift

        bpy.context.view_layer.update()

        if ground_feet:
            # Measure exact foot/ball lowest Z in Armature space and shift pelvis vertically
            min_z = 999.0
            for fbone in ("foot_l", "foot_r", "ball_l", "ball_r"):
                if fbone in self.pose_bones:
                    pb = self.pose_bones[fbone]
                    min_z = min(min_z, pb.head.z, pb.tail.z)
            dz = (0.012 - min_z) + extra_z
            shift = Vector(pelvis_loc) + Vector((0.0, 0.0, dz))
            pelvis_pb.location = pelvis_rest_rot.inverted() @ shift
            bpy.context.view_layer.update()

        # Place active props in Armature space
        if props:
            for pname, (world_pos, rot_deg, scale_val) in props.items():
                if pname not in self.pose_bones:
                    continue
                pb = self.pose_bones[pname]
                p_rest_rot = self.rest_q[pname]
                rx, ry, rz = rot_deg
                q_w = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), "XYZ").to_quaternion()
                # Convert desired world matrix rotation to bone local delta
                pb.rotation_quaternion = p_rest_rot.inverted() @ q_w @ p_rest_rot
                pb.location = p_rest_rot.inverted() @ world_pos
                pb.scale = Vector((scale_val, scale_val, scale_val))
            bpy.context.view_layer.update()

    def _pose_delta_q_to_local(self, par, delta, par_cache):
        return None

    def bone_mid(self, name: str) -> Vector:
        pb = self.pose_bones[name]
        return (pb.head + pb.tail) * 0.5

    def bone_head(self, name: str) -> Vector:
        return self.pose_bones[name].head.copy()

    def bone_tail(self, name: str) -> Vector:
        return self.pose_bones[name].tail.copy()


def lerp(a: float, b: float, t: float) -> float:
    return a + (b - a) * t


def smooth_wave(phase01: float) -> float:
    """Maps normalized cycle 0..1 to smooth movement depth 0..1..0.
    Frame 0 (0.00): Phase 1 Placement (depth=0.0)
    Frame 30 (0.25): Phase 2 Descente (depth=0.55)
    Frame 60 (0.50): Phase 3 Bas (depth=1.0)
    Frame 90 (0.75): Phase 4 Poussée (depth=0.45)
    Frame 120 (1.00): Back to Phase 1 (depth=0.0)
    """
    return 0.5 - 0.5 * math.cos(phase01 * 2.0 * math.pi)


# ---------------------------------------------------------------------------
# All 26 Biomechanical Exercise Generators (matching assets/data/exercises.json)
# ---------------------------------------------------------------------------
def build_exercise_pose(
    ex_id: str,
    d: float,
    rig: PoseRigHelper,
) -> Tuple[Dict[str, Tuple[float, float, float]], Tuple[float, float, float], bool, float, Dict]:
    """Returns (bone_world_eulers_deg, pelvis_loc, ground_feet, extra_z, props_spec)."""
    # Neutral athletic standing arm pose (arms hanging cleanly by sides, not T-pose!)
    base_stand = {
        "pelvis": (0, 0, 0),
        "spine_01": (0, 0, 0),
        "spine_02": (0, 0, 0),
        "spine_03": (0, 0, 0),
        "neck_01": (0, 0, 0),
        "head": (0, 0, 0),
        "clavicle_l": (0, 0, 0),
        "clavicle_r": (0, 0, 0),
        "upperarm_l": (-4, 42, 0),
        "upperarm_r": (-4, -42, 0),
        "lowerarm_l": (-10, 36, 0),
        "lowerarm_r": (-10, -36, 0),
        "hand_l": (-10, 36, 0),
        "hand_r": (-10, -36, 0),
        "thigh_l": (0, -2, 0),
        "thigh_r": (0, 2, 0),
        "calf_l": (2, -2, 0),
        "calf_r": (2, 2, 0),
        "foot_l": (0, 0, 0),
        "foot_r": (0, 0, 0),
        "ball_l": (0, 0, 0),
        "ball_r": (0, 0, 0),
    }

    def p(d_map: dict) -> dict:
        m = dict(base_stand)
        m.update(d_map)
        return m

    def both_hands_bar(offset: Vector = Vector((0, 0, 0)), rot_deg=(0, 0, 0)):
        # Called dynamically after rig update via sentinel
        return {"__bar_hands__": (offset, rot_deg)}

    def hand_dbs(rot_l=(0, 0, 0), rot_r=(0, 0, 0)):
        return {"__dbs__": (rot_l, rot_r)}

    # --- 1. Barbell Squat ---
    if ex_id == "barbell_squat":
        torso = lerp(10, 28, d)
        hip_f = lerp(-6, -84, d)
        pose = p({
            "pelvis": (torso * 0.5, 0, 0),
            "spine_01": (torso * 0.78, 0, 0),
            "spine_02": (torso * 0.90, 0, 0),
            "spine_03": (torso * 1.0, 0, 0),
            "neck_01": (torso * 0.25, 0, 0),
            "head": (2, 0, 0),
            "thigh_l": (hip_f, -10, 0),
            "thigh_r": (hip_f, 10, 0),
            "calf_l": (lerp(6, 28, d), -6, 0),
            "calf_r": (lerp(6, 28, d), 6, 0),
            "foot_l": (0, 0, 10),
            "foot_r": (0, 0, -10),
            # Upper arms angled slightly out/back; forearms bent up tightly to grip bar on upper traps
            "upperarm_l": (lerp(18, 26, d), lerp(6, 12, d), 0),
            "upperarm_r": (lerp(18, 26, d), lerp(-6, -12, d), 0),
            "lowerarm_l": (lerp(-148, -142, d), lerp(-2, 4, d), 0),
            "lowerarm_r": (lerp(-148, -142, d), lerp(2, -4, d), 0),
            "hand_l": (-158, 0, 0),
            "hand_r": (-158, 0, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {"__bar_traps__": None}

    # --- 2. Bench Press Barbell (supine on flat bench, head toward +Y, feet planted on floor) ---
    if ex_id == "bench_press_barbell":
        pose = p({
            "pelvis": (-88, 0, 0),
            "spine_01": (-84, 0, 0),
            "spine_02": (-82, 0, 0),
            "spine_03": (-88, 0, 0),
            "neck_01": (-88, 0, 0),
            "head": (-88, 0, 0),
            # Upper arms: top = straight up (+Z); bottom = comfortable 45° tuck right above sternum
            "upperarm_l": (lerp(-168, -138, d), lerp(36, 10, d), 0),
            "upperarm_r": (lerp(-168, -138, d), lerp(-36, -10, d), 0),
            "lowerarm_l": (lerp(-172, -168, d), lerp(34, 30, d), 0),
            "lowerarm_r": (lerp(-172, -168, d), lerp(-34, -30, d), 0),
            "hand_l": (-172, 32, 0),
            "hand_r": (-172, -32, 0),
            # Knees bent cleanly past bench edge, shins angled so feet touch floor without lifting back
            "thigh_l": (-44, -14, 0),
            "thigh_r": (-44, 14, 0),
            "calf_l": (26, -4, 0),
            "calf_r": (26, 4, 0),
            "foot_l": (0, 0, 8),
            "foot_r": (0, 0, -8),
        })
        return pose, (0, 0.04, 0.50), False, 0.0, {
            "prop_bench_flat": (Vector((0.0, 0.42, 0.0)), (0, 0, 0), 1.0),
            "__bar_hands__": (Vector((0, 0, 0.02)), (0, 0, 0)),
        }

    # --- 3. Incline Dumbbell Press ---
    if ex_id == "incline_dumbbell_press":
        pose = p({
            "pelvis": (-48, 0, 0),
            "spine_01": (-48, 0, 0),
            "spine_02": (-48, 0, 0),
            "spine_03": (-48, 0, 0),
            "neck_01": (-48, 0, 0),
            "head": (-46, 0, 0),
            "upperarm_l": (lerp(-155, -82, d), lerp(30, -24, d), 0),
            "upperarm_r": (lerp(-155, -82, d), lerp(-30, 24, d), 0),
            "lowerarm_l": (lerp(-168, -162, d), lerp(24, 28, d), 0),
            "lowerarm_r": (lerp(-168, -162, d), lerp(-24, -28, d), 0),
            "hand_l": (-168, 24, 0),
            "hand_r": (-168, -24, 0),
            "thigh_l": (-88, -12, 0),
            "thigh_r": (-88, 12, 0),
            "calf_l": (4, -4, 0),
            "calf_r": (4, 4, 0),
            "foot_l": (0, 0, 8),
            "foot_r": (0, 0, -8),
        })
        return pose, (0, 0.05, 0.48), False, 0.0, {
            "prop_bench_incline": (Vector((0.0, 0.14, 0.0)), (0, 0, 0), 1.0),
            "__dbs__": ((0, 0, 0), (0, 0, 0)),
        }

    # --- 4. Converging Chest Press (seated upright pressing forward) ---
    if ex_id == "converging_chest_press":
        pose = p({
            "pelvis": (-10, 0, 0),
            "spine_01": (-10, 0, 0),
            "spine_02": (-10, 0, 0),
            "spine_03": (-10, 0, 0),
            "head": (-4, 0, 0),
            "upperarm_l": (lerp(-82, -16, d), lerp(22, -26, d), 0),
            "upperarm_r": (lerp(-82, -16, d), lerp(-22, 26, d), 0),
            "lowerarm_l": (lerp(-92, -88, d), lerp(22, 32, d), 0),
            "lowerarm_r": (lerp(-92, -88, d), lerp(-22, -32, d), 0),
            "thigh_l": (-88, -10, 0),
            "thigh_r": (-88, 10, 0),
            "calf_l": (4, -4, 0),
            "calf_r": (4, 4, 0),
        })
        return pose, (0, 0.08, 0.48), False, 0.0, {
            "prop_bench_incline": (Vector((0.0, 0.24, 0.0)), (0, 0, 0), 1.0),
        }

    # --- 5. Cable Fly ---
    if ex_id == "cable_fly":
        pose = p({
            "spine_01": (12, 0, 0),
            "spine_02": (14, 0, 0),
            "spine_03": (14, 0, 0),
            "head": (8, 0, 0),
            "upperarm_l": (lerp(-78, -22, d), lerp(40, -34, d), 0),
            "upperarm_r": (lerp(-78, -22, d), lerp(-40, 34, d), 0),
            "lowerarm_l": (lerp(-84, -48, d), lerp(30, -14, d), 0),
            "lowerarm_r": (lerp(-84, -48, d), lerp(-30, 14, d), 0),
            "thigh_l": (-18, -4, 0),
            "thigh_r": (16, 4, 0),
            "calf_l": (12, -2, 0),
            "calf_r": (10, 2, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {}

    # --- 6. Chest Dips ---
    if ex_id == "chest_dips":
        pose = p({
            "pelvis": (20, 0, 0),
            "spine_01": (22, 0, 0),
            "spine_02": (24, 0, 0),
            "spine_03": (24, 0, 0),
            "head": (12, 0, 0),
            "upperarm_l": (lerp(4, 52, d), lerp(38, 12, d), 0),
            "upperarm_r": (lerp(4, 52, d), lerp(-38, -12, d), 0),
            "lowerarm_l": (lerp(0, -12, d), lerp(34, 24, d), 0),
            "lowerarm_r": (lerp(0, -12, d), lerp(-34, -24, d), 0),
            "thigh_l": (-22, -4, 0),
            "thigh_r": (-22, 4, 0),
            "calf_l": (58, -2, 0),
            "calf_r": (58, 2, 0),
        })
        return pose, (0, 0.0, lerp(1.16, 0.90, d)), False, 0.0, {
            "prop_dip_bars": (Vector((0.0, 0.0, 0.0)), (0, 0, 0), 1.0),
        }

    # --- 7. Triceps Rope Pushdown ---
    if ex_id == "triceps_rope_pushdown":
        pose = p({
            "spine_02": (10, 0, 0),
            "spine_03": (12, 0, 0),
            "head": (6, 0, 0),
            "upperarm_l": (-10, 38, 0),
            "upperarm_r": (-10, -38, 0),
            "lowerarm_l": (lerp(-18, -108, d), 30, 0),
            "lowerarm_r": (lerp(-18, -108, d), -30, 0),
            "thigh_l": (-10, -4, 0),
            "thigh_r": (10, 4, 0),
            "calf_l": (8, -2, 0),
            "calf_r": (8, 2, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {"__cable_hands__": None}

    # --- 8. Overhead Triceps Extension ---
    if ex_id == "overhead_triceps_extension":
        pose = p({
            "spine_01": (8, 0, 0),
            "spine_02": (10, 0, 0),
            "spine_03": (10, 0, 0),
            "head": (4, 0, 0),
            "upperarm_l": (-166, 26, 0),
            "upperarm_r": (-166, -26, 0),
            "lowerarm_l": (lerp(-172, 138, d), 22, 0),
            "lowerarm_r": (lerp(-172, 138, d), -22, 0),
            "thigh_l": (-10, -4, 0),
            "thigh_r": (10, 4, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {"__cable_hands__": None}

    # --- 9. Pull-up ---
    if ex_id == "pull_up":
        pose = p({
            "pelvis": (-4, 0, 0),
            "spine_01": (-6, 0, 0),
            "spine_02": (-10, 0, 0),
            "spine_03": (-14, 0, 0),
            "head": (-16, 0, 0),
            "upperarm_l": (lerp(-168, -62, d), lerp(20, -28, d), 0),
            "upperarm_r": (lerp(-168, -62, d), lerp(-20, 28, d), 0),
            "lowerarm_l": (lerp(-170, -148, d), lerp(18, 28, d), 0),
            "lowerarm_r": (lerp(-170, -148, d), lerp(-18, -28, d), 0),
            "thigh_l": (-12, -2, 0),
            "thigh_r": (-12, 2, 0),
            "calf_l": (36, -2, 0),
            "calf_r": (36, 2, 0),
        })
        return pose, (0, 0.0, lerp(1.06, 1.48, d)), False, 0.0, {
            "prop_pullup_bar": (Vector((0.0, -0.08, 0.0)), (0, 0, 0), 1.0),
        }

    # --- 10. Barbell Row (45° hinge, pulling bar to navel) ---
    if ex_id == "barbell_row":
        pose = p({
            "pelvis": (44, 0, 0),
            "spine_01": (48, 0, 0),
            "spine_02": (52, 0, 0),
            "spine_03": (52, 0, 0),
            "neck_01": (36, 0, 0),
            "head": (24, 0, 0),
            "thigh_l": (-20, -6, 0),
            "thigh_r": (-20, 6, 0),
            "calf_l": (16, -2, 0),
            "calf_r": (16, 2, 0),
            "upperarm_l": (lerp(-4, 54, d), 30, 0),
            "upperarm_r": (lerp(-4, 54, d), -30, 0),
            "lowerarm_l": (lerp(-6, -26, d), 28, 0),
            "lowerarm_r": (lerp(-6, -26, d), -28, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {
            "__bar_hands__": (Vector((0, -0.02, -0.02)), (0, 0, 0)),
        }

    # --- 11. Lat Pulldown ---
    if ex_id == "lat_pulldown":
        pose = p({
            "pelvis": (-10, 0, 0),
            "spine_01": (-12, 0, 0),
            "spine_02": (-16, 0, 0),
            "spine_03": (-18, 0, 0),
            "head": (-12, 0, 0),
            "upperarm_l": (lerp(-168, -74, d), lerp(18, -32, d), 0),
            "upperarm_r": (lerp(-168, -74, d), lerp(-18, 32, d), 0),
            "lowerarm_l": (lerp(-172, -148, d), lerp(18, 28, d), 0),
            "lowerarm_r": (lerp(-172, -148, d), lerp(-18, -28, d), 0),
            "thigh_l": (-88, -10, 0),
            "thigh_r": (-88, 10, 0),
            "calf_l": (4, -4, 0),
            "calf_r": (4, 4, 0),
        })
        return pose, (0, 0.0, 0.48), False, 0.0, {
            "prop_bench_flat": (Vector((0.0, 0.14, 0.0)), (0, 0, 0), 1.0),
            "__cable_hands__": None,
        }

    # --- 12. Seated Cable Row ---
    if ex_id == "seated_cable_row":
        pose = p({
            "pelvis": (4, 0, 0),
            "spine_01": (lerp(12, -4, d), 0, 0),
            "spine_02": (lerp(14, -6, d), 0, 0),
            "spine_03": (lerp(16, -6, d), 0, 0),
            "head": (2, 0, 0),
            "upperarm_l": (lerp(-66, 26, d), lerp(28, 30, d), 0),
            "upperarm_r": (lerp(-66, 26, d), lerp(-28, -30, d), 0),
            "lowerarm_l": (lerp(-78, -82, d), lerp(26, 28, d), 0),
            "lowerarm_r": (lerp(-78, -82, d), lerp(-26, -28, d), 0),
            "thigh_l": (-78, -8, 0),
            "thigh_r": (-78, 8, 0),
            "calf_l": (-46, -4, 0),
            "calf_r": (-46, 4, 0),
        })
        return pose, (0, 0.0, 0.48), False, 0.0, {
            "prop_bench_flat": (Vector((0.0, 0.12, 0.0)), (0, 0, 0), 1.0),
            "__cable_hands__": None,
        }

    # --- 13. Face Pull ---
    if ex_id == "face_pull":
        pose = p({
            "spine_02": (-4, 0, 0),
            "spine_03": (-6, 0, 0),
            "upperarm_l": (lerp(-82, -78, d), lerp(28, -26, d), 0),
            "upperarm_r": (lerp(-82, -78, d), lerp(-28, 26, d), 0),
            "lowerarm_l": (lerp(-84, -158, d), lerp(26, 22, d), 0),
            "lowerarm_r": (lerp(-84, -158, d), lerp(-26, -22, d), 0),
            "thigh_l": (-14, -4, 0),
            "thigh_r": (14, 4, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {"__cable_hands__": None}

    # --- 14. Barbell Curl ---
    if ex_id == "barbell_curl":
        pose = p({
            "spine_02": (-2, 0, 0),
            "upperarm_l": (lerp(-4, -12, d), 38, 0),
            "upperarm_r": (lerp(-4, -12, d), -38, 0),
            "lowerarm_l": (lerp(-14, -138, d), 34, 0),
            "lowerarm_r": (lerp(-14, -138, d), -34, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {
            "__bar_hands__": (Vector((0, -0.02, 0.0)), (0, 0, 0)),
        }

    # --- 15. Incline Dumbbell Curl ---
    if ex_id == "incline_dumbbell_curl":
        pose = p({
            "pelvis": (-42, 0, 0),
            "spine_01": (-42, 0, 0),
            "spine_02": (-42, 0, 0),
            "spine_03": (-42, 0, 0),
            "head": (-32, 0, 0),
            "upperarm_l": (6, 36, 0),
            "upperarm_r": (6, -36, 0),
            "lowerarm_l": (lerp(-2, -132, d), 32, 0),
            "lowerarm_r": (lerp(-2, -132, d), -32, 0),
            "thigh_l": (-88, -10, 0),
            "thigh_r": (-88, 10, 0),
            "calf_l": (4, -4, 0),
            "calf_r": (4, 4, 0),
        })
        return pose, (0, 0.06, 0.48), False, 0.0, {
            "prop_bench_incline": (Vector((0.0, 0.14, 0.0)), (0, 0, 0), 1.0),
            "__dbs__": ((0, 0, 0), (0, 0, 0)),
        }

    # --- 16. Leg Press (reclined ~45°, pushing feet up-forward) ---
    if ex_id == "leg_press":
        pose = p({
            "pelvis": (-52, 0, 0),
            "spine_01": (-52, 0, 0),
            "spine_02": (-52, 0, 0),
            "spine_03": (-52, 0, 0),
            "head": (-42, 0, 0),
            "upperarm_l": (-18, 28, 0),
            "upperarm_r": (-18, -28, 0),
            "lowerarm_l": (-86, 28, 0),
            "lowerarm_r": (-86, -28, 0),
            "thigh_l": (lerp(-118, -158, d), -8, 0),
            "thigh_r": (lerp(-118, -158, d), 8, 0),
            "calf_l": (lerp(-110, -48, d), -4, 0),
            "calf_r": (lerp(-110, -48, d), 4, 0),
            "foot_l": (-120, 0, 0),
            "foot_r": (-120, 0, 0),
        })
        return pose, (0, 0.06, 0.48), False, 0.0, {
            "prop_bench_incline": (Vector((0.0, 0.18, 0.0)), (0, 0, 0), 1.0),
        }

    # --- 17. Bulgarian Split Squat ---
    if ex_id == "bulgarian_split_squat":
        pose = p({
            "spine_01": (lerp(10, 22, d), 0, 0),
            "spine_02": (lerp(10, 24, d), 0, 0),
            "spine_03": (lerp(10, 24, d), 0, 0),
            "head": (8, 0, 0),
            "upperarm_l": (0, 38, 0),
            "upperarm_r": (0, -38, 0),
            "lowerarm_l": (-4, 34, 0),
            "lowerarm_r": (-4, -34, 0),
            "thigh_l": (lerp(-18, -82, d), -4, 0),
            "calf_l": (lerp(8, 12, d), -2, 0),
            "thigh_r": (lerp(20, 26, d), 4, 0),
            "calf_r": (lerp(66, 98, d), 2, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {
            "prop_bench_flat": (Vector((0.0, 0.78, 0.0)), (0, 0, 90), 0.78),
            "__dbs__": ((0, 0, 0), (0, 0, 0)),
        }

    # --- 18. Leg Extension ---
    if ex_id == "leg_extension":
        pose = p({
            "pelvis": (-10, 0, 0),
            "spine_01": (-10, 0, 0),
            "spine_02": (-10, 0, 0),
            "spine_03": (-10, 0, 0),
            "upperarm_l": (-8, 28, 0),
            "upperarm_r": (-8, -28, 0),
            "lowerarm_l": (-82, 26, 0),
            "lowerarm_r": (-82, -26, 0),
            "thigh_l": (-88, -6, 0),
            "thigh_r": (-88, 6, 0),
            "calf_l": (lerp(-82, 6, d), -2, 0),
            "calf_r": (lerp(-82, 6, d), 2, 0),
        })
        return pose, (0, 0.06, 0.48), False, 0.0, {
            "prop_bench_incline": (Vector((0.0, 0.22, 0.0)), (0, 0, 0), 1.0),
        }

    # --- 19. Romanian Deadlift (deep hip hinge, bar skimming shins) ---
    if ex_id == "romanian_deadlift":
        hinge = lerp(10, 76, d)
        pose = p({
            "pelvis": (hinge * 0.85, 0, 0),
            "spine_01": (hinge * 0.94, 0, 0),
            "spine_02": (hinge, 0, 0),
            "spine_03": (hinge, 0, 0),
            "neck_01": (hinge * 0.65, 0, 0),
            "head": (hinge * 0.50, 0, 0),
            "thigh_l": (lerp(-4, -20, d), -4, 0),
            "thigh_r": (lerp(-4, -20, d), 4, 0),
            "calf_l": (lerp(4, 14, d), -2, 0),
            "calf_r": (lerp(4, 14, d), 2, 0),
            # Arms hang straight down toward the floor holding the barbell close to shins
            "upperarm_l": (lerp(-4, -6, d), 34, 0),
            "upperarm_r": (lerp(-4, -6, d), -34, 0),
            "lowerarm_l": (lerp(-6, -4, d), 32, 0),
            "lowerarm_r": (lerp(-6, -4, d), -32, 0),
        })
        return pose, (0, 0, 0), True, 0.0, {
            "__bar_hands__": (Vector((0, -0.02, -0.02)), (0, 0, 0)),
        }

    # --- 20. Seated Leg Curl ---
    if ex_id == "seated_leg_curl":
        pose = p({
            "pelvis": (-8, 0, 0),
            "spine_01": (-8, 0, 0),
            "spine_02": (-8, 0, 0),
            "spine_03": (-8, 0, 0),
            "upperarm_l": (-8, 28, 0),
            "upperarm_r": (-8, -28, 0),
            "lowerarm_l": (-82, 26, 0),
            "lowerarm_r": (-82, -26, 0),
            "thigh_l": (-88, -6, 0),
            "thigh_r": (-88, 6, 0),
            "calf_l": (lerp(4, -76, d), -2, 0),
            "calf_r": (lerp(4, -76, d), 2, 0),
        })
        return pose, (0, 0.06, 0.48), False, 0.0, {
            "prop_bench_incline": (Vector((0.0, 0.22, 0.0)), (0, 0, 0), 1.0),
        }

    # --- 21. Overhead Barbell Press ---
    if ex_id == "overhead_barbell_press":
        pose = p({
            "spine_01": (-2, 0, 0),
            "spine_02": (-4, 0, 0),
            "spine_03": (lerp(-2, -6, d), 0, 0),
            "head": (-8, 0, 0),
            "upperarm_l": (lerp(-166, -42, d), lerp(24, 16, d), 0),
            "upperarm_r": (lerp(-166, -42, d), lerp(-24, -16, d), 0),
            "lowerarm_l": (lerp(-172, -168, d), lerp(22, 26, d), 0),
            "lowerarm_r": (lerp(-172, -168, d), lerp(-22, -26, d), 0),
        })
        return pose, (0, 0, 0), True, 0.0, {
            "__bar_hands__": (Vector((0, -0.02, 0.02)), (0, 0, 0)),
        }

    # --- 22. Dumbbell Shoulder Press ---
    if ex_id == "dumbbell_shoulder_press":
        pose = p({
            "pelvis": (-10, 0, 0),
            "spine_01": (-10, 0, 0),
            "spine_02": (-10, 0, 0),
            "spine_03": (-10, 0, 0),
            "upperarm_l": (lerp(-164, -84, d), lerp(22, -28, d), 0),
            "upperarm_r": (lerp(-164, -84, d), lerp(-22, 28, d), 0),
            "lowerarm_l": (lerp(-170, -172, d), lerp(20, 26, d), 0),
            "lowerarm_r": (lerp(-170, -172, d), lerp(-20, -26, d), 0),
            "thigh_l": (-88, -10, 0),
            "thigh_r": (-88, 10, 0),
            "calf_l": (4, -4, 0),
            "calf_r": (4, 4, 0),
        })
        return pose, (0, 0.06, 0.48), False, 0.0, {
            "prop_bench_incline": (Vector((0.0, 0.22, 0.0)), (0, 0, 0), 1.0),
            "__dbs__": ((0, 0, 0), (0, 0, 0)),
        }

    # --- 23. Lateral Raise ---
    if ex_id == "lateral_raise":
        pose = p({
            "spine_02": (6, 0, 0),
            "spine_03": (6, 0, 0),
            "upperarm_l": (lerp(-10, -20, d), lerp(-44, 34, d), 0),
            "upperarm_r": (lerp(-10, -20, d), lerp(44, -34, d), 0),
            "lowerarm_l": (lerp(-16, -24, d), lerp(-44, 28, d), 0),
            "lowerarm_r": (lerp(-16, -24, d), lerp(44, -28, d), 0),
        })
        return pose, (0, 0, 0), True, 0.0, {
            "__dbs__": ((0, 0, 0), (0, 0, 0)),
        }

    # --- 24. Standing Calf Raise ---
    if ex_id == "standing_calf_raise":
        plantar = lerp(24, -14, d)
        pose = p({
            "upperarm_l": (-18, 22, 0),
            "upperarm_r": (-18, -22, 0),
            "lowerarm_l": (-118, 22, 0),
            "lowerarm_r": (-118, -22, 0),
            "foot_l": (plantar, 0, 0),
            "foot_r": (plantar, 0, 0),
            "ball_l": (0, 0, 0),
            "ball_r": (0, 0, 0),
        })
        return pose, (0, 0, 0), True, lerp(0.06, 0.0, d), {}

    # --- 25. Cable Crunch (kneeling crunch) ---
    if ex_id == "cable_crunch":
        curl = lerp(18, 78, d)
        pose = p({
            "pelvis": (10, 0, 0),
            "spine_01": (curl * 0.55, 0, 0),
            "spine_02": (curl * 0.85, 0, 0),
            "spine_03": (curl, 0, 0),
            "head": (curl + 10, 0, 0),
            "upperarm_l": (-115 + curl * 0.8, 28, 0),
            "upperarm_r": (-115 + curl * 0.8, -28, 0),
            "lowerarm_l": (-160 + curl * 0.9, 26, 0),
            "lowerarm_r": (-160 + curl * 0.9, -26, 0),
            "thigh_l": (6, -4, 0),
            "thigh_r": (6, 4, 0),
            "calf_l": (88, -2, 0),
            "calf_r": (88, 2, 0),
        })
        return pose, (0, 0.0, 0.45), False, 0.0, {"__cable_hands__": None}

    # --- 26. Plank (horizontal forearm plank with subtle breathing micro-shift) ---
    if ex_id == "plank":
        sway = lerp(0.0, 2.5, d)
        pose = p({
            "pelvis": (86 + sway, 0, 0),
            "spine_01": (88 + sway, 0, 0),
            "spine_02": (90 + sway, 0, 0),
            "spine_03": (90 + sway, 0, 0),
            "neck_01": (88, 0, 0),
            "head": (84, 0, 0),
            "upperarm_l": (2, 34, 0),
            "upperarm_r": (2, -34, 0),
            "lowerarm_l": (-90, 32, 0),
            "lowerarm_r": (-90, -32, 0),
            "hand_l": (-90, 30, 0),
            "hand_r": (-90, -30, 0),
            "thigh_l": (88 + sway, -2, 0),
            "thigh_r": (88 + sway, 2, 0),
            "calf_l": (88, -2, 0),
            "calf_r": (88, 2, 0),
            "foot_l": (0, 0, 0),
            "foot_r": (0, 0, 0),
        })
        return pose, (0, 0.0, 0.30 + lerp(0.0, 0.015, d)), False, 0.0, {}

    return base_stand, (0, 0, 0), True, 0.0, {}


def _apply_finger_curl(arm_obj: bpy.types.Object, curl_amount: float) -> None:
    """Naturally curls all fingers inward around bar/dumbbell/handle (0=open, 1=closed fist)."""
    if curl_amount <= 0.01:
        return
    ang = math.radians(68.0 * curl_amount)
    for side in ("l", "r"):
        sign = 1.0 if side == "l" else -1.0
        for digit in ("index", "middle", "ring", "pinky"):
            for seg in ("01", "02", "03"):
                bn = f"{digit}_{seg}_{side}"
                if bn in arm_obj.pose.bones:
                    pb = arm_obj.pose.bones[bn]
                    pb.rotation_mode = "QUATERNION"
                    f = 0.72 if seg == "01" else (0.95 if seg == "02" else 0.78)
                    pb.rotation_quaternion = Quaternion((0, 0, 1), -sign * ang * f)
        for seg in ("01", "02", "03"):
            bn = f"thumb_{seg}_{side}"
            if bn in arm_obj.pose.bones:
                pb = arm_obj.pose.bones[bn]
                pb.rotation_mode = "QUATERNION"
                pb.rotation_quaternion = Quaternion((1, 0, 0), math.radians(28.0 * curl_amount))


def resolve_dynamic_props(raw_props: dict, rig: PoseRigHelper) -> Dict[str, Tuple[Vector, Tuple[float, float, float], float]]:
    resolved: Dict[str, Tuple[Vector, Tuple[float, float, float], float]] = {}
    hl = rig.bone_head("hand_l")
    hr = rig.bone_head("hand_r")
    mid_hands = (hl + hr) * 0.5
    for k, v in raw_props.items():
        if k == "__bar_traps__":
            s3 = rig.bone_tail("spine_03")
            pos = Vector((0.0, s3.y + 0.088, s3.z + 0.015))
            resolved["prop_barbell"] = (pos, (0, 0, 0), 1.0)
        elif k == "__bar_hands__":
            off, rot = v
            resolved["prop_barbell"] = (Vector((0.0, mid_hands.y, mid_hands.z)) + off, rot, 1.0)
        elif k == "__dbs__":
            rot_l, rot_r = v
            resolved["prop_db_l"] = (rig.bone_mid("hand_l"), rot_l, 1.0)
            resolved["prop_db_r"] = (rig.bone_mid("hand_r"), rot_r, 1.0)
        elif k == "__cable_hands__":
            resolved["prop_cable_bar"] = (Vector((0.0, mid_hands.y, mid_hands.z)), (0, 0, 0), 1.0)
        else:
            resolved[k] = v
    return resolved


def bake_all_exercise_actions(
    arm_obj: bpy.types.Object,
    bone_pos: Dict[str, Tuple[Vector, Vector]],
    prop_bones: List[str],
    exercise_ids: List[str],
) -> None:
    """Creates one clean Blender Action per exercise (120 frames, 30 fps) and pushes to NLA."""
    helper = PoseRigHelper(arm_obj, bone_pos, prop_bones)
    arm_obj.animation_data_create()

    # Keyframe every 10 frames (13 keyframes/action -> super lightweight Draco/glTF clips!)
    key_frames = list(range(0, ANIM_FRAMES + 1, 10))
    relevant_bones = [b.name for b in arm_obj.pose.bones]

    for ex_id in exercise_ids:
        action = bpy.data.actions.new(name=ex_id)
        action.use_fake_user = True
        arm_obj.animation_data.action = action
        grip_curl = 0.0 if ex_id in ("plank", "standing_calf_raise", "leg_extension", "seated_leg_curl", "leg_press") else 0.92

        for f in key_frames:
            d = smooth_wave(f / float(ANIM_FRAMES))
            pose_map, pel_loc, ground, ex_z, raw_props = build_exercise_pose(ex_id, d, helper)
            # First pass computes bone world positions
            helper.apply_pose(pose_map, pelvis_loc=pel_loc, ground_feet=ground, extra_z=ex_z, props=None)
            _apply_finger_curl(arm_obj, grip_curl)
            # Second pass places dynamic barbell/dumbbells/cables directly into posed hands/traps
            resolved_props = resolve_dynamic_props(raw_props, helper)
            for pname, (world_pos, rot_deg, scale_val) in resolved_props.items():
                if pname not in helper.pose_bones:
                    continue
                pb = helper.pose_bones[pname]
                p_rest_rot = helper.rest_q[pname]
                rx, ry, rz = rot_deg
                q_w = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), "XYZ").to_quaternion()
                pb.rotation_quaternion = p_rest_rot.inverted() @ q_w @ p_rest_rot
                pb.location = p_rest_rot.inverted() @ world_pos
                pb.scale = Vector((scale_val, scale_val, scale_val))
            bpy.context.view_layer.update()

            for bn in relevant_bones:
                is_finger = any(fg in bn for fg in ("index_", "middle_", "ring_", "pinky_", "thumb_"))
                if is_finger and f not in (0, ANIM_FRAMES):
                    continue
                pb = helper.pose_bones[bn]
                pb.keyframe_insert(data_path="rotation_quaternion", frame=f)
                if bn == "pelvis" or bn in prop_bones:
                    pb.keyframe_insert(data_path="location", frame=f)
                if bn in prop_bones:
                    pb.keyframe_insert(data_path="scale", frame=f)

        # Register as NLA track so glTF exporter outputs ALL 26 named animation clips
        track = arm_obj.animation_data.nla_tracks.new()
        track.name = ex_id
        strip = track.strips.new(ex_id, 0, action)
        strip.name = ex_id
        arm_obj.animation_data.action = None

    print(f"[ANIM] Baked {len(exercise_ids)} exercise actions on {arm_obj.name}")


# ---------------------------------------------------------------------------
# glTF Draco export
# ---------------------------------------------------------------------------
def export_glb(filepath: Path, export_animations: bool, draco_level: int = 6) -> None:
    filepath.parent.mkdir(parents=True, exist_ok=True)
    bpy.ops.export_scene.gltf(
        filepath=str(filepath),
        export_format="GLB",
        export_yup=True,
        export_apply=False,
        export_materials="EXPORT",
        export_texcoords=False,
        export_normals=True,
        export_skins=True,
        export_animations=export_animations,
        export_animation_mode="NLA_TRACKS" if export_animations else "ACTIONS",
        export_nla_strips=export_animations,
        export_frame_range=False,
        export_force_sampling=True,
        export_def_bones=False,
        export_draco_mesh_compression_enable=True,
        export_draco_mesh_compression_level=draco_level,
        export_draco_position_quantization=11,
        export_draco_normal_quantization=8,
        export_draco_generic_quantization=10,
        export_optimize_animation_size=True,
        export_optimize_animation_keep_anim_armature=False,
        export_optimize_animation_keep_anim_object=False,
        export_current_frame=False,
    )
    size_mb = filepath.stat().st_size / (1024 * 1024)
    print(f"[EXPORT] {filepath.name}: {size_mb:.2f} MB")


def inspect_glb_metadata(filepath: Path) -> Tuple[List[str], List[str], int]:
    """Reads glTF JSON chunk inside a `.glb` to verify materials, animation names, and triangle count."""
    data = filepath.read_bytes()
    magic, version, total_len = struct.unpack_from("<III", data, 0)
    assert magic == 0x46546C67, f"Invalid GLB magic in {filepath}"
    chunk_len, chunk_type = struct.unpack_from("<II", data, 12)
    assert chunk_type == 0x4E4F534A, f"Expected JSON chunk in {filepath}"
    gltf = json.loads(data[20 : 20 + chunk_len].decode("utf-8"))
    mats = [m.get("name", "") for m in gltf.get("materials", [])]
    anims = [a.get("name", "") for a in gltf.get("animations", [])]
    accessors = gltf.get("accessors", [])
    tris = 0
    for mesh in gltf.get("meshes", []):
        for prim in mesh.get("primitives", []):
            idx_acc = prim.get("indices")
            if idx_acc is not None:
                tris += accessors[idx_acc]["count"] // 3
    return mats, anims, tris


# ---------------------------------------------------------------------------
# Studio Apple Kinetic Rendering (Cyclorama #EFEFF4, 3-point soft lights)
# ---------------------------------------------------------------------------
def setup_studio_scene(cam_loc: Tuple[float, float, float], target: Tuple[float, float, float], ortho: bool = False, ortho_scale: float = 2.05) -> None:
    scene = bpy.context.scene
    # Use EEVEE (fast, clean soft shadows) — Blender 5.2 uses BLENDER_EEVEE
    engine_ids = [e.identifier for e in scene.render.bl_rna.properties["engine"].enum_items]
    scene.render.engine = "BLENDER_EEVEE" if "BLENDER_EEVEE" in engine_ids else "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = 800
    scene.render.resolution_y = 960
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "AgX"
    scene.view_settings.look = "AgX - Medium High Contrast" if "AgX - Medium High Contrast" in [
        i.identifier for i in scene.view_settings.bl_rna.properties["look"].enum_items
    ] else "None"
    scene.view_settings.exposure = 0.08

    if hasattr(scene, "eevee"):
        if hasattr(scene.eevee, "taa_render_samples"):
            scene.eevee.taa_render_samples = 32
        if hasattr(scene.eevee, "use_raytracing"):
            scene.eevee.use_raytracing = False

    # World: bright airy Apple studio cyclorama (#EFEFF4)
    world = bpy.data.worlds.new("StudioWorld")
    scene.world = world
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = rgba_lin((0.935, 0.935, 0.955, 1.0))
        bg.inputs["Strength"].default_value = 0.46

    # Floor plane for soft grounded shadow
    bpy.ops.mesh.primitive_plane_add(size=14.0, location=(0.0, 0.0, 0.0))
    floor = bpy.context.active_object
    floor.name = "StudioFloor"
    fmat = make_pbr_material("StudioFloorMat", (0.91, 0.91, 0.94, 1.0), roughness=0.90, metallic=0.0)
    floor.data.materials.append(fmat)

    # 3-Point Apple Product Studio Area Lights (airy bright studio, crisp alabaster contours)
    def add_area(name: str, loc: Tuple[float, float, float], rot_target: Tuple[float, float, float], energy: float, size: float, color=(1, 1, 1)):
        ld = bpy.data.lights.new(name=name, type="AREA")
        ld.energy = energy
        ld.size = size
        ld.color = color
        lo = bpy.data.objects.new(name=name, object_data=ld)
        bpy.context.collection.objects.link(lo)
        lo.location = Vector(loc)
        direction = Vector(rot_target) - lo.location
        lo.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()

    add_area("KeyLight", (-2.6, -2.2, 3.6), (0, 0, 0.95), 96.0, 1.9, (1.0, 0.985, 0.96))
    add_area("FillLight", (2.8, -2.4, 2.0), (0, 0, 0.90), 34.0, 3.0, (0.94, 0.96, 1.0))
    add_area("RimLight", (1.2, 2.8, 2.6), (0, 0, 1.0), 74.0, 1.6, (1.0, 1.0, 1.0))

    # Camera
    cd = bpy.data.cameras.new("StudioCam")
    if ortho:
        cd.type = "ORTHO"
        cd.ortho_scale = ortho_scale
    else:
        cd.lens = 58.0
    co = bpy.data.objects.new("StudioCam", cd)
    bpy.context.collection.objects.link(co)
    co.location = Vector(cam_loc)
    direction = Vector(target) - co.location
    co.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()
    scene.camera = co


def set_material_color(mats: Dict[str, bpy.types.Material], key: str, srgb: Tuple[float, float, float, float]) -> None:
    if key not in mats:
        return
    bsdf = mats[key].node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = rgba_lin(srgb)


def render_previews() -> None:
    OUT_PREVIEW_DIR.mkdir(parents=True, exist_ok=True)

    # --- Preview 1 & 2: Male Heatmap Front & Back ---
    reset_scene()
    mats = create_all_materials()
    arm_m, _, _ = build_human(is_female=False, mats=mats, decimate_ratio=0.54)
    # Apply relaxed standing pose (arms out slightly from T-pose)
    helper = PoseRigHelper(arm_m, {}, [])
    helper.apply_pose({
        "upperarm_l": (0, 38, 0),
        "upperarm_r": (0, -38, 0),
        "lowerarm_l": (-6, 36, 0),
        "lowerarm_r": (-6, -36, 0),
    }, ground_feet=True)
    # Recovery heatmap palette matching DESIGN.md
    heatmap_palette = {
        "muscle_chest": PREVIEW_COLORS["avoid"],
        "muscle_shoulders": PREVIEW_COLORS["moderate"],
        "muscle_back": PREVIEW_COLORS["moderate"],
        "muscle_lower_back": PREVIEW_COLORS["avoid"],
        "muscle_abs": PREVIEW_COLORS["feel"],
        "muscle_quads": PREVIEW_COLORS["feel"],
        "muscle_hamstrings": PREVIEW_COLORS["feel"],
        "muscle_glutes": PREVIEW_COLORS["feel"],
        "muscle_biceps": PREVIEW_COLORS["feel"],
        "muscle_triceps": PREVIEW_COLORS["feel"],
        "muscle_forearms": PREVIEW_COLORS["feel"],
        "muscle_calves": PREVIEW_COLORS["feel"],
    }
    for k, c in heatmap_palette.items():
        set_material_color(mats, k, c)

    setup_studio_scene((0.0, -3.55, 1.05), (0.0, 0.0, 0.90))
    bpy.context.scene.render.filepath = str(OUT_PREVIEW_DIR / "heatmap_male_front.png")
    bpy.ops.render.render(write_still=True)

    cam = bpy.context.scene.camera
    cam.location = Vector((0.0, 3.55, 1.05))
    cam.rotation_euler = (Vector((0.0, 0.0, 0.90)) - cam.location).to_track_quat("-Z", "Y").to_euler()
    bpy.context.scene.render.filepath = str(OUT_PREVIEW_DIR / "heatmap_male_back.png")
    bpy.ops.render.render(write_still=True)

    # --- Preview 3: Female Heatmap Front ---
    reset_scene()
    mats = create_all_materials()
    arm_f, _, _ = build_human(is_female=True, mats=mats, decimate_ratio=0.54)
    helper_f = PoseRigHelper(arm_f, {}, [])
    helper_f.apply_pose({
        "upperarm_l": (0, 38, 0),
        "upperarm_r": (0, -38, 0),
        "lowerarm_l": (-6, 36, 0),
        "lowerarm_r": (-6, -36, 0),
    }, ground_feet=True)
    for k, c in heatmap_palette.items():
        set_material_color(mats, k, c)
    setup_studio_scene((0.0, -3.35, 1.00), (0.0, 0.0, 0.85))
    bpy.context.scene.render.filepath = str(OUT_PREVIEW_DIR / "heatmap_female_front.png")
    bpy.ops.render.render(write_still=True)

    # --- Preview 4: Female Squat Phase 2 Descente (matching docs/stitch/v2_04_mannequin_squat_3d.jpg) ---
    reset_scene()
    mats = create_all_materials()
    arm_sq, _, bp_sq = build_human(is_female=True, mats=mats, decimate_ratio=0.62)
    props_sq = add_gym_props(arm_sq, mats)
    h_sq = PoseRigHelper(arm_sq, bp_sq, props_sq)
    pose_map, pel, gr, ez, rprops = build_exercise_pose("barbell_squat", 0.58, h_sq)
    h_sq.apply_pose(pose_map, pelvis_loc=pel, ground_feet=gr, extra_z=ez, props=None)
    _apply_finger_curl(arm_sq, 0.92)
    r_res = resolve_dynamic_props(rprops, h_sq)
    for pname, (wp, rdeg, sv) in r_res.items():
        pb = h_sq.pose_bones[pname]
        pr = h_sq.rest_q[pname]
        qw = Euler((math.radians(rdeg[0]), math.radians(rdeg[1]), math.radians(rdeg[2])), "XYZ").to_quaternion()
        pb.rotation_quaternion = pr.inverted() @ qw @ pr
        pb.location = pr.inverted() @ wp
        pb.scale = Vector((sv, sv, sv))
    bpy.context.view_layer.update()
    set_material_color(mats, "muscle_quads", PREVIEW_COLORS["feel"])
    set_material_color(mats, "muscle_glutes", PREVIEW_COLORS["feel_soft"])
    set_material_color(mats, "muscle_lower_back", PREVIEW_COLORS["avoid"])
    setup_studio_scene((-2.15, -2.10, 1.12), (0.0, 0.0, 0.78))
    bpy.context.scene.render.filepath = str(OUT_PREVIEW_DIR / "ex_barbell_squat_phase2.png")
    bpy.ops.render.render(write_still=True)

    # --- Previews 5-7: Male Bench Press, Barbell Row, Romanian Deadlift ---
    showcase = [
        (
            "bench_press_barbell",
            0.85,
            "ex_bench_press_barbell_phase3.png",
            (-2.35, -2.25, 1.32),
            (0.0, 0.25, 0.55),
            {"muscle_chest": "feel", "muscle_triceps": "feel_soft", "muscle_shoulders": "avoid"},
        ),
        (
            "barbell_row",
            0.78,
            "ex_barbell_row_phase4.png",
            (-2.35, -2.05, 1.05),
            (0.0, 0.0, 0.78),
            {"muscle_back": "feel", "muscle_biceps": "feel_soft", "muscle_lower_back": "avoid"},
        ),
        (
            "romanian_deadlift",
            0.92,
            "ex_romanian_deadlift_phase3.png",
            (-2.40, -1.90, 0.96),
            (0.0, 0.0, 0.74),
            {"muscle_hamstrings": "feel", "muscle_glutes": "feel_soft", "muscle_lower_back": "avoid"},
        ),
    ]
    for ex_id, depth, fname, cloc, ctgt, colors in showcase:
        reset_scene()
        mats = create_all_materials()
        arm_e, _, bp_e = build_human(is_female=False, mats=mats, decimate_ratio=0.62)
        props_e = add_gym_props(arm_e, mats)
        he = PoseRigHelper(arm_e, bp_e, props_e)
        pose_map, pel, gr, ez, rprops = build_exercise_pose(ex_id, depth, he)
        he.apply_pose(pose_map, pelvis_loc=pel, ground_feet=gr, extra_z=ez, props=None)
        _apply_finger_curl(arm_e, 0.92)
        r_res = resolve_dynamic_props(rprops, he)
        for pname, (wp, rdeg, sv) in r_res.items():
            pb = he.pose_bones[pname]
            pr = he.rest_q[pname]
            qw = Euler((math.radians(rdeg[0]), math.radians(rdeg[1]), math.radians(rdeg[2])), "XYZ").to_quaternion()
            pb.rotation_quaternion = pr.inverted() @ qw @ pr
            pb.location = pr.inverted() @ wp
            pb.scale = Vector((sv, sv, sv))
        bpy.context.view_layer.update()
        for mkey, ctag in colors.items():
            set_material_color(mats, mkey, PREVIEW_COLORS[ctag])
        setup_studio_scene(cloc, ctgt)
        bpy.context.scene.render.filepath = str(OUT_PREVIEW_DIR / fname)
        bpy.ops.render.render(write_still=True)

    print(f"[RENDER] All studio previews saved in {OUT_PREVIEW_DIR}")


def export_all_models() -> None:
    exercises = json.load(open(EXERCISES_JSON_PATH, "r", encoding="utf-8"))
    exercise_ids = [e["id"] for e in exercises]
    print(f"[INFO] Loaded {len(exercise_ids)} exercises from exercises.json")

    for is_female, label in ((False, "male"), (True, "female")):
        # 1. Anatomy Heatmap GLB (< 15,000 tris, < 3 MB)
        reset_scene()
        mats = create_all_materials()
        arm, _, _ = build_human(is_female=is_female, mats=mats, decimate_ratio=0.53)
        # Apply relaxed natural standing pose directly as base pose? Better: keep rest pose rotated gently via single idle pose action
        h = PoseRigHelper(arm, {}, [])
        arm.animation_data_create()
        idle = bpy.data.actions.new(name="idle")
        arm.animation_data.action = idle
        h.apply_pose({
            "upperarm_l": (0, 38, 0),
            "upperarm_r": (0, -38, 0),
            "lowerarm_l": (-6, 36, 0),
            "lowerarm_r": (-6, -36, 0),
        }, ground_feet=True)
        for bn in h.pose_bones.keys():
            pb = h.pose_bones[bn]
            pb.keyframe_insert(data_path="rotation_quaternion", frame=0)
            if bn == "pelvis":
                pb.keyframe_insert(data_path="location", frame=0)
        # Apply pose to rest? No, keep as single-frame idle pose AND apply modifier so static frame 0 looks relaxed!
        bpy.ops.object.mode_set(mode="OBJECT")
        track = arm.animation_data.nla_tracks.new()
        track.name = "idle"
        track.strips.new("idle", 0, idle)
        arm.animation_data.action = None
        out_anat = OUT_MODELS_DIR / f"anatomy_{label}.glb"
        export_glb(out_anat, export_animations=True, draco_level=6)

        # 2. Exercises Pack GLB (26 animations, < 25,000 tris)
        reset_scene()
        mats = create_all_materials()
        arm, _, bp = build_human(is_female=is_female, mats=mats, decimate_ratio=0.60)
        props = add_gym_props(arm, mats)
        bake_all_exercise_actions(arm, bp, props, exercise_ids)
        out_ex = OUT_MODELS_DIR / f"exercises_{label}.glb"
        export_glb(out_ex, export_animations=True, draco_level=6)

    # Verify all 4 exported GLBs
    total_bytes = 0
    print("\n=== GLB VERIFICATION SUMMARY ===")
    for fname in ("anatomy_male.glb", "anatomy_female.glb", "exercises_male.glb", "exercises_female.glb"):
        p = OUT_MODELS_DIR / fname
        sz = p.stat().st_size
        total_bytes += sz
        mats_found, anims_found, tris = inspect_glb_metadata(p)
        missing_muscles = [m for m in MUSCLE_KEYS if m not in mats_found]
        print(
            f"  {fname}: {sz/1024/1024:.2f} MB | {tris} tris | {len(mats_found)} mats "
            f"(missing muscles: {missing_muscles}) | {len(anims_found)} anims"
        )
        if fname.startswith("exercises_"):
            missing_anims = [e for e in exercise_ids if e not in anims_found]
            assert not missing_anims, f"Missing animations in {fname}: {missing_anims}"
        assert not missing_muscles, f"Missing muscle materials in {fname}: {missing_muscles}"
    draco_bytes = sum(f.stat().st_size for f in (OUT_MODELS_DIR / "draco").glob("*") if f.is_file())
    print(f"  TOTAL 3D ASSETS (GLBs + Draco decoder): {(total_bytes + draco_bytes)/1024/1024:.2f} MB (budget < 15 MB)")


def parse_mode() -> str:
    argv = sys.argv
    if "--" in argv:
        argv = argv[argv.index("--") + 1 :]
    else:
        argv = []
    parser = argparse.ArgumentParser()
    parser.add_argument("--mode", choices=["all", "export", "render"], default="all")
    args = parser.parse_args(argv)
    return args.mode


def main() -> None:
    mode = parse_mode()
    if mode in ("all", "export"):
        export_all_models()
    if mode in ("all", "render"):
        render_previews()


if __name__ == "__main__":
    main()
