; Ce programme s'exécute à partir de la RAM 
; afin de pouvoir programmer l'EEPROM 
; il utilise les routines de xkeyMon 
;
;constantes
TMP          EQU 0      ; registre de travail 
ADR			 EQU 1      ; adresse destination
SP           EQU 2      ; pointeur de pile 
PC_MAIN      EQU 3      ; PC programme principal 
PC_GETBYTE   EQU 4      ; PC sous-routine GETBYTE 
PC_GETKEY    EQU 5      ; PC sous-routine GETKEY 
PC_DELAY     EQU 6      ; PC sous-routine DELAY 
PC_BEEP      EQU 7      ; PC sous-routine BEEP 
DLY_CNTR     EQU 15     ; registre compteur délais 

; codes des E/S 
TOGGLES     EQU 4       ; N code de l'entrée toggle switches 
DISPLAY     EQU 4       ; N code de la sortie affichage 
KEYPAD      EQU 1       ; N code entrée keypad 
 



	ORG 8400H 
; au lancement par xkeyMon 
; PC_MAIN est R3 

MAIN
; obtient l'adresse de départ 
		MARK 
		SEP PC_GETBYTE
		DEC SP 
		PHI ADR
		STR SP 
		OUT DISPLAY 
		DEC SP  
		MARK 
		SEP PC_GETBYTE 
		DEC SP 
		PLO ADR
		STR SP 
		OUT DISPLAY 
		DEC SP
LOOP
		MARK 
		SEP PC_BEEP    ; signal début saisie des octets 
		DEC SP   
; receille les valeur entrées au clavier
; et les dépose dans l'EEPROM à l'adresse fournie 
; en incrémentant l'adresse après chaque octet		
		MARK 
		SEP PC_GETBYTE
		DEC SP
        STR ADR 
		STR SP
		OUT DISPLAY 
		DEC SP  
LP02         
        LDN ADR 
        XOR      ; cette opération résulte en 0 lorsque la programmation est complétée
        BNZ LP02 	         
		INC ADR 
		BR LOOP 
		
	END 
		
 
 

