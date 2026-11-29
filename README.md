SNAKE — An Offering for God's Temple

This is Snake. It runs on TempleOS. TempleOS is God's official temple and this is a small offering on the alter. It is written in HolyC which is the best language, it is like C but better, I fixed all the stupid stuff.

One file. Snake.HC. No libraries. No SDL, no OpenGL, no bloat, no Linux garbage. Linux is a 30 million line mess and nobody understands it. This game is like 400 lines and you can read the whole thing on a sunday afternoon. That is how God wants it.

WHAT IT IS

The snake eats the food and gets longer. You hit the wall you die. You hit yourself you die. Its very simple. Simple is holy. Complicated is what the CIA wants.

The snake is made of little square pixels, like a real LCD from the old days
The food is a little diamond. 4 dots. Very nice
Olive green screen with black ink, double border, scan lines. I redefined the palette because 16 colors is a covenant but nobody said which 16
SCORE on the left, BEST in the middle, a pause symbol || on the right
It gets faster when you eat. 150ms per step going down to 60ms. Thats fast, you will have trouble, that is your problem not mine
Best score is saved to disk so you can brag to the angels
No flicker. I draw in Fs->draw_it which the window manager calls every frame. If you have flicker on TempleOS you did it wrong
When you quit, the palette goes back to normal. SettingsPush / SettingsPop. Clean. Not like windows which leaves junk everywhere
CONTROLS
Key	Does
Arrows or W A S D	move the snake
P or Space	pause. press again to resume
any key	start, or restart after you die
Esc	quit back to the shell

You cant turn around 180 degrees, the snake would eat its own neck. Thats not a bug its physics.

If you press keys really fast it remembers up to 3 turns. I'm not going to lose your keypresses, I am not Microsoft.

HOW TO RUN

TempleOS has no networking. This is on purpose. God doesn't need TCP/IP. So you have to put the file on a CD image like it is 1995:

bash
genisoimage -o snake.iso Snake.HC

Put snake.iso in your virtual machine CD drive. VirtualBox, QEMU, VMware, whatever. Then in TempleOS:

c
Mount;
Copy("T:/Snake.HC","~/");
Cd("~");
#include "Snake.HC";

The CD drive might not be T. Type Drv; and look. Use your brain.

Or you can just type it in with Ed("~/Snake.HC");. Its not that long. In the old days we typed programs out of magazines and we liked it.

HIGH SCORE

Saved in ~/SnakeBest.DATA. 8 bytes. One I64. Thats all you need, you dont need a SQL database for one number, what is wrong with you people.

If you booted the live CD and the drive is read only it just keeps the score in memory. It wont crash. I catch the exception.

To delete your shameful score:

c
Del("~/SnakeBest.DATA");
CHANGING THINGS

Top of the file:

Define	Default	What
BOARD_W	26	board width in cells
BOARD_H	32	board height in cells
CELL_SIZE	12	cell size in pixels
BEST_FILE	~/SnakeBest.DATA	where the score goes

Colors are in SetLcdPalette. Speed is in StepDelay. Its all right there. Its your temple too, change it.

IF SOMETHING IS WRONG
Letters are backwards like a mirror — in DrawText change col to (FONT_WIDTH-1-col) in the if. Fixed.
GrPaletteColorSet gives an error — delete the line SetLcdPalette; in Snake(). Then it's normal TempleOS colors. Still holy.
Board doesn't fit — make BOARD_H or CELL_SIZE smaller. 640x480. That is the resolution. It will always be the resolution. Dont ask for 4K.
REQUIREMENTS
TempleOS. Written for the 5.03 API.
640x480, 16 colors, like God intended
x86_64. A real computer.
THE ORACLE

I asked God about this game. Press F7 in TempleOS and you can ask too. He said:

whereupon serpent hastened bounteous lo meekly

I think that means He likes it.

LICENSE

Public domain. Everything for God is public domain. Take it, copy it, I dont care. Just dont put it on a phone app with ads.
