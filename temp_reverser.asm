; Author: Nishat Yasmin
; Last Modified: 12/07/25
; Description: This program gets and opens a file of ASCII temperature readings (separated by a delimiter), reads the first
;              line into a buffer, converts and stores the ASCII-formatted integers as their numerical value representation
;              them in in SDWORD array, and finally prints the temperatures in reverse order.

INCLUDE Irvine32.inc

; ---------------------------------------------------------------------------------
; Name: mGetString
;
; Displays prompt string, gets user's keyboard input into memory location of a specified
;	maximum length, and provides a number of bytes read by the macro from the terminal.
;
; Preconditions: 
;	promptAddr must point to null-terminated prompt string. 
;	bufferAddr must point to byte buffer. 
;	bufferSize must be at least as long as expected input character count.
;	countAddr must point to DWORD to store byte count.
;
; Postconditions: number of characters read stored at [countAddr]
;
; Receives: 
;	promptAddr = address of prompt string
;	bufferSize = maximum length of input buffer
;	bufferAddr = address of input buffer
;	countAddr = address of byte count
; 
; Returns: input string stored at [bufferAddr]
; ---------------------------------------------------------------------------------
mGetString MACRO promptAddr:REQ, bufferSize:REQ, bufferAddr:REQ, countAddr:REQ
	; preserve registers
	push	eax
	push	ecx
	push	edx

	; display prompt			
	mDisplayString promptAddr		

	; read string into buffer
	mov		edx, bufferAddr
	mov		ecx, bufferSize
	call	ReadString

	; store byte count
	mov		edx, countAddr
	mov		[edx], eax

	; restore registers
	pop		edx
	pop		ecx
	pop		eax
ENDM

; ---------------------------------------------------------------------------------
; Name: mDisplayString
;
; Prints string stored in a specified memory location. Used to display all strings in
;	the program.
;
; Preconditions: strAddr must point to null-terminated byte string.
;
; Postconditions: string at [strAddr] is printed to the console.
;
; Receives: strAddr = address of string to display
; 
; Returns: none.
; ---------------------------------------------------------------------------------
mDisplayString MACRO strAddr:REQ
	push	edx
	mov		edx, strAddr
	call	WriteString
	pop		edx
ENDM

; ---------------------------------------------------------------------------------
; Name: mDisplayChar
;
; Prints an ASCII-formatted character.
;
; Preconditions: char must be an immediate, constant, or register value containing an
;	ASCII character.
;
; Postconditions: character is printed to the console.
;
; Receives: char = character to display
; 
; Returns: none.
; ---------------------------------------------------------------------------------
mDisplayChar MACRO char:REQ
	push	eax
	mov		al, char
	call	WriteChar
	pop		eax
ENDM

TEMPS_PER_DAY         = 24
DELIMITER             = ','
FILE_NAME_BUFFER_SIZE = 64 
FILE_BUFFER_SIZE      = TEMPS_PER_DAY * 5
LAST_TEMP_OFFSET      = 4 * (TEMPS_PER_DAY - 1)

.data
intro_1		BYTE	"Welcome to Intern Error Corrector by Nishat Yasmin",13,10,"I'll read a '",0
intro_2		BYTE	"'-delimited file storing a series of temperature values. The file must be ASCII-formatted.",13,10,
					"Then, I'll reverse the ordering and provide the corrected temperature ordering as a printout!",13,10,13,10,0
prompt_1	BYTE	"Enter the name of the file to be read: ",0
errorMsg	BYTE	"There was an error opening the file. Goodbye!",0
fNameBuffer	BYTE	FILE_NAME_BUFFER_SIZE DUP(?)
fNameSize	DWORD	?
fHandle		DWORD	?
fBuffer		BYTE	FILE_BUFFER_SIZE DUP(?)	
outputMsg	BYTE	13,10,"Here's the corrected temperature order!",13,10,0
tempArray	SDWORD	TEMPS_PER_DAY DUP(?)
goodbye_1	BYTE	13,10,13,10,"I hope that helps resolve the issue. Goodbye!",13,10,0

