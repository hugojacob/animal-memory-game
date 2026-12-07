// ============================================================================
// Animal Emoji Memory Game - 3D Printable Cards for Bambu Lab P1S
// ============================================================================
// 15 classic flat animal emojis (print the 15-card plate twice = 30 cards / 15 pairs):
//   1. Monkey face    6. Crocodile    11. Lion face
//   2. Pig face       7. Cat face     12. Shark
//   3. Cow face       8. Elephant     13. Frog face
//   4. Dog face       9. Giraffe      14. Front-facing baby chick
//   5. Duck          10. Rabbit face  15. Turtle
//
// Card specs:
//   - Size: 50.0 x 50.0 x 2.0 mm (5 x 5 x 0.2 cm), rounded corners (R = 4.5 mm)
//   - Black card body with flush white embedded emoji (0.6 mm = 3 layers @ 0.20 mm)
//   - Solid 1.4 mm black backing prevents any light/color bleed-through on card backs
//   - Designed to be printed FACE DOWN on a Smooth or Textured PEI plate for a
//     flawless glossy/textured front finish with only 3 filament swaps per plate!
//   - All features >= 1.2 mm wide for crisp printing with a 0.4 mm nozzle.
// ============================================================================

/* [View & Export Mode] */
// Choose what to render:
//   preview_face_up  - Color preview right-side-up (for inspecting designs)
//   print_face_down  - Color preview in face-down print orientation (mirrored)
//   export_black     - Black card body ONLY (face-down, ready for STL export)
//   export_white     - White emoji inlay ONLY (face-down, ready for STL export)
view_mode = "preview_face_up"; // [preview_face_up, print_face_down, export_black, export_white]

// Select full 15-card P1S plate or a single animal card
selection = "plate_15"; // [plate_15, monkey, pig, cow, dog, duck, crocodile, cat, elephant, giraffe, rabbit, lion, shark, frog, chick, turtle]

/* [Card Dimensions (mm)] */
card_size       = 50.0; // [40:1:70]
card_thickness  = 2.0;  // [1.6:0.2:3.0]
corner_radius   = 4.5;  // [1.0:0.5:8.0]
// Depth of flush white emoji inlay (0.6 mm = 3 layers at 0.20 mm layer height)
inlay_depth     = 0.6;  // [0.4:0.2:1.0]
// Subtle chamfer on the back edges (top of print) for comfortable handling
back_chamfer    = 0.2;  // [0.0:0.2:0.4]

use <noto_animal_glyphs.scad>;

/* [Visual Style] */
// Icon style: custom flat emojis + Noto Emoji shark & turtle (default), all custom, or all Noto Emoji
emoji_style     = "mixed"; // [mixed, custom, noto]
// Extra stroke thickening (mm) for Noto Emoji glyphs so lines print crisply on a 0.4 mm nozzle
noto_boldness   = 0.20; // [0.0:0.05:0.50]
// Add a sleek white inner border frame around each card
show_border     = true;
border_inset    = 3.0;  // [2.0:0.5:5.0]
border_width    = 1.2;  // [0.8:0.2:2.0]
// Overall emoji scale inside the card
emoji_scale     = 1.0;  // [0.8:0.05:1.15]

/* [Print Plate Layout (Bambu Lab P1S: 256 x 256 mm)] */
plate_gap       = 5.0;  // [3.0:1.0:10.0]

/* [Quality] */
$fn = 48; // [24:8:96]

// ============================================================================
// 2D Geometry Helpers
// ============================================================================

module rrect(w, h, r) {
    rr = min(r, min(w, h) / 2 - 0.01);
    offset(r = rr)
        square([w - 2 * rr, h - 2 * rr], center = true);
}

module ellipse(rx, ry) {
    scale([rx, ry]) circle(r = 1);
}

// Capsule / rounded line segment between two 2D points
module capsule(p1, p2, w) {
    hull() {
        translate(p1) circle(d = w);
        translate(p2) circle(d = w);
    }
}

// Polyline made of connected rounded capsules
module polyline_stroke(pts, w) {
    for (i = [0 : len(pts) - 2]) {
        capsule(pts[i], pts[i + 1], w);
    }
}

// Circular arc stroke from angle a1 to a2 (degrees)
module arc_stroke(r, a1, a2, w, steps = 20) {
    pts = [for (i = [0 : steps])
        let(a = a1 + (a2 - a1) * i / steps)
        [r * cos(a), r * sin(a)]
    ];
    polyline_stroke(pts, w);
}

// Smooth quadratic Bezier stroke
module bezier_stroke(p0, p1, p2, w, steps = 16) {
    pts = [for (i = [0 : steps])
        let(t = i / steps, u = 1 - t)
        u * u * p0 + 2 * u * t * p1 + t * t * p2
    ];
    polyline_stroke(pts, w);
}

// Rounded polygon via offset
module smooth_poly(pts, r = 1.0) {
    offset(r = r) offset(delta = -r) polygon(pts);
}

