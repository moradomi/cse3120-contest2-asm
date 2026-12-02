; DotDashDepths.asm - Morse code submarine game (Irvine32)
INCLUDE Irvine32.inc

FIELD_W     = 60
FIELD_H     = 13
FIELD_TOP   = 2
FRAME_MS    = 50
KEY_ESC     = 27
KEY_SPACE   = 32
KEY_ENTER   = 13
KEY_BACK    = 8
NUM_LANES   = 3
LANE_ROW    = 5
HIT_X       = 9
SPAWN_GAP   = 20
NUM_LETTERS = 26
CODE_LEN    = 5
MAX_SYMS    = 4
START_HULL  = 3
START_DELAY = 6
MIN_DELAY   = 2
SPEED_STEP  = 5
SCREEN_CLR  = lightCyan + (black * 16)
WATER_CLR   = lightCyan + (blue * 16)
SURF_CLR    = white + (cyan * 16)
SHALLOW_CLR = lightCyan + (cyan * 16)
DEEP_CLR    = lightBlue + (blue * 16)
BED_CLR     = yellow + (brown * 16)
WEED_CLR    = lightGreen + (blue * 16)
SHALLOW_END = 4
NUM_BUBBLES = 3
BUBBLE_DELAY = 4
DEEP_START  = 9
BORDER_CLR  = lightBlue + (black * 16)
HUD_CLR     = white + (black * 16)
SUB_CLR     = yellow + (blue * 16)
TORP_CLR    = lightRed + (blue * 16)
LETTER_CLR  = white + (blue * 16)
HIT_CLR     = lightGreen + (black * 16)
MISS_CLR    = yellow + (black * 16)
HELP_CLR    = lightGray + (black * 16)
TITLE_CLR   = yellow + (black * 16)
LOST_CLR    = lightRed + (black * 16)
CODE_CLR    = white + (black * 16)

.data
quitFlag    DWORD 0
oldColor    DWORD ?
cursorInfo  CONSOLE_CURSOR_INFO <25, 0>
torpX       SDWORD NUM_LANES DUP(?)
torpLetter  DWORD NUM_LANES DUP(?)
moveTimer   DWORD ?
bubbleX     DWORD NUM_BUBBLES DUP(?)
bubbleY     DWORD NUM_BUBBLES DUP(?)
bubbleTimer DWORD ?
moveDelay   DWORD ?
hull        DWORD ?
score       DWORD ?
bestScore   DWORD 0
symCount    DWORD ?
statusPtr   DWORD ?
statusClr   DWORD ?
codeBuf     BYTE CODE_LEN DUP(0)
hardMode    DWORD 0

morseTable  BYTE ".-",0,0,0,  "-...",0,  "-.-.",0,  "-..",0,0,  ".",0,0,0,0
            BYTE "..-.",0,  "--.",0,0,  "....",0,  "..",0,0,0,  ".---",0
            BYTE "-.-",0,0,  ".-..",0,  "--",0,0,0,  "-.",0,0,0,  "---",0,0
            BYTE ".--.",0,  "--.-",0,  ".-.",0,0,  "...",0,0,  "-",0,0,0,0
            BYTE "..-",0,0,  "...-",0,  ".--",0,0,  "-..-",0,  "-.--",0
            BYTE "--..",0

rowBuf      BYTE '|', FIELD_W DUP(' '), '|', 0
waveLine    BYTE '|', FIELD_W DUP('~'), '|', 0
weedLine    BYTE '|', 5 DUP(" )     (  ) "), '|', 0
seabedLine  BYTE '|', 5 DUP("  .    ,   ."), '|', 0
borderLine  BYTE '+', FIELD_W DUP('-'), '+', 0
subTop      BYTE "  __|__", 0
subMid      BYTE " (o o o)>", 0
subBot      BYTE "  \___/", 0
hullMsg     BYTE "Hull: ", 0
scoreMsg    BYTE "   Score: ", 0
bestMsg     BYTE "   Best: ", 0
codeMsg     BYTE "Sonar code: ", 0
blankMsg    BYTE "                ", 0
hitMsg      BYTE "   DIRECT HIT!  ", 0
missMsg     BYTE "   NO MATCH     ", 0
breachMsg   BYTE "   HULL BREACH! ", 0
chart1      BYTE "A .-   B -... C -.-. D -..  E .    F ..-. G --.  H .... I ..", 0
chart2      BYTE "J .--- K -.-  L .-.. M --   N -.   O ---  P .--. Q --.- R .-.", 0
chart3      BYTE "S ...  T -    U ..-  V ...- W .--  X -..- Y -.-- Z --..", 0
helpMsg     BYTE ". / J = dot   - / K = dash   SPACE = fire   BKSP = clear   ESC = quit", 0
hardHelpMsg BYTE "A-Z = fire at the torpedo with that letter   ESC = quit", 0
titleMsg    BYTE "D O T   D A S H   D E P T H S", 0
introMsg    BYTE "Key the Morse code of a torpedo's letter to sink it", 0
startMsg    BYTE "Press E for easy, H for hard, ESC to quit", 0
overMsg     BYTE "S U B   L O S T", 0
againMsg    BYTE "R = pick a mode    ESC = quit", 0

