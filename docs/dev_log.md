# Dev Log — VR Piano OER

## 2026-06-25 — Milestone 0 + Milestone 1

### Completed
- **Milestone 0: Repository setup**
  - Initialized git repository.
  - MIT LICENSE added.
  - README with project purpose, OER framing, pedagogical limitations, and hardware target.
  - `.gitignore` for Godot 4 (ignores `.godot/`, `android/build/`, `.DS_Store`).
  - `icon.svg` — minimal piano-keys graphic.
  - `docs/` folder with `dev_log.md`, `testing_checklist_quest2.md`, `architecture.md`.

- **Milestone 1: Desktop piano sandbox**
  - `project.godot` — Godot 4.4, Forward Plus renderer, NoteEventBus autoload.
  - `scripts/piano/note_event_bus.gd` — Autoload singleton. Defines `note_on(note, vel, source)` and `note_off(note, source)` signals. All input adapters call `emit_note_on/off`; all consumers connect to signals.
  - `scripts/piano/note_mapper.gd` — `class_name NoteMapper`. Static helpers: `midi_to_frequency`, `midi_to_name`, `is_white_key`.
  - `scripts/piano/synth_engine.gd` — 8-voice polyphonic synthesizer using `AudioStreamGenerator`. Simple ADSR envelope (attack 12ms, decay 80ms, sustain 0.65, release 280ms). Sine wave. Listens to `NoteEventBus`.
  - `scripts/piano/virtual_keyboard.gd` — Generates 25 keys (MIDI 48–72, C3–C5) programmatically. White keys + black keys as `Area3D` nodes. Mouse-click triggers `note_on/off` via NoteEventBus. Visual press animation (5mm key depression + colour change). Listens to NoteEventBus for visual feedback so any future input source drives animation.
  - `scripts/main.gd` — Creates camera, lighting, SynthEngine, VirtualKeyboard, and debug UI overlay in `_ready()`.
  - `scenes/main.tscn` — Minimal scene file (single Node3D + main.gd script); everything else built at runtime.

### Architecture decisions
- **NoteEventBus as autoload** keeps input sources (mouse, XR controller, MIDI) decoupled from audio and visual layers. Adding a new input source requires only calling `NoteEventBus.emit_note_on/off`.
- **Programmatic key generation** avoids a complex scene tree for the 25-key layout; easier to reconfigure key count or starting octave.
- **AudioStreamGenerator** chosen over pre-generated WAV buffers to avoid memory overhead and allow future real-time synthesis changes (e.g. additive harmonics, tremolo).
- **Forward Plus** renderer used for desktop M1. Will need to switch to **GL Compatibility** for Quest 2 APK builds in Milestone 2.

### Known limitations / next steps
- Sound is a pure sine wave — acceptable for prototype, somewhat harsh. Consider adding harmonics (triangle/sawtooth mix) for a more piano-like tone in a future pass.
- No velocity sensitivity in the current visual animation (key always depresses same amount).
- Mouse release outside a key area relies on `_unhandled_input` global catch — this handles edge cases cleanly.
- Quest 2 Milestone 2: add OpenXR scene, Android export config, Compatibility renderer switch, XR controller input adapter.

---

## 2026-06-25 — Bug fixes (parse errors blocking Milestone 1 testing)

### Fixed
- `synth_engine.gd`: Added explicit `float` type annotations to `amp`, `freq`, `phase`, `pd` (Dictionary values inferred as Variant). Replaced `sinf()` (not a GDScript 4 built-in) with `sin()`.
- `virtual_keyboard.gd`: Added explicit `int` type annotations to `lx`, `rx` (Dictionary `.get()` returns Variant, triggering warning-as-error).

---
