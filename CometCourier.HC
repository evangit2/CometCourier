// COMET COURIER / An original TempleOS 5.03 arcade game.
// At the TempleOS prompt: #include "CometCourier.HC"
// Then enter: CCPlay;
// LEFT/RIGHT switch lanes; ENTER launches or retries; Q exits.

#define CC_WAVES 9
#define CC_PERIOD 40
#define CC_DELAY 45

I64 cc_rock[CC_WAVES]={1,0,2,1,0,2,0,1,2};
I64 cc_crystal[CC_WAVES]={0,2,1,2,1,0,2,0,1};
I64 cc_tick,cc_lane,cc_ship,cc_hull,cc_cargo,cc_flash,cc_state,cc_clock;


I64 CCPick(Bool cond,I64 yes,I64 no)
{
  if(cond)return yes;
  return no;
}

U0 CCBox(CDC *dc,I64 x,I64 y,I64 w,I64 h,I64 color)
{
  dc->color=color;
  GrRect(dc,x,y,w,h);
}

U0 CCText(CDC *dc,I64 x,I64 y,I64 color,U8 *s)
{
  dc->color=color;
  GrPrint(dc,x,y,"%s",s);
}

U0 CCShip(CDC *dc,I64 x,I64 y)
{
  I64 j;
  for (j=0;j<22;j++)
    CCBox(dc,x-j,y+j,2*j+1,1,CCPick(j<9,WHITE,LTCYAN));
  CCBox(dc,x-4,y+9,9,9,BLUE);
  CCBox(dc,x-14,y+22,29,4,LTBLUE);
  CCBox(dc,x-3,y+26,7,4+cc_clock%11,YELLOW);
  CCBox(dc,x-1,y+28,3,3+cc_clock%7,LTRED);
}

U0 CCRock(CDC *dc,I64 x,I64 y,I64 r)
{
  I64 j,k;
  for(j=-r;j<=r;j++) {
    k=r-AbsI64(j)*2/5;
    CCBox(dc,x-k,y+j,2*k+1,1,CCPick(j<0,BROWN,DKGRAY));
  }
  CCBox(dc,x-r/3,y-r/2,r/2,4,LTRED);
  CCBox(dc,x+r/4,y+3,r/2,5,BLACK);
  CCBox(dc,x-r/2,y+5,5,4,BLACK);
}

U0 CCCrystal(CDC *dc,I64 x,I64 y)
{
  I64 j,k;
  for(j=-10;j<=10;j++) {
    k=10-AbsI64(j);
    CCBox(dc,x-k,y+j,2*k+1,1,CCPick(j<0,WHITE,LTCYAN));
  }
  CCBox(dc,x-1,y-3,3,7,YELLOW);
}

