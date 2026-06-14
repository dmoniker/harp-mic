// === PARAMETERS ===
$fn = 80;
outer_L = 120;
outer_W = 46;
outer_H = 30;
wall = 2;
floor = 2;
lid_thick = 3;
clearance = 0.35;
cup_corner_radius = 0;
notch_depth = 4;
large_hole_d = 26;
cable_hole_d = 16;
pot_hole_d = 8;
boss_od = 10;
insert_hole_d = 5.0;
boss_corner_offset = 2;
extension_length = 41;
boss_x = outer_L - wall - boss_od/2 - boss_corner_offset;
boss_y1 = wall + boss_od/2 + boss_corner_offset;
boss_y2 = outer_W - wall - boss_od/2 - boss_corner_offset;
part = "lid";
cup_hole_L = 70;
cup_hole_H = 20;
cup_hole_x_start = (outer_L - cup_hole_L) / 2;
inner_L = outer_L - 2*wall;
inner_W = outer_W - 2*wall;
arch_span = 25.4;
arch_extra_h = 6.35;
scoop_extra_x = 15;
arch_offset = 2;
lip_width = 4;
// === ROUNDING RADIUS ===
round_radius = 2; // Perfect balance of softness and precision
                    // Base gets fully rounded bottom + full-height vertical edge rounding
                    // Lid gets fully rounded top + full-height vertical edge rounding
                    // → Mating faces (top of base + bottom of lid) are perfectly flat with sharp, clean rims
                    // → Zero visible gap at the joint, continuous rounded vertical edges across the seam
                    // → Overall dimensions stay exactly the same, lid thickness stays exactly 3 mm
// === RENDERING ===
if (part == "base" || part == "both") base();
if (part == "lid" || part == "both") {
    translate([-9.5/2 + 4.2/2, 0, outer_H+0])
        rotate([0, 0, 0])
            translate([9.5/2 - 4.2/2, 0, 0])
                color("gray")
                    lid();
}
// === BASE (rounded bottom + rounded vertical edges + flat sharp-rimmed top) ===
module base() {
    arch_r = (arch_span/2)*(arch_span/2)/arch_extra_h + arch_extra_h/2;
    groove_d = 6;
    groove_r = groove_d / 6;
    left_len = cup_hole_x_start;
    right_len = outer_L - (cup_hole_x_start + cup_hole_L);
    difference() {
        union() {
       
           // === MAIN ROUNDED BODY (new method – perfect mating with lid) ===
hull() {
// Bottom corners – full spherical rounding on bottom (on both sides)
for (ix = [round_radius, outer_L - round_radius])
for (iy = [round_radius, outer_W - round_radius])
translate([ix, iy, round_radius])
sphere(r = round_radius, $fn = 80);

// Vertical corner fillets – full height, continuous across lid joint
// Both sides: start at z=round_radius for rounded bottom edge, with matching heights
for (ix = [round_radius, outer_L - round_radius])
for (iy = [round_radius, outer_W - round_radius])
translate([ix, iy, round_radius])
cylinder(h = outer_H - round_radius, r = round_radius, $fn = 80);
}
         
         
        
            // External arch (unchanged – merges perfectly)
            intersection() {
                translate([arch_offset + arch_span/2, outer_W/2, arch_r - arch_extra_h])
                    rotate([0,90,0])
                        cylinder(h = outer_W + 40, d = arch_r * 2, center = true, $fn=160);
                translate([0, -10, -arch_extra_h - 18])
                    cube([arch_span + 4, outer_W + 20, arch_extra_h + 20]);
            }
           
        }
       
        // hollow
        translate([wall, wall, floor])
            cube([inner_L, inner_W, outer_H + 5]);
        // capsule hole
        translate([-1, outer_W/2, outer_H/2])
            rotate([0,90,0])
                cylinder(h = wall+2, d = large_hole_d);
        // cable hole
        translate([outer_L - wall -1, outer_W/2-6, 15])
            rotate([0,90,0])
                cylinder(h = wall+2, d = cable_hole_d);
        // pot hole on long side
        translate([outer_L - 14, outer_W - wall -1, 15])
            rotate([90,0,0])
                cylinder(h = wall+2, d = pot_hole_d);
        // cupping hole + bottom notch
        translate([cup_hole_x_start, -2, 0])
            cube([cup_hole_L, wall + 2, cup_hole_H]);
        translate([cup_hole_x_start, 0, -1])
            hull() {
                for (ix = [cup_corner_radius, cup_hole_L - cup_corner_radius])
                    for (iy = [cup_corner_radius, notch_depth - cup_corner_radius])
                        translate([ix, iy, 0])
                            cylinder(h = floor + 2, r = cup_corner_radius, $fn=60);
            }
            
            // middle lip
    difference() {
        translate([cup_hole_x_start+5, 2, 0])
            cube([lip_width+50, notch_depth-1, floor]);
            }
    
        // mounting holes
        hole_d = 2;
        spacing = 25.4;
        translate([outer_L/2 - spacing/2, outer_W/3, -1]) cylinder(h = floor + 2, d = hole_d, $fn=32);
        translate([outer_L/2 + spacing/2, outer_W/3, -1]) cylinder(h = floor + 2, d = hole_d, $fn=32);
   
     
        // pot hole on long side
translate([outer_L - 14, outer_W - wall -1, 15])
    rotate([-90,0,0])
        cylinder(h = wall+2, d = pot_hole_d);
     
        // internal scoop
        intersection() {
            translate([arch_offset + arch_span/2, outer_W/2, arch_r - arch_extra_h])
                rotate([0,90,0])
                    cylinder(h = outer_W + 40, d = (arch_r - floor)*2-2, center = true, $fn=160);
            translate([arch_offset, -10, -50])
                cube([arch_span, outer_W + 20, floor + 51]);
        }
        // === CONCAVE FINGER-PULL GROOVES ===
        translate([left_len/2, groove_r-1, 0])
            rotate([0,90,0])
                cylinder(h = left_len + 10.2, d = groove_d, center = true, $fn = 80);
        translate([outer_L - right_len/2, groove_r-1, 0])
            rotate([0,90,0])
                cylinder(h = right_len + 22.2, d = groove_d, center = true, $fn = 80);
    }
   