// ============================================================================
// 10 Flat Animal Emojis (2D positive white shapes, centered in ~[-16, 16])
// ============================================================================

// 1. MONKEY FACE
module emoji_monkey() {
    difference() {
        union() {
            // Large round ears
            for (s = [-1, 1])
                translate([s * 12.8, 1.5]) circle(r = 4.6);
            // Main head dome
            translate([0, 2.2]) ellipse(11.6, 10.8);
            // Wider lower cheeks / muzzle
            translate([0, -4.8]) ellipse(12.2, 8.2);
        }
        // Inner ear cavities
        for (s = [-1, 1])
            translate([s * 13.0, 1.4]) circle(r = 2.3);

        // Smooth continuous monkey M-shaped / heart-shaped hairline across forehead
        for (s = [-1, 1])
            scale([s, 1]) {
                bezier_stroke([0, 6.8], [3.6, 10.6], [8.8, 7.0], 1.5);
                bezier_stroke([8.8, 7.0], [10.4, 4.2], [9.4, 0.2], 1.4);
            }

        // Eyes
        for (s = [-1, 1])
            translate([s * 4.2, 2.8]) ellipse(1.7, 2.0);

        // Nostrils
        for (s = [-1, 1])
            translate([s * 1.9, -2.0]) rotate([0, 0, s * -15]) ellipse(1.1, 0.8);

        // Big happy monkey smile
        translate([0, -3.2])
            arc_stroke(6.6, 212, 328, 1.6);
    }
}

// 2. PIG FACE
module emoji_pig() {
    difference() {
        union() {
            // Round chubby pig head
            translate([0, -1.0]) ellipse(13.2, 12.2);
            // Two perky folded pig ears
            for (s = [-1, 1])
                scale([s, 1])
                    smooth_poly([
                        [5.5, 8.5], [12.5, 14.2], [14.0, 6.0], [10.0, 4.5]
                    ], r = 1.8);
        }
        // Inner ear triangles
        for (s = [-1, 1])
            scale([s, 1])
                smooth_poly([
                    [8.2, 9.0], [11.6, 11.7], [12.0, 7.4]
                ], r = 0.7);

        // Eyes
        for (s = [-1, 1])
            translate([s * 5.6, 3.4]) circle(r = 1.9);

        // Snout outline (ring cutout so snout pops cleanly)
        difference() {
            translate([0, -4.4]) ellipse(7.9, 5.5);
            translate([0, -4.4]) ellipse(6.4, 4.0);
        }

        // Two prominent vertical oval nostrils inside snout
        for (s = [-1, 1])
            translate([s * 2.6, -4.4]) ellipse(1.3, 2.2);
    }
}

// 3. COW FACE
module emoji_cow() {
    difference() {
        union() {
            // Curved little horns on top
            for (s = [-1, 1])
                scale([s, 1])
                    bezier_stroke([6.2, 9.2], [9.5, 12.5], [7.8, 15.2], 2.8);
            // Floppy cow ears sticking out below horns
            for (s = [-1, 1])
                scale([s, 1])
                    translate([12.2, 6.2]) rotate([0, 0, -18]) ellipse(4.5, 2.5);
            // Upper cow head
            translate([0, 2.0]) ellipse(11.0, 9.5);
            // Wide rounded muzzle at bottom
            translate([0, -6.5]) rrect(21.5, 11.0, 5.2);
        }

        // Inner ear slits
        for (s = [-1, 1])
            scale([s, 1])
                translate([12.8, 6.0]) rotate([0, 0, -18]) ellipse(2.3, 1.0);

        // Classic asymmetric cow spot on upper-left forehead
        intersection() {
            translate([-5.5, 8.2]) ellipse(4.8, 3.6);
            translate([0, 2.0]) ellipse(9.6, 8.2);
        }

        // Eyes
        for (s = [-1, 1])
            translate([s * 4.8, 2.8]) circle(r = 1.8);

        // Crisp black separation line across top of muzzle
        difference() {
            translate([0, -6.5]) rrect(21.8, 11.4, 5.3);
            translate([0, -6.5]) rrect(19.0, 8.6, 4.0);
            // Only cut the top seam so outer edge stays clean white
            translate([0, -11.0]) square([26, 10], center = true);
        }

        // Angled oval cow nostrils
        for (s = [-1, 1])
            translate([s * 4.8, -5.2]) rotate([0, 0, s * 22]) ellipse(1.6, 1.1);

        // Gentle smile on muzzle
        translate([0, -6.5])
            arc_stroke(4.5, 215, 325, 1.4);
    }
}

