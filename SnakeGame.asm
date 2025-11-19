;==============================================================
;              SNAKE GAME (MASM + Irvine32)
;              With Menu and Color Selection
;==============================================================
INCLUDE Irvine32.inc

;==============================================================
;                    CONSTANTS & DATA
;==============================================================
.data
BOARD_WIDTH        = 40
BOARD_HEIGHT       = 20
MAX_SNAKE_LENGTH   = 800

; Snake data
snakeX             BYTE MAX_SNAKE_LENGTH DUP(?)
snakeY             BYTE MAX_SNAKE_LENGTH DUP(?)
snakeLength        DWORD 3
direction          BYTE 1          ; 0=Up, 1=Right, 2=Down, 3=Left

; Snake colors (stored in memory)
snakeHeadColor     BYTE 0Eh        ; Yellow
snakeBodyColor     BYTE 0Ah        ; Green

; Food
foodX              BYTE 15
foodY              BYTE 10

; Game state
gameOver           BYTE 0
score              DWORD 0

; Menu messages
msgTitle           BYTE "========================================",0
msgGameTitle       BYTE "         SNAKE GAME - MASM",0
msgDivider         BYTE "========================================",0
msgMenu1           BYTE "         1. Play Game",0
msgMenu2           BYTE "         2. Select Snake Color",0
msgMenu3           BYTE "         3. Exit",0
msgChoice          BYTE "         Enter your choice (1-3): ",0

; Color selection messages
msgColorTitle      BYTE "===== SELECT SNAKE COLOR =====",0
msgColorHead       BYTE "Select Head Color:",0
msgColorBody       BYTE "Select Body Color:",0
msgColor1          BYTE "  1. Yellow",0
msgColor2          BYTE "  2. Green",0
msgColor3          BYTE "  3. Cyan",0
msgColor4          BYTE "  4. Red",0
msgColor5          BYTE "  5. Magenta",0
msgColor6          BYTE "  6. Blue",0
msgColor7          BYTE "  7. White",0
msgColorChoice     BYTE "Enter choice (1-7): ",0
msgColorSaved      BYTE "Colors saved! Press any key...",0

; Game messages
msgWelcome         BYTE "=== SNAKE GAME ===",0
msgControls        BYTE "Use Arrow Keys to move. Press ESC to quit.",0
msgScore           BYTE "Score: ",0
msgLength          BYTE " Length: ",0
msgGameOver        BYTE "GAME OVER! Final Score: ",0
msgPlayAgain       BYTE "Play again? (Y/N): ",0

; Characters
snakeHeadChar      BYTE 254,0      ; █
snakeBodyChar      BYTE 178,0      ; ▓
foodChar           BYTE 15,0       ; ☼
borderChar         BYTE 219,0      ; █
emptyChar          BYTE ' ',0

;==============================================================
;                     CODE SECTION
;==============================================================
.code
main PROC
    call Randomize

;==============================================================
;                     MAIN MENU
;==============================================================
MainMenu:
    call Clrscr
    mov eax, 0Fh
    call SetTextColor

    ; Display title
    mov dh, 3
    mov dl, 20
    call Gotoxy
    mov edx, OFFSET msgTitle
    call WriteString

    mov dh, 4
    mov dl, 20
    call Gotoxy
    mov eax, 0Eh
    call SetTextColor
    mov edx, OFFSET msgGameTitle
    call WriteString

    mov eax, 0Fh
    call SetTextColor
    mov dh, 5
    mov dl, 20
    call Gotoxy
    mov edx, OFFSET msgDivider
    call WriteString

    ; Display menu options
    mov dh, 8
    mov dl, 20
    call Gotoxy
    mov eax, 0Bh
    call SetTextColor
    mov edx, OFFSET msgMenu1
    call WriteString

    mov dh, 10
    mov dl, 20
    call Gotoxy
    mov edx, OFFSET msgMenu2
    call WriteString

    mov dh, 12
    mov dl, 20
    call Gotoxy
    mov edx, OFFSET msgMenu3
    call WriteString

    ; Get choice
    mov dh, 15
    mov dl, 20
    call Gotoxy
    mov eax, 0Fh
    call SetTextColor
    mov edx, OFFSET msgChoice
    call WriteString
    call ReadChar
    call WriteChar
    call Crlf

    cmp al, '1'
    je StartGame
    cmp al, '2'
    je ColorSelection
    cmp al, '3'
    je ExitGame
    jmp MainMenu

