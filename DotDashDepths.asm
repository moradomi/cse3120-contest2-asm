; DotDashDepths.asm - Morse code submarine game (Irvine32)
INCLUDE Irvine32.inc

.data
oldColor    DWORD ?
cursorInfo  CONSOLE_CURSOR_INFO <25, 0>

.code
main PROC
    call GetTextColor
    movzx eax, al
    mov  oldColor, eax
    mov  eax, lightCyan + (blue * 16)
    call SetTextColor
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    INVOKE SetConsoleCursorInfo, eax, ADDR cursorInfo
Quit:
    mov  cursorInfo.bVisible, 1
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    INVOKE SetConsoleCursorInfo, eax, ADDR cursorInfo
    mov  eax, oldColor
    call SetTextColor
    call Clrscr
    exit
main ENDP

END main