.code
main PROC
    call GetTextColor
    movzx eax, al
    mov  oldColor, eax
    mov  eax, SCREEN_CLR
    call SetTextColor
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    INVOKE SetConsoleCursorInfo, eax, ADDR cursorInfo
    call Randomize
TitleScreen:
    call ShowTitle
    cmp  quitFlag, 1
    je   Quit

NewGame:
    mov  eax, SCREEN_CLR
    call SetTextColor
    call Clrscr
    call ResetGame

GameLoop:
    call HandleInput
    cmp  quitFlag, 1
    je   Quit
    call UpdateTorps
    call UpdateBubbles
    call DrawFrame
    cmp  hull, 0
    je   GameOver
    mov  eax, FRAME_MS
    call Delay
    jmp  GameLoop

GameOver:
    call ShowGameOver
    cmp  quitFlag, 1
    jne  TitleScreen

Quit:
    mov  cursorInfo.bVisible, 1
    INVOKE GetStdHandle, STD_OUTPUT_HANDLE
    INVOKE SetConsoleCursorInfo, eax, ADDR cursorInfo
    mov  eax, oldColor
    call SetTextColor
    call Clrscr
    exit
main ENDP

ResetGame PROC USES eax ebx esi
    mov  moveTimer, 0
    mov  moveDelay, START_DELAY
    mov  hull, START_HULL
    mov  score, 0
    mov  statusPtr, OFFSET blankMsg
    mov  statusClr, SCREEN_CLR
    call ClearCode
    mov  esi, 0
    mov  ebx, 0
LaneLoop:
    call SpawnTorp
    add  torpX[esi], ebx
    add  ebx, SPAWN_GAP
    add  esi, TYPE torpX
    cmp  esi, SIZEOF torpX
    jl   LaneLoop
    mov  bubbleTimer, 0
    mov  esi, 0
BubbleLoop:
    call SpawnBubble
    mov  eax, esi
    shr  eax, 2
    sub  bubbleY[esi], eax
    add  esi, TYPE bubbleX
    cmp  esi, SIZEOF bubbleX
    jl   BubbleLoop
    ret
ResetGame ENDP

SpawnTorp PROC USES eax
    mov  eax, SPAWN_GAP
    call RandomRange
    add  eax, FIELD_W
    mov  torpX[esi], eax
    mov  eax, NUM_LETTERS
    call RandomRange
    mov  torpLetter[esi], eax
    ret
SpawnTorp ENDP

SpawnBubble PROC USES eax
    mov  eax, 3
    call RandomRange
    add  eax, 4
    mov  bubbleX[esi], eax
    mov  bubbleY[esi], LANE_ROW - 1
    ret
SpawnBubble ENDP

UpdateTorps PROC USES eax esi
    inc  moveTimer
    mov  eax, moveTimer
    cmp  eax, moveDelay
    jl   Done
    mov  moveTimer, 0
    mov  esi, 0
LaneLoop:
    dec  torpX[esi]
    cmp  torpX[esi], HIT_X
    jg   NextLane
    .IF hull > 0
        dec  hull
    .ENDIF
    mov  statusPtr, OFFSET breachMsg
    mov  statusClr, LOST_CLR
    call SpawnTorp
NextLane:
    add  esi, TYPE torpX
    cmp  esi, SIZEOF torpX
    jl   LaneLoop
Done:
    ret
UpdateTorps ENDP

UpdateBubbles PROC USES esi
    inc  bubbleTimer
    cmp  bubbleTimer, BUBBLE_DELAY
    jl   Done
    mov  bubbleTimer, 0
    mov  esi, 0
