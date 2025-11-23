INCLUDE c:\Users\mukht\.vscode\extensions\istareatscreens.masm-runner-0.9.1\native\irvine\Irvine32.inc

;==============================================================
;                    CONSTANTS & DATA
;==============================================================
.data
BOARD_WIDTH        = 40
BOARD_HEIGHT       = 20
MAX_SNAKE_LENGTH   = 800
BOARD_OFFSET_X  = 5
BOARD_OFFSET_Y  = 3


; --- Visual & color settings (dark theme)
borderTopChar      BYTE 205      ; ═
borderSideChar     BYTE 186      ; ║
cornerTL           BYTE 201      ; ╔
cornerTR           BYTE 187      ; ╗
cornerBL           BYTE 200      ; ╚
cornerBR           BYTE 188      ; ╝

borderColor        BYTE 08h      ; Gray
snakeHeadColor     BYTE 0Bh      ; Bright Cyan
snakeBodyColor     BYTE 03h      ; Cyan
foodColor          BYTE 0Dh      ; Magenta
textColor          BYTE 0Fh      ; White

; Characters (console-friendly equivalents)
snakeHeadChar      BYTE 254      ; solid block ~ ●
snakeBodyChar      BYTE 176      ; light shade ~ ○
foodChar           BYTE 15       ; star/sun ~ ★
emptyChar          BYTE ' '      ; single byte only

; Snake data
snakeX             BYTE MAX_SNAKE_LENGTH DUP(?)
snakeY             BYTE MAX_SNAKE_LENGTH DUP(?)
snakeLength        DWORD 3
direction          BYTE 1          ; 0=Up,1=Right,2=Down,3=Left

; Food position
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
msgColor1          BYTE "  1. Bright Cyan",0
msgColor2          BYTE "  2. Cyan",0
msgColor3          BYTE "  3. White",0
msgColor4          BYTE "  4. Red",0
msgColor5          BYTE "  5. Magenta",0
msgColor6          BYTE "  6. Blue",0
msgColor7          BYTE "  7. Gray",0
msgColorChoice     BYTE "Enter choice (1-7): ",0
msgColorSaved      BYTE "Colors saved! Press any key...",0

; Game messages
msgWelcome         BYTE "=== SNAKE GAME ===",0
msgControls        BYTE "Use Arrow Keys to move. Press ESC to quit.",0
msgScore           BYTE "Score: ",0
msgLength          BYTE " Length: ",0
msgGameOver        BYTE "GAME OVER! Final Score: ",0
msgPlayAgain       BYTE "Play again? (Y/N): ",0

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

    ; Title block (white)
    movzx eax, textColor
    call SetTextColor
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

    movzx eax, textColor
    call SetTextColor
    mov dh, 5
    mov dl, 20
    call Gotoxy
    mov edx, OFFSET msgDivider
    call WriteString

    ; Menu options
    movzx eax, textColor
    call SetTextColor
    mov dh, 8
    mov dl, 20
    call Gotoxy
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
    movzx eax, textColor
    call SetTextColor
    mov dh, 15
    mov dl, 20
    call Gotoxy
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

    movzx eax, textColor
    call SetTextColor
    mov dh, 2
    mov dl, 25
    call Gotoxy
    mov edx, OFFSET msgColorTitle
    call WriteString

    ; Select head color
    mov dh, 5
    mov dl, 28
    call Gotoxy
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
    call Crlf

    call GetColorValue
    mov snakeHeadColor, al

    ; Select body color
    call Clrscr
    movzx eax, textColor
    call SetTextColor
    mov dh, 2
    mov dl, 25
    call Gotoxy
    mov edx, OFFSET msgColorTitle
    call WriteString

    mov dh, 5
    mov dl, 28
    call Gotoxy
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
    call Crlf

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

    movzx eax, textColor
    call SetTextColor

    mov dh, 7
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET msgColor1
    call WriteString

    mov dh, 8
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET msgColor2
    call WriteString

    mov dh, 9
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET msgColor3
    call WriteString

    mov dh, 10
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET msgColor4
    call WriteString

    mov dh, 11
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET msgColor5
    call WriteString

    mov dh, 12
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET msgColor6
    call WriteString

    mov dh, 13
    mov dl, 30
    call Gotoxy
    mov edx, OFFSET msgColor7
    call WriteString

    pop edx
    pop eax
    ret
DisplayColorOptions ENDP

GetColorValue PROC
    ; Convert user input to color code (returns in AL)
    cmp al, '1'
    je GCV1
    cmp al, '2'
    je GCV2
    cmp al, '3'
    je GCV3
    cmp al, '4'
    je GCV4
    cmp al, '5'
    je GCV5
    cmp al, '6'
    je GCV6
    cmp al, '7'
    je GCV7
    ; Default to bright cyan
    mov al, 0Bh
    ret