.code
; ---------------------------------------------------------------------------------
; Name: main
;
; Prints introduction, gets filename from user, opens and reads first line from file
;	into buffer, converts and stores ASCII-formatted temperatures in SDWORD array,
;   prints array values in reverse order separated by defined delimiter, and prints 
;	farewell message before exiting. Uses mGetString to get the filename, mDisplayString
;	to print all strings in the program, and mDisplayChar to print the delimiter.
;
; Preconditions: Irvine32 library must be linked.
;
; Postconditions: changes registers eax, ecx, and edx. introduction, corrected temperature 
;	order, and farewell printed to console.
;
; Receives: none.
;	
; Returns: none.
; ---------------------------------------------------------------------------------
main PROC
	; display introduction
	push	OFFSET intro_1
	push	OFFSET intro_2
	call	PrintIntroduction

	; get filename from user 
	mGetString OFFSET prompt_1, FILE_NAME_BUFFER_SIZE, OFFSET fNameBuffer, OFFSET fNameSize

	; open file (precondition: edx = file name address)
	mov		edx, OFFSET fNameBuffer	
	call	OpenInputFile
	
	; check if file failed to open
	cmp		eax, INVALID_HANDLE_VALUE
	jne		_SaveHandle
	mDisplayString OFFSET errorMsg
	jmp		_Exit

_SaveHandle:
	; save valid file handle
	mov		fHandle, eax	

	; read first line into buffer (preconditions: eax = file handle, ecx = buffer size, edx = buffer address)
	mov		eax, fHandle			
	mov		ecx, FILE_BUFFER_SIZE	
	mov		edx, OFFSET fBuffer		
	call	ReadFromFile

	; close file (precondition: eax = file handle)
	mov		eax, fHandle			
	call	CloseFile

	; parse temps into array
	push	OFFSET fBuffer
	push	OFFSET tempArray
	call	ParseTempsFromString

	; display temps in corrected order
	push	OFFSET outputMsg
	push	OFFSET tempArray
	call	WriteTempsReverse

	; display farewell
	push	OFFSET goodbye_1
	call	PrintFarewell

_Exit:
	Invoke ExitProcess,0			; exit to operating system
main ENDP

; ---------------------------------------------------------------------------------
; Name: PrintIntroduction
;
; Prints two strings separated by constant-defined delimiter. Used for introduction.
;
; Preconditions: 
;	intro_1 and intro_2 must be BYTE strings that describe the program. 
;	DELIMITER must be defined ASCII character.
;
; Postconditions: two strings separated by delimiter printed to console.
;
; Receives: 
;	[ebp + 12] = address of first string
;	[ebp + 8]  = address of second string
;	DELIMITER is global constant
; 
; Returns: none.
; ---------------------------------------------------------------------------------
PrintIntroduction PROC
	; preserve registers
	push	ebp
	mov		ebp, esp

	mDisplayString [ebp + 12]
	mDisplayChar   DELIMITER
	mDisplayString [ebp + 8]

	; restore registers and return
	pop		ebp
	ret		8
PrintIntroduction ENDP

; ---------------------------------------------------------------------------------
; Name: ParseTempsFromString
;
; Parses TEMPS_PER_DAY number of delimiter-separated ASCII temperature readings from
;	a file buffer, converts them into signed integers, and stores them in an SDWORD 
;	array.
;
; Preconditions:
;	fBuffer must be BYTE string containing first line of file.
;	tempArray must be declared SDWORD array of TEMPS_PER_DAY elements.
;	TEMPS_PER_DAY must be defined integer constant in the range [1, 48].
;	DELIMITER must be defined ASCII character.
;
; Postconditions: tempArray filled with TEMPS_PER_DAY SDWORD integers in the range [-100, 200].
;	direction flag is cleared.
;
; Receives: 
;	[ebp + 12] = address of fileBuffer
;	[ebp + 8]  = address of tempArray
;	TEMPS_PER_DAY, DELIMITER are global constants
; 
; Returns: tempArray is filled with TEMPS_PER_DAY signed integers.
; ---------------------------------------------------------------------------------
ParseTempsFromString PROC
	; preserve registers
	push	ebp
	mov		ebp, esp
	push	eax
	push	ebx
	push	ecx
	push	edx
	push	esi
	push	edi

	; initialize registers and direction flag
	mov		esi, [ebp + 12]			; esi = fBuffer addr
	mov		edi, [ebp + 8]			; edi = tempArray addr
	mov		ecx, TEMPS_PER_DAY		; ecx = num temps to parse
	cld
