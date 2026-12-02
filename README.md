# Dot Dash Depths

A submarine console game in MASM assembly (Irvine32) built around Morse code.

## How to play

Torpedoes race toward your submarine in three lanes, and each one carries a letter.
Key that letter in Morse code and fire to sink it before it reaches your hull.
The reference chart below the field shows the code for every letter.
Every 5 hits the torpedoes speed up. After three hull breaches the sub is lost.

## Modes

- Easy (E on the title screen): each torpedo shows its letter and you key the Morse code. The chart is shown.
- Hard (H on the title screen): each torpedo shows its Morse code and you type the letter. The chart is hidden.

## Controls

- `.` or `J`: dot (easy)
- `-` or `K`: dash (easy)
- SPACE or ENTER: fire the keyed code (easy)
- BACKSPACE: clear the code (easy)
- `A` to `Z`: fire at the torpedo with that letter (hard)
- ESC: quit
- R: go back to the title screen after the sub is lost

## Build

1. Install Visual Studio with the "Desktop development with C++" workload, which includes MASM.
2. Put the Irvine32 library in `C:\Irvine`, or edit the paths in `Project.vcxproj`.
3. Open `Project.sln` and select `Debug` and `Win32`.
4. Run Build > Build Solution, then Debug > Start Without Debugging.