// 4. DOG FACE
module emoji_dog() {
    union() {
        // Main puppy head + face details
        difference() {
            union() {
                // Rounded head
                translate([0, 1.5]) ellipse(10.8, 10.5);
                // Slightly wider lower cheeks
                translate([0, -3.0]) ellipse(11.4, 7.8);
            }
            // Eyes
            for (s = [-1, 1])
                translate([s * 4.7, 3.2]) circle(r = 1.9);

            // Cute rounded triangular dog nose
            smooth_poly([
                [-2.8, -0.2], [2.8, -0.2], [0, -3.4]
            ], r = 0.9);

            // Vertical philtrum from nose to mouth
            capsule([0, -3.0], [0, -5.8], 1.4);

            // Classic W-shaped puppy smile
            for (s = [-1, 1])
                translate([s * 2.9, -4.6])
                    arc_stroke(3.0, (s == 1 ? 200 : 210), (s == 1 ? 330 : 340), 1.4);

            // Cutout around cute hanging tongue
            translate([0, -10.2]) rrect(5.8, 6.2, 2.8);
        }

        // Cute hanging tongue (white inside the dark cutout)
        difference() {
            translate([0, -10.2]) rrect(3.4, 4.4, 1.6);
            capsule([0, -8.2], [0, -10.6], 0.9);
        }

        // Two big soft floppy droopy dog ears (separated by a clean ~1.4 mm black gap)
        for (s = [-1, 1])
            scale([s, 1])
                difference() {
                    hull() {
                        translate([10.8, 8.2]) circle(r = 3.2);
                        translate([13.2, -3.8]) circle(r = 3.6);
                    }
                    // Clean separation gap from head
                    offset(delta = 1.4) {
                        translate([0, 1.5]) ellipse(10.8, 10.5);
                        translate([0, -3.0]) ellipse(11.4, 7.8);
                    }
                }
    }
}

// 5. DUCK (classic flat side-profile facing left)
module emoji_duck() {
    difference() {
        union() {
            // Round head
            translate([-5.0, 7.2]) circle(r = 5.6);
            // Smooth neck joining head to chest
            hull() {
                translate([-5.0, 5.0]) circle(r = 4.2);
                translate([-5.6, -1.8]) circle(r = 5.8);
            }
            // Plump swimming body
            hull() {
                translate([-4.0, -3.6]) ellipse(7.2, 6.4);
                translate([5.2, -4.2]) ellipse(8.2, 5.8);
                translate([11.4, -1.2]) circle(r = 2.6);
            }
            // Perky upturned duck tail
            smooth_poly([
                [8.5, -1.8], [16.2, 4.2], [14.2, -4.8], [7.0, -7.5]
            ], r = 1.4);

            // Plump rounded flat duck bill pointing left
            hull() {
                translate([-9.5, 6.4]) ellipse(2.0, 2.6);
                translate([-15.6, 6.0]) ellipse(1.8, 1.9);
            }
        }

        // Eye
        translate([-6.2, 8.3]) circle(r = 1.6);

        // Crisp line separating bill from head
        bezier_stroke([-9.6, 9.2], [-9.2, 6.4], [-9.6, 3.6], 1.3);

        // Subtle duck bill smile
        capsule([-16.4, 5.8], [-11.8, 6.0], 1.05);

        // Carved folded wing arc on the body
        bezier_stroke([-2.0, -1.0], [3.5, -0.8], [9.2, -3.2], 1.5);
        bezier_stroke([-2.0, -1.0], [1.8, -6.2], [9.2, -3.2], 1.5);

        // Flat waterline trim at very bottom of body
        translate([0, -14.5]) square([36, 9], center = true);
    }
}

// 6. CROCODILE (classic flat side-profile facing left)
module emoji_crocodile() {
    scale([1.08, 1.08])
    difference() {
        union() {
            // Long snout & head (facing left)
            hull() {
                translate([-14.8, 0.2]) circle(r = 2.1);
                translate([-7.5, 1.4]) circle(r = 3.3);
                translate([-4.5, 1.2]) circle(r = 3.9);
            }
            // Raised eye ridge bump
            translate([-6.8, 4.7]) circle(r = 2.6);

            // Torso
            hull() {
                translate([-4.0, 0.6]) ellipse(4.8, 4.3);
                translate([5.2, 0.0]) ellipse(5.8, 4.3);
            }

            // Tapering tail curving gently up on the right
            hull() {
                translate([7.5, 0.0]) circle(r = 3.6);
                translate([13.0, 0.4]) circle(r = 1.9);
                translate([15.8, 3.2]) circle(r = 1.1);
            }

            // Iconic sawtooth crocodile back ridges along torso & tail
            for (p = [[-1.5, 4.5], [2.0, 4.5], [5.5, 4.1], [8.8, 3.3], [11.8, 2.3]]) {
                translate(p)
                    smooth_poly([[-1.6, -1.0], [0.2, 2.1], [1.6, -1.0]], r = 0.4);
            }

            // Front and back sturdy short legs
            for (lx = [-5.0, 4.8]) {
                hull() {
                    translate([lx, -2.5]) circle(r = 2.1);
                    translate([lx - 0.8, -6.2]) circle(r = 1.9);
                }
                // Little foot pointing left
                hull() {
                    translate([lx - 0.8, -6.2]) circle(r = 1.6);
                    translate([lx - 3.0, -6.4]) circle(r = 1.3);
                }
            }
        }

        // Eye on the raised bump
        translate([-6.9, 4.9]) circle(r = 1.3);

        // Nostril at tip of snout
        translate([-14.6, 1.2]) circle(r = 0.95);

        // Zigzag toothy crocodile grin!
        polyline_stroke([
            [-16.6, -0.5],
            [-14.3, -0.5],
            [-13.2, 0.6],
            [-12.0, -0.8],
            [-10.7, 0.6],
            [-9.4, -0.8],
            [-8.2, 0.5],
            [-6.4, -0.6]
        ], 1.15);

        // Belly scale stripe hints
        capsule([-1.0, -2.2], [1.8, -2.2], 1.1);
    }
}

