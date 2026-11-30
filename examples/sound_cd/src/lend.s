// Main CPU: lend 2M Word RAM to the Sub CPU and wait for it in Work RAM.
//
// The disc build's Main program runs in place in Word RAM, and its VBLANK
// handler is there too, so neither can run while the Sub CPU owns Word RAM.
// This code is in .data: the module's init (main/ipx_init.s) copies it to
// Work RAM with the variables, and it runs from there. Meanwhile VBLANK only
// raises INT2 on the Sub CPU, which paces its program and the CD-ROM access
// by it.
//
// The Z80 is held off the bus for as long as the Sub CPU has Word RAM. Pausing
// the music is not enough: a paused Echo still reads the envelope of every
// PSG channel that had a note on, each tick, and while the Sub CPU owns Word
// RAM those reads find no data (0xFF in MAME, where Echo then loops on the
// envelope's loop marker). Held off the bus, the Z80 reads nothing; the
// pause keeps the YM2612 and the PSG silent meanwhile.
//
// In the Mode 1 build the code runs from Work RAM as well (md_init.s
// copies .data), though there the Main program could stay in the cartridge.

#include <main/memmap.def.h>
#include <main/gate_arr.def.h>
#include <main/gate_arr.macro.s>
#include <main/z80.macro.s>

.section .data

.align 2
lend_frames:
  .word 0

// u16 lend_word_ram(u16 done)
// Hold the Z80 off the bus, give Word RAM to the Sub CPU and wait until
// COMSTAT2 reads `done` (the Sub CPU has given it back) and Word RAM is the
// Main CPU's again; then let the Z80 go. Returns the number of VBLANKs that
// came meanwhile. The bus is requested after the VBLANK handler is replaced:
// the program's handler requests and releases it to read the pad.
  .global lend_word_ram
lend_word_ram:
  move.w   6(sp), d1                     // done (an int-sized argument)
  move.l   (EXVEC_LEVEL6), -(sp)         // the program's VBLANK handler
  clr.w    lend_frames
  move.l   #lend_vblank, (EXVEC_LEVEL6)
  Z80_REQUEST_BUS
  GA_MAIN_GRANT_2M
0:cmp.w    (GA_MAIN_REG_COMSTAT2), d1
  bne      0b
  GA_MAIN_WAIT_2M
  Z80_RELEASE_BUS
  move.l   (sp)+, (EXVEC_LEVEL6)
  move.w   lend_frames, d0
  rts

lend_vblank:
  move.b   #1, (GA_MAIN_REG_INT2)
  addq.w   #1, lend_frames
  rte
