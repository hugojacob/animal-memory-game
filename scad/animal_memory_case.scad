// ============================================================================
// Toddler-Friendly Vertical Card Case for Animal Emoji Memory Game
// ============================================================================
// Designed for 30 vertical cards (50 x 50 x 2.0 mm each, 15 pairs) & Bambu Lab P1S.
//
// Toddler-safe & accidental-open-proof design (ages 2+):
//   - Natural two-handed pull-to-open telescoping lid: no tiny latches, no
//     magnets, no pinch hazards, no sharp corners (6 mm outer corner radius).
//   - Dual integrated compliant spring-tab detents on the lid click softly into
//     matching grooves on the base — holds securely even when shaken upside
//     down or tossed in a bag, yet opens smoothly with a gentle toddler pull.
//   - Stress-free closed state: detent nubs rest relaxed in the base grooves
//     so PLA/PETG never loses spring tension over time.
//   - Symmetric 180-deg lid with 45-deg internal lead-in chamfers: no "wrong
//     way round", self-centers easily when a toddler puts the lid back on.
//   - Cards stand vertically with ~18 mm exposed above the base rim plus wide
//     front/back finger scoops for effortless card pickup and put-away.
//   - 100% support-free printing on Bambu Lab P1S (0.20 mm layer height).
// ============================================================================

/* [View & Export Mode] */
//   plate_print   - Base + Lid side-by-side in print orientation (ready to slice!)
//   assembled     - Closed case preview (with cards ghosted inside)
//   section       - Cutaway cross-section showing cards, clearances & detent click
//   base_only     - Base tray only (for individual STL export)
//   lid_only      - Lid cap only, upside-down for support-free printing
view_mode = "plate_print"; // [plate_print, assembled, section, base_only, lid_only]

/* [Card Stack Specs (mm)] */
card_width      = 50.0; // [40:1:70]
card_height     = 50.0; // [40:1:70]
card_thickness  = 2.0;  // [1.5:0.1:3.0]
card_count      = 30;   // [10:2:40]

/* [Fit & Detent Tuning (mm)] */
// Extra clearance around cards so a 2-year-old can drop them in easily
card_xy_play    = 3.0;  // [1.5:0.5:5.0]
// Generous stack play (+12 mm = 0.4 mm/card) for Textured PEI & loose toddler stacking
stack_play      = 12.0; // [4.0:1.0:20.0]
// Sliding radial clearance between base sleeve and lid inner wall
lid_clearance   = 0.40; // [0.25:0.05:0.60]
// Snap-detent engagement depth (0.45 = light, 0.55 = toddler ideal, 0.70 = firm)
detent_depth    = 0.55; // [0.35:0.05:0.80]

/* [Case Proportions (mm)] */
wall_t          = 2.4;  // Base sleeve wall thickness
floor_t         = 2.4;  // Base floor & lid roof thickness
lid_wall_t      = 3.2;  // Chunky lid wall thickness (matches base grip pedestal)
pedestal_h      = 16.0; // Bottom grip height on base (easy for toddler hands)
sleeve_overlap  = 18.0; // Telescoping overlap (prevents accidental opening)
outer_r         = 6.0;  // Soft toddler-safe outer corner radius
part_gap        = 12.0; // Spacing between base and lid on print plate

/* [Quality] */
$fn = 48; // [24:8:96]

// ============================================================================
// Derived Dimensions
// ============================================================================
inner_w   = card_width + card_xy_play;                    // 53.0 mm
inner_d   = card_count * card_thickness + stack_play;     // 72.0 mm (30 cards + 12 mm play)
sleeve_w  = inner_w + 2 * wall_t;                         // 57.8 mm
sleeve_d  = inner_d + 2 * wall_t;                         // 76.8 mm

lid_in_w  = sleeve_w + 2 * lid_clearance;                 // 58.6 mm
lid_in_d  = sleeve_d + 2 * lid_clearance;                 // 77.6 mm