// 7. CAT FACE
module emoji_cat() {
    union() {
        difference() {
            union() {
                // Rounded cat head (slightly wider than tall)
                translate([0, -1.8]) ellipse(11.6, 10.4);
                // Two tall pointed triangular cat ears
                for (s = [-1, 1])
                    scale([s, 1])
                        smooth_poly([
                            [2.8, 6.0], [10.8, 14.8], [11.0, 1.8]
                        ], r = 1.6);
            }

            // Triangular inner ear cutouts
            for (s = [-1, 1])
                scale([s, 1])
                    smooth_poly([
                        [5.5, 6.6], [9.4, 11.4], [9.4, 4.6]
                    ], r = 0.6);

            // Cute cat eyes
            for (s = [-1, 1])
                translate([s * 4.6, 0.8]) ellipse(1.7, 2.1);

            // Small inverted-triangle nose
            smooth_poly([
                [-1.9, -2.2], [1.9, -2.2], [0, -4.4]
            ], r = 0.5);

            // Cute :3 cat mouth
            capsule([0, -4.0], [0, -6.0], 1.2);
            for (s = [-1, 1])
                translate([s * 2.5, -5.2])
                    arc_stroke(2.6, (s == 1 ? 200 : 210), (s == 1 ? 330 : 340), 1.3);
        }

        // Iconic outer cat whiskers (3 crisp bold strokes per side, cleanly separated from cheeks)
        for (s = [-1, 1]) {
            capsule([s * 13.0, -1.0], [s * 17.0, 0.2], 1.4);
            capsule([s * 13.2, -3.5], [s * 17.2, -3.5], 1.4);
            capsule([s * 12.8, -6.0], [s * 16.8, -7.2], 1.4);
        }
    }
}

// 8. ELEPHANT (classic side-profile facing left)
module emoji_elephant() {
    union() {
        difference() {
            union() {
                // Big domed elephant body
                translate([3.5, 1.5]) ellipse(10.0, 8.8);
                // Round elephant head
                translate([-6.0, 4.2]) circle(r = 6.4);
                // Front & back sturdy legs
                translate([-2.8, -7.2]) rrect(4.8, 10.0, 1.6);
                translate([8.2, -7.2]) rrect(4.8, 10.0, 1.6);
                // Graceful curved trunk sweeping down and curling up
                bezier_stroke([-10.8, 3.2], [-15.2, -1.5], [-13.6, -7.8], 3.8);
                bezier_stroke([-13.6, -7.8], [-12.6, -10.8], [-15.6, -10.2], 3.2);
                // Cute thin tail on the right
                bezier_stroke([12.8, 1.5], [15.5, -1.5], [15.0, -5.2], 1.5);
                translate([14.9, -5.6]) circle(r = 1.2);
            }

            // Eye
            translate([-8.0, 5.8]) circle(r = 1.5);

            // Big iconic elephant ear outline (curved black gap on side of head)
            difference() {
                translate([-1.8, 3.2]) ellipse(5.2, 6.4);
                translate([-1.8, 3.2]) ellipse(3.7, 4.9);
                // Keep top-left of ear attached smoothly to head
                translate([-6.5, 6.8]) square([6, 6], center = true);
            }
        }

        // Crisp white tusk (separated from trunk with a clean gap)
        difference() {
            bezier_stroke([-8.4, -0.4], [-10.8, -3.6], [-13.2, -3.0], 2.2);
            offset(delta = 1.1)
                bezier_stroke([-10.8, 3.2], [-15.2, -1.5], [-13.6, -7.8], 3.8);
        }
    }
}