BubbleLoop:
    dec  bubbleY[esi]
    cmp  bubbleY[esi], 1
    jge  NextBubble
    call SpawnBubble
NextBubble:
    add  esi, TYPE bubbleX
    cmp  esi, SIZEOF bubbleX
    jl   BubbleLoop
Done:
    ret
UpdateBubbles ENDP

HandleInput PROC USES eax
NextKey:
    call ReadKey
    jz   Done
    .IF al == KEY_ESC
        mov  quitFlag, 1
    .ELSEIF hardMode == 1
        call HardKey
    .ELSEIF al == '.'
        call AddSymbol
    .ELSEIF al == 'j'
        mov  al, '.'
        call AddSymbol
    .ELSEIF al == 'J'
        mov  al, '.'
        call AddSymbol
    .ELSEIF al == '-'
        call AddSymbol
    .ELSEIF al == 'k'
        mov  al, '-'
        call AddSymbol
    .ELSEIF al == 'K'
        mov  al, '-'
        call AddSymbol
    .ELSEIF al == KEY_SPACE
        call LookupCode
        call FireCode
    .ELSEIF al == KEY_ENTER
        call LookupCode
        call FireCode
    .ELSEIF al == KEY_BACK
        call ClearCode
    .ENDIF
    jmp  NextKey
Done:
    ret
HandleInput ENDP

HardKey PROC USES eax
    .IF al >= 'a' && al <= 'z'
        and  al, 11011111b
    .ENDIF
    .IF al >= 'A' && al <= 'Z'
        movzx eax, al
        sub  eax, 'A'
        call FireCode
    .ENDIF
    ret
HardKey ENDP

AddSymbol PROC USES ebx
    mov  ebx, symCount
    cmp  ebx, MAX_SYMS
    jge  Full
    mov  codeBuf[ebx], al
    inc  symCount
Full:
    ret
AddSymbol ENDP

ClearCode PROC USES eax ecx edi
    mov  edi, OFFSET codeBuf
    mov  ecx, CODE_LEN
    mov  al, 0
    cld
    rep  stosb
    mov  symCount, 0
    ret
ClearCode ENDP

LookupCode PROC USES ecx esi edi
    mov  eax, 0
    mov  esi, OFFSET morseTable
NextEntry:
    push esi
    mov  edi, OFFSET codeBuf
    mov  ecx, CODE_LEN
    cld
    repe cmpsb
    pop  esi
    je   Found
    add  esi, CODE_LEN
    inc  eax
    cmp  eax, NUM_LETTERS
    jl   NextEntry
    mov  eax, -1
Found:
    ret
LookupCode ENDP

FireCode PROC USES eax ebx ecx esi
    mov  ebx, -1
    mov  ecx, FIELD_W
    mov  esi, 0
LaneLoop:
    cmp  torpLetter[esi], eax
    jne  NextLane
    cmp  torpX[esi], ecx
    jge  NextLane
    mov  ecx, torpX[esi]
    mov  ebx, esi
NextLane:
    add  esi, TYPE torpX
    cmp  esi, SIZEOF torpX
    jl   LaneLoop
    cmp  ebx, -1
    je   Miss
    mov  esi, ebx
    call SpawnTorp
    inc  score
    call SpeedUp
    mov  statusPtr, OFFSET hitMsg
    mov  statusClr, HIT_CLR
    jmp  Done
Miss:
    mov  statusPtr, OFFSET missMsg
    mov  statusClr, MISS_CLR
Done:
    call ClearCode
    ret
FireCode ENDP

SpeedUp PROC USES eax ebx edx
    mov  eax, score
    mov  edx, 0
    mov  ebx, SPEED_STEP
    div  ebx
    cmp  edx, 0
    jne  Done
    cmp  moveDelay, MIN_DELAY
    jle  Done
    dec  moveDelay
Done:
    ret
SpeedUp ENDP

RowColor PROC
    .IF ecx == 0
        mov  eax, SURF_CLR
    .ELSEIF ecx < SHALLOW_END
        mov  eax, SHALLOW_CLR
    .ELSEIF ecx < DEEP_START
        mov  eax, WATER_CLR
    .ELSEIF ecx == FIELD_H - 2
        mov  eax, WEED_CLR
    .ELSEIF ecx < FIELD_H - 1
        mov  eax, DEEP_CLR
    .ELSE
        mov  eax, BED_CLR
    .ENDIF
    ret
