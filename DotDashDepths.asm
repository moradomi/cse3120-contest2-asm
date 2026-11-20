; DotDashDepths.asm - Morse code submarine game (Irvine32)
INCLUDE Irvine32.inc

FRAME_MS    = 50
KEY_ESC     = 27

.data
quitFlag    DWORD 0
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

GameLoop:
    call HandleInput
    cmp  quitFlag, 1
    je   Quit
    mov  eax, FRAME_MS
    call Delay
    jmp  GameLoop

Quit:
    mov  cursorInfo.bVisible, 1
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    INVOKE SetConsoleCursorInfo, eax, ADDR cursorInfo
    mov  eax, oldColor
    call SetTextColor
    call Clrscr
    exit
main ENDP
HandleInput PROC USES eax
NextKey:
    call ReadKey
    jz   Done
    .IF al == KEY_ESC
        mov  quitFlag, 1
    .ENDIF
    jmp  NextKey
Done:
    ret
HandleInput ENDP


END main