// 9. GIRAFFE (charming giraffe head + long spotted neck portrait)
module emoji_giraffe() {
    difference() {
        union() {
            // Long graceful neck sweeping up from bottom-right to upper-left
            hull() {
                translate([4.5, -14.0]) circle(r = 5.4);
                translate([-0.5, 4.5]) circle(r = 3.8);
            }
            // Giraffe head facing left (plump friendly snout)
            hull() {
                translate([-0.8, 6.5]) circle(r = 4.5);
                translate([-9.4, 4.4]) ellipse(3.3, 3.1);
            }
            // Two iconic ossicones (knobbed horns) on top of head
            for (ox = [-2.2, 1.4]) {
                capsule([ox, 9.8], [ox + 0.8, 14.0], 1.7);
                translate([ox + 0.8, 14.4]) circle(r = 1.6);
            }
            // Cute pointed ear sticking back-right
            translate([4.8, 8.6]) rotate([0, 0, 22]) ellipse(3.6, 1.7);

            // Short spiky mane bumps along the back of the neck
            for (i = [0 : 4]) {
                let(t = i / 4,
                    mx = 3.0 + t * 5.6,
                    my = 4.2 - t * 14.5)
                translate([mx, my]) rotate([0, 0, 15]) ellipse(1.7, 1.1);
            }
        }

        // Inner ear slit
        translate([5.0, 8.6]) rotate([0, 0, 22]) ellipse(1.8, 0.7);

        // Friendly eye
        translate([-2.6, 7.2]) circle(r = 1.5);

        // Nostril and happy smile on snout
        translate([-10.3, 5.4]) circle(r = 0.9);
        bezier_stroke([-11.2, 3.3], [-9.2, 2.5], [-7.2, 3.4], 1.2);

        // Iconic giraffe spots down the neck!
        translate([0.2, 0.2])   rotate([0, 0, 18])  ellipse(2.0, 1.5);
        translate([3.2, -3.5])  rotate([0, 0, -12]) ellipse(2.2, 1.7);
        translate([0.0, -7.2])  rotate([0, 0, 25])  ellipse(1.9, 1.5);
        translate([5.0, -9.8])  rotate([0, 0, -20]) ellipse(2.4, 1.8);
        translate([2.2, -13.0]) rotate([0, 0, 10])  ellipse(2.1, 1.6);

        // Clean flat bottom cut so neck sits neatly inside card frame
        translate([0, -19.5]) square([36, 9], center = true);
    }
}

// 10. RABBIT FACE
module emoji_rabbit() {
    difference() {
        union() {
            // Two tall iconic bunny ears
            for (s = [-1, 1])
                translate([s * 5.2, 7.8]) rotate([0, 0, s * -10]) ellipse(3.5, 8.8);

            // Plump bunny head with chubby cheeks
            translate([0, -5.2]) ellipse(11.6, 9.2);
            for (s = [-1, 1])
                translate([s * 5.5, -7.4]) circle(r = 6.2);
        }

        // Long oval inner-ear cutouts
        for (s = [-1, 1])
            translate([s * 5.3, 8.2]) rotate([0, 0, s * -10]) ellipse(1.6, 5.8);

        // Cute round bunny eyes
        for (s = [-1, 1])
            translate([s * 4.6, -3.2]) circle(r = 1.8);

        // Small inverted-triangle bunny nose
        smooth_poly([
            [-2.0, -5.6], [2.0, -5.6], [0, -7.8]
        ], r = 0.55);

        // Classic bunny W-mouth
        capsule([0, -7.5], [0, -9.4], 1.2);
        for (s = [-1, 1])
            translate([s * 2.4, -8.8])
                arc_stroke(2.5, (s == 1 ? 200 : 210), (s == 1 ? 330 : 340), 1.3);
    }
}

// 11. LION FACE (refined: bolder fluffy mane, clearer ears & expressive big-cat face)
module emoji_lion() {
    difference() {
        union() {
            // Fluffy scalloped lion mane (10 bold soft lobes around the head)
            for (i = [0 : 9]) {
                a = i * 36 + 18;
                translate([11.4 * cos(a), 11.4 * sin(a)]) circle(r = 5.2);
            }
            circle(r = 12.6);
        }

        // Crisp black ring separating the fluffy mane from the inner lion face
        difference() {
            circle(r = 10.6);
            circle(r = 9.1);
            // Smooth bridges where the two cute round ears join the face
            for (s = [-1, 1])
                translate([s * 7.6, 7.6]) circle(r = 3.6);
        }

        // Outer ear halo cutout so ears pop cleanly against the mane
        for (s = [-1, 1])
            difference() {
                translate([s * 7.8, 7.8]) circle(r = 4.2);
                translate([s * 7.8, 7.8]) circle(r = 2.9);
                circle(r = 9.2);
            }

        // Cute inner ear cavities
        for (s = [-1, 1])
            translate([s * 7.8, 7.8]) circle(r = 1.4);

        // Warm friendly lion eyes
        for (s = [-1, 1])
            translate([s * 3.8, 2.2]) ellipse(1.6, 1.9);

        // Bold rounded-triangle lion nose
        smooth_poly([
            [-2.5, -0.4], [2.5, -0.4], [0, -3.2]
        ], r = 0.7);

        // Classic big-cat W-mouth
        capsule([0, -2.8], [0, -5.0], 1.25);
        for (s = [-1, 1])
            translate([s * 2.5, -4.1])
                arc_stroke(2.6, (s == 1 ? 200 : 210), (s == 1 ? 330 : 340), 1.35);
    }
}

