;----------------
; constantes
;----------------

			CPU 1802
			
; caractères ASCII 
; caractères ASCII 
LF          EQU 0AH   ; line feed 
CR      	EQU 0DH    ; carriage return 
CAN			EQU 18H    ; cancel 
ESC         EQU 1BH
COL     	EQU 3AH    ; ':'

TMP     	EQU 0       ; R0 usage temporaire 
STPTR     	EQU 1        ; pointeur de chaîne
SP      	EQU 2       ; pointeur de pile 
PC_MAIN 	EQU 3       ; PC termite 
PC_CIN  	EQU 4       ; PC routine CIN 
PC_COUT 	EQU 5       ; PC routine COUT 
PC_PUTS 	EQU 6       ; PC routine PUTS 
PC_ECHO 	EQU 7       ; PC routine ECHO 
PC_PRHEX 	EQU 8       ; PC routine PRHEX 
PC_NXTBYTE  EQU 9       ; PC de la routine NXTBYTE
PC_ASC2HEX  EQU 0AH     ; pc de la routine ASC2HEX 
LDADR  	    EQU 0BH     ; adresse début chargement   
DCNTR   	EQU 0FH     ; compte d'octets DATA 
TPTR    	EQU 1       ; pointeur des transactions terminal 
STKTOP      EQU 0FFFFH  ; stack empty address, réserve  16 octets 
TIB     	EQU 0FF00H  ; tampon de réception des commandes, réserve 128 octets 
EEWAIT_ADR  EQU 0FE00H  ; routine copiée sous le TIB  

; types d'enregistrement
; seul les type 0 et 1 sont supporté par ce programme
REC_DATA   EQU 0       ; ligne de data 
REC_EOF    EQU 1       ; fin de fichier
REC_XADR   EQU 2       ; adresse segment étendu 
REC_START  EQU 3       ; adresse début de segment étendu 
REC_XLADR  EQU 4       ; adresse linéaire étendue
REC_SLADR  EQU 5       ; début adresse linéaire 

; error code 
ERR_NONE    EQU 0       ; pas d'erreur 
ERR_FRMT    EQU 1       ; format de la ligne incorrect
ERR_CSUM    EQU 2       ; check sum erronée
ERR_NSUP    EQU 3       ; type d'enregistrement non supportée. 


		ORG 8400H 
		
INIT 
		GHI 0 
		PHI PC_MAIN 
		LDI LOW MAIN 
		PLO PC_MAIN 
		SEP PC_MAIN 
MAIN
		LDI HIGH NXTBYTE 
		PHI PC_NXTBYTE
		PHI PC_ASC2HEX
		LDI LOW NXTBYTE 
		PLO PC_NXTBYTE
		LDI LOW ASC2HEX
		PLO PC_ASC2HEX 
		NOP 
		SEQ 
		LDI HIGH PROMPT 
		PHI STPTR 
		LDI LOW PROMPT 
		PLO STPTR 
		MARK 
		SEP PC_PUTS 
		DEC SP  
		LDI HIGH HEX 
		PHI TPTR 
		LDI LOW HEX-1 
		PLO TPTR
		LDI 8 
		PLO 15
		LDI 0 
		STXD
LOOP 
	    SEP PC_NXTBYTE
		STR SP 
		OUT 4 
		DEC SP 
LP01		
		BN4 LP01
LP02		
		B4  LP02	
		DEC 15 
		GLO 15 
		BNZ LOOP 
		REQ 
		IDL 
BAD_FORMAT
		LDI HIGH ERROR 
		PHI STPTR 
		LDI LOW ERROR 
		PLO STPTR 
		MARK 
		SEP PC_PUTS 
		DEC SP 
		IDL 
			
		ORG 8450H 
		
;--------------------------------
; convertie la valeur suivante 
; sur la ligne 
; attend 2 caractères [0-9A-Z]
; sortie:
;    D 
;-------------------------------
NBYTE_EXIT
		SEP PC_MAIN 
NXTBYTE                         
		INC TPTR 
		LDN TPTR 
		SEP PC_ASC2HEX
		SHL              		; 16*n 
		SHL 
		SHL 
		SHL 
		STR SP 
		INC TPTR 
		LDN TPTR
		SEP PC_ASC2HEX   
		ADD 					; byte=D+D+M(SP)
		PHI TMP                 ; copie de sauvegarde 
		INC SP 
		ADD                     ; somme de contrôle 
		STXD                 ;
		GHI TMP                 ; récupère BYTE 
		BR NBYTE_EXIT 
		
;----------------------------------
; conversion caractère ascii 
; en valeur hexadécimale 
; sortie:
;    D 
;----------------------------------
A2H_EXIT
		SEP PC_NXTBYTE
ASC2HEX
		SMI '0' 
		BNF  BAD_CHAR 
		PLO TMP 
		SMI 17H       
		BDF  BAD_CHAR
		GLO TMP 
		SMI 10 
		GLO TMP 
		BNF A2H_EXIT  
		SMI 7 
		BR A2H_EXIT 
BAD_CHAR 
		LDI LOW BAD_FORMAT 
		PLO PC_MAIN 
		SEP PC_MAIN 
		
		ORG 8490H 
		
;-----------------------
;  SEGMENT DATA
;-----------------------
PROMPT
		BYTE ESC,'c' 
		TEXT "READY" 
		BYTE CR,0
ERROR
		BYTE CR
		TEXT "ERREUR"
		BYTE CR,0 
		
HEX
		BYTE 30H,31H,32H,33H,34H,35H,36H,37H,38H,39H
		BYTE 41H,42H,43H,44H,45H,46H 
	   
		END