;==============================================================
;                   COLOR SELECTION
;==============================================================
ColorSelection:
    call Clrscr
    mov eax, 0Fh
    call SetTextColor

    ; Title
    mov dh, 2
    mov dl, 25
    call Gotoxy
    mov eax, 0Eh
    call SetTextColor
    mov edx, OFFSET msgColorTitle
    call WriteString

    ; Select head color
    mov dh, 5
    mov dl, 28
    call Gotoxy
    mov eax, 0Fh
    call SetTextColor
    mov edx, OFFSET msgColorHead
    call WriteString

    call DisplayColorOptions
    
    mov dh, 14
    mov dl, 28
    call Gotoxy
    mov edx, OFFSET msgColorChoice
    call WriteString
    call ReadChar
    call WriteChar
    
    call GetColorValue
    mov snakeHeadColor, al

    ; Select body color
    call Clrscr
    mov dh, 2
    mov dl, 25
    call Gotoxy
    mov eax, 0Eh
    call SetTextColor
    mov edx, OFFSET msgColorTitle
    call WriteString

    mov dh, 5
    mov dl, 28
    call Gotoxy
    mov eax, 0Fh
    call SetTextColor
    mov edx, OFFSET msgColorBody
    call WriteString

    call DisplayColorOptions

    mov dh, 14
    mov dl, 28
    call Gotoxy
    mov edx, OFFSET msgColorChoice
    call WriteString
    call ReadChar
    call WriteChar
    
    call GetColorValue
    mov snakeBodyColor, al

    ; Confirmation
    mov dh, 17
    mov dl, 25
    call Gotoxy
    mov eax, 0Ah
    call SetTextColor
    mov edx, OFFSET msgColorSaved
    call WriteString
    call ReadChar

    jmp MainMenu

DisplayColorOptions PROC
    push eax
    push edx

    mov dh, 7
    mov dl, 30
    call Gotoxy
    mov eax, 0Eh
    call SetTextColor
    mov edx, OFFSET msgColor1
    call WriteString

    mov dh, 8
    mov dl, 30
    call Gotoxy
    mov eax, 0Ah
    call SetTextColor
    mov edx, OFFSET msgColor2
    call WriteString

    mov dh, 9
    mov dl, 30
    call Gotoxy
    mov eax, 0Bh
    call SetTextColor
    mov edx, OFFSET msgColor3
    call WriteString

    mov dh, 10
    mov dl, 30
    call Gotoxy
    mov eax, 0Ch
    call SetTextColor
    mov edx, OFFSET msgColor4
    call WriteString

    mov dh, 11
    mov dl, 30
    call Gotoxy
    mov eax, 0Dh
    call SetTextColor
    mov edx, OFFSET msgColor5
    call WriteString

    mov dh, 12
    mov dl, 30
    call Gotoxy
    mov eax, 09h
    call SetTextColor
    mov edx, OFFSET msgColor6
    call WriteString

    mov dh, 13
    mov dl, 30
    call Gotoxy
    mov eax, 0Fh
    call SetTextColor
    mov edx, OFFSET msgColor7
    call WriteString

    pop edx
    pop eax
    ret
DisplayColorOptions ENDP

GetColorValue PROC
    ; Convert user input to color code
    cmp al, '1'
    je Color1
    cmp al, '2'
    je Color2
    cmp al, '3'
    je Color3
    cmp al, '4'
    je Color4
    cmp al, '5'
    je Color5
    cmp al, '6'
    je Color6
    cmp al, '7'
    je Color7
    ; Default to yellow
    mov al, 0Eh
    ret

Color1:
    mov al, 0Eh    ; Yellow
    ret
Color2:
    mov al, 0Ah    ; Green
    ret
Color3:
    mov al, 0Bh    ; Cyan
    ret
Color4:
    mov al, 0Ch    ; Red
    ret
Color5:
    mov al, 0Dh    ; Magenta
    ret
Color6:
    mov al, 09h    ; Blue
    ret
Color7:
    mov al, 0Fh    ; White
    ret
GetColorValue ENDP

;==============================================================
;                     START GAME
;==============================================================
StartGame:
    call InitGame
    call DrawBorder

GameLoop:
    call DrawSnake
    call DrawFood
    call ShowScore

    ; Delay (game speed)
    mov eax, 150
    call Delay

    ; Key handling
    call ReadKey
    jz NoKey

    cmp ah, 48h       ; Up arrow
    je MoveUp
    cmp ah, 50h       ; Down arrow
    je MoveDown
    cmp ah, 4Bh       ; Left arrow
    je MoveLeft
    cmp ah, 4Dh       ; Right arrow
    je MoveRight
    cmp al, 27        ; ESC
    je MainMenu
    jmp NoKey

MoveUp:
    cmp direction, 2
    jne SetUp
    jmp NoKey
SetUp:
    mov direction, 0
    jmp NoKey

