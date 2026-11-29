#define BOARD_W		26
#define BOARD_H		32
#define CELL_SIZE	12
#define FRAME		11
#define HEADER_H	36
#define MAX_LEN		(BOARD_W*BOARD_H)
#define QUEUE_MAX	3

#define GS_TITLE	0
#define GS_PLAY		1
#define GS_PAUSED	2
#define GS_OVER		3

#define BEST_FILE	"~/SnakeBest.DATA"

#define LCD_BG		LTGREEN
#define LCD_LINE	GREEN
#define LCD_INK		BLACK

#define PAT_HEAD	0x1EF
#define PAT_BODY_A	0x0F3
#define PAT_BODY_B	0x19E
#define PAT_FOOD	0x0AA

I64 snake_x[MAX_LEN],snake_y[MAX_LEN],snake_len;
I64 dir_x,dir_y;
I64 queue_dx[QUEUE_MAX],queue_dy[QUEUE_MAX],queue_len;
I64 food_x,food_y;
I64 score,best_score,prev_best,game_state;
F64 next_step_time,game_over_time;

U0 SetPaletteRGB(I64 slot,I64 r,I64 g,I64 b)
{
  CBGR48 bgr;
  MemSet(&bgr,0,sizeof(CBGR48));
  bgr.r=r*0x101;
  bgr.g=g*0x101;
  bgr.b=b*0x101;
  GrPaletteColorSet(slot,bgr);
}

U0 SetLcdPalette()
{
  SetPaletteRGB(LCD_BG,  170,182,68);
  SetPaletteRGB(LCD_LINE,156,168,60);
  SetPaletteRGB(LCD_INK,  28, 30,14);
}

U0 LoadBest()
{
  I64 size=0,*buf;
  best_score=0;
  if (FileFind(BEST_FILE)) {
    buf=FileRead(BEST_FILE,&size);
    if (buf && size==sizeof(I64))
      best_score=*buf;
    Free(buf);
  }
}

U0 SaveBest()
{
  try {
    FileWrite(BEST_FILE,&best_score,sizeof(I64));
  } catch {
    Fs->catch_except=TRUE;
  }
}

F64 StepDelay()
{
  F64 delay=0.15-score*0.004;
  if (delay<0.06)
    delay=0.06;
  return delay;
}

U0 PlaceFood()
{
  U8 taken[MAX_LEN];
  I64 i,free_cells,pick;

  MemSet(taken,0,MAX_LEN);
  for (i=0;i<snake_len;i++)
    taken[snake_y[i]*BOARD_W+snake_x[i]]=TRUE;

  free_cells=MAX_LEN-snake_len;
  if (free_cells<=0)
    return;

  pick=RandU32%free_cells;
  for (i=0;i<MAX_LEN;i++) {
    if (!taken[i]) {
      if (!pick) {
        food_x=i%BOARD_W;
        food_y=i/BOARD_W;
        return;
      }
      pick--;
    }
  }
}

U0 ResetGame()
{
  I64 i;
  snake_len=4;
  for (i=0;i<snake_len;i++) {
    snake_x[i]=BOARD_W/2-i;
    snake_y[i]=BOARD_H/2;
  }
  dir_x=1;
  dir_y=0;
  queue_len=0;
  score=0;
  PlaceFood;
}

U0 StartGame()
{
  ResetGame;
  prev_best=best_score;
  game_state=GS_PLAY;
  next_step_time=tS+StepDelay;
}

U0 QueueTurn(I64 dx,I64 dy)
{
  I64 last_dx=dir_x,last_dy=dir_y;

  if (queue_len) {
    last_dx=queue_dx[queue_len-1];
    last_dy=queue_dy[queue_len-1];
  }
  if (dx==last_dx && dy==last_dy)
    return;
  if (dx==-last_dx && dy==-last_dy)
    return;
  if (queue_len<QUEUE_MAX) {
    queue_dx[queue_len]=dx;
    queue_dy[queue_len]=dy;
    queue_len++;
  }
}

U0 EndGame()
{
  game_state=GS_OVER;
  game_over_time=tS;
  if (score>prev_best)
    SaveBest;
}

