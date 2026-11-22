INCLUDE Irvine32.inc

.data
titleMsg  BYTE "Dot Dash Depths", 0
startMsg  BYTE "Press any key to start", 0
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
    exit
main ENDP

END main
