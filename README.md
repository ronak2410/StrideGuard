# StrideGuard V1

A student prototype of a modular walking stick with three ultrasonic sensors, a coin vibration motor in the grip, Cane and Support modes, and a guarded local SOS button.

**Status: simulated and digitally checked. Physical fit, durability, electrical operation and safe independent mobility remain unverified. Do not use this prototype as a mobility aid or weight-bearing support.**

## Files

- `StrideGuard_v1.scad` is the editable OpenSCAD assembly. Select `assembly`, `cutaway`, `exploded` or an individual part at the top.
- `cad/stl/` contains seven printable concept parts. Check orientation, tolerances and supports in your slicer.
- `cad/` contains rendered views of the front, cutaway and full stick.
- `wokwi_v1/` contains the exact saved Wokwi circuit and firmware, including the custom virtual coin motor. Wokwi requires the standard filenames `sketch.ino` and `diagram.json`.
- `references_v1/` holds the expo slides and illustrations. The reference drawing is illustrative and may differ from the latest CAD.
- `archive_v1/` preserves earlier concept files for history. Use the root CAD and Wokwi folder for the current design.
- `tests/` contains repeatable checks and their recorded results.
- `StrideGuard_Hardware_Guide_v1.md` explains assembly and outstanding checks.

## Run the simulation

Open [the saved Wokwi project](https://wokwi.com/projects/484840057813422081). Start it and select a sensor to change its distance. In Cane mode, 81–150 cm produces one pulse, 41–80 cm two pulses and 2–40 cm three pulses. The virtual coin graphic marks motor commands. Support mode suppresses sensing and haptics. Hold SOS for two seconds to activate the local buzzer and LED, then press again to silence it. There is no remote SOS service.

To import manually, create an ESP32 Wokwi project and add all four files from `wokwi_v1/` with their original names. Custom-chip compilation requires Wokwi's custom chip support. The model does not simulate physical vibration.

## Recheck

With Node.js and Python installed, run from this folder:

```text
node tests/check_firmware.cjs
python tests/check_meshes.py
```

For the CAD checks, install OpenSCAD and pass its command-line executable:

```text
python tests/render_cad.py path/to/openscad
python tests/check_fit.py path/to/openscad
```

The mesh check expects the ASCII STL exports produced by the tested OpenSCAD 2026.11 RC1. Other releases may export binary STL, which requires adapting that checker. The fit check expects empty intersections for selected idealized envelopes and a nonempty control. It does not model fasteners, wiring or manufacturing tolerances.

## V1 verification

- Wokwi compiled and ran the saved sketch. Changing distance produced patterns 1, 2 and 3. Support mode produced pattern 0. Holding SOS activated the local alarm and another press silenced it.
- OpenSCAD rendered all seven part exports as manifold with no reported errors. Mesh checks found closed edges and nonzero volume.
- Selected idealized component envelopes did not overlap the checked housing, shaft, grip or each other. The intended grip mating plane was excluded from the overlap test.
- No physical hardware, structural load, sensor coverage, battery runtime or user trials were tested. No claim of real-world safety or efficiency is made.

## Version

V1 is a prototype baseline. Future changes should be committed separately and tested again. The CAD and simulation are separate representations and do not execute together.