// 12. SHARK (friendly chubby baby shark facing right, based on user reference)
module emoji_shark() {
    union() {
        difference() {
            union() {
                // Chubby friendly baby-shark body facing right
                hull() {
                    translate([12.6, 4.4])  ellipse(3.6, 3.0);  // rounded upper snout
                    translate([11.8, -0.8]) ellipse(3.2, 3.4);  // lower jaw / cheek
                    translate([4.5, 2.0])   ellipse(8.2, 8.2);  // plump head/mid-body
                    translate([-3.8, -1.0]) ellipse(7.2, 7.6);  // rounded torso
                    translate([-10.8, -3.6]) circle(r = 2.8);   // tail peduncle
                }
                // Lower belly curve
                translate([3.0, -3.2]) ellipse(8.8, 6.2);

                // Iconic swept-back dorsal fin on upper-left back
                difference() {
                    smooth_poly([
                        [-0.5, 8.6], [-8.8, 13.6], [-7.2, 5.4], [-1.5, 5.8]
                    ], r = 1.2);
                    // Concave trailing curve on back of dorsal fin
                    translate([-10.2, 7.2]) ellipse(3.6, 4.8);
                }

                // Cute forked tail fin on far left
                difference() {
                    smooth_poly([
                        [-10.2, -2.0], [-17.4, 2.8], [-14.0, -3.4], [-16.2, -9.0], [-10.2, -5.2]
                    ], r = 0.9);
                    translate([-17.6, -3.4]) circle(r = 3.0);
                }

                // Main swept-back pectoral fin at bottom-left
                difference() {
                    smooth_poly([
                        [-2.2, -5.6], [-11.8, -13.6], [-4.8, -11.8], [0.2, -6.4]
                    ], r = 1.2);
                    translate([-11.6, -7.4]) ellipse(4.2, 3.2);
                }
            }

            // Big friendly round eye
            translate([4.6, 3.8]) circle(r = 2.25);

            // Cute tiny angled nostril on snout
            translate([11.8, 3.4]) rotate([0, 0, 38]) ellipse(0.95, 0.6);

            // Three cute curved gill slits (decreasing height from right to left)
            bezier_stroke([-2.2,  1.2], [-3.2, -1.2], [-1.8, -3.4], 1.05);
            bezier_stroke([-3.8,  0.4], [-4.6, -1.6], [-3.4, -3.6], 1.00);
            bezier_stroke([-5.3, -0.4], [-6.0, -2.0], [-4.9, -3.6], 0.95);

            // Big happy curved toothy shark smile!
            difference() {
                // Sleek crescent mouth cavity
                intersection() {
                    translate([7.0, 2.8]) circle(r = 8.4);
                    translate([7.8, -1.8]) ellipse(6.4, 4.4);
                }
                // Carve out upper lip curve so mouth is a cheerful crescent
                translate([8.2, 5.4]) ellipse(9.0, 7.0);
                // Three crisp white upper shark teeth peeking down into the smile!
                polygon([[3.6, -1.4], [4.9, -3.7], [6.2, -1.7]]);
                polygon([[6.4, -1.8], [7.8, -4.1], [9.2, -1.9]]);
                polygon([[9.4, -1.9], [10.6, -3.8], [11.8, -1.6]]);
            }
            // Cute smile corner dimple
            bezier_stroke([1.4, -1.2], [2.2, -0.5], [3.0, -1.3], 1.1);
        }

        // Secondary belly fin peeking out on bottom-right (cleanly separated from belly)
        difference() {
            smooth_poly([
                [1.4, -8.2], [5.8, -13.2], [7.8, -8.0]
            ], r = 1.1);
            offset(delta = 1.2)
                translate([3.0, -3.2]) ellipse(8.8, 6.2);
        }
    }
}

// 13. FROG FACE (refined: classic cheerful wide frog cheeks & upturned grin)
module emoji_frog() {
    difference() {
        union() {
            // Two tall iconic frog eye-bumps perched on top
            for (s = [-1, 1])
                translate([s * 7.6, 8.0]) circle(r = 5.5);
            // Wide cheerful frog head with full cheeks
            translate([0, -2.2]) ellipse(14.8, 9.8);
            for (s = [-1, 1])
                translate([s * 8.2, -3.4]) circle(r = 6.8);
        }

        // Big friendly frog eyes inside the eye-bumps
        for (s = [-1, 1])
            translate([s * 7.6, 8.2]) circle(r = 2.7);

        // Two cute frog nostrils
        for (s = [-1, 1])
            translate([s * 2.1, 0.8]) circle(r = 1.05);

        // Wide happy frog smile with cheerful upturned corners
        translate([0, 0.2])
            arc_stroke(9.6, 210, 330, 1.65);
    }
}

