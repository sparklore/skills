"""Dynamic Workflow: World Studio Bounded Lookdev & Visual QC Gate (Max 3 Pro Reviewers).

Usage:
  /run-workflow Run <WORLD_STUDIO_ROOT>/.agents/workflows/lookdev_qc_gate.py
Optional Args:
  {"workspace": "", "qc_dir": "assets/sparklore-v2/spec/qc", "render_cmd": "", "max_shots": 6}
"""

import os
import pathlib

WORLD_STUDIO_ROOT = (
    str(args.get("workspace") or "").strip()
    or os.environ.get("WORLD_STUDIO_ROOT", "").strip()
    or (str(pathlib.Path(__file__).resolve().parents[2]) if "__file__" in globals() else os.getcwd())
)
qc_dir = args.get("qc_dir", "assets/sparklore-v2/spec/qc")
render_cmd = args.get("render_cmd", "").strip()
max_shots = int(args.get("max_shots", 6))

phase("1. Prepare & Inventory Render Frames")

prep = await agent(
    f"""In `{WORLD_STUDIO_ROOT}`:
1. If render_cmd is non-empty (`{render_cmd}`), execute it and verify exit code 0.
2. Find the most recent PNG/JPG QC render frames under `{qc_dir}` (up to {max_shots} representative shots/angles).
3. Return their absolute file paths grouped by shot name.""",
    schema={
        "type": "object",
        "properties": {
            "render_ok": {"type": "boolean"},
            "shots": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "shot": {"type": "string"},
                        "images": {"type": "array", "items": {"type": "string"}},
                    },
                    "required": ["shot", "images"],
                },
            },
        },
        "required": ["render_ok", "shots"],
    },
    role="Render Inventory",
    model="flash",
)
log(f"Prepared {len(prep['shots'])} shot(s); render_ok={prep['render_ok']}")

phase("2. High-Craft Visual Lookdev Review (Strict Max 3 Concurrent Pro Reviewers)")

reviews = []
shots = prep["shots"][:max_shots]
for i in range(0, len(shots), 3):
    batch = shots[i : i + 3]
    res = await parallel(
        batch,
        lambda s: agent(
            f"""Inspect the rendered images for shot `{s['shot']}` using `read_file`: {s['images']}.
Audit strictly against Studio Ghibli / World Studio high-craft visual standards:
- Silhouette & anatomy/prop grounding (zero floating props/goggles, zero paper-cutout / 皮影戏 flatness)
- Lighting, specular discipline, contact shadows, and sky/horizon seam continuity
- Shader/material readability and framing composition
Cite exact code/asset targets for every defect found. Be brutally honest — never pass mediocre renders.""",
            schema={
                "type": "object",
                "properties": {
                    "shot": {"type": "string"},
                    "pass": {"type": "boolean"},
                    "score_10": {"type": "number"},
                    "defects": {"type": "array", "items": {"type": "string"}},
                    "fix_targets": {"type": "array", "items": {"type": "string"}},
                },
                "required": ["shot", "pass", "score_10", "defects", "fix_targets"],
            },
            role=f"Visual QA {s['shot']}",
            model="pro",
        ),
    )
    reviews.extend(res)

phase("3. Consolidated QC Scoreboard")

passed = sum(1 for r in reviews if r["pass"])
log(f"Lookdev QC Scoreboard: {passed}/{len(reviews)} passed")
for r in reviews:
    log(f"  {r['shot']:20s}: {'PASS' if r['pass'] else 'FAIL'} ({r['score_10']}/10) defects={len(r['defects'])}")

print({"passed": passed, "total": len(reviews), "reviews": reviews})