U0 StepGame()
{
  I64 i,nx,ny,limit;
  Bool grow;

  if (queue_len) {
    dir_x=queue_dx[0];
    dir_y=queue_dy[0];
    for (i=1;i<queue_len;i++) {
      queue_dx[i-1]=queue_dx[i];
      queue_dy[i-1]=queue_dy[i];
    }
    queue_len--;
  }

  nx=snake_x[0]+dir_x;
  ny=snake_y[0]+dir_y;

  if (nx<0 || nx>=BOARD_W || ny<0 || ny>=BOARD_H) {
    EndGame;
    return;
  }

  grow=(nx==food_x && ny==food_y);

  limit=snake_len;
  if (!grow)
    limit--;
  for (i=0;i<limit;i++) {
    if (snake_x[i]==nx && snake_y[i]==ny) {
      EndGame;
      return;
    }
  }

  if (grow)
    snake_len++;
  for (i=snake_len-1;i>0;i--) {
    snake_x[i]=snake_x[i-1];
    snake_y[i]=snake_y[i-1];
  }
  snake_x[0]=nx;
  snake_y[0]=ny;

  if (grow) {
    score++;
    if (score>best_score)
      best_score=score;
    if (snake_len==MAX_LEN)
      EndGame;
    else
      PlaceFood;
  }
}

I64 TextWidth(U8 *s,I64 scale)
{
  return StrLen(s)*FONT_WIDTH*scale;
}

U0 DrawText(CDC *dc,I64 x,I64 y,U8 *s,I64 scale)
{
  I64 i,row,col,w=scale+scale/2;
  U64 glyph;

  for (i=0;s[i];i++) {
    glyph=text.font[s[i]];
    for (row=0;row<FONT_HEIGHT;row++)
      for (col=0;col<FONT_WIDTH;col++)
        if ((glyph>>(row*FONT_WIDTH+col))&1)
          GrRect(dc,x+(i*FONT_WIDTH+col)*scale,y+row*scale,w,scale);
  }
}

U0 DrawCentered(CDC *dc,I64 cx,I64 y,U8 *s,I64 scale)
{
  DrawText(dc,cx-TextWidth(s,scale)/2,y,s,scale);
}

U0 DrawRing(CDC *dc,I64 x,I64 y,I64 w,I64 h,I64 t)
{
  GrRect(dc,x,y,w,t);
  GrRect(dc,x,y+h-t,w,t);
  GrRect(dc,x,y,t,h);
  GrRect(dc,x+w-t,y,t,h);
}

U0 DrawPanel(CDC *dc,I64 x,I64 y,I64 w,I64 h)
{
  dc->color=LCD_BG;
  GrRect(dc,x,y,w,h);
  dc->color=LCD_INK;
  DrawRing(dc,x,y,w,h,2);
}

U0 DrawCell(CDC *dc,I64 field_x,I64 field_y,I64 cx,I64 cy,I64 pattern)
{
  I64 r,c,px=field_x+cx*CELL_SIZE,py=field_y+cy*CELL_SIZE;

  for (r=0;r<3;r++)
    for (c=0;c<3;c++)
      if ((pattern>>(r*3+c))&1)
        GrRect(dc,px+c*4,py+r*4,3,3);
}

U0 DrawHeader(CDC *dc,I64 x,I64 y,I64 w)
{
  U8 buf[32];

  dc->color=LCD_INK;
  StrPrint(buf,"SCORE %d",score);
  DrawText(dc,x+2,y,buf,2);

  StrPrint(buf,"BEST %d",best_score);
  DrawCentered(dc,x+w/2,y,buf,2);

  GrRect(dc,x+w-14,y+1,4,14);
  GrRect(dc,x+w-6, y+1,4,14);
}

U0 DrawBoard(CDC *dc,I64 bx,I64 by,I64 w,I64 h)
{
  I64 i,y,pattern,field_x=bx+FRAME,field_y=by+FRAME;

  dc->color=LCD_INK;
  DrawRing(dc,bx,by,w,h,3);
  DrawRing(dc,bx+6,by+6,w-12,h-12,2);

  dc->color=LCD_LINE;
  for (y=by+8;y<by+h-8;y+=3)
    GrRect(dc,bx+8,y,w-16,1);

  if (game_state==GS_TITLE)
    return;

  dc->color=LCD_INK;
  DrawCell(dc,field_x,field_y,food_x,food_y,PAT_FOOD);
  for (i=snake_len-1;i>=0;i--) {
    if (!i)
      pattern=PAT_HEAD;
    else if ((snake_x[i]+snake_y[i])&1)
      pattern=PAT_BODY_A;
    else
      pattern=PAT_BODY_B;
    DrawCell(dc,field_x,field_y,snake_x[i],snake_y[i],pattern);
  }
}