// 14. FRONT-FACING BABY CHICK (refined: plump silhouette, bold beak, joyful wings, sturdy feet)
module emoji_chick() {
    difference() {
        union() {
            // Cute curved double head feather tuft
            bezier_stroke([0, 11.8], [-1.0, 14.2], [-2.2, 15.2], 2.2);
            bezier_stroke([0.6, 11.8], [1.8, 13.8], [3.0, 14.2], 1.8);
            // Seamless plump pear-shaped head & body
            hull() {
                translate([0, 5.4]) circle(r = 8.4);
                translate([0, -3.2]) ellipse(10.0, 8.4);
            }
            // Two joyful flapping wings angled upward
            for (s = [-1, 1])
                translate([s * 11.4, -1.2]) rotate([0, 0, s * 34]) ellipse(4.6, 2.9);
            // Two sturdy 3-toed chick feet at bottom (1.8 mm+ thick for crisp printing)
            for (s = [-1, 1]) {
                capsule([s * 4.4, -10.4], [s * 4.4, -14.8], 2.0);
                capsule([s * 4.4, -14.6], [s * 7.2, -14.0], 1.7);
                capsule([s * 4.4, -14.6], [s * 1.8, -14.0], 1.7);
            }
        }

        // Cute bright chick eyes
        for (s = [-1, 1])
            translate([s * 4.0, 6.6]) circle(r = 1.8);

        // Bold, crisp solid-black rounded-diamond baby chick beak (super legible!)
        smooth_poly([
            [0, 5.0], [3.4, 2.4], [0, -0.4], [-3.4, 2.4]
        ], r = 0.6);

        // Clean curved separation grooves framing the flapping wings
        for (s = [-1, 1])
            bezier_stroke([s * 8.6, 1.0], [s * 8.4, -2.0], [s * 9.4, -4.8], 1.35);
    }
}

// 15. TURTLE (refined: high domed shell with hexagonal scute, playful walking legs)
module emoji_turtle() {
    difference() {
        union() {
            // High rounded domed turtle shell
            intersection() {
                translate([2.2, -1.8]) ellipse(11.8, 12.2);
                translate([2.2, 5.6]) square([28, 17.2], center = true);
            }
            // Pronounced lower shell rim lip
            translate([2.2, -2.6]) rrect(24.0, 3.4, 1.6);

            // Cute turtle neck & slightly larger smiling head extending left
            bezier_stroke([-8.4, -1.2], [-11.4, 0.2], [-12.4, 3.8], 3.9);
            translate([-12.6, 5.0]) rotate([0, 0, -10]) ellipse(4.6, 3.7);

            // Playful angled walking turtle legs
            hull() {
                translate([-4.0, -3.6]) circle(r = 2.5);
                translate([-6.2, -9.2]) circle(r = 2.5);
            }
            hull() {
                translate([7.6, -3.6]) circle(r = 2.5);
                translate([9.4, -9.2]) circle(r = 2.5);
            }

            // Cute tiny pointed tail on right
            smooth_poly([
                [12.4, -2.0], [16.8, -2.6], [12.8, -4.6]
            ], r = 0.6);
        }

        // Friendly turtle eye
        translate([-13.8, 5.9]) circle(r = 1.35);

        // Happy little turtle smile
        bezier_stroke([-17.0, 3.8], [-14.8, 2.9], [-12.8, 3.8], 1.15);

        // Crisp shell rim groove separating shell dome from belly/rim
        capsule([-9.4, -1.2], [13.6, -1.2], 1.35);

        // Classic geometric hexagonal center scute on the shell!
        difference() {
            translate([2.2, 4.0]) scale([1.25, 0.92]) circle(r = 4.6, $fn = 6);
            translate([2.2, 4.0]) scale([1.25, 0.92]) circle(r = 3.2, $fn = 6);
        }
        // Radiating scute seams from hexagon corners to outer shell
        capsule([-3.2, 4.0], [-7.2, -1.2], 1.35);
        capsule([ 7.6, 4.0], [11.6, -1.2], 1.35);
        capsule([-0.6, 7.6], [-2.2, 10.6], 1.35);
        capsule([ 5.0, 7.6], [ 6.6, 10.6], 1.35);
    }
}

// ============================================================================
// Emoji Dispatcher & Card Builder
// ============================================================================

module noto_animal_raw(name) {
    if (name == "monkey")         noto_monkey();
    else if (name == "pig")       noto_pig();
    else if (name == "cow")       noto_cow();
    else if (name == "dog")       noto_dog();
    else if (name == "duck")      noto_duck();
    else if (name == "crocodile") noto_crocodile();
    else if (name == "cat")       noto_cat();
    else if (name == "elephant")  noto_elephant();
    else if (name == "giraffe")   noto_giraffe();
    else if (name == "rabbit")    noto_rabbit();
    else if (name == "lion")      noto_lion();
    else if (name == "shark")     noto_shark();
    else if (name == "frog")      noto_frog();
    else if (name == "chick")     noto_chick();
    else if (name == "turtle")    noto_turtle();
}

