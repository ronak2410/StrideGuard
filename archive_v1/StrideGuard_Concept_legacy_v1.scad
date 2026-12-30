// StrideGuard concept assembly. Dimensions in mm.
// Visual planning model only. Verify actual component dimensions before fabrication.
$fn = 48;
view = "assembly"; // [assembly,cutaway,grip,housing]
shaft_length = 855;
housing_height = 110;
grip_length = 135;
sensor_yaw = 25;
z0 = shaft_length;
z1 = z0 + housing_height;

module rounded_box(w,d,h,r) {
  hull() for(x=[-w/2+r,w/2-r],y=[-d/2+r,d/2-r],z=[r,h-r])
    translate([x,y,z]) sphere(r=r);
}
module along_y(r,h) { rotate([-90,0,0]) cylinder(r=r,h=h); }
module sensor(angle,z) {
  translate([0,23,z]) rotate([0,0,angle]) {
    color("#176b83") translate([-22.5,-2,-10]) cube([45,2,20]);
    for(x=[-13,13]) {
      color("#b9c5cd") translate([x,0,0]) along_y(8,9);
      color("#343e48") translate([x,9,0]) along_y(5.8,0.6);
    }
  }
}
module grip() {
  color("#253d48") translate([0,0,z1]) cylinder(r=15,h=grip_length);
  color("#152a35") translate([0,0,z1+grip_length-5]) cylinder(r=15.8,h=5);
  for(z=[z1+12:8:z1+110]) color("#314b57") translate([0,0,z]) cylinder(r=15.4,h=1.2);
}
module housing() {
  // Hollow concept enclosure with rear access and sensor openings.
  color("#197c83") difference() {
    translate([0,0,z0]) rounded_box(55,43,housing_height,6);
    translate([0,0,z0+3]) rounded_box(49,37,housing_height-6,4);
    translate([-20,-24,z0+8]) cube([40,8,housing_height-16]);
    for (s=[[sensor_yaw,23],[0,55],[-sensor_yaw,87]])
      translate([0,23,z0+s[1]]) rotate([0,0,s[0]])
        translate([-21.5,-12,-9]) cube([43,30,18]);
    translate([0,0,z0-1]) cylinder(r=6.5,h=housing_height+2);
  }
}
module electronics() {
  // Illustrative envelopes, not verified component footprints.
  color("#317a51") translate([-12,-17,z0+14]) cube([24,5,65]);
  color("#d2a15d") translate([-12,-10,z0+10]) cube([24,9,55]);
  color("#b9c5cd") translate([13,0,z1+62]) rotate([0,90,0]) cylinder(r=5,h=3);
}
module controls() {
  color("#ad3936") translate([14,0,z1+105]) rotate([0,90,0]) cylinder(r=4,h=2);
  color("#243945") translate([22,-5,z0+52]) cube([6,10,7]);
}
module shaft() {
  color("#e5e9e8") translate([0,0,13]) cylinder(r=6,h=shaft_length-13);
  color("#d75e38") translate([0,0,65]) cylinder(r=6.15,h=110);
  color("#34444c") cylinder(r1=8,r2=6,h=15);
  color("#394e58") translate([0,0,z0-18]) cylinder(r=8,h=18);
}
if(view=="assembly") { shaft(); housing(); grip(); controls(); }
if(view=="cutaway") {
  shaft();
  %translate([0,0,z0]) rounded_box(55,43,housing_height,6);
  %translate([0,0,z1]) cylinder(r=15,h=grip_length);
  electronics(); controls();
}
if(view=="assembly" || view=="cutaway") {
  sensor(sensor_yaw,z0+23); sensor(0,z0+55); sensor(-sensor_yaw,z0+87);
}
if(view=="grip") { translate([0,0,-z1]) grip(); }
if(view=="housing") { translate([0,0,-z0]) housing(); }
