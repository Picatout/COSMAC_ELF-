;----------------------------------------------
; chargeur de fichier hexadécimal 
; au format Intel
; ref: https://en.wikipedia.org/wiki/Intel_HEX
; fonctionnement:
;   D'abord la ligne est reçue dans le TIB. 
;   Ensuite la ligne est analysée pour déposer 
;   les octets de donnée à partir de l'adresse 
;   indiquée en début de la ligne. 
;   Ensuite le texte original est retourné au terminal.
;   Attend la prochaine ligne jusqu'au type REC_EOF.
;   Si le fichier est reçu sans erreur retourne à NEXTFILE en
;   attente du prochain fichier. 
;   La touche ESC permet de retourner à Termite.
;   Un caractère CAN est envoyé au terminal lorsque la 
;   touche ESC est utilisée pour retourner à Termite.
;  
;   Si une erreur se produit pendant le chargement .
;   un code d'erreur est affiché et l'exécution 
;   est suspendue jusqu'à ce que le bouton input 
;   soit enfoncé.
; CODES D'ERREURS:
;	01  mauvais format, un caractère non reconnu
;   02  erreur sur la somme de contrôle 
;   03  type d'enregistrement non supporté
; 
; CONFIGURATION DU TERMINAL SUR LE PC 
;	Le elf+ a besoin de 200msec pour traiter 
;   les lignes de 32 octets donc il faut 
;   configurer le terminal sur le PC avec 
;   un délais de 200msec entre l'envoie de 
;   chaque ligne.
;---------------------------------------------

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

		ORG 1C00H 


		
INIT 
		GHI PC_MAIN  
		PHI PC_NXTBYTE
		PHI PC_ASC2HEX
		LDI LOW NXTBYTE 
		PLO PC_NXTBYTE 
		LDI LOW ASC2HEX 
		PLO PC_ASC2HEX
VERSION
		LDI HIGH PROMPT 
		PHI STPTR 
		LDI LOW PROMPT 
		PLO STPTR 
		MARK 
		SEP PC_PUTS 
		DEC SP  
		
NEXTFILE
		LDI HIGH READY 
		PHI STPTR 
		LDI LOW READY 
		PLO STPTR 
		MARK 
		SEP PC_PUTS 
		DEC SP 
GETLINE
		LDI HIGH TIB 
		PHI TPTR 
		LDI LOW TIB 
		PLO TPTR
		LDI '#'
		SEP PC_ECHO 
NEXTCHAR 		
		MARK 
		SEP PC_CIN 
		DEC SP 
		STR TPTR
		XRI ESC
		BZ  EXIT
		LDN TPTR
		INC TPTR 
		XRI LF 
		BNZ NEXTCHAR 
PARSE                           ; analyse de la ligne
		LDI LOW TIB 
		PLO TPTR 
		LDN TPTR 
		XRI COL					; débute par ':' 
		BNZ BAD_FORMAT          ; sinon mauvais format
		LDI 0 
		STXD                    ; initiale la somme de contrôle sur la pile
		SEP PC_NXTBYTE          ; nombre d'octets de données, maximum 32
		PLO DCNTR  
		SEP PC_NXTBYTE          ; partie haute de l'adresse 
		PHI LDADR 
		SEP PC_NXTBYTE          ; partie basse de l'adresse  
		PLO LDADR 
		SEP PC_NXTBYTE          ; type d'enregistrement 
		PHI DCNTR               ; utilisé dand ECHO_LN 
		BZ  DATALN 
		XRI REC_EOF 
		BZ  EOL   
		BR NOT_SUPPORTED        ; type d'enregistrement non supporté  
DATALN                          ; ligne de data   
        SEP PC_NXTBYTE 			; première champ nombre d'octets DATA 
		STR LDADR 
		INC LDADR 
		DEC DCNTR 
		GLO DCNTR 
		BNZ DATALN
EOL                             ; fin de ligne 
		SEP PC_NXTBYTE          ; complément de la somme de contrôle 
		INC SP 
		LDN SP                  ; doit-être zéro 
        BNZ BAD_CSUM
ECHO_LN							; écho la ligne reçue 
		INC TPTR 
		LDI CR   
		STR TPTR
		INC TPTR 
		LDI 0  
		STR TPTR
		PLO TPTR
		MARK 
		SEP PC_PUTS 
		DEC SP
		GHI DCNTR              ; type d'enregistrement dernière ligne 
		BZ GETLINE             ; REC_DATA = 0  
EOF                            ; REC_EOF = 1
		LDI HIGH EOF_MSG 
		PHI STPTR 
		LDI LOW EOF_MSG 
		PLO STPTR 
		MARK 
		SEP PC_PUTS 
		DEC SP 
		BR NEXTFILE
BAD_FORMAT 
		LDI ERR_FRMT 
		BR ERROR 
BAD_CSUM
		LDI ERR_CSUM
		BR ERROR 
NOT_SUPPORTED
		LDI ERR_NSUP
ERROR
		STXD  
		LDI HIGH ERR_MSG 
		PHI STPTR 
		LDI LOW ERR_MSG 
		PLO STPTR 
		MARK
		SEP PC_PUTS 
		LDX   
		SEP PC_PRHEX
		LDI CR                 
		SEP PC_ECHO
ER01		  
		BN4 ER01 
ER02
		B4  ER02
		BR NEXTFILE
		
;---------------------------
; touche ESC 
; retourne à Termite
;---------------------------		
EXIT
		LDI HIGH EXIT01
		PHI TMP 
		LDI LOW EXIT01 
		PLO TMP 
		SEP TMP 
EXIT01
	    LDI 1Eh 
	    PHI PC_MAIN 
	    LDI 0 
		PLO PC_MAIN 
		SEP PC_MAIN

;------------------------------
; SEGMENT SOUS-ROUTINES 
;------------------------------
		ORG 1CB0H 
		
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
		
;-----------------------
;  SEGMENT CONSTANT DATA
;-----------------------
		ORG 1D00H 

PROMPT
		BYTE 1BH,'c'
		TEXT "HEXADECIMAL FILE LOADER V1.0"
		BYTE CR,00 
READY 		  
		TEXT "READY" 
		BYTE CR,0
ERR_MSG
	   BYTE CR 
	   TEXT "ERROR " 
	   BYTE 0 
EOF_MSG
	   BYTE CR 
	   TEXT "END OF FILE"
	   BYTE CR,0 
	   
		END