    // === INNER LIPS ===
    
    // left lip
    difference() {
        translate([cup_hole_x_start-24, 2, 2])
            cube([lip_width+20, notch_depth-1, floor]);
        translate([left_len/2, groove_r-1, 0])
            rotate([0,90,0])
                cylinder(h = left_len + 0.2, d = groove_d, center = true, $fn = 80);
    }
    // right lip
    difference() {
        translate([cup_hole_x_start+4 + cup_hole_L - lip_width, 2, 2])
            cube([lip_width+20, notch_depth-1, floor]);
        translate([outer_L - right_len/2, groove_r-1, 0])
            rotate([0,90,0])
                cylinder(h = right_len + 0.2, d = groove_d, center = true, $fn = 80);
    }
   
    // === CENTRAL RIDGE + BOSSES ===
    ridge_width = 4;
    ridge_height = outer_H - floor;
    ridge_length = outer_L - 86;
    ridge_x_start = 50;
    ridge_y_center = outer_W / 2;
    left_boss_x = ridge_x_start + boss_od / 2;
    right_boss_x = ridge_x_start + ridge_length - boss_od / 2;
   
    difference() {
        union() {
            translate([ridge_x_start, ridge_y_center - ridge_width/2, floor])
                cube([ridge_length, ridge_width, ridge_height]);
            translate([left_boss_x, ridge_y_center, floor]) cylinder(h = ridge_height, d = boss_od, $fn=60);
            translate([right_boss_x, ridge_y_center, floor]) cylinder(h = ridge_height, d = boss_od, $fn=60);
        }
        translate([left_boss_x, ridge_y_center, ridge_height - 8]) cylinder(h = 12, d = insert_hole_d, $fn=40);
        translate([right_boss_x, ridge_y_center, ridge_height - 8]) cylinder(h = 12, d = insert_hole_d, $fn=40);
    }
    // === CAPPED CYLINDER WITH FULLY ROUNDED END RIM ===
    translate([-extension_length, outer_W/2, outer_H/2])
        rotate([0,90,0])
            difference() {
                union() {
                    cylinder(h = extension_length + wall, d = large_hole_d + 2*wall, $fn=160);
                    // External rounded rim (perfect 2 mm fillet, no sharp edge, zero added length)
                    translate([0, 0, round_radius])
                        rotate_extrude($fn=200)
                            translate([large_hole_d/2 + wall + round_radius-4, -2, 0])
                                circle(r = round_radius, $fn=80);
                    // Bonus: rounded rim on the small center hole too (nice detail)
                    translate([0, 0, round_radius])
                        rotate_extrude($fn=120)
                            translate([5/2 + round_radius, 0, 0])
                                circle(r = round_radius, $fn=60);
                }
                translate([0,0,wall])
                    cylinder(h = extension_length + wall + 10, d = large_hole_d, $fn=160);
                translate([0,0,-1])
                    cylinder(h = wall + 2, d = 5, $fn=80);
            }
}
// === LID (rounded top + rounded vertical edges + flat sharp-rimmed bottom) ===
module lid() {
    arch_r = (arch_span/2)*(arch_span/2)/arch_extra_h + arch_extra_h/2;
    ridge_x_start = 28;
    ridge_length = outer_L - 64;
    left_boss_x = ridge_x_start + boss_od / 2;
    right_boss_x = ridge_x_start + ridge_length - boss_od / 2;
    boss_y_center = outer_W / 2;
    difference() {
        union() {
            // === MAIN ROUNDED BODY (new method – perfect mating with base) ===
            intersection() {
                hull() {
                    // Top corners – full spherical rounding on top
                    for (ix = [round_radius, outer_L - round_radius])
                        for (iy = [round_radius, outer_W - round_radius])
                            translate([ix, iy, lid_thick - round_radius])
                                sphere(r = round_radius, $fn = 80);
                
                    // Vertical corner fillets – full height, continuous with base
                    for (ix = [round_radius, outer_L - round_radius])
                        for (iy = [round_radius, outer_W - round_radius])
                            translate([ix, iy, 0])
                                cylinder(h = lid_thick - round_radius, r = round_radius, $fn = 80);
                }
                cube([outer_L, outer_W, lid_thick]);
            }
        
      
            // external arch
            intersection() {
                translate([arch_offset + arch_span/2, outer_W/2, lid_thick - (arch_r - arch_extra_h)])
                    rotate([0,90,0])
                        cylinder(h = outer_W -10, d = arch_r * 2, center = true, $fn=160);
                translate([0, 0, 1])
                    cube([arch_span + 3, outer_W + 20, arch_extra_h + 20]);
            }
        }
        // countersunk M3 holes
        translate([left_boss_x+22, boss_y_center, lid_thick - 1.6])
            cylinder(h = 2, d1 = 3.4, d2 = 6.8, $fn=40);
        translate([left_boss_x+22, boss_y_center, -1])
            cylinder(h = lid_thick + 2, d = 4.6, $fn=40);
        translate([right_boss_x, boss_y_center, lid_thick - 1.6])
            cylinder(h = 2, d1 = 3.4, d2 = 6.8, $fn=40);
        translate([right_boss_x, boss_y_center, -1])
            cylinder(h = lid_thick + 2, d = 4.6, $fn=40);
        // internal scoop
        intersection() {
            translate([arch_offset + arch_span/2, outer_W/2, lid_thick - (arch_r - arch_extra_h)])
                rotate([0,90,0])
                    cylinder(h = outer_W + 40, d = (arch_r - lid_thick)*2, center = true, $fn=160);
            translate([arch_offset, -10, -50])
                cube([arch_span, outer_W + 20, lid_thick + 70]);
        }
    }
}