RowColor ENDP

DrawFrame PROC USES eax ecx edx
    mov  eax, HUD_CLR
    call SetTextColor
    mov  dh, 0
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET hullMsg
    call WriteString
    mov  eax, hull
    call WriteDec
    mov  edx, OFFSET scoreMsg
    call WriteString
    mov  eax, score
    call WriteDec
    mov  edx, OFFSET bestMsg
    call WriteString
    mov  eax, bestScore
    call WriteDec

    mov  eax, BORDER_CLR
    call SetTextColor
    mov  dh, FIELD_TOP - 1
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET borderLine
    call WriteString

    mov  ecx, 0
RowLoop:
    mov  dh, cl
    add  dh, FIELD_TOP
    mov  dl, 0
    call Gotoxy
    call RowColor
    call SetTextColor
    mov  edx, OFFSET rowBuf
    .IF ecx == 0
        mov  edx, OFFSET waveLine
    .ELSEIF ecx == FIELD_H - 2
        mov  edx, OFFSET weedLine
    .ELSEIF ecx == FIELD_H - 1
        mov  edx, OFFSET seabedLine
    .ENDIF
    call WriteString
    inc  ecx
    cmp  ecx, FIELD_H
    jl   RowLoop

    mov  eax, BORDER_CLR
    call SetTextColor
    mov  dh, FIELD_TOP + FIELD_H
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET borderLine
    call WriteString

    call DrawSub
    call DrawTorps
    call DrawBubbles
    call DrawStatus
    .IF hardMode == 0
        call DrawChart
    .ELSE
        call DrawHardHelp
    .ENDIF

    mov  dh, FIELD_TOP + FIELD_H + 8
    mov  dl, 0
    call Gotoxy
    ret
DrawFrame ENDP

DrawSub PROC USES eax edx
    mov  eax, SUB_CLR
    call SetTextColor
    mov  dh, FIELD_TOP + LANE_ROW
    mov  dl, 1
    call Gotoxy
    mov  edx, OFFSET subTop
    call WriteString
    mov  dh, FIELD_TOP + LANE_ROW + 1
    mov  dl, 1
    call Gotoxy
    mov  edx, OFFSET subMid
    call WriteString
    mov  dh, FIELD_TOP + LANE_ROW + 2
    mov  dl, 1
    call Gotoxy
    mov  edx, OFFSET subBot
    call WriteString
    ret
DrawSub ENDP

DrawTorps PROC USES eax ebx ecx edx esi
    mov  esi, 0
    mov  ecx, FIELD_W - 2
    .IF hardMode == 1
        mov  ecx, FIELD_W - 5
    .ENDIF
    mov  dh, FIELD_TOP + LANE_ROW
LaneLoop:
    mov  ebx, torpX[esi]
    .IF ebx < ecx
        mov  dl, bl
        inc  dl
        call Gotoxy
        mov  eax, TORP_CLR
        call SetTextColor
        mov  al, '<'
        call WriteChar
        mov  al, '='
        call WriteChar
        mov  eax, LETTER_CLR
        call SetTextColor
        mov  eax, torpLetter[esi]
        .IF hardMode == 1
            push edx
            mov  edx, eax
            imul edx, CODE_LEN
            add  edx, OFFSET morseTable
            call WriteString
            pop  edx
        .ELSE
            add  al, 'A'
            call WriteChar
        .ENDIF
    .ENDIF
    inc  dh
    add  esi, TYPE torpX
    cmp  esi, SIZEOF torpX
    jl   LaneLoop
    ret
DrawTorps ENDP

DrawBubbles PROC USES eax ecx edx esi
    mov  esi, 0
BubbleLoop:
    mov  ecx, bubbleY[esi]
    mov  edx, bubbleX[esi]
    mov  dh, cl
    add  dh, FIELD_TOP
    call Gotoxy
    call RowColor
    or   eax, white
    call SetTextColor
    mov  al, 'o'
    call WriteChar
    add  esi, TYPE bubbleX
    cmp  esi, SIZEOF bubbleX
    jl   BubbleLoop
    ret
DrawBubbles ENDP

DrawStatus PROC USES eax ebx edx
    mov  eax, SCREEN_CLR
    call SetTextColor
    mov  dh, FIELD_TOP + FIELD_H + 1
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET codeMsg
    call WriteString
    mov  eax, CODE_CLR
    call SetTextColor
    mov  ebx, 0
