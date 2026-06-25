# Quest 2 Testing Checklist

Use this checklist before each Quest 2 build milestone.

## Desktop smoke test (run before every Quest build)

- [ ] Project opens in Godot 4 without errors
- [ ] Main scene runs in desktop debug mode
- [ ] All 25 keys are visible and correctly coloured (white/black)
- [ ] Key labels show correct note names and MIDI numbers
- [ ] Clicking a key plays the correct pitch (use C4 = 261 Hz as reference)
- [ ] Releasing mouse stops the note cleanly (no stuck notes)
- [ ] Multiple notes can play simultaneously (test C + E + G chord)
- [ ] Notes release cleanly — no pops or clicks at note-off
- [ ] No console errors in Godot output panel

## Milestone 2 — Quest 2 first launch

- [ ] APK builds without errors (Android export)
- [ ] APK installs via `adb` or wireless deployment
- [ ] App launches on Quest 2 without crashing
- [ ] User sees a test scene (even if just grey space)
- [ ] OpenXR initialises (check debug panel / Godot logs)
- [ ] App can be exited cleanly (home button or graceful exit)
- [ ] No "black screen" or "compositor failed" issues

## Milestone 3 — VR controller interaction

- [ ] Keyboard appears at a comfortable playing height
- [ ] At least one controller ray or direct collision can trigger a note
- [ ] Visual key press corresponds to audio trigger
- [ ] Notes release when controller leaves the key
- [ ] Stuck notes do not occur after rapid playing
- [ ] FPS stays above 72 (Quest 2 minimum comfortable framerate)
- [ ] Debug panel shows FPS and XR state

## Milestone 4 — Hand tracking

- [ ] Hand tracking activates without crash
- [ ] Index fingertip position is tracked and shown (debug visualisation)
- [ ] Downward finger motion crossing key plane triggers a note
- [ ] Notes release when finger lifts
- [ ] Controller fallback still works when hand tracking is off
- [ ] Hand tracking lost/found is handled gracefully (no stuck notes)

## General quality gates (all milestones)

- [ ] Can trigger C major pentascale (C D E F G) cleanly
- [ ] Audio has no persistent crackling or dropouts
- [ ] There is a reset / recenter option
- [ ] Errors are visible in logs after failed tests
- [ ] Pedagogical limitations are documented honestly in README

## Known Quest 2 limitations to document

- Quest 2 passthrough is lower quality than Quest 3/3S; tabletop MR will be less precise.
- Hand tracking is useful but imprecise for fast or expressive playing.
- Bluetooth MIDI reliability on Quest is uncertain — USB MIDI should be tested first.
- WebXR is a planned second distribution path, not a first target.