GCV1:
    mov al, 0Bh    ; Bright Cyan
    ret
GCV2:
    mov al, 03h    ; Cyan
    ret
GCV3:
    mov al, 0Fh    ; White
    ret
GCV4:
    mov al, 0Ch    ; Red
    ret
GCV5:
    mov al, 0Dh    ; Magenta
    ret
GCV6:
    mov al, 09h    ; Blue
    ret
GCV7:
    mov al, 08h    ; Gray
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
    ; compare direction (byte) safely
    mov al, direction
    cmp al, 2
    je NoKeyDir
    mov direction, 0
NoKeyDir:
    jmp NoKey

MoveDown:
    mov al, direction
    cmp al, 0
    je NoKeyDir2
    mov direction, 2
NoKeyDir2:
    jmp NoKey

MoveLeft:
    mov al, direction
    cmp al, 1
    je NoKeyDir3
    mov direction, 3
NoKeyDir3:
    jmp NoKey

MoveRight:
    mov al, direction
    cmp al, 3
    je NoKeyDir4
    mov direction, 1
NoKeyDir4:
    ; fall through
    jmp NoKey

NoKey:
    call MoveSnake
    call CheckCollision

    ; check gameOver byte
    mov al, gameOver
    cmp al, 1
    je GameOverScreen

    call CheckFood
    jmp GameLoop

;==============================================================
;                      GAME OVER SCREEN
;==============================================================
GameOverScreen:
    call Clrscr

    ; Display "GAME OVER!" message
    mov al, 0Ch             ; Red text for Game Over
    call SetTextColor
    mov dh, 10
    mov dl, 15
    call Gotoxy
    mov edx, OFFSET msgGameOver
    call WriteString

    ; Display the score
    mov al, textColor       ; normal text color
    call SetTextColor
    mov eax, score
    call WriteDec
    call Crlf
    call Crlf

    ; Ask "Play again?"
    mov al, textColor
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

    movzx eax, textColor
    call SetTextColor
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
    mov byte ptr gameOver, 0
    mov dword ptr score, 0
    mov dword ptr snakeLength, 3
    mov byte ptr direction, 1

    ; Snake start position (center)
    mov eax, BOARD_WIDTH
    shr eax, 1
    mov ebx, eax
    mov al, bl
    mov snakeX[0], al
    mov al, bl
    dec al
    mov snakeX[1], al
    mov al, bl
    dec al
    mov snakeX[2], al

    mov eax, BOARD_HEIGHT
    shr eax, 1
    mov ebx, eax
    mov al, bl
    mov snakeY[0], al
    mov al, bl
    mov snakeY[1], al
    mov snakeY[2], al

    call PlaceFood
    ret
InitGame ENDP

;==============================================================
;                   DRAW BORDER (rounded box)
;==============================================================
DrawBorder PROC
    push eax
    push ebx
    push ecx
    push edx

    movzx eax, borderColor
    call SetTextColor

    ; Top-left corner
    mov dh, 0
    mov dl, 0
    call Gotoxy
    mov al, cornerTL
    call WriteChar

    ; Top border (BOARD_WIDTH wide)
    mov ecx, BOARD_WIDTH
TopLine:
    mov al, borderTopChar
    call WriteChar
    loop TopLine

    ; Top-right corner
    mov al, cornerTR
    call WriteChar

    ; Sides
    mov ecx, BOARD_HEIGHT
    mov dh, 1
SideLoop:
    push ecx

    mov dl, 0
    call Gotoxy
    mov al, borderSideChar
    call WriteChar

    ; set dl = BOARD_WIDTH + 1 safely in 8-bit
    mov al, BOARD_WIDTH
    inc al
    mov dl, al
    call Gotoxy
    mov al, borderSideChar
    call WriteChar

    inc dh
    pop ecx
    loop SideLoop

    ; Bottom-left corner
    mov dh, BOARD_HEIGHT + 1
    mov dl, 0
    call Gotoxy
    mov al, cornerBL
    call WriteChar

    ; Bottom border
    mov ecx, BOARD_WIDTH
BottomLine:
    mov al, borderTopChar
    call WriteChar
    loop BottomLine

    ; Bottom-right corner
    mov al, cornerBR
    call WriteChar

    movzx eax, textColor
    call SetTextColor

    pop edx
    pop ecx
    pop ebx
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
    push esi

    ; ecx = count, esi = index (0..count-1)
    mov eax, snakeLength
    mov ecx, eax        ; ecx is loop counter (fits in 32-bit)
    xor esi, esi

