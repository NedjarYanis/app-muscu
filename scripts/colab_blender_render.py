"""
Reproducible Google Colab GPU (L4 / G4 RTX PRO 6000 96 Go VRAM) Blender render
and optional Hunyuan3D-2 generation pipeline for App_Muscu (V2 APPLE KINETIC).

SAFETY (CCU preservation): ALWAYS executes inside `try ... finally: runtime.unassign()`
so the Colab GPU runtime shuts down immediately after work or on any error.
"""

from __future__ import annotations

import os
import subprocess
import sys
from pathlib import Path


def run(cmd: list[str], check: bool = True) -> subprocess.CompletedProcess:
    print(f"$ {' '.join(cmd)}")
    return subprocess.run(cmd, check=check, text=True)


def detect_gpu() -> str:
    try:
        out = subprocess.check_output(
            ["nvidia-smi", "--query-gpu=name,memory.total", "--format=csv,noheader"],
            text=True,
        ).strip()
        print(f"[GPU] Detected: {out}")
        return out
    except Exception as exc:
        print(f"[GPU] No NVIDIA GPU detected ({exc}), falling back to CPU.")
        return ""


def mount_google_drive() -> Path:
    from google.colab import drive  # type: ignore

    drive.mount("/content/drive", force_remount=False)
    work_dir = Path("/content/drive/MyDrive/App_Muscu_3D")
    work_dir.mkdir(parents=True, exist_ok=True)
    return work_dir


def install_blender_headless(version: str = "5.2.3") -> Path:
    blender_dir = Path(f"/opt/blender-{version}-linux-x64")
    blender_bin = blender_dir / "blender"
    if blender_bin.exists():
        print(f"[BLENDER] Already installed at {blender_bin}")
        return blender_bin

    tarball = Path(f"/tmp/blender-{version}-linux-x64.tar.xz")
    major_minor = ".".join(version.split(".")[:2])
    url = f"https://download.blender.org/release/Blender{major_minor}/{tarball.name}"
    run(["apt-get", "-qq", "update"])
    run(["apt-get", "-qq", "install", "-y", "libxrender1", "libxi6", "libxkbcommon0", "libgl1", "libsm6", "xz-utils"])
    run(["wget", "-q", "-O", str(tarball), url])
    run(["tar", "-xf", str(tarball), "-C", "/opt"])
    tarball.unlink(missing_ok=True)
    return blender_bin


def render_cycles_optix(blender_bin: Path, work_dir: Path, script_path: Path) -> None:
    gpu_info = detect_gpu()
    device_type = "OPTIX" if any(k in gpu_info for k in ("L4", "A100", "RTX", "PRO 6000")) else "CUDA"
    env = os.environ.copy()
    env["CYCLES_DEVICE_TYPE"] = device_type
    env["OUT_PREVIEW_DIR"] = str(work_dir / "3d_preview")
    print(f"[CYCLES] Rendering batch previews with device={device_type} -> {work_dir / '3d_preview'}")
    subprocess.run(
        [str(blender_bin), "--background", "--python", str(script_path), "--", "--mode", "all"],
        check=True,
        env=env,
    )


def main() -> None:
    try:
        work_dir = mount_google_drive()
        blender_bin = install_blender_headless("5.2.3")
        script_path = work_dir / "scripts" / "build_3d_models.py"
        if not script_path.exists():
            raise FileNotFoundError(
                f"Upload scripts/build_3d_models.py to {script_path} on Google Drive first."
            )
        render_cycles_optix(blender_bin, work_dir, script_path)
        print(f"[DONE] Assets and previews synced to Google Drive: {work_dir}")
    finally:
        # CRITICAL: Always unassign runtime to avoid draining Google Pro CCUs.
        try:
            from google.colab import runtime  # type: ignore

            print("[COLAB] Calling runtime.unassign() to release GPU cleanly.")
            runtime.unassign()
        except Exception as exc:
            print(f"[COLAB] runtime.unassign() skipped/failed (local run?): {exc}")


if __name__ == "__main__":
    main()
