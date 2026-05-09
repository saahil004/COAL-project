INCLUDE Irvine32.inc

.data
TitleStr BYTE "-*-*- Minesweeper Game -*-*-",0
Rules1 BYTE "Rules:",0
Rules2 BYTE "~ Enter Row and Column numbers to reveal a cell.",0
Rules3 BYTE "~ Avoid mines (*). Numbers show nearby mines.",0
PromptStart BYTE "Enter 0 to start: ",0
PromptN BYTE "Enter grid size N (3-10): ",0
MsgInvalid BYTE "Invalid input. Try again.",0
MsgRow BYTE "Enter Row: ",0
MsgCol BYTE "Enter Column: ",0
MsgMineHit BYTE "BOOM! You hit a mine!",0
MsgWin BYTE "CONGRATULATIONS! You cleared the field!",0
MsgPlayAgain BYTE "Play again? (1=Yes, 0=No): ",0
newline BYTE 13,10,0
Separator BYTE "   +---+---+---+---+---+---+---+---+---+---+",0
ColHeader BYTE "     0   1   2   3   4   5   6   7   8   9",0
RowFmt BYTE " ",0
Pipe BYTE " | ",0
MAX_ROWS = 10
MAX_COLS = 10
MINE_VAL = 9
Rows DWORD ?
Cols DWORD ?
numMines DWORD ?
SafeCells DWORD ?
RevealedCount DWORD 0
HiddenBoard BYTE MAX_ROWS*MAX_COLS DUP(0)
PlayerView BYTE MAX_ROWS*MAX_COLS DUP('#')
InputRow DWORD ?
InputCol DWORD ?

.code
main PROC
call Randomize
MasterLoop:
call StartScreens
call ReadGridSize
call InitBoard
call PlaceMines
call ComputeAdjacency
mov eax,Rows
mul Cols
sub eax,numMines
mov SafeCells,eax
mov RevealedCount,0
call PlayGame
mov edx,OFFSET newline
call WriteString
mov edx,OFFSET MsgPlayAgain
call WriteString
call ReadDec
cmp eax,1
je MasterLoop
exit
main ENDP

StartScreens PROC
call ClrScr
mov edx,OFFSET TitleStr
call WriteString
mov edx,OFFSET newline
call WriteString
call WriteString
mov edx,OFFSET Rules1
call WriteString
mov edx,OFFSET newline
call WriteString
mov edx,OFFSET Rules2
call WriteString
mov edx,OFFSET newline
call WriteString
mov edx,OFFSET Rules3
call WriteString
mov edx,OFFSET newline
call WriteString
mov eax,1000
call Delay
mov edx,OFFSET PromptStart
call WriteString
call ReadDec
ret
StartScreens ENDP

ReadGridSize PROC
GetSize:
call ClrScr
mov edx,OFFSET PromptN
call WriteString
call ReadDec
cmp eax,3
jl InvalidSize
cmp eax,10
jg InvalidSize
mov Rows,eax
mov Cols,eax
ret
InvalidSize:
mov edx,OFFSET MsgInvalid
call WriteString
mov eax,1000
call Delay
jmp GetSize
ReadGridSize ENDP

InitBoard PROC
cld
mov ecx,MAX_ROWS*MAX_COLS
mov edi,OFFSET HiddenBoard
mov al,0
rep stosb
mov ecx,MAX_ROWS*MAX_COLS
mov edi,OFFSET PlayerView
mov al,'#'
rep stosb
ret
InitBoard ENDP

PlaceMines PROC
mov eax,Rows
imul eax,Cols
mov ebx,6
xor edx,edx
div ebx
mov numMines,eax
cmp numMines,0
jg DoPlace
mov numMines,1
DoPlace:
mov ecx,numMines
PlaceLoop:
push ecx
mov eax,Rows
call RandomRange
mov ebx,eax
mov eax,Cols
call RandomRange
mov ecx,eax
mov eax,ebx
imul eax,MAX_COLS
add eax,ecx
mov esi,OFFSET HiddenBoard
add esi,eax
cmp BYTE PTR [esi],MINE_VAL
je RetryMine
mov BYTE PTR [esi],MINE_VAL
pop ecx
loop PlaceLoop
ret
RetryMine:
pop ecx
jmp PlaceLoop
PlaceMines ENDP