outer_w   = lid_in_w + 2 * lid_wall_t;                    // 65.0 mm
outer_d   = lid_in_d + 2 * lid_wall_t;                    // 84.0 mm

sleeve_h  = pedestal_h + sleeve_overlap;                  // 34.0 mm
card_top  = floor_t + card_height;                        // 52.4 mm
total_h   = card_top + 2.2 + floor_t;                     // 57.0 mm
lid_h     = total_h - pedestal_h;                         // 41.0 mm

// Corner radii (concentric so wall thickness is uniform around corners)
lid_in_r  = max(2.0, outer_r - lid_wall_t);
sleeve_r  = max(1.8, lid_in_r - lid_clearance);
inner_r   = max(1.2, sleeve_r - wall_t);

// Detent geometry (centered on +-X faces)
detent_z_from_pedestal = 6.0;                             // 6 mm above split line
detent_z               = pedestal_h + detent_z_from_pedestal; // Z = 22.0 mm
detent_len             = 10.0;                            // Horizontal pill length
detent_h               = 2.6;                             // Vertical pill height
tab_w                  = 13.0;                            // Compliant spring tongue width
tab_slot_w             = 1.4;                             // Vertical relief slot width
tab_len                = 14.0;                            // Flexure arm length from lid rim

// ============================================================================
// 2D & 3D Helpers
// ============================================================================

module rrect(w, d, r) {
    rr = min(r, min(w, d) / 2 - 0.01);
    offset(r = rr)
        square([w - 2 * rr, d - 2 * rr], center = true);
}

// Extruded rounded box with optional 45-deg bottom and top chamfers
module chamfered_rbox(w, d, h, r, c_bot = 0, c_top = 0) {
    union() {
        if (c_bot > 0) {
            hull() {
                linear_extrude(height = 0.01)
                    offset(delta = -c_bot) rrect(w, d, r);
                translate([0, 0, c_bot])
                    linear_extrude(height = 0.01)
                        rrect(w, d, r);
            }
        }
        translate([0, 0, c_bot])
            linear_extrude(height = h - c_bot - c_top)
                rrect(w, d, r);
        if (c_top > 0) {
            translate([0, 0, h - c_top])
                hull() {
                    linear_extrude(height = 0.01)
                        rrect(w, d, r);
                    translate([0, 0, c_top - 0.01])
                        linear_extrude(height = 0.01)
                            offset(delta = -c_top) rrect(w, d, r);
                }
        }
    }
}

// Smooth 45-deg ramped horizontal detent pill (support-free in both directions)
// Centered at origin; protrudes along +X by `depth`, length `len` along Y, height `h` along Z
module detent_pill(depth, len, h) {
    hull() {
        // Base footprint at X = 0
        translate([0, 0, 0])
            cube([0.02, len, h + 2 * depth], center = true);
        // Crest at X = depth
        translate([depth, 0, 0])
            cube([0.02, max(1.0, len - 2 * depth), h], center = true);
    }
}

// Tactile horizontal grip grooves on front & back (+-Y) walls for small toddler hands
module grip_grooves(z_list, groove_len = 28.0, depth = 0.6) {
    for (s = [-1, 1])
        for (zg = z_list)
            translate([0, s * (outer_d / 2), zg])
                rotate([0, 90, 0])
                    hull() {
                        translate([0, 0, -groove_len / 2]) sphere(r = depth);
                        translate([0, 0,  groove_len / 2]) sphere(r = depth);
                    }
}

