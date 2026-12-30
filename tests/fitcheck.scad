// Expected empty intersections refer to idealized component envelopes only.
include <../StrideGuard_v1.scad>
check="housing_core";

if(check=="housing_core") intersection(){housing(); core_electronics();}
if(check=="shaft_core") intersection(){
  translate([0,0,-shaft_len+18]) cylinder(d=shaft_d,h=shaft_len);
  core_electronics();
}
if(check=="grip_core") intersection(){
  translate([0,0,h]) grip_all();
  core_electronics();
}
if(check=="housing_shaft") intersection(){
  housing(); translate([0,0,-shaft_len+18]) cylinder(d=shaft_d,h=shaft_len);
}
if(check=="housing_grip") intersection(){housing(); translate([0,0,h]) grip_all(); translate([-100,-100,-100]) cube([200,200,h+100-0.01]);} // Exclude intended mating plane
if(check=="core_pairs") union(){
  for(i=[0:2],j=[i+1:3]) intersection(){core_component(i); core_component(j);}
}
if(check=="grip_motor_sos") union(){
  intersection(){grip_all(); translate([0,14,48]) yc(6,3);}
  intersection(){grip_all(); translate([8,0,112]) xc(4,5);}
}
if(check=="carrier_sensors") union(){
  for(a=[-20,0,20]) intersection(){carrier(a); sensor_mock(a,0);}
}
if(check=="control") intersection(){cube(2); translate([1,1,1]) cube(2);}