ComputeAdjacency PROC
mov ecx,0
OuterRow:
cmp ecx,Rows
jge DoneAdj
mov ebx,0
InnerCol:
cmp ebx,Cols
jge NextRowAdj
mov eax,ecx
imul eax,MAX_COLS
add eax,ebx
mov esi,OFFSET HiddenBoard
add esi,eax
cmp BYTE PTR [esi],MINE_VAL
je NextColAdj
push ecx
push ebx
push esi
call CountNeighbors
pop esi
pop ebx
pop ecx
mov [esi],al
NextColAdj:
inc ebx
jmp InnerCol
NextRowAdj:
inc ecx
jmp OuterRow
DoneAdj:
ret
ComputeAdjacency ENDP

CountNeighbors PROC USES ebx ecx edx esi edi
mov edi,0
mov esi,ecx
dec esi
mov edx,ecx
inc edx
RowLoop:
cmp esi,edx
jg DoneCounting
cmp esi,0
jl NextRowIter
cmp esi,Rows
jge NextRowIter
push edx
mov edx,ebx
dec edx
mov ecx,ebx
inc ecx
ColLoop:
cmp edx,ecx
jg EndColLoop
cmp edx,0
jl NextColIter
cmp edx,Cols
jge NextColIter
push eax
mov eax,esi
imul eax,MAX_COLS
add eax,edx
push esi
mov esi,OFFSET HiddenBoard
add esi,eax
cmp BYTE PTR [esi],MINE_VAL
jne NotAMine
inc edi
NotAMine:
pop esi
pop eax
NextColIter:
inc edx
jmp ColLoop
EndColLoop:
pop edx
NextRowIter:
inc esi
jmp RowLoop
DoneCounting:
mov eax,edi
ret
CountNeighbors ENDP

PrintGameScreen PROC
call ClrScr
mov edx,OFFSET TitleStr
call WriteString
mov edx,OFFSET newline
call WriteString
mov edx,OFFSET ColHeader
call WriteString
mov edx,OFFSET newline
call WriteString
mov edx,OFFSET Separator
call WriteString
mov edx,OFFSET newline
call WriteString
mov ecx,0
PrintRowLoop:
cmp ecx,Rows
jge PrintDone
mov eax,ecx
call WriteDec
cmp eax,10
jge NoSpace
mov al,' '
call WriteChar
NoSpace:
mov edx,OFFSET Pipe
call WriteString
mov ebx,0
PrintColLoop:
cmp ebx,Cols
jge EndPrintRow
mov eax,ecx
imul eax,MAX_COLS
add eax,ebx
mov esi,OFFSET PlayerView
add esi,eax
mov al,[esi]
cmp al,'*'
jne CheckNum
mov eax,lightRed+(black*16)
call SetTextColor
mov al,'*'
jmp ShowChar
CheckNum:
cmp al,'#'
je DefaultColor
cmp al,' '
je DefaultColor
mov eax,lightGreen+(black*16)
call SetTextColor
mov al,[esi]
jmp ShowChar
DefaultColor:
mov eax,white+(black*16)
call SetTextColor
ShowChar:
call WriteChar
mov eax,white+(black*16)
call SetTextColor
mov edx,OFFSET Pipe
call WriteString
inc ebx
jmp PrintColLoop
EndPrintRow:
mov edx,OFFSET newline
call WriteString
mov edx,OFFSET Separator
call WriteString
mov edx,OFFSET newline
call WriteString
inc ecx
jmp PrintRowLoop
PrintDone:
ret
PrintGameScreen ENDP

ReadUserInput PROC
mov edx,OFFSET MsgRow
call WriteString
call ReadDec
mov InputRow,eax
mov edx,OFFSET MsgCol
call WriteString
call ReadDec
mov InputCol,eax
ret
ReadUserInput ENDP