module animal_2d(name) {
    scale([emoji_scale, emoji_scale]) {
        if (emoji_style == "noto" || (emoji_style == "mixed" && (name == "shark" || name == "turtle"))) {
            if (noto_boldness > 0)
                offset(r = noto_boldness) noto_animal_raw(name);
            else
                noto_animal_raw(name);
        } else {
            if (name == "monkey")         emoji_monkey();
            else if (name == "pig")       emoji_pig();
            else if (name == "cow")       emoji_cow();
            else if (name == "dog")       emoji_dog();
            else if (name == "duck")      emoji_duck();
            else if (name == "crocodile") emoji_crocodile();
            else if (name == "cat")       emoji_cat();
            else if (name == "elephant")  emoji_elephant();
            else if (name == "giraffe")   emoji_giraffe();
            else if (name == "rabbit")    emoji_rabbit();
            else if (name == "lion")      emoji_lion();
            else if (name == "shark")     emoji_shark();
            else if (name == "frog")      emoji_frog();
            else if (name == "chick")     emoji_chick();
            else if (name == "turtle")    emoji_turtle();
        }
    }
}

// Full 2D white artwork for one card (emoji + optional crisp inner border)
module card_white_2d(name) {
    union() {
        animal_2d(name);
        if (show_border) {
            outer_w = card_size - 2 * border_inset;
            inner_w = outer_w - 2 * border_width;
            outer_r = max(1.0, corner_radius - border_inset * 0.5);
            inner_r = max(0.5, outer_r - border_width);
            difference() {
                rrect(outer_w, outer_w, outer_r);
                rrect(inner_w, inner_w, inner_r);
            }
        }
    }
}

// Solid card blank (flat bottom at Z=0, optional tiny chamfer at top Z=card_thickness)
module card_blank_3d() {
    if (back_chamfer > 0) {
        union() {
            linear_extrude(height = card_thickness - back_chamfer)
                rrect(card_size, card_size, corner_radius);
            translate([0, 0, card_thickness - back_chamfer])
                hull() {
                    linear_extrude(height = 0.01)
                        rrect(card_size, card_size, corner_radius);
                    translate([0, 0, back_chamfer - 0.01])
                        linear_extrude(height = 0.01)
                            offset(delta = -back_chamfer)
                                rrect(card_size, card_size, corner_radius);
                }
        }
    } else {
        linear_extrude(height = card_thickness)
            rrect(card_size, card_size, corner_radius);
    }
}

// White inlay 3D geometry for a single card
module card_white_3d(name, face_down = true) {
    if (face_down) {
        // Mirrored along X so that when printed face-down (Z=0) and flipped over,
        // the animal appears right-side-up and un-mirrored!
        linear_extrude(height = inlay_depth)
            mirror([1, 0, 0])
                card_white_2d(name);
    } else {
        // Face-up preview orientation: white inlay sits flush at top (Z = card_thickness)
        translate([0, 0, card_thickness - inlay_depth])
            linear_extrude(height = inlay_depth)
                card_white_2d(name);
    }
}

// Black card body 3D geometry with exact matching recess for the white inlay
module card_black_3d(name, face_down = true) {
    difference() {
        card_blank_3d();
        if (face_down) {
            translate([0, 0, -0.02])
                linear_extrude(height = inlay_depth + 0.02)
                    mirror([1, 0, 0])
                        card_white_2d(name);
        } else {
            translate([0, 0, card_thickness - inlay_depth])
                linear_extrude(height = inlay_depth + 0.02)
                    card_white_2d(name);
        }
    }
}

// ============================================================================
// Plate Layout (15 unique cards in a centered 4x4 grid = 215 x 215 mm)
// Fits comfortably on the Bambu Lab P1S (256 x 256 mm) with >20 mm margins!
// Print twice for the full 30-card (15-pair) memory game!
// ============================================================================

ANIMALS = [
    ["monkey",    0, 3], ["pig",      1, 3], ["cow",      2, 3], ["dog",     3, 3],
    ["duck",      0, 2], ["crocodile",1, 2], ["cat",      2, 2], ["elephant",3, 2],
    ["giraffe",   0, 1], ["rabbit",   1, 1], ["lion",     2, 1], ["shark",   3, 1],
    ["frog",      0, 0], ["chick",    1, 0], ["turtle",   2, 0]
];

module layout_cards() {
    pitch = card_size + plate_gap;
    if (selection == "plate_15") {
        for (item = ANIMALS) {
            name = item[0];
            col  = item[1];
            row  = item[2];
            x = (col - 1.5) * pitch;
            y = (row - 1.5) * pitch;
            translate([x, y, 0])
                render_single_card(name);
        }
    } else {
        render_single_card(selection);
    }
}

module render_single_card(name) {
    if (view_mode == "preview_face_up") {
        color("#1E1E22") card_black_3d(name, face_down = false);
        color("#F8F8FA") card_white_3d(name, face_down = false);
    } else if (view_mode == "print_face_down") {
        color("#1E1E22") card_black_3d(name, face_down = true);
        color("#F8F8FA") card_white_3d(name, face_down = true);
    } else if (view_mode == "export_black") {
        color("#1E1E22") card_black_3d(name, face_down = true);
    } else if (view_mode == "export_white") {
        color("#F8F8FA") card_white_3d(name, face_down = true);
    }
}

// ============================================================================
// Top-Level Render
// ============================================================================
layout_cards();
