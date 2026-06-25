# VR Piano OER

An open-source Godot 4 virtual piano prototype for students and educators, targeting Meta Quest 2 via OpenXR. Released under the MIT License.

## Purpose

This project supports Open Educational Resource (OER) group piano instruction. The goal is a free, student-accessible virtual keyboard that runs on a Meta Quest 2 headset without requiring a paid app or subscription. Students can explore keyboard geography, practice note recognition, and eventually connect a MIDI keyboard for sight-reading and guided repertoire work.

This is not intended to replace a real acoustic or weighted-action piano. Without tactile key feedback, virtual keyboards are best suited for: orientation to keyboard layout, note-name and chord-shape drills, beginner exploration, OER demonstrations, and sight-reading visualization when paired with a physical MIDI keyboard.

## Pedagogical Limitations

A virtual piano projected into space or onto a table surface cannot replicate weighted-key action, dynamic tone production, expressive technique, or fast passagework. These limitations are intentional to acknowledge and not obstacles to this project's OER goals.

## Hardware Target

- **Primary:** Meta Quest 2 (native OpenXR APK)
- **Secondary:** WebXR (planned for OER browser access)
- **Development:** Desktop/non-XR (Godot editor, no headset needed)

## License

Code: MIT License (see LICENSE file).

Non-code assets (audio samples, notation images, etc.) must be individually documented as public domain, CC0, or compatibly permissive. See `docs/asset_licenses.md` when that file exists.

## Current Status

- **Milestone 0:** Repository setup — complete
- **Milestone 1:** Desktop piano sandbox — complete (25-key clickable keyboard, MIDI note mapping, synthesized audio, visual key animation, modular note-event architecture)
- **Milestone 2:** Quest/OpenXR bootstrap — not started
- **Milestone 3+:** VR interaction, hand tracking, calibration, MIDI, OER exercises — not started

## Running the Desktop Sandbox

1. Open the project in Godot 4.4+ (Forward Plus renderer).
2. Run the main scene (`scenes/main.tscn`).
3. Click piano keys with the mouse to play notes.
4. Key labels show note name and MIDI number.

## Project Structure

```
scenes/         Godot scene files
scripts/        GDScript source files
  piano/        Piano keyboard, note events, audio synth
docs/           Project documentation and checklists
```

## Contributing

This is an OER project. Contributions should remain MIT-compatible. No copyrighted music samples, notation, or repertoire should be committed without explicit licensing documentation.
