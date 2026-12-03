"""Dynamic Workflow: Sparklore Multi-Repo Sync, SSoT Parity & Live Port Health.

Usage:
  /run-workflow Run <SPARKLORE_WORKSPACE>/.agents/workflows/multi_repo_sync_and_health.py
Optional Args:
  {"workspace": "", "run_tests": true, "refresh_graphify": false}
"""

import os
import pathlib

WS = (
    str(args.get("workspace") or "").strip()
    or os.environ.get("SPARKLORE_WORKSPACE", "").strip()
    or (str(pathlib.Path(__file__).resolve().parents[2]) if "__file__" in globals() else os.getcwd())
)
run_tests = bool(args.get("run_tests", True))
refresh_graphify = bool(args.get("refresh_graphify", False))

repos = [
    {"name": "sparklore-forge", "path": f"{WS}/sparklore-forge", "checks": "git branch/status; ./skills/sync-tool-rules.sh --check if clean; check AGENTS.md < 24KB"},
    {"name": "sparklore-clients", "path": f"{WS}/sparklore-clients", "checks": "git branch/status; check .agents/rules count; if run_tests: `go test ./internal/server -run 'TestNoDomainLeak|TestFreeze'`"},
    {"name": "world-studio", "path": f"{WS}/world-studio", "checks": "git branch/status; run `make check-docs`"},
]

phase("1. Parallel Per-Repo Parity & Build Audit (3 bounded workers)")

repo_reports = await parallel(
    repos,
    lambda r: agent(
        f"""Audit repository `{r['name']}` at `{r['path']}` (read-only except optional graphify update when `refresh_graphify={refresh_graphify}`).
Checks to run: {r['checks']}.
Also report whether `graphify-out/graph.json` exists and whether any stale `.gitnexus` directory exists.
run_tests={run_tests}, refresh_graphify={refresh_graphify}.""",
        schema={
            "type": "object",
            "properties": {
                "repo": {"type": "string"},
                "branch": {"type": "string"},
                "dirty_count": {"type": "integer"},
                "checks_passed": {"type": "boolean"},
                "graphify_ready": {"type": "boolean"},
                "issues": {"type": "array", "items": {"type": "string"}},
            },
            "required": ["repo", "branch", "dirty_count", "checks_passed", "graphify_ready", "issues"],
        },
        role=f"Audit {r['name']}",
        model="flash",
    ),
)

for rep in repo_reports:
    log(f"{rep['repo']} ({rep['branch']}, dirty={rep['dirty_count']}): checks_passed={rep['checks_passed']}, graphify={rep['graphify_ready']}, issues={rep['issues']}")

phase("2. Live Local Service Port Probes")

ports = await agent(
    """Probe Sparklore local dev services cleanly (non-mutating HTTP GET with 2s timeout):
- Forge Quest :8080
- Forge BFF :8081
- Forge Bridge :8082
- Clients Sparklore :8090
- World Studio :19473
- agy-local-llm proxy :11435 (/health)
Report which ports are UP (HTTP status) vs DOWN.""",
    schema={
        "type": "object",
        "properties": {
            "services": {
                "type": "array",
                "items": {
                    "type": "object",
                    "properties": {
                        "name": {"type": "string"},
                        "port": {"type": "integer"},
                        "up": {"type": "boolean"},
                        "detail": {"type": "string"},
                    },
                    "required": ["name", "port", "up", "detail"],
                },
            }
        },
        "required": ["services"],
    },
    role="Port Health Probe",
    model="flash_lite",
)

for s in ports["services"]:
    log(f"  :{s['port']} {s['name']:18s} -> {'UP' if s['up'] else 'DOWN'} ({s['detail']})")

print({"repos": repo_reports, "services": ports["services"]})
