INCLUDE Irvine32.inc

.data
titleMsg  BYTE "Dot Dash Depths", 0
startMsg  BYTE "Press any key to start", 0
sendMsg   BYTE "Send the code for: ", 0
letter    DWORD ?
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
    mov  edx, OFFSET sendMsg
    call WriteString
    mov  eax, 26
    call RandomRange
    mov  letter, eax
    add  al, 'A'
    call WriteChar
    call Crlf
    call WaitMsg
    exit
main ENDP

END main
