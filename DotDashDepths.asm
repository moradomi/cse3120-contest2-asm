; DotDashDepths.asm - Morse code submarine game (Irvine32)
INCLUDE Irvine32.inc

.data
oldColor    DWORD ?

.code
main PROC
    call GetTextColor
    movzx eax, al
    mov  oldColor, eax
    mov  eax, lightCyan + (blue * 16)
    call SetTextColor
Quit:
    mov  eax, oldColor
    call SetTextColor
    call Clrscr
    exit
main ENDP
END main