_GetNextTemp:
	; initialize value and sign
	mov		edx, 0					; edx = value
	mov		ebx, 1					; ebx = sign
	
	; get first char (could be sign or digit)
	lodsb

	; check for '-' sign
	cmp		al, '-'
	jne		_CheckPositive			
	mov		ebx, -1					; first digit is '-'
	lodsb							; get first digit after sign
	jmp		_GetNextDigit			

_CheckPositive:
	; check for '+' sign
	cmp		al, '+'
	jne		_GetNextDigit			; first non-sign digit already in AL
	lodsb							; else, get first digit after sign

_GetNextDigit:
	; convert ASCII-formatted number to numeric value representation (value = 10 * value + (AL - '0'))
	sub		al, '0'
	movzx	eax, al
	imul	edx, 10					
	add		edx, eax				

	; get next character and check if reached delimiter
	lodsb
	cmp		al, DELIMITER			
	jne		_GetNextDigit			

_ApplySign:
	; apply "-" sign to value if necessary
	mov		eax, edx
	cmp		ebx, 1	
	je		_StoreTemp
	neg		eax

_StoreTemp:
	; store converted temp in an SDWORD array (output param, by reference)
	stosd
	dec		ecx
	cmp		ecx, 0					
	je		_DoneParsing
	jmp		_GetNextTemp

_DoneParsing:
	; restore registers and return
	pop		edi
	pop		esi
	pop		edx
	pop		ecx
	pop		ebx
	pop		eax
	pop		ebp
	ret		8
ParseTempsFromString ENDP

; ---------------------------------------------------------------------------------
; Name: WriteTempsReverse
;
; Prints SDWORD integer array in reverse order, separated by a constant-defined delimiter
;	character and preceded by a descriptive message string. Uses mDisplayString to print the
;	descriptive string and mDisplayChar to print the delimiter.
;
; Preconditions: 
;	outputMsg must be defined BYTE string.
;	tempArray must be declared SDWORD array of TEMPS_PER_DAY elements.
;	LAST_TEMP_OFFSET must be defined integer representing offset of last element in tempArray.
;	TEMPS_PER_DAY must be defined integer constant in the range [1, 48].
;	DELIMITER must be defined ASCII character.
;
; Postconditions: values in tempArray are printed to console in reverse order and
;	separated by delimiter.
;
; Receives: 
;	[ebp + 12] = address of outputMsg
;	[ebp + 8] = address of tempArray
;	LAST_TEMP_OFFSET, TEMPS_PER_DAY, DELIMITER are global constants
; 
; Returns: none.
; ---------------------------------------------------------------------------------
WriteTempsReverse PROC
	; preserve registers
	push	ebp
	mov		ebp, esp
	push	eax
	push	ecx
	push	esi

	; display descriptive string
	mDisplayString [ebp + 12]

	; set pointer to last element in array and initialize counter
	mov		esi, [ebp + 8]
	add		esi, LAST_TEMP_OFFSET
	mov		ecx, TEMPS_PER_DAY		
_PrintTemp:
	; iterate backwards through array to print temperatures (in reverse order) separated by delimiter
	std								
	lodsd
	call	WriteInt
	mDisplayChar DELIMITER
	dec		ecx
	cmp		ecx, 0
	ja		_PrintTemp
	cld

	; restore registers and return
	pop		esi
	pop		ecx
	pop		eax
	pop		ebp
	ret		8
WriteTempsReverse ENDP

; ---------------------------------------------------------------------------------
; Name: PrintFarewell
;
; Prints closing message.
;
; Preconditions: 
;	goodbye_1 must be BYTE string that contains closing message.
;
; Postconditions: closing message printed to console.
;
; Receives: 
;	[ebp + 8] = address of closing string
; 
; Returns: none.
; ---------------------------------------------------------------------------------
PrintFarewell PROC
	; preserve registers
	push	ebp
	mov		ebp, esp
	
	mDisplayString [ebp + 8]

	; restore registers and return
	pop		ebp
	ret		4
PrintFarewell ENDP

END main
