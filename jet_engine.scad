// Fighter jet engine (stylized) - OpenSCAD model
// Open in OpenSCAD (https://www.openscad.org/) and render (F5), then export to STL/OBJ.

$fn = 64; // smoothness

// Parameters
inlet_length = 28;
inlet_radius = 22;
fan_radius = 24;
fan_thickness = 2.5;
fan_blades = 18;
shaft_radius = 4;

compressor_length = 36;
compressor_radius = 16;

combustor_length = 30;
combustor_radius = 17;

turbine_blades = 12;
turbine_radius = 15;

nozzle_length = 36;
nozzle_exit = 6;

// Helpers
module tapered_cylinder(len, r1, r2) {
  // simple tapered section using hull of two thin cylinders
  hull() {
    translate([0,0,0]) cylinder(h=0.1, r=r1, center=false);
    translate([0,0,len]) cylinder(h=0.1, r=r2, center=false);
  }
}

module disc(r, h) { cylinder(h=h, r=r, center=false); }

module shaft(len) { translate([0,0, -len/2]) cylinder(h=len, r=shaft_radius, center=true); }

module fan(radius, thickness, blade_count) {
  // central hub
  union() {
    translate([0,0,-thickness/2]) cylinder(h=thickness, r=radius*0.25, center=true);
    // fan disk
    translate([0,0,-thickness/2]) cylinder(h=thickness, r=radius, center=true);
    // blades (stylized)
    for(i=[0:blade_count-1]) {
      rotate([0,0,i*360/blade_count])
        translate([radius*0.45,0,-thickness/2])
          rotate([0,0,12])
            cube([radius*0.8, thickness*0.6, thickness*2], center=true);
    }
    // shaft hole
    translate([0,0, -thickness]) cylinder(h=thickness*3, r=shaft_radius, center=true);
  }
}

module blade_ring(radius, blade_count, thickness, tilt=20, inner=2) {
  union() {
    for(i=[0:blade_count-1]) {
      rotate([0,0,i*360/blade_count])
        translate([radius*0.6,0,0])
          rotate([0,0,tilt])
            cube([radius*0.55, thickness, thickness*3], center=true);
    }
    // inner ring
    translate([0,0,-thickness]) cylinder(h=thickness*3, r=radius*0.55, center=true);
    translate([0,0,-thickness*2]) cylinder(h=thickness*6, r=inner, center=true);
  }
}

module nozzle(length, in_r, out_r) {
  translate([0,0,0]) tapered_cylinder(length, in_r, out_r);
}

// Assemble engine along Z axis (front at positive Z)
module engine() {
  // Inlet cone
  translate([0,0,0]) tapered_cylinder(inlet_length, inlet_radius, fan_radius*0.9);

  // Fan
  translate([0,0,inlet_length]) fan(fan_radius, fan_thickness, fan_blades);

  // Compressor stages (simplified as stacked rings)
  z = inlet_length + fan_thickness + 2;
  for(s=[0:3]) {
    translate([0,0,z + s*(compressor_length/4)])
      difference() {
        translate([0,0,0]) cylinder(h=compressor_length/4, r=compressor_radius + (2 - s), center=false);
        translate([0,0,-5]) cylinder(h=compressor_length, r=shaft_radius, center=true);
      }
  }

  // Combustor (ring)
  translate([0,0,z + compressor_length + 4])
    difference() {
      translate([0,0,0]) tapered_cylinder(combustor_length, combustor_radius, combustor_radius*0.9);
      // inner hollow
      translate([0,0,2]) cylinder(h=combustor_length+4, r=combustor_radius*0.45, center=false);
    }

  // Turbine (blades) - stylized
  translate([0,0,z + compressor_length + combustor_length + 6])
    blade_ring(turbine_radius, turbine_blades, 2.8, -18, shaft_radius+0.5);

  // Nozzle
  translate([0,0,z + compressor_length + combustor_length + 12 + 6])
    nozzle(nozzle_length, turbine_radius*0.9, nozzle_exit);

  // Shaft (through center)
  translate([0,0,z + compressor_length/2]) rotate([90,0,0]) shaft(inlet_length + compressor_length + combustor_length + nozzle_length + 40);
}

// Export / show
union() {
  engine();
}
