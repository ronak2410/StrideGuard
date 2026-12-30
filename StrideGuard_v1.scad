// StrideGuard V1 | student prototype, dimensions in mm
// +Y is forward, +Z is up. Purchased components are illustrative envelopes.
part = "assembly"; // [assembly,cutaway,exploded,housing,lid,carrier_left,carrier_center,carrier_right,grip_front,grip_back]
$fn = 48;
w=72; d=54; h=150; wall=3; R=d/2;
shaft_d=12; shaft_len=838; grip_h=130;
eps=0.1;

module rounded_xy(a,b,r){
  offset(r=r) offset(delta=-r) square([a,b],center=true);
}
module shell_shape(){
  linear_extrude(height=h) rounded_xy(w,d,5);
}
module yc(r,l){ rotate([-90,0,0]) cylinder(r=r,h=l); }
module xc(r,l){ rotate([0,90,0]) cylinder(r=r,h=l); }
module housing(){
  difference(){
    union(){
      difference(){
        shell_shape();
        // rear opening and internal cavity
        translate([-w/2+wall,-R-1,wall])
          cube([w-2*wall,d-wall+1,h-2*wall]);
        // shaft socket and grip stem socket
        translate([0,0,-eps]) cylinder(d=shaft_d+0.6,h=18+eps);
        translate([0,0,h-18]) cylinder(r=9.3,h=18+eps);
        // cable opening through top
        translate([0,0,h-21]) cylinder(r=3,h=22);
        // front cable ports and cradle screw pilots
        for(z=[25,75,125]){
          translate([0,R-wall-1,z]) yc(4,wall+2);
          for(x=[-17,17]) translate([x,R-wall-1,z-14]) yc(1.3,wall+2);
        }
        // side mode switch slot, opposite SOS LED
        translate([w/2-wall-1,-5,72]) cube([wall+2,10,5]);
        translate([-w/2-1,-1.7,75]) xc(1.7,wall+2);
      }
      // Rear lid screw bosses join the side walls
      for(x=[-30,30],z=[8,142])
        translate([x,-R,z]) yc(3.5,d-wall-0.2);
    }
    for(x=[-30,30],z=[8,142])
      translate([x,-R-0.2,z]) yc(1.3,9);
  }
}
module lid(){
  difference(){
    translate([0,-R-3,0]) cube([w,3,h],center=false);
    // replaced by centered outline below in lid_center
  }
}
module lid_center(){
  difference(){
    translate([-w/2,-R-3,0]) cube([w,3,h]);
    for(x=[-30,30],z=[8,142])
      translate([x,-R-3-eps,z]) yc(1.8,3+2*eps);
    for(x=[-10:5:10],z=[132:4:140])
      translate([x,-R-3-eps,z]) yc(0.9,3+2*eps);
  }
}
module slab(y0,y1,ww,hh){
  translate([-ww/2,y0,-hh/2]) cube([ww,y1-y0,hh]);
}
module carrier(a){
  difference(){
    union(){
      hull(){
        slab(R-0.1,R+0.8,50,32);
        translate([0,R+12,0]) rotate([0,0,a]) slab(-5,-4,50,32);
      }
      translate([0,R+12,0]) rotate([0,0,a]){
        for(x=[-24,22]) translate([x,-5,-11]) cube([2,3,22]);
        for(z=[-12,10]) translate([-24,-5,z]) cube([48,3,2]);
      }
    }
    // Through cable passage and mounting holes
    translate([0,R-1,0]) yc(4,21);
    for(x=[-17,17]) translate([x,R-1,-14]) yc(1.5,22);
  }
}
module sensor_mock(a,z){
  translate([0,R+12,z]) rotate([0,0,a]){
    color("seagreen") translate([-22.5,-2,-10]) cube([45,2,20]);
    for(x=[-13,13]) color("silver") translate([x,0,0]) yc(8,9);
  }
}
module grip_form(){
  hull(){
    for(p=[[0,13.5,16],[12,15,18],[55,16,19],[100,15,18],[126,14,17],[129.8,12,15]])
      translate([0,0,p[0]]) scale([p[1],p[2],1]) cylinder(r=1,h=0.2);
  }
}
module grip_all(){
  difference(){
    union(){
      grip_form();
      translate([0,0,-18]) cylinder(r=9,h=19);
      translate([12,0,112]) xc(7,4.5);
    }
    // wire passage
    translate([0,0,-18-eps]) cylinder(r=3,h=132);
    // motor pocket against front wall, 12 mm coin with clearance
    translate([0,13.8,48]) yc(6.35,3.5); 
    translate([0,0,48]) yc(2,14); 
    translate([0,0,112]) xc(2,8);
    // recessed SOS button
    translate([6,0,112]) xc(4.35,15);
    translate([14.5,0,112]) xc(5.5,7);
    for(x=[-8,8],z=[16,84])
      translate([x,-22,z]) yc(1.5,44);
  }
}
module grip_half(front=true){
  intersection(){
    grip_all();
    if(front) translate([-25,0,-20]) cube([50,25,155]);
    else translate([-25,-25,-20]) cube([50,25,155]);
  }
}
module core_component(i){
  if(i==0) color("seagreen") translate([-14,-23,20]) cube([28,13,55]);
  if(i==1) color("goldenrod") translate([-15,-8,69]) cube([30,15,60]);
  if(i==2) color("royalblue") translate([20,-12,35]) cube([10,8,20]);
  if(i==3) color("dimgray") translate([23,-8,105]) yc(6,8);
}
module core_electronics(){
  for(i=[0:3]) core_component(i);
}
module electronics(){
  core_electronics();
  // Representative switch body and LED, not manufacturer footprints
  color("dimgray") translate([25,-7,70]) cube([7.5,14,8]);
  color("silver") translate([32.5,-3,72]) cube([5.5,6,4]);
  color("red") translate([-37,0,75]) xc(1.5,5);
}
module shaft_mock(){
  color("silver") translate([0,0,-shaft_len+18]) cylinder(d=shaft_d,h=shaft_len);
  color("dimgray") translate([0,0,-shaft_len+18]) cylinder(r=8,h=12);
}
module assembly(cut=false,explode=false){
  shaft_mock();
  color("teal") housing();
  if(!cut) color("slategray") translate([0,explode?-25:0,0]) lid_center();
  for(p=[[20,25],[0,75],[-20,125]]){
    translate([0,explode?22:0,p[1]]){
      color("orange") carrier(p[0]);
      sensor_mock(p[0],0);
    }
  }
  electronics();
  translate([0,0,h]){
    color("slategray") grip_half(false);
    if(!cut) color("slategray") translate([0,explode?28:0,0]) grip_half(true);
    {
      color("silver") translate([0,14,48]) yc(6,3);
      color("darkred") translate([8,0,112]) xc(4,5);
    }
  }
}
if(part=="assembly") assembly();
else if(part=="cutaway") assembly(true);
else if(part=="exploded") assembly(false,true);
else if(part=="housing") translate([0,0,R]) rotate([90,0,0]) housing();
else if(part=="lid") translate([0,0,R+3]) rotate([90,0,0]) lid_center();
else if(part=="carrier_left") translate([0,0,16]) rotate([90,0,0]) translate([0,-R,0]) carrier(20);
else if(part=="carrier_center") translate([0,0,16]) rotate([90,0,0]) translate([0,-R,0]) carrier(0);
else if(part=="carrier_right") translate([0,0,16]) rotate([90,0,0]) translate([0,-R,0]) carrier(-20);
else if(part=="grip_front") translate([0,0,22]) rotate([-90,0,0]) grip_half(true);
else if(part=="grip_back") translate([0,0,22]) rotate([90,0,0]) grip_half(false);







