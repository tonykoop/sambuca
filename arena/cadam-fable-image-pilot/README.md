# CADAM + Fable 5 image-conditioned sambuca (pilot, 2026-07-02)

**Generated model** — NOT a measured master. Produced from the British Museum
reference photo via CADAM (local, GPLv3) with Claude Fable 5 as the engine
(OpenRouter), exported from the in-browser BOSL2 renderer.

- `sambuca-cadam-fable.scad` — parametric source (needs BOSL2;
  `string_count`, `body_*_mm`, `neck_height_mm`, wall thicknesses,
  `soundport_radius_mm`, `show_strings` all editable)
- `sambuca-cadam-fable.stl` — as-exported mesh (881 bodies, all watertight)
- `gate.json` — arena mesh gate: 0.833 (fails only min_wall 0.015mm vs 1.0mm floor)
- `provenance.json` — full pipeline record (makerbench-hwe #609 pilot)

Editable live with sliders in local CADAM (conversation preserved), or open
the .scad in OpenSCAD (BOSL2 installed at Documents\OpenSCAD\libraries).
