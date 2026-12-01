; copie code de la RAM vers l'EEPROM 
; R2 STKPTR 
; R3 PC 
; R4 SRC 
; R5 DEST 
; RF COMPTE 

; copie les sous-routine de 0x8130 vers 0x1F30
	ORG 8400H 
		REQ	
	    LDI 80H 
        PHI 4
        LDI 00H
        PLO 4
        PLO 5
        PLO 15
        LDI 1EH
        PHI 5 
        LDI 2 
        PHI 15 
LOOP
		LDA 4
        STR 5
        STR 2
LP02         
        LDN 5 
        XOR 
        BNZ LP02 	         
		INC 5 
		DEC 15 
		GLO 15
		STR 2 
		GHI 15 
		OR  
		BNZ LOOP
		SEQ
		IDL 
 
	END 
		
 
 