// ============================================================================
// BASE TRAY (prints upright on Z = 0, zero supports)
// ============================================================================
module case_base() {
    difference() {
        union() {
            // 1. Chunky lower toddler grip pedestal (Z = 0 .. pedestal_h)
            chamfered_rbox(outer_w, outer_d, pedestal_h, outer_r, c_bot = 1.2, c_top = 0.8);

            // 2. Inner telescoping card sleeve (Z = 0 .. sleeve_h)
            //    Generous 1.4 mm top chamfer helps the lid self-center effortlessly!
            chamfered_rbox(sleeve_w, sleeve_d, sleeve_h, sleeve_r, c_bot = 0, c_top = 1.4);
        }

        // Hollow vertical card cavity
        translate([0, 0, floor_t])
            chamfered_rbox(inner_w, inner_d, sleeve_h - floor_t + 1.0, inner_r, c_bot = 0, c_top = 0);

        // Gentle top inner bevel on card cavity so cards glide in easily
        translate([0, 0, sleeve_h - 1.0])
            hull() {
                linear_extrude(height = 0.01)
                    rrect(inner_w, inner_d, inner_r);
                translate([0, 0, 1.02])
                    linear_extrude(height = 0.01)
                        offset(delta = 1.0) rrect(inner_w, inner_d, inner_r);
            }

        // Wide U-shaped finger scoops on front & back (+-Y) sleeve walls
        // so a toddler can easily grab or fan the vertical cards
        scoop_r = 12.0;
        scoop_z = sleeve_h - 2.0; // dips ~14 mm below sleeve rim (well above pedestal)
        for (s = [-1, 1])
            translate([0, s * (sleeve_d / 2), scoop_z])
                rotate([90, 0, 0])
                    hull() {
                        cylinder(r = scoop_r, h = wall_t * 3, center = true);
                        translate([0, 12, 0])
                            cylinder(r = scoop_r + 2.0, h = wall_t * 3, center = true);
                    }

        // Matching detent grooves on left & right (+-X) sleeve walls
        // Slightly deeper (+0.15 mm) than bump engagement so lid rests stress-free when closed
        for (s = [-1, 1])
            translate([s * (sleeve_w / 2 + 0.02), 0, detent_z])
                scale([-s, 1, 1])
                    detent_pill(detent_depth + 0.15, detent_len + 1.4, detent_h + 0.6);

        // Tactile grip grooves on pedestal front & back for secure toddler grip
        grip_grooves([5.2, 8.6, 12.0], groove_len = 30.0, depth = 0.65);
    }
}

// ============================================================================
// LID CAP (defined in assembled orientation: rim at Z = 0, closed roof at Z = lid_h)
// Flip 180 deg around X when printing so the flat roof sits on Z = 0 (zero supports!)
// ============================================================================
module case_lid_assembled() {
    difference() {
        union() {
            // Outer lid body (with soft rounded top & subtle bottom seam bevel)
            chamfered_rbox(outer_w, outer_d, lid_h, outer_r, c_bot = 0.8, c_top = 1.6);
        }

        // Hollow interior cavity (open at Z = 0, roof thickness = floor_t at top)
        translate([0, 0, -0.05])
            linear_extrude(height = lid_h - floor_t + 0.05)
                rrect(lid_in_w, lid_in_d, lid_in_r);

        // Generous 1.2 mm internal lead-in chamfer at open rim (self-centering for toddlers!)
        translate([0, 0, -0.02])
            hull() {
                linear_extrude(height = 0.01)
                    offset(delta = 1.2) rrect(lid_in_w, lid_in_d, lid_in_r);
                translate([0, 0, 1.22])
                    linear_extrude(height = 0.01)
                        rrect(lid_in_w, lid_in_d, lid_in_r);
            }

        // Two vertical relief slots on each +-X wall forming compliant spring tongues
        // (Open at lid rim Z = 0, extending up to Z = tab_len — ZERO overhang when printed upside down!)
        for (s = [-1, 1])
            for (sy = [-1, 1])
                translate([s * (outer_w / 2 - lid_wall_t / 2), sy * (tab_w / 2 + tab_slot_w / 2), 0]) {
                    // Slot body
                    translate([0, 0, (tab_len - tab_slot_w / 2) / 2 - 0.1])
                        cube([lid_wall_t + 2.0, tab_slot_w, tab_len - tab_slot_w / 2 + 0.2], center = true);
                    // Rounded stress-relief top of slot
                    translate([0, 0, tab_len - tab_slot_w / 2])
                        rotate([0, 90, 0])
                            cylinder(d = tab_slot_w, h = lid_wall_t + 2.0, center = true);
                }

        // Thin out the spring tongue wall from the outside (1.8 mm thick) with a 45-deg
        // top ramp so it prints 100% support-free when upside down and flexes smoothly
        tongue_recess = lid_wall_t - 1.8; // 1.4 mm recess on outer face
        if (tongue_recess > 0.1) {
            for (s = [-1, 1])
                translate([s * (outer_w / 2 + 0.05), 0, 0])
                    scale([-s, 1, 1])
                        hull() {
                            translate([0, -(tab_w - 0.2) / 2, -0.5])
                                cube([0.02, tab_w - 0.2, tab_len + tongue_recess + 0.5], center = false);
                            translate([0, -(tab_w - 0.2) / 2, -0.5])
                                cube([tongue_recess + 0.05, tab_w - 0.2, tab_len + 0.5], center = false);
                        }
        }

        // Tactile grip grooves on lid front & back walls
        grip_grooves([12.0, 16.0, 20.0, 24.0], groove_len = 30.0, depth = 0.65);

        // Subtle recessed rounded-square decorative frame on lid top
        translate([0, 0, lid_h - 0.6])
            linear_extrude(height = 0.7)
                difference() {
                    rrect(outer_w - 14, outer_d - 14, 4.0);
                    rrect(outer_w - 16.8, outer_d - 16.8, 2.8);
                }
    }

