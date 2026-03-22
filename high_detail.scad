// High-detail fighter jet engine (stylized) - OpenSCAD
// Higher polygon count and more detailed features. Render with F6 (compile) before export.

$fn = 160; // smoother

// Tunable parameters
inlet_length = 36;
inlet_radius = 26;
fan_radius = 28;
fan_thickness = 3.5;
fan_blades = 24;
shaft_radius = 3.5;

compressor_stages = 6;
compressor_stage_len = 8;
compressor_radius = 20;

combustor_length = 36;
combustor_radius = 18;

turbine_stages = 4;
turbine_radius = 17;
turbine_blades = 20;

nozzle_length = 48;
nozzle_exit = 8;

// helper: tapered section
module tapered(len, r1, r2) {
  hull() {
    translate([0,0,0]) cylinder(h=0.1, r=r1);
    translate([0,0,len]) cylinder(h=0.1, r=r2);
  }
}

// generate an aerodynamic-ish blade by rotate_extrude of a profile
module radial_blade(radius, chord, thickness, angle=12) {
  profile = [ [radius, 0], [radius-chord*0.25, thickness*0.6], [radius-chord, 0] ];
  rotate_extrude(angle = 360)
    translate([0,0,0])
      linear_extrude(height=thickness)
        polygon(points=profile);
}

module fan_assembly(r, thickness, count) {
  union(){
    // hub
    translate([0,0,-thickness/2]) cylinder(h=thickness, r=r*0.18, center=true);
    // disk
    translate([0,0,-thickness/2]) cylinder(h=thickness, r=r, center=true);
    // blades as boolean-cut so they look distinct
    for(i=[0:count-1]){
      rotate([0,0,i*360/count])
        translate([0,0,0])
          rotate([0,90,0])
            translate([0,r*0.35,0])
              rotate([0,0,8])
                scale([1,0.8,1])
                  translate([-r*0.5, -thickness*2, -thickness])
                    hull(){
                      translate([0,0,0]) cube([r*0.7, thickness*0.6, thickness*3], center=true);
                      translate([r*0.18, thickness*0.8, thickness]) rotate([0,20,0]) cube([r*0.35, thickness*0.3, thickness*1.2], center=true);
                    }
    }
    // shaft hole
    translate([0,0,-thickness*2]) cylinder(h=thickness*6, r=shaft_radius);
  }
}

module compressor(stage_count, stage_len, base_r) {
  z = 0;
  union(){
    for(i=[0:stage_count-1]){
      translate([0,0,z + i*stage_len])
        difference(){
          cylinder(h=stage_len, r=base_r - i*0.6, center=false);
          translate([0,0,-5]) cylinder(h=stage_count*stage_len + 10, r=shaft_radius, center=true);
        }
    }
  }
}

module turbine_ring(radius, blade_count) {
  union(){
    for(i=[0:blade_count-1]){
      rotate([0,0,i*360/blade_count])
        translate([radius*0.55,0,0])
          rotate([0,0,-14])
            translate([-radius*0.25,0,0])
              hull(){
                translate([0,0,0]) cube([radius*0.5, 3, 6], center=true);
                translate([radius*0.25, 1.2, 2]) cube([radius*0.28, 2, 4], center=true);
              }
    }
    translate([0,0,-4]) cylinder(h=8, r=radius*0.55, center=true);
  }
}

module nozzle(len, inr, outr) { tapered(len, inr, outr); }

// Build engine
module engine(){
  // inlet
  translate([0,0,0]) tapered(inlet_length, inlet_radius, fan_radius*0.95);

  // fan
  translate([0,0,inlet_length]) fan_assembly(fan_radius, fan_thickness, fan_blades);

  // fan spacer
  z = inlet_length + fan_thickness + 3;

  // compressor
  translate([0,0,z]) compressor(compressor_stages, compressor_stage_len, compressor_radius);

  // combustion chamber
  translate([0,0,z + compressor_stages*compressor_stage_len + 4])
    difference(){
      tapered(combustor_length, combustor_radius, combustor_radius*0.92);
      translate([0,0,2]) cylinder(h=combustor_length+4, r=combustor_radius*0.4);
    }

  // turbine stages
  translate([0,0,z + compressor_stages*compressor_stage_len + combustor_length + 8])
    turbine_ring(turbine_radius, turbine_blades);

  // nozzle
  translate([0,0,z + compressor_stages*compressor_stage_len + combustor_length + 30])
    nozzle(nozzle_length, turbine_radius*0.9, nozzle_exit);

  // long shaft
  translate([0,0,z + compressor_stages*compressor_stage_len/2]) rotate([90,0,0]) cylinder(h=inlet_length + compressor_stages*compressor_stage_len + combustor_length + nozzle_length + 60, r=shaft_radius, center=true);
}

// final
union(){
  engine();
}
