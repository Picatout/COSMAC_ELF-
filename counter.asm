		; Ce programme affiche un compte en continue
		; R0 utilisé comme compteur 
		; R1 compteur ordinal du programme 
		; R2 compteur de délais
		
	ORG 0000
	LDI 0FFH        ; 
	PLO 2
	PHI 2 
	SEX 2
	LDI 0 
COUNTER 
	STR 2  
	OUT 4 
	DEC 2 
	LDI 40H 
	PHI 0FH 
DELAY 
	DEC 0FH 
	GHI 0FH 
	BNZ DELAY 
	LDI 1 
	ADD 
	BR COUNTER 

	END 