MoveDown:
    cmp direction, 0
    jne SetDown
    jmp NoKey
SetDown:
    mov direction, 2
    jmp NoKey

MoveLeft:
    cmp direction, 1
    jne SetLeft
    jmp NoKey
SetLeft:
    mov direction, 3
    jmp NoKey

MoveRight:
    cmp direction, 3
    jne SetRight
    jmp NoKey
SetRight:
    mov direction, 1

NoKey:
    call MoveSnake
    call CheckCollision

    cmp gameOver, 1
    je GameOverScreen

    call CheckFood
    jmp GameLoop

;==============================================================
;                      GAME OVER SCREEN
;==============================================================
GameOverScreen:
    call Clrscr
    mov eax, 0Ch
    call SetTextColor

    mov dh, 10
    mov dl, 15
    call Gotoxy
    mov edx, OFFSET msgGameOver
    call WriteString

    mov eax, 0Eh
    call SetTextColor
    mov eax, score
    call WriteDec
    call Crlf
    call Crlf

    mov eax, 0Fh
    call SetTextColor

    mov dh, 12
    mov dl, 15
    call Gotoxy
    mov edx, OFFSET msgPlayAgain
    call WriteString
    call ReadChar
    call Crlf

    cmp al, 'Y'
    je StartGame
    cmp al, 'y'
    je StartGame
    jmp MainMenu

ExitGame:
    call Clrscr
    exit
main ENDP

;==============================================================
;                   INITIALIZATION
;==============================================================
InitGame PROC
    call Clrscr
    mov eax, 0Fh
    call SetTextColor

    ; Welcome message
    mov dh, 1
    mov dl, 10
    call Gotoxy
    mov edx, OFFSET msgWelcome
    call WriteString

    mov dh, 2
    mov dl, 5
    call Gotoxy
    mov edx, OFFSET msgControls
    call WriteString

    mov dh, 3
    mov dl, 15
    call Gotoxy
    mov edx, OFFSET msgScore
    call WriteString
    mov eax, 0
    call WriteDec

    mov eax, 1000
    call Delay
    call Clrscr

    ; Reset game state
    mov gameOver, 0
    mov score, 0
    mov snakeLength, 3
    mov direction, 1

    ; Snake start position (center)
    mov snakeX[0], BOARD_WIDTH / 2
    mov snakeY[0], BOARD_HEIGHT / 2
    mov snakeX[1], (BOARD_WIDTH / 2) - 1
    mov snakeY[1], BOARD_HEIGHT / 2
    mov snakeX[2], (BOARD_WIDTH / 2) - 2
    mov snakeY[2], BOARD_HEIGHT / 2

    call PlaceFood
    ret
InitGame ENDP

;==============================================================
;                   DRAW BORDER
;==============================================================
DrawBorder PROC
    push eax
    push edx

    mov eax, 0Bh
    call SetTextColor

    ; Top border
    mov dh, 0
    mov dl, 0
    call Gotoxy
    mov ecx, BOARD_WIDTH + 2
TopLoop:
    mov al, borderChar
    call WriteChar
    loop TopLoop

    ; Side borders
    mov ecx, BOARD_HEIGHT
    mov dh, 1
SideLoop:
    push ecx
    mov dl, 0
    call Gotoxy
    mov al, borderChar
    call WriteChar

    mov dl, BOARD_WIDTH + 1
    call Gotoxy
    mov al, borderChar
    call WriteChar
    inc dh
    pop ecx
    loop SideLoop

    ; Bottom border
    mov dh, BOARD_HEIGHT + 1
    mov dl, 0
    call Gotoxy
    mov ecx, BOARD_WIDTH + 2
BottomLoop:
    mov al, borderChar
    call WriteChar
    loop BottomLoop

    mov eax, 0Fh
    call SetTextColor
    pop edx
    pop eax
    ret
DrawBorder ENDP

;==============================================================
;                   DRAW SNAKE (with custom colors)
;==============================================================
DrawSnake PROC
    push eax
    push ecx
    push edx

    mov ecx, snakeLength
    mov esi, 0

DrawLoop:
    movzx eax, snakeX[esi]
    mov dl, al
    inc dl
    movzx eax, snakeY[esi]
    mov dh, al
    inc dh
    call Gotoxy

    cmp esi, 0
    je DrawHead

    movzx eax, snakeBodyColor
    call SetTextColor
    mov al, snakeBodyChar
    call WriteChar
    jmp Next

DrawHead:
    movzx eax, snakeHeadColor
    call SetTextColor
    mov al, snakeHeadChar
    call WriteChar

Next:
    inc esi
    loop DrawLoop

    mov eax, 0Fh
    call SetTextColor

    pop edx
    pop ecx
    pop eax
    ret