    // Add the two inward-facing compliant snap-detent bumps on the spring tongues
    bump_protrusion = lid_clearance + detent_depth; // crosses clearance + engages base groove
    for (s = [-1, 1])
        translate([s * (lid_in_w / 2 + 0.02), 0, detent_z_from_pedestal])
            scale([-s, 1, 1])
                detent_pill(bump_protrusion, detent_len, detent_h);
}

// Lid oriented upside-down on Z = 0 for 100% support-free printing
module case_lid_print() {
    translate([0, 0, lid_h])
        rotate([180, 0, 0])
            case_lid_assembled();
}

// Ghost stack of 20 cards (for assembled & section previews only)
module ghost_cards() {
    for (i = [0 : card_count - 1]) {
        y_pos = -(card_count - 1) * card_thickness / 2 + i * card_thickness;
        translate([0, y_pos, floor_t + card_height / 2])
            rotate([90, 0, 0])
                linear_extrude(height = card_thickness - 0.15, center = true)
                    rrect(card_width, card_height, 4.5);
    }
}

// ============================================================================
// Top-Level Render
// ============================================================================

if (view_mode == "plate_print") {
    // Both parts side-by-side in print orientation (142 x 56 x 41 mm total)
    translate([-(outer_w + part_gap) / 2, 0, 0])
        color("#2A2E35") case_base();
    translate([ (outer_w + part_gap) / 2, 0, 0])
        color("#E8ECEF") case_lid_print();
} else if (view_mode == "base_only") {
    color("#2A2E35") case_base();
} else if (view_mode == "lid_only") {
    color("#E8ECEF") case_lid_print();
} else if (view_mode == "assembled") {
    color("#2A2E35") case_base();
    translate([0, 0, pedestal_h])
        color("#E8ECEF", 0.55) case_lid_assembled();
    color("#4A90E2", 0.85) ghost_cards();
} else if (view_mode == "section") {
    // Front-half cutaway along Y = 0 to inspect cards, clearances, and both +-X detents
    difference() {
        union() {
            color("#2A2E35") case_base();
            translate([0, 0, pedestal_h])
                color("#E8ECEF") case_lid_assembled();
            color("#4A90E2") ghost_cards();
        }
        translate([-outer_w / 2 - 2, -outer_d - 2, -1])
            cube([outer_w + 4, outer_d + 2, total_h + 10], center = false);
    }
}