U0 CCDraw(CTask *task,CDC *dc)
{
  I64 i,x,y,j,progress;
  no_warn task;
  CCBox(dc,0,0,640,480,BLACK);
  CCBox(dc,20,12,600,35,BLUE);
  CCBox(dc,20,45,600,2,LTCYAN);
  CCText(dc,32,21,WHITE,"C O M E T   C O U R I E R");
  CCText(dc,433,21,LTCYAN,"HOLYC / TOS 5.03");
  CCBox(dc,25,58,406,352,DKGRAY);
  CCBox(dc,27,60,402,348,BLACK);
  for(i=0;i<86;i++) {
    x=31+(i*997)%392;
    y=63+(i*379+cc_clock*(1+i%3))%338;
    CCBox(dc,x,y,1+i%2,1,CCPick(i%7!=0,DKGRAY,LTGRAY));
  }
  for(i=0;i<4;i++)
    for(j=0;j<17;j++)
      CCBox(dc,43+i*120,64+(j*20+cc_clock*2)%337,1,5,BLUE);
  CCBox(dc,451,58,168,351,BLUE);
  CCBox(dc,455,62,160,343,BLACK);
  CCText(dc,467,74,LTCYAN,"FLIGHT COMPUTER");
  CCText(dc,467,111,LTGRAY,"HULL");
  for(i=0;i<3;i++) {
    CCBox(dc,467+i*40,133,32,10,CCPick(i<cc_hull,LTGREEN,DKGRAY));
  }
  CCText(dc,467,173,LTGRAY,"CARGO RECOVERED");
  dc->color=YELLOW;
  GrPrint(dc,467,195,"%02d / %02d",cc_cargo,CC_WAVES);
  CCText(dc,467,237,LTGRAY,"ROUTE");
  progress=cc_tick*126/(CC_DELAY+CC_WAVES*CC_PERIOD);
  if(progress>126)progress=126;
  CCBox(dc,467,259,126,9,DKGRAY);
  if(progress>0)CCBox(dc,467,259,progress,9,LTCYAN);
  CCText(dc,467,301,LTRED,"ROCK = DAMAGE");
  CCText(dc,467,324,LTCYAN,"GEM  = CARGO");
  CCText(dc,467,370,LTGRAY,"Q  QUIT");
  CCText(dc,27,425,LTGRAY,"LEFT / RIGHT  SWITCH LANES      ENTER  LAUNCH / REPLAY");
  for(i=0;i<CC_WAVES;i++) {
    y=365+(cc_tick-(CC_DELAY+i*CC_PERIOD))*5;
    if(y>75 && y<388) {
      CCRock(dc,103+120*cc_rock[i],y,17+i%3*3);
      CCCrystal(dc,103+120*cc_crystal[i],y);
    }
  }
  if(!cc_flash || (cc_flash%6)<3)
    CCShip(dc,cc_ship,349);
  if(cc_state!=1) {
    CCBox(dc,45,143,365,145,BLUE);
    CCBox(dc,48,146,359,139,BLACK);
    if(!cc_state) {
      CCText(dc,62,161,LTCYAN,"ASTEROID BELT // COURIER-01");
      CCText(dc,62,194,WHITE,"Dodge rocks. Recover crystals.");
      CCText(dc,62,217,LTGRAY,"Make it through with any hull left.");
      CCText(dc,62,252,YELLOW,"PRESS ENTER TO LAUNCH");
    } else {
      if(cc_state==2)CCText(dc,62,163,LTGREEN,"ROUTE COMPLETE");
      else CCText(dc,62,163,LTRED,"HULL LOST");
      dc->color=WHITE;
      GrPrint(dc,62,198,"Crystals recovered: %d  Hull: %d",cc_cargo,cc_hull);
      CCText(dc,62,250,YELLOW,"ENTER TO FLY AGAIN");
    }
  }
}

U0 CCReset()
{
  cc_tick=0; cc_lane=1; cc_ship=223; cc_hull=3;
  cc_cargo=0; cc_flash=0;
}

U0 CCPlay()
{
  I64 l,r,e,pr_l=0,pr_r=0,pr_e=1,target,w,sc_enter;
  SettingsPush;
  try {
    Fs->win_inhibit=WIG_TASK_DFT-WIF_SELF_FOCUS-WIF_SELF_GRAB_SCROLL-WIF_FOCUS_TASK_MENU;
    AutoComplete;
    WinBorder;
    WinMax;
    DocCursor;
    DocClear;
    CCReset;
    cc_clock=0; cc_state=0;
    sc_enter=SC_ENTER;
    Fs->draw_it=&CCDraw;
    while(TRUE) {
      if(cc_clock>25 && Bt(kbd.down_bitmap,0x10))break;
      l=Bt(kbd.down_bitmap,SC_CURSOR_LEFT);
      r=Bt(kbd.down_bitmap,SC_CURSOR_RIGHT);
      e=Bt(kbd.down_bitmap,sc_enter);
      if(e && !pr_e && cc_state!=1) {
        CCReset;
        cc_state=1;
      }
      if(cc_state==1) {
        if(l && !pr_l && cc_lane>0)cc_lane--;
        if(r && !pr_r && cc_lane<2)cc_lane++;
        target=103+120*cc_lane;
        cc_ship+=(target-cc_ship)/3;
        if(AbsI64(target-cc_ship)<3)cc_ship=target;
        if(cc_flash)cc_flash--;
        if(cc_tick>=CC_DELAY && !((cc_tick-CC_DELAY)%CC_PERIOD)) {
          w=(cc_tick-CC_DELAY)/CC_PERIOD;
          if(w<CC_WAVES) {
            if(AbsI64(cc_ship-(103+cc_rock[w]*120))<28) {
              cc_hull--; cc_flash=20;
              if(!cc_hull)cc_state=3;
            }
            if(AbsI64(cc_ship-(103+cc_crystal[w]*120))<24)cc_cargo++;
          }
        }
        cc_tick++;
        if(cc_tick>=CC_DELAY+CC_WAVES*CC_PERIOD && cc_hull)cc_state=2;
      }
      pr_l=l;pr_r=r;pr_e=e;cc_clock++;
      Sleep(34);
    }
    Fs->draw_it=NULL;
  } catch
    PutExcept;
  SettingsPop;
}