U0 DrawOverlay(CDC *dc,I64 cx,I64 cy)
{
  U8 buf[32];
  Bool blink=ToI64(tS*2)&1;

  dc->color=LCD_INK;
  switch (game_state) {
    case GS_TITLE:
      DrawCentered(dc,cx,cy-56,"SNAKE",4);
      if (blink)
        DrawCentered(dc,cx,cy+8,"PRESS ANY KEY TO START",1);
      DrawCentered(dc,cx,cy+40,"ARROWS/WASD MOVE  P PAUSE  ESC QUIT",1);
      break;

    case GS_PAUSED:
      DrawPanel(dc,cx-80,cy-28,160,56);
      DrawCentered(dc,cx,cy-14,"PAUSED",2);
      DrawCentered(dc,cx,cy+8,"P TO RESUME",1);
      break;

    case GS_OVER:
      DrawPanel(dc,cx-124,cy-56,248,112);
      DrawCentered(dc,cx,cy-44,"GAME OVER",3);
      StrPrint(buf,"SCORE %d",score);
      DrawCentered(dc,cx,cy-8,buf,2);
      if (score>prev_best)
        DrawCentered(dc,cx,cy+14,"NEW BEST",1);
      if (blink)
        DrawCentered(dc,cx,cy+32,"PRESS ANY KEY TO RESTART",1);
      break;
  }
}

U0 DrawIt(CTask *task,CDC *dc)
{
  I64 w=BOARD_W*CELL_SIZE+2*FRAME,h=BOARD_H*CELL_SIZE+2*FRAME,bx,by;

  bx=(task->pix_width-w)/2;
  by=(task->pix_height-h-HEADER_H)/2+HEADER_H;

  dc->color=LCD_BG;
  GrRect(dc,0,0,task->pix_width,task->pix_height);

  DrawHeader(dc,bx,by-HEADER_H+10,w);
  DrawBoard(dc,bx,by,w,h);
  DrawOverlay(dc,bx+w/2,by+h/2);
}

U0 HandleKey(I64 ch,I64 sc)
{
  switch (game_state) {
    case GS_TITLE:
      StartGame;
      break;

    case GS_OVER:
      if (tS-game_over_time>0.5)
        StartGame;
      break;

    case GS_PAUSED:
      if (ch=='p' || ch=='P' || ch==' ' || ch=='\n') {
        game_state=GS_PLAY;
        next_step_time=tS+StepDelay;
      }
      break;

    case GS_PLAY:
      if (ch=='p' || ch=='P' || ch==' ') {
        game_state=GS_PAUSED;
        break;
      }
      switch (sc.u8[0]) {
        case SC_CURSOR_UP:    QueueTurn(0,-1); break;
        case SC_CURSOR_DOWN:  QueueTurn(0,1);  break;
        case SC_CURSOR_LEFT:  QueueTurn(-1,0); break;
        case SC_CURSOR_RIGHT: QueueTurn(1,0);  break;
      }
      switch (ToUpper(ch)) {
        case 'W': QueueTurn(0,-1); break;
        case 'S': QueueTurn(0,1);  break;
        case 'A': QueueTurn(-1,0); break;
        case 'D': QueueTurn(1,0);  break;
      }
      break;
  }
}

U0 Snake()
{
  I64 ch,sc;
  Bool running=TRUE;

  SettingsPush;
  AutoComplete;
  WinBorder;
  WinMax;
  DocCursor;
  SetLcdPalette;
  Fs->text_attr=LCD_BG<<4+LCD_INK;
  DocClear;

  LoadBest;
  ResetGame;
  game_state=GS_TITLE;
  Fs->draw_it=&DrawIt;

  try {
    while (running) {
      while (ScanKey(&ch,&sc)) {
        if (ch==CH_ESC || ch==CH_SHIFT_ESC) {
          running=FALSE;
          break;
        }
        HandleKey(ch,sc);
      }
      if (game_state==GS_PLAY && tS>=next_step_time) {
        StepGame;
        next_step_time=tS+StepDelay;
      }
      Sleep(5);
    }
  } catch
    PutExcept;

  Fs->draw_it=NULL;
  DocClear;
  SettingsPop;
}

Snake;