DrawLoop:
    ; load X into DL, Y into DH (Gotoxy expects DL=col, DH=row)
    movzx eax, snakeX[esi]
    mov dl, al
    inc dl
    movzx eax, snakeY[esi]
    mov dh, al
    inc dh
    call Gotoxy

    cmp esi, 0
    jne DrawBody

    ; Head
    movzx eax, snakeHeadColor
    call SetTextColor
    mov al, snakeHeadChar
    call WriteChar
    jmp NextSeg

DrawBody:
    movzx eax, snakeBodyColor
    call SetTextColor
    mov al, snakeBodyChar
    call WriteChar

NextSeg:
    inc esi
    dec ecx
    jnz DrawLoop

    movzx eax, textColor
    call SetTextColor

    pop esi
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

    movzx eax, foodColor
    call SetTextColor
    mov al, foodChar
    call WriteChar

    movzx eax, textColor
    call SetTextColor

    pop edx
    pop eax
    ret
DrawFood ENDP

;==============================================================
;                  MOVE SNAKE  (fixed indexing + sizes)
;==============================================================
MoveSnake PROC
    push eax
    push ebx
    push ecx
    push esi

    ; Erase tail: index = snakeLength - 1
    mov eax, snakeLength
    dec eax
    mov ecx, eax            ; ecx = tail index
    mov esi, ecx            ; esi = tail index (we will use esi as index)
    ; draw space at tail
    movzx eax, snakeX[esi]
    mov dl, al
    inc dl
    movzx eax, snakeY[esi]
    mov dh, al
    inc dh
    call Gotoxy
    mov al, emptyChar
    call WriteChar

    ; Move body: for i = snakeLength-1 downto 1: snake[i] = snake[i-1]
    mov eax, snakeLength
    dec eax                 ; eax = last index
    mov esi, eax            ; esi = index

MoveBodyLoop:
    cmp esi, 0
    je MoveDone

    ; ebx = esi - 1
    mov ebx, esi
    dec ebx

    ; move X: load snakeX[ebx], store into snakeX[esi]
    mov al, snakeX[ebx]
    mov snakeX[esi], al

    ; move Y: load snakeY[ebx], store into snakeY[esi]
    mov al, snakeY[ebx]
    mov snakeY[esi], al

    dec esi
    jmp MoveBodyLoop

MoveDone:
    ; Move head based on direction (direction is byte)
    mov al, direction
    cmp al, 0
    je MoveUpDir
    cmp al, 1
    je MoveRightDir
    cmp al, 2
    je MoveDownDir
    cmp al, 3
    je MoveLeftDir

MoveUpDir:
    dec byte ptr snakeY[0]
    jmp EndMove
MoveRightDir:
    inc byte ptr snakeX[0]
    jmp EndMove
MoveDownDir:
    inc byte ptr snakeY[0]
    jmp EndMove
MoveLeftDir:
    dec byte ptr snakeX[0]

EndMove:
    pop esi
    pop ecx
    pop ebx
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

    ; Wall collision: load head X into AL then compare
    movzx eax, snakeX[0]
    mov al, al
    cmp al, 0
    jl Collision
    mov al, BOARD_WIDTH - 1
    cmp byte ptr snakeX[0], al
    jg Collision

    movzx eax, snakeY[0]
    mov al, al
    cmp al, 0
    jl Collision
    mov al, BOARD_HEIGHT - 1
    cmp byte ptr snakeY[0], al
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
    mov byte ptr gameOver, 1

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

    ; increment length and score (snakeLength is DWORD)
    mov eax, snakeLength
    inc eax
    mov snakeLength, eax

    mov eax, score
    inc eax
    mov score, eax

    call PlaceFood
NoFood:
    pop eax
    ret
CheckFood ENDP

PlaceFood PROC
    push eax
    push edx
    push ecx
    push esi

PlaceAgain:
    mov eax, BOARD_WIDTH - 2
    call RandomRange
    inc al
    mov foodX, al

    mov eax, BOARD_HEIGHT - 2
    call RandomRange
    inc al
    mov foodY, al

    ; Ensure food not on snake
    mov ecx, snakeLength
    xor esi, esi
CheckOnSnake:
    cmp esi, ecx
    jae DonePlace
    mov al, foodX
    cmp al, snakeX[esi]
    jne NextCheck
    mov al, foodY
    cmp al, snakeY[esi]
    je PlaceAgain
NextCheck:
    inc esi
    jmp CheckOnSnake
DonePlace:
    pop esi
    pop ecx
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
    mov dl, 1
    call Gotoxy
    movzx eax, textColor
    call SetTextColor

    mov edx, OFFSET msgScore
    call WriteString
    mov eax, score
    call WriteDec

    mov edx, OFFSET msgLength
    call WriteString
    mov eax, snakeLength
    call WriteDec

    movzx eax, textColor
    call SetTextColor
    pop edx
    pop eax
    ret
ShowScore ENDP

;==============================================================
;                   END
;==============================================================
END main