SymLoop:
    mov  al, codeBuf[ebx]
    .IF al == 0
        mov  al, ' '
    .ENDIF
    call WriteChar
    inc  ebx
    cmp  ebx, MAX_SYMS
    jl   SymLoop
    mov  eax, statusClr
    call SetTextColor
    mov  edx, statusPtr
    call WriteString
    ret
DrawStatus ENDP

DrawChart PROC USES eax edx
    mov  eax, SCREEN_CLR
    call SetTextColor
    mov  dh, FIELD_TOP + FIELD_H + 3
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET chart1
    call WriteString
    mov  dh, FIELD_TOP + FIELD_H + 4
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET chart2
    call WriteString
    mov  dh, FIELD_TOP + FIELD_H + 5
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET chart3
    call WriteString
    mov  dh, FIELD_TOP + FIELD_H + 7
    mov  dl, 0
    call Gotoxy
    mov  eax, HELP_CLR
    call SetTextColor
    mov  edx, OFFSET helpMsg
    call WriteString
    mov  eax, SCREEN_CLR
    call SetTextColor
    ret
DrawChart ENDP

DrawHardHelp PROC USES eax edx
    mov  dh, FIELD_TOP + FIELD_H + 7
    mov  dl, 0
    call Gotoxy
    mov  eax, HELP_CLR
    call SetTextColor
    mov  edx, OFFSET hardHelpMsg
    call WriteString
    ret
DrawHardHelp ENDP

WaitKey PROC USES ebx edx
Wait1:
    mov  eax, 10
    call Delay
    call ReadKey
    jz   Wait1
    ret
WaitKey ENDP

ShowTitle PROC USES eax edx
    call Clrscr
    mov  eax, SURF_CLR
    call SetTextColor
    mov  dh, FIELD_TOP
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET waveLine
    call WriteString
    mov  eax, BED_CLR
    call SetTextColor
    mov  dh, FIELD_TOP + FIELD_H - 1
    mov  dl, 0
    call Gotoxy
    mov  edx, OFFSET seabedLine
    call WriteString
    mov  dh, FIELD_TOP + 5
    mov  dl, 16
    call Gotoxy
    mov  eax, TITLE_CLR
    call SetTextColor
    mov  edx, OFFSET titleMsg
    call WriteString
    mov  eax, SCREEN_CLR
    call SetTextColor
    mov  dh, FIELD_TOP + 8
    mov  dl, 5
    call Gotoxy
    mov  edx, OFFSET introMsg
    call WriteString
    mov  dh, FIELD_TOP + 10
    mov  dl, 10
    call Gotoxy
    mov  edx, OFFSET startMsg
    call WriteString
    call DrawChart

KeyLoop:
    call WaitKey
    .IF al == 'e' || al == 'E'
        mov  hardMode, 0
        ret
    .ELSEIF al == 'h' || al == 'H'
        mov  hardMode, 1
        ret
    .ELSEIF al == KEY_ESC
        mov  quitFlag, 1
        ret
    .ENDIF
    jmp  KeyLoop
ShowTitle ENDP

ShowGameOver PROC USES eax edx
    mov  eax, score
    .IF eax > bestScore
        mov  bestScore, eax
    .ENDIF

    mov  dh, FIELD_TOP + 4
    mov  dl, 23
    call Gotoxy
    mov  eax, LOST_CLR
    call SetTextColor
    mov  edx, OFFSET overMsg
    call WriteString
    mov  eax, HUD_CLR
    call SetTextColor
    mov  dh, FIELD_TOP + 6
    mov  dl, 19
    call Gotoxy
    mov  edx, OFFSET scoreMsg
    call WriteString
    mov  eax, score
    call WriteDec
    mov  edx, OFFSET bestMsg
    call WriteString
    mov  eax, bestScore
    call WriteDec
    mov  dh, FIELD_TOP + 8
    mov  dl, 16
    call Gotoxy
    mov  edx, OFFSET againMsg
    call WriteString

    mov  eax, 600
    call Delay

KeyLoop:
    call WaitKey
    .IF al == 'r'
        ret
    .ELSEIF al == 'R'
        ret
    .ELSEIF al == KEY_ESC
        mov  quitFlag, 1
        ret
    .ENDIF
    jmp  KeyLoop
ShowGameOver ENDP

END main
