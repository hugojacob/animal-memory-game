# Animal Emoji Memory Game & Toddler Case (3D Printable)

[![Open Cards in 3D Viewer](https://img.shields.io/badge/3D_Viewer-Memory_Cards-blue?logo=openscad)](https://hugojacob.github.io/openscad-viewer/?repo=hugojacob/animal-memory-game&file=scad/animal_memory_game.scad)
[![Open Case in 3D Viewer](https://img.shields.io/badge/3D_Viewer-Toddler_Case-blue?logo=openscad)](https://hugojacob.github.io/openscad-viewer/?repo=hugojacob/animal-memory-game&file=scad/animal_memory_case.scad)

A parametric, 3D-printable **Animal Emoji Memory Game** (15 matching pairs = 30 cards) with a matching **toddler-friendly vertical storage case**, designed in **OpenSCAD** and pre-configured for the **Bambu Lab P1S** (multi-color AMS or manual swap).

![Preview of all 15 animal memory cards](images/preview_cards.png)

## What's Included

### 1. Memory Cards (15 Animals — Print Plate 1 Twice for 30 Cards)
Each card measures **`50 × 50 × 2.0 mm`** (`5 × 5 × 0.2 cm`) with `4.5 mm` rounded corners, a solid black body, and a **`0.6 mm` flush white embedded emoji** (3 layers at `0.20 mm` layer height). Cards are oriented **face-down** so the artwork gets a smooth or textured PEI build-plate finish with only **3 filament swaps per plate** and zero color bleed-through on the card backs.

**15 Animals:**
Monkey face · Pig face · Cow face · Dog face · Duck · Crocodile · Cat face · Elephant · Giraffe · Rabbit face · Lion face · Shark *(Noto Emoji)* · Frog face · Front-facing baby chick · Turtle *(Noto Emoji)*

### 2. Toddler-Friendly Vertical Card Case (30-Card Capacity)
A compact vertical deck box (`65 × 84 × 57 mm` closed) engineered specifically so a **2-year-old can open and close it independently**, while staying securely closed when carried in a bag or turned upside down:
- **Two-handed pull-to-open telescoping lid**: Natural bilateral motion for toddlers — chunky `16 mm` base grip pedestal + tactile horizontal grip grooves on both base and lid.
- **Dual compliant spring-tab detents**: Integrated flush spring tongues on the lid click gently into matching grooves on the base (`18 mm` telescoping overlap). The detents sit stress-free when closed so PLA/PETG will not lose tension over time.
- **Self-centering symmetric lid**: Works either way around (180° symmetric) with generous `1.2–1.4 mm` 45° lead-in chamfers.
- **Easy vertical card access**: Cards stand vertically with ~`18 mm` exposed above the base rim, plus wide front/back finger scoops and generous interior wiggle room (`53 × 72 mm` cavity — `12 mm` stack play for all 15 pairs / 30 cards).
- **100% support-free** printing.

---

## Repository Structure

```text
├── Makefile                            # Rebuild STLs, 3MF project, and 3D previews
├── animal_memory_game_P1S.3mf          # Ready-to-slice 2-plate Bambu Studio project
├── scad/
│   ├── animal_memory_game.scad         # Parametric card generator (Customizer-ready)
│   ├── noto_animal_glyphs.scad         # Embedded Google Noto Emoji vector outlines
│   └── animal_memory_case.scad         # Parametric toddler-safe vertical card case
├── scripts/
│   └── build_3mf.py                    # Packages STLs into a 2-plate Bambu Studio .3mf
├── stl/
│   ├── animal_memory_plate_15_black.stl
│   ├── animal_memory_plate_15_white.stl
│   ├── animal_memory_case_base.stl
│   └── animal_memory_case_lid.stl
└── images/
    └── preview_cards.png
```

---

## Printing Instructions (Bambu Lab P1S)

1. Open **`animal_memory_game_P1S.3mf`** in **Bambu Studio**.
2. Assign **Filament 1 = Black** and **Filament 2 = White** (PLA or PETG).
3. **Plate 1 — `Memory Cards - 15 Animals (Print 2x)`**:
   - Print on a **Smooth PEI** or **Textured PEI** plate (cards are already mirrored and oriented face-down).
   - Recommended settings (pre-configured): `0.20 mm` layer height, **Arachne** wall generator, `3` walls, `15%` gyroid infill.
   - *Tip*: In Plate 1's *First layer filament sequence*, print **White (2) before Black (1)** for razor-sharp emoji edges.
   - **Print Plate 1 twice** to produce all 30 cards (15 matching pairs).
4. **Plate 2 — `Toddler Card Case (30 Cards)`**:
   - No supports needed. Base prints upright (`Z = 0`), lid prints upside-down (`Z = 0`).
   - Print the base and lid in contrasting colors (e.g., Black base + White or bright-colored lid) so a toddler can visually see where to grip and pull apart.

---

## Toddler Safety Considerations (Ages 2+)

This toy was designed with 2-year-olds in mind, but **3D-printed toys require extra care and adult inspection**:

### Built-In Safety Design Choices
- **Oversized parts (anti-choking)**: Every card is `50 × 50 mm`, and both case halves are `65 × 76 mm` — well above the standard `31.7 mm` small-parts choking cylinder threshold.
- **No magnets, hinges, screws, or small latches**: Eliminates swallowed-magnet hazards, snapping small clips, and finger-pinch points.
- **Flush embedded graphics (no stickers or paint)**: The white animal inlays are fused directly into the black card body (`0.6 mm` deep), so nothing can peel off into a toddler's mouth.
- **Soft rounded edges**: All card corners (`R = 4.5 mm`) and case outer corners (`R = 6.0 mm`) are generously rounded with smooth edge chamfers.
- **Flush compliant detents**: The spring tongues sit flush within the lid wall rather than protruding as chewable external tabs.

### Important Precautions Before Giving to a Toddler
- **Adult supervision**: Recommended for children under 3 years old. 3D-printed parts are not laboratory-certified toys (ASTM F963 / EN 71).
- **Inspect for sharp edges & elephant's foot**: After printing, run your finger along every card edge and the case rim. Lightly deburr or sand any bottom-layer "elephant's foot" ridge, stray stringing, or seam blobs.
- **Check layer adhesion & structural integrity**: Flex-test the lid's two compliant spring tongues firmly before handing the case to a child. Discard and reprint any part that shows cracking, delamination, or loose pieces — especially if a toddler tends to chew on toys.
- **Choose toddler-safe filament**: Use plain, reputable **PLA** or **PETG** without glitter, glow-in-the-dark abrasives, carbon/glass fibers, wood fillers, or unknown pigments. (PETG offers higher impact toughness and slightly gentler spring flex on the lid detents than PLA.)
- **Hygiene & cleaning**: FDM 3D prints have microscopic layer lines that can trap dirt and moisture. Wipe clean with mild warm soapy water and dry thoroughly; do **not** put PLA/PETG prints in a dishwasher or boiling water (they will warp).

---

## Building with Make

You can regenerate the STLs, the 2-plate Bambu Studio `.3mf`, or 3D preview renders from the command line:

```bash
make help                                   # List all targets and variables
make all                                    # Build card STLs, case STLs, and .3mf
make 3mf                                    # Repackage existing STLs into .3mf
make all EMOJI_STYLE=noto DETENT_DEPTH=0.6  # Custom build options
```

## Customizing in OpenSCAD

Open `scad/animal_memory_game.scad` or `scad/animal_memory_case.scad` in OpenSCAD and use the **Customizer** panel to adjust:
- **Cards**: `emoji_style` (`mixed`, `custom`, or `noto`), `show_border`, `inlay_depth`, `card_size`, `card_thickness`, `view_mode` (`preview_face_up`, `print_face_down`, `export_black`, `export_white`).
- **Case**: `card_count`, `detent_depth` (`0.45` = lighter pull, `0.55` = default for 2-year-olds, `0.70` = firmer snap), `lid_clearance`, `view_mode` (`plate_print`, `assembled`, `section`, `base_only`, `lid_only`).

## Attribution & License

- Shark (`🦈`) and Turtle (`🐢`) outlines (and the optional full Noto set in `scad/noto_animal_glyphs.scad`) are derived from Google's **Noto Emoji** font, licensed under the [SIL Open Font License 1.1](https://scripts.sil.org/OFL).
- All OpenSCAD models and custom animal designs are released under the **MIT License**.
