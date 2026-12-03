---
trigger: glob
description: "Orb is the unified multi-form/XR-ready interface; keep voice/interaction controls inside Orb via progressive disclosure (zero idle sliders); keep tuning thresholds data-driven (voice-timing-config + synced prefs.voice)"
globs: "*orb*, *voice*, *companion*, *ext-quest*"
---

# Orb Unified Interface, Multimodal Input & Companion Protocol

This rule is mandatory for all user-facing assistant, voice, multimodal attachment, and mobile companion work across `sparklore-forge` and `sparklore-clients`.

## Rule 1 — Orb Is the Unified System Interface (Multi-Form, Companion & Future XR-Ready)

1. The Orb is converging into the **single primary interface** through which users interact with Sparklore across hosts and form factors (floating desktop panel, side rail, mobile bottom sheet, paired phone Companion peripheral, and future XR/AR holograms).
2. All conversational, voice, multimodal attachment, and assistant interaction controls MUST live **inside the Orb itself** — NEVER scatter Orb/voice/attachment controls into outer 2D shell chrome (such as `#userMenu`, workspace top bars, or shell-only modals) that will not exist in Companion or spatial/XR presenters.
3. The Orb remains a **thin, domain-agnostic presenter** decoupled from the engine/brain: it consumes data-driven contracts (`Context`, `Proposal`, `Anchor`, `voice-timing-config`, `prefs.voice`, `orb_companion_mode`) rather than embedding business logic or hardcoded domain workflows.

## Rule 2 — Zero Idle Chat Clutter (Progressive Disclosure Floor)

1. Normal text chat inside the Orb MUST remain clean and uncluttered — NEVER render persistent sliders, tuning strips, empty attachment staging bars, or debug controls on initial chat open.
2. Voice timing/interruption controls MUST appear only via contextual progressive disclosure (a quiet trigger on the active voice strip opening a top-layer `[popover="auto"]`, with low-level DSP/VAD parameters inside a collapsed `<details>` drawer). Attachment preview chips MUST render only while media files are actively staged or attached to a turn.

## Rule 3 — Data-Driven Tuning & Thresholds (Zero Locked Magic Constants)

1. User- or operator-tunable interaction parameters (voice pause patience, Smart Turn ratios, barge-in thresholds, dip-tolerance grace frames, presets, and turn timeouts) MUST be driven by data records (`voice-timing-config` in `extensions/ext-quest.json`, served via `GET /api/gen/voice/status`) and per-user synced preferences (`user_config["*"].prefs.voice` via `GET/POST /api/prefs`), NEVER locked as unconfigurable magic constants requiring code edits to test.
2. Changes to voice timing/sensitivity MUST apply live without restarting the voice session (both local browser AudioWorklet DSP and `/api/gen/voice/ws` live `config` control frames).
3. In Private / Ephemeral Mode (`ZeroPersist`), tuning changes and staged/sent media MUST stay in RAM only and NEVER write to `ud_sync` or `localStorage`.

## Rule 4 — Unified Multimodal `MediaParts` & Companion Protocol SSoT

1. **Single Multimodal Pipeline (`MediaParts`):** Direct Orb media attachments (`+` picker, drag-drop, clipboard paste) and paired Companion captures (`CaptureEnvelope`) MUST feed the same turn-scoped `[]genloop.MediaPart` contract across `/api/quest/start`, `/api/quest/reply`, and `/api/gen/ask`. Multi-turn Quest runs MUST clear consumed `st.MediaParts` after the target agent turn so prior-turn media is never re-sent on later text-only turns.
2. **Zero Raw Base64 in `ud_sync` / `orbthread/*`:** NEVER persist raw `data_base64` blobs into `orbthread/*`, `LocalRunState` KV checkpoints, CME memory, or SSE payloads. Serialized user messages in `orbthread/*` may store only compact attachment metadata plus a tiny preview thumbnail (`≤ 12 KB`), and zero bytes in Private Mode (`ZeroPersist`).
3. **Shared Companion Engine & Data-Driven Modes:** Shared QR pairing, LAN discovery, role-token auth, SSE fan-out, and `CaptureEnvelope` types live once in `sparklore-forge/companion` (wire-aligned with `world-studio` Companion Protocol v1 — never fork a second incompatible QR/companion hub). App-specific phone sensor/camera behaviors (`auto_steady` smart scan, `voice_frame` gaze-turn fusion, walkie-talkie, review pins) MUST be declared as `orb_companion_mode` data records (`ModeSpec`), NEVER hardcoded per vertical in Go or JS.

Chinese reference (not installed): `zh/orb-unified-interface.md`
