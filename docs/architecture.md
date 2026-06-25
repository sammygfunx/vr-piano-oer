# Architecture — VR Piano OER

## Core principle

All input sources emit identical note events. All consumers listen to note events. Input and output are never directly coupled.

## Note-event pipeline

```
Input sources                 NoteEventBus (autoload)        Consumers
─────────────                 ───────────────────────        ─────────
MouseInputAdapter  ──┐        signal note_on(                SynthEngine
XRControllerAdapter─┤──emit──   note_number: int,   ──connect──▶ VirtualKeyboard (animation)
HandTrackingAdapter─┤          velocity: float,              ExerciseManager (future)
MidiInputManager ──┘           source: String)               DebugLogger (future)

                              signal note_off(
                                note_number: int,
                                source: String)
```

## File map (Milestone 1)

| File | Role |
|------|------|
| `scripts/piano/note_event_bus.gd` | Autoload singleton. Signals + emit helpers. |
| `scripts/piano/note_mapper.gd` | `class_name NoteMapper`. Static: MIDI↔Hz, MIDI↔name, white/black test. |
| `scripts/piano/synth_engine.gd` | 8-voice ADSR sine synth via `AudioStreamGenerator`. |
| `scripts/piano/virtual_keyboard.gd` | 25-key keyboard generator. Mouse input. Visual animation. |
| `scripts/main.gd` | Scene root. Creates camera, lights, synth, keyboard, debug UI. |
| `scenes/main.tscn` | Minimal scene (1 node + main.gd). Everything else runtime-built. |

## Planned additions per milestone

### Milestone 2 — XR bootstrap
- `scripts/xr/xr_boot.gd` — initialise OpenXR, handle XR failure gracefully
- `scripts/xr/passthrough_manager.gd` — enable passthrough on Quest 2
- Switch renderer to GL Compatibility for Quest 2

### Milestone 3 — VR controller input
- `scripts/xr/controller_input_adapter.gd` — ray or direct collision → `NoteEventBus.emit_note_on/off`
- Stuck-note watchdog (release all notes on XR session pause)

### Milestone 4 — Hand tracking
- `scripts/xr/hand_tracking_adapter.gd` — track index fingertip → key-plane crossing → `NoteEventBus`
- Debug visualisation for fingertip positions

### Milestone 5 — Calibration
- `scripts/calibration/keyboard_calibrator.gd` — floating / tabletop / two-point modes
- `scripts/calibration/surface_anchor.gd` — persist placement between sessions

### Milestone 6 — MIDI
- `scripts/midi/midi_input_manager.gd` — Godot MIDI → `NoteEventBus`
- Visual mirroring: MIDI note_on lights the corresponding VirtualKeyboard key

### Milestone 7 — OER exercises
- `scripts/exercises/exercise_manager.gd` — JSON exercise loader, note-checking against `NoteEventBus`
- `scripts/exercises/note_prompt.gd` — display upcoming note cue

## Key invariants

1. `NoteEventBus.note_on/off` are the *only* channels that trigger audio and animation. Nothing bypasses the bus.
2. `SynthEngine` and `VirtualKeyboard` must handle notes for MIDI numbers outside their current range gracefully (ignore, no crash).
3. A note_on for an already-playing note number retriggers (re-enters attack). A note_off for a non-playing note is silently ignored.
4. `NoteMapper` is stateless (all static functions) — safe to call from anywhere without an instance.

## Renderer notes

- **Desktop / Milestone 1:** Forward Plus (good visuals, not Quest-compatible).
- **Quest 2 / Milestone 2+:** Switch to GL Compatibility in Project → Rendering → Renderer. Required for OpenXR on Android.
