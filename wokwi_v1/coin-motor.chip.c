// Virtual illustration of a coin vibration motor. No physical vibration is simulated.
#include "wokwi-api.h"
#include <stdint.h>

typedef struct { buffer_t fb; pin_t input; } motor_t;
static motor_t motor;
static uint8_t frame[72][96][4];

static void paint_motor(motor_t *m, uint32_t active) {
  for (int y=0;y<72;y++) for (int x=0;x<96;x++) {
    uint8_t r=34,g=37,b=42;
    int cx=48+(active?2:0), cy=30;
    int dx=x-cx, dy=y-cy, d=dx*dx+dy*dy;
    // Two leads emerging below the metal coin.
    if(y>=49 && y<70 && x>=43 && x<=46){r=205;g=52;b=46;}
    if(y>=49 && y<70 && x>=50 && x<=53){r=12;g=15;b=20;}
    if(d<=23*23){
      int shade=190-(x-cx)*2-(y-cy)*2;
      if(shade<80) shade=80; if(shade>235) shade=235;
      r=g=b=(uint8_t)shade;
      if(d>=21*21){r=g=b=95;}
      if(d>=18*18 && d<19*19){r=g=b=145;}
      if(d<3*3){r=g=b=105;}
    }
    // Amber marks indicate an active vibration command.
    if(active && ((x>=15 && x<=18)||(x>=77 && x<=80)) && y>=20 && y<=40 && ((y/4)%2==0)){r=255;g=180;b=45;}
    frame[y][x][0]=r;frame[y][x][1]=g;frame[y][x][2]=b;frame[y][x][3]=255;
  }
  buffer_write(m->fb,0,frame,sizeof(frame));
}
static void changed(void *data,pin_t pin,uint32_t value){paint_motor((motor_t *)data,value);}
void chip_init(void){
  uint32_t width,height;
  motor.fb=framebuffer_init(&width,&height);
  motor.input=pin_init("IN",INPUT_PULLDOWN);
  pin_init("VCC",INPUT); pin_init("GND",INPUT);
  paint_motor(&motor,pin_read(motor.input));
  static const pin_watch_config_t watch={.edge=BOTH,.pin_change=changed,.user_data=&motor};
  pin_watch(motor.input,&watch);
}