DrawSnake ENDP

;==============================================================
;                  DRAW FOOD
;==============================================================
DrawFood PROC
    push eax
    push edx

    movzx eax, foodX
    mov dl, al
    inc dl
    movzx eax, foodY
    mov dh, al
    inc dh
    call Gotoxy

    mov eax, 0Ch
    call SetTextColor
    mov al, foodChar
    call WriteChar
    mov eax, 0Fh
    call SetTextColor

    pop edx
    pop eax
    ret
DrawFood ENDP

;==============================================================
;                  MOVE SNAKE
;==============================================================
MoveSnake PROC
    push eax
    push ecx
    push esi

    ; Erase tail
    mov ecx, snakeLength
    dec ecx
    movzx esi, cl
    movzx eax, snakeX[esi]
    mov dl, al
    inc dl
    movzx eax, snakeY[esi]
    mov dh, al
    inc dh
    call Gotoxy
    mov al, ' '
    call WriteChar

    ; Move body
    mov ecx, snakeLength
    dec ecx
    movzx esi, cl

MoveBodyLoop:
    cmp esi, 0
    je MoveDone
    dec esi
    mov al, snakeX[esi]
    mov snakeX[esi + 1], al
    mov al, snakeY[esi]
    mov snakeY[esi + 1], al
    jmp MoveBodyLoop

MoveDone:
    movzx eax, direction
    cmp al, 0
    je MoveUpDir
    cmp al, 1
    je MoveRightDir
    cmp al, 2
    je MoveDownDir
    cmp al, 3
    je MoveLeftDir

MoveUpDir:
    dec snakeY[0]
    jmp EndMove
MoveRightDir:
    inc snakeX[0]
    jmp EndMove
MoveDownDir:
    inc snakeY[0]
    jmp EndMove
MoveLeftDir:
    dec snakeX[0]

EndMove:
    pop esi
    pop ecx
    pop eax
    ret
MoveSnake ENDP

;==============================================================
;                 COLLISION CHECK
;==============================================================
CheckCollision PROC
    push eax
    push ecx
    push esi

    ; Wall collision
    movzx eax, snakeX[0]
    cmp al, 0
    jl Collision
    cmp al, BOARD_WIDTH - 1
    jg Collision

    movzx eax, snakeY[0]
    cmp al, 0
    jl Collision
    cmp al, BOARD_HEIGHT - 1
    jg Collision

    ; Self collision
    mov ecx, snakeLength
    dec ecx
    mov esi, 1
CheckSelf:
    cmp esi, ecx
    ja NoCollision
    mov al, snakeX[0]
    cmp al, snakeX[esi]
    jne Skip
    mov al, snakeY[0]
    cmp al, snakeY[esi]
    je Collision
Skip:
    inc esi
    jmp CheckSelf

Collision:
    mov gameOver, 1

NoCollision:
    pop esi
    pop ecx
    pop eax
    ret
CheckCollision ENDP

;==============================================================
;                 FOOD CHECK & PLACE
;==============================================================
CheckFood PROC
    push eax
    mov al, snakeX[0]
    cmp al, foodX
    jne NoFood
    mov al, snakeY[0]
    cmp al, foodY
    jne NoFood

    inc snakeLength
    inc score
    call PlaceFood
NoFood:
    pop eax
    ret
CheckFood ENDP

PlaceFood PROC
    push eax
    push edx
PlaceAgain:
    mov eax, BOARD_WIDTH - 2
    call RandomRange
    inc al
    mov foodX, al
    mov eax, BOARD_HEIGHT - 2
    call RandomRange
    inc al
    mov foodY, al

    mov ecx, snakeLength
    mov esi, 0
CheckOnSnake:
    cmp esi, ecx
    jae Done
    mov al, foodX
    cmp al, snakeX[esi]
    jne NextCheck
    mov al, foodY
    cmp al, snakeY[esi]
    je PlaceAgain
NextCheck:
    inc esi
    jmp CheckOnSnake
Done:
    pop edx
    pop eax
    ret
PlaceFood ENDP

;==============================================================
;                   SCORE DISPLAY
;==============================================================
ShowScore PROC
    push eax
    push edx
    mov dh, BOARD_HEIGHT + 3
    mov dl, 0
    call Gotoxy
    mov eax, 0Eh
    call SetTextColor

    mov edx, OFFSET msgScore
    call WriteString
    mov eax, score
    call WriteDec

    mov edx, OFFSET msgLength
    call WriteString
    mov eax, snakeLength
    call WriteDec

    mov eax, 0Fh
    call SetTextColor
    pop edx
    pop eax
    ret
ShowScore ENDP

;==============================================================
END main