ValidateInput PROC
mov eax,InputRow
cmp eax,Rows
jae BadInput
mov eax,InputCol
cmp eax,Cols
jae BadInput
mov eax,InputRow
imul eax,MAX_COLS
add eax,InputCol
mov esi,OFFSET PlayerView
add esi,eax
cmp BYTE PTR [esi],'#'
jne BadInput
mov eax,1
ret
BadInput:
mov eax,0
ret
ValidateInput ENDP

RevealCell PROC USES eax ebx ecx edx esi
cmp eax,0
jl RetReveal
cmp eax,Rows
jge RetReveal
cmp ebx,0
jl RetReveal
cmp ebx,Cols
jge RetReveal
push eax
imul eax,MAX_COLS
add eax,ebx
mov edx,eax
pop eax
mov esi,OFFSET PlayerView
add esi,edx
cmp BYTE PTR [esi],'#'
jne RetReveal
mov edi,OFFSET HiddenBoard
add edi,edx
mov cl,[edi]
inc RevealedCount
cmp cl,0
jne IsNumber
mov BYTE PTR [esi],'0'
push eax
dec eax
call RevealCell
pop eax
push eax
inc eax
call RevealCell
pop eax
push ebx
inc ebx
call RevealCell
pop ebx
push ebx
dec ebx
call RevealCell
pop ebx
push eax
push ebx
dec eax
inc ebx
call RevealCell
pop ebx
pop eax
push eax
push ebx
inc eax
inc ebx
call RevealCell
pop ebx
pop eax
push eax
push ebx
inc eax
dec ebx
call RevealCell
pop ebx
pop eax
push eax
push ebx
dec eax
dec ebx
call RevealCell
pop ebx
pop eax
jmp RetReveal
IsNumber:
add cl,'0'
mov BYTE PTR [esi],cl
RetReveal:
ret
RevealCell ENDP

PlayGame PROC
GameLoop:
call PrintGameScreen
GetMove:
call ReadUserInput
call ValidateInput
cmp eax,0
je InvalidMove
jmp ProcessMove
InvalidMove:
mov edx,OFFSET MsgInvalid
call WriteString
mov eax,1000
call Delay
call PrintGameScreen
jmp GetMove
ProcessMove:
mov eax,InputRow
imul eax,MAX_COLS
add eax,InputCol
mov esi,OFFSET HiddenBoard
add esi,eax
cmp BYTE PTR [esi],MINE_VAL
je GameOverLoss
mov eax,InputRow
mov ebx,InputCol
call RevealCell
mov eax,RevealedCount
cmp eax,SafeCells
jge GameOverWin
jmp GameLoop
GameOverLoss:
call RevealAllMines
call PrintGameScreen
mov edx,OFFSET newline
call WriteString
mov eax,lightRed+(black*16)
call SetTextColor
mov edx,OFFSET MsgMineHit
call WriteString
mov eax,white+(black*16)
call SetTextColor
ret
GameOverWin:
call RevealAllMines
call PrintGameScreen
mov edx,OFFSET newline
call WriteString
mov eax,yellow+(black*16)
call SetTextColor
mov edx,OFFSET MsgWin
call WriteString
mov eax,white+(black*16)
call SetTextColor
ret
PlayGame ENDP

RevealAllMines PROC
mov ecx,0
RowL:
cmp ecx,Rows
jge DoneRev
mov ebx,0
ColL:
cmp ebx,Cols
jge NextR
mov eax,ecx
imul eax,MAX_COLS
add eax,ebx
mov esi,OFFSET HiddenBoard
add esi,eax
cmp BYTE PTR [esi],MINE_VAL
jne SkipM
mov edi,OFFSET PlayerView
add edi,eax
mov BYTE PTR [edi],'*'
SkipM:
inc ebx
jmp ColL
NextR:
inc ecx
jmp RowL
DoneRev:
ret
RevealAllMines ENDP
END main