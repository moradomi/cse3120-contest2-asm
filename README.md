# Dot Dash Depths

A submarine console game in MASM assembly (Irvine32) built around Morse code.

## How to play

Torpedoes race toward your submarine in three lanes, and each one carries a letter.
Key that letter in Morse code and fire to sink it before it reaches your hull.
The reference chart below the field shows the code for every letter.
Every 5 hits the torpedoes speed up. After three hull breaches the sub is lost.

## Controls

- `.` or `J`: dot
- `-` or `K`: dash
- SPACE or ENTER: fire the keyed code
- BACKSPACE: clear the code
- ESC: quit
- R: dive again after the sub is lost

## Build

1. Install Visual Studio with the "Desktop development with C++" workload, which includes MASM.
2. Put the Irvine32 library in `C:\Irvine`, or edit the paths in `Project.vcxproj`.
3. Open `Project.sln` and select `Debug` and `Win32`.
4. Run Build > Build Solution, then Debug > Start Without Debugging.
