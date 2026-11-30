// Definitions shared by the Main CPU and Sub CPU programs: commands, their
// parameters and the comm registers they use.
//
//   COMCMD0/COMSTAT0  a command from the Main CPU and its acknowledgment
//   COMCMD1           the command's parameter
//   COMCMD2           the buttons held on pad 1, every frame (active high)
//   COMSTAT2/COMCMD3  the Sub CPU borrowing Word RAM, and the acknowledgment
//   COMCMD4/COMSTAT4  sound commands from the Sub CPU (SOUND_COMM, sound.def.h)
//   COMSTAT1          the Sub CPU's state, for the Main CPU to show

#ifndef SHARED_H
#define SHARED_H

#define CMD_LOAD_FILE 1 // load file COMCMD1 into Word RAM and hand it over
#define CMD_START     2 // the Main CPU has Echo running: start playing

#define FILE_MAIN 0

// COMSTAT1: what the Sub CPU has the music doing
#define STATE_STOPPED 1
#define STATE_PLAYING 2
#define STATE_PAUSED  3

// Word RAM lent to the Sub CPU (button Up), as a program does to load data
// from the disc while music plays. The Sub CPU pauses the music, stops the
// effects and sets COMSTAT2 to LEND_REQUEST | count; the Main CPU gives it
// Word RAM and waits in Work RAM (lend.s). The Sub CPU writes a pattern,
// keeps Word RAM for LEND_FRAMES, gives it back and adds LEND_DONE; the Main
// CPU checks the pattern and echoes that word in COMCMD3; the Sub CPU clears
// COMSTAT2, the Main CPU then COMCMD3, and the Sub CPU resumes the music.
#define LEND_REQUEST 0x0100
#define LEND_DONE    0x8000
#define LEND_OFFSET  0x3C000 // where the pattern goes, past the Main module
#define LEND_WORDS   0x2000  // 16 KB
#define LEND_STEP    0x9E37  // pattern: word i = count + i * LEND_STEP
#define LEND_FRAMES  60      // about as long as a short disc load

// The Main CPU's tables for sound_set_tables
#define BGM_SONG   0
#define SFX_BEEP   0
#define SFX_CHIME  1

#endif
