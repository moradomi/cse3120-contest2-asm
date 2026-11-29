INCLUDE Irvine32.inc

.data
titleMsg  BYTE "Dot Dash Depths", 0
startMsg  BYTE "Press any key to start. Press ENTER with no code to quit.", 0
sendMsg   BYTE "Send the code for: ", 0
letter    DWORD ?
inputBuf  BYTE 6 DUP(0)
hitMsg    BYTE "Hit!", 0
missMsg   BYTE "Miss!", 0
morseTable BYTE ".-",0,0,0, "-...",0, "-.-.",0, "-..",0,0, ".",0,0,0,0
           BYTE "..-.",0, "--.",0,0, "....",0, "..",0,0,0, ".---",0
           BYTE "-.-",0,0, ".-..",0, "--",0,0,0, "-.",0,0,0, "---",0,0
           BYTE ".--.",0, "--.-",0, ".-.",0,0, "...",0,0, "-",0,0,0,0
           BYTE "..-",0,0, "...-",0, ".--",0,0, "-..-",0, "-.--",0
           BYTE "--..",0

.code
main PROC
    call Clrscr
    mov  edx, OFFSET titleMsg
    call WriteString
    call Crlf
    mov  edx, OFFSET startMsg
    call WriteString
    call ReadChar
    call Crlf
    call Randomize
NextLetter:
    mov  edx, OFFSET sendMsg
    call WriteString
    mov  eax, 26
    call RandomRange
    mov  letter, eax
    add  al, 'A'
    call WriteChar
    call Crlf
    mov  edx, OFFSET inputBuf
    mov  ecx, SIZEOF inputBuf
    call ReadString
    cmp  eax, 0
    je   Quit
    mov  esi, letter
    imul esi, 5
    add  esi, OFFSET morseTable
    INVOKE Str_compare, ADDR inputBuf, esi
    jne  Miss
    mov  edx, OFFSET hitMsg
    jmp  Show
Miss:
    mov  edx, OFFSET missMsg
Show:
    call WriteString
    call Crlf
    jmp  NextLetter
Quit:
    exit
main ENDP

END main
