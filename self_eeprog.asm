;--------------------------------------
; self_eeprog est presque identique 
; hex_loader excepter qu'il est 
; conçu pour fonctionner entièrement 
; dans la mémoire RAM dans le but 
; de permettre au elf+ de programmer 
; sa propre EEPROM sans avoir à la 
; sortir de son embase pour la 
; programmer sur un programmeur d'EEPROM 
;
; Pour atteindre cet objectif, toutes
; les sous-routines utilisées par 
; hex_loader qui faisait partie 
; de termite sont copiées dans 
; le programme self_eeprog 
; Utilisation:
;   1) utiliser hex_loader pour charger 
;      self_eeprog en RAM 
;   2) mettre la switch MP à OFF 
;   3) lancer self_eeprog à partir 
;      de termite 
;   4) utiser GTKTerm pour envoyer 
;      le fichier hex générer par 
;      a18   
;   5) Si tout se passe bien 
;      il ne devrait pas y avoir de 
;      message d'erreur 
;   NOTE: l'adresse de base du programme
;         à charger en EEPROM doit-être 
;         alignée sur 32 octets, 
;         i.e. les bits 0..4 sont à 0   
;-------------------------------------

			CPU 1802

;----------------
; constantes
;----------------

DISPLAY		EQU 4
			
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
PC_ASC2HEX  EQU 0AH     ; PC de la routine ASC2HEX 
LDADR  	    EQU 0BH     ; adresse début EEPROM, alignée modulo(32)==0   
DBUFFER     EQU 0DH     ; pointeur pour DATA_BUFFER 
BCNTR   	EQU 0EH     ; compteur de bits pour CIN et COUT 
DCNTR   	EQU 0FH     ; compte pour délais et autre 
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
ERR_EEP     EQU 4       ; programmation EEPROM a échouée.
		
		ORG  8000H      ; adresse de base de la RAM du elf+ 0x8000...0xFFFF

INIT 
		SEQ                     ; Q doit-être à 1 lorsqu'utilisé 
								; pour La communication sérielle
	    LDI HIGH COUT           ; initialisation des PC de sous-routines 
	    PHI PC_CIN		        ; PC de CIN 
	    PHI PC_COUT		        ; PC de COUT 
	    PHI PC_PUTS		        ; PC de PUTS 
	    PHI PC_ECHO		        ; PC de ECHO 
	    PHI PC_PRHEX     	    ; PC de PRHEX
	    PHI PC_NXTBYTE          ; PC de NXTBYTE 
	    PHI PC_ASC2HEX          ; PC de ASC2HEX 
	    LDI  LOW CIN      	    
	    PLO  PC_CIN   	        
	    LDI  LOW COUT     	
	    PLO  PC_COUT  	
	    LDI  LOW PUTS   	
	    PLO  PC_PUTS  	
	    LDI  LOW ECHO 
	    PLO  PC_ECHO 
	    LDI  LOW PRHEX 
	    PLO  PC_PRHEX
		LDI  LOW NXTBYTE 
		PLO  PC_NXTBYTE
		LDI  LOW ASC2HEX 
		PLO  PC_ASC2HEX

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
GETLINE							; reçoit tous les caractères jusqu'à LF
		LDI HIGH TIB            ; dans le tampon TIB 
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
		LDI HIGH BYTE_BUFFER    ; initialiase le pointeur DBUFFER 
		PHI DBUFFER 
		LDI LOW BYTE_BUFFER 
		PLO DBUFFER 
		LDI LOW TIB             ; initialise le pointeur TIB 
		PLO TPTR 
		LDN TPTR 
		XRI COL					; chaque ligne débute par ':' 
		BNZ BAD_FORMAT          ; sinon mauvais format
		LDI 0 
		STXD                    ; initiale la somme de contrôle sur la pile
		SEP PC_NXTBYTE          ; nombre d'octets de données
		PLO BCNTR               ; sur cette ligne, maximum 32  
		SEP PC_NXTBYTE          ; partie haute de l'adresse 
		PHI LDADR 
		SEP PC_NXTBYTE          ; partie basse de l'adresse  
		PLO LDADR 
		SEP PC_NXTBYTE          ; type d'enregistrement 
		PHI BCNTR               ; utilisé dand ECHO_LN 
		BZ  DATALN 
		XRI REC_EOF 
		BZ  EOF   
		BR NOT_SUPPORTED        ; type d'enregistrement non supporté  
DATALN                          ; ligne de data   
		GLO BCNTR 
		PLO DCNTR 
DLN
        SEP PC_NXTBYTE 			
		STR DBUFFER  
		INC DBUFFER  
		DEC DCNTR 
		GLO DCNTR 
		BNZ DLN             ; fin de ligne marquée par caractère LF 

;-------------------------------
; toute la ligne a été reçue.
; vérification de la somme 
; de contrôle. Doit-être 
; à zéro 
;------------------------------
EOL 
		SEP  PC_NXTBYTE 
		INC  SP
		LDN  SP 
		BNZ  BAD_CSUM

;-----------------------------		
; Programmation de l'EEPROM 
; l'adresse doit-être alignée 
; sur modulo(32)==0 
; BCNTR maximum 32 
; délais de programmation 
; maximum 10msec pour AT28C64B
;------------------------------
EEPROM                          ; transfert DATA_BUFFER dans l'EEPROM 
        LDI LOW BYTE_BUFFER 
        PLO DBUFFER 
        GLO BCNTR
        PLO DCNTR
        GLO LDADR 
        STXD
        GHI LDADR 
        STXD   
MOV_LOOP
		LDN  DBUFFER 
		STR  LDADR 
		INC  DBUFFER 
		INC  LDADR 
		DEC  DCNTR
		GLO  DCNTR 
		BNZ  MOV_LOOP 
		LDI  1					; délais=10msec -> .01/2e-6/12=416
		PHI  DCNTR 
		LDI  0A1H 
		PLO  DCNTR 
EE_DLY							; boucle de délais 12T
		DEC DCNTR 
		GLO DCNTR 
		STR SP  
		GHI DCNTR 
		OR 
		BNZ EE_DLY 
; vérifie si l'opération a réussie
		LDI LOW BYTE_BUFFER 
		PLO DBUFFER 
		INC  SP  
		LDXA  			        ; HIGH LDADR 
		PHI LDADR
		LDX  					; LOW LDADR 
		PLO LDADR  
		GLO BCNTR 
		PLO DCNTR 
EE_CHECK						
		LDN LDADR 
		INC LDADR 
		STR SP  
		LDN DBUFFER 
		INC DBUFFER 
		XOR 
		BNZ PROG_ERR 
		DEC DCNTR 
		BNZ EE_CHECK 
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
		GHI BCNTR              ; type d'enregistrement dernière ligne 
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
PROG_ERR 
		LDI ERR_EEP 
		BR ERROR 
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
		BR INIT 
		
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
		ORG 8100H 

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

;---------------------------------------
; PRHEX 
; imprime un octetet en hexadécimal 
; paramètre:
;    D
; sortie:
;    TOP  digit fort 
;    NEXT digit faible 
;--------------------------------------- 
PRHEX_EXIT
			SEP PC_MAIN 
PRHEX 
			PLO TMP 
			SHR         ; D/16
			SHR 
			SHR 
			SHR 
			ADI '0'  
			STR  SP 
			SMI  COL
			BNF   PRH01 
			LDI  7 
			ADD
			STR SP  
PRH01
			LDX 
			MARK 
			SEP PC_COUT 
			DEC SP 
			GLO TMP 
			ANI 0FH 
			ADI '0' 
			STR SP 
			SMI COL
			BNF PRH02 
			LDI 7 
			ADD 
			STR SP 
PRH02		
			LDX 
			MARK 
			SEP  PC_COUT 
			DEC  SP 
			BR   PRHEX_EXIT
			
			
;--------------------------------------
; CIN 
; reçoit un caractère du terminal 
; PC=R4
; paramètre:
;   caractère reçu retourné dans D
;--------------------------------------
CIN_EXIT
              DIS            ; retour au programme principal  
CIN
              SEX SP         ; X = stack pointer
CIN01               
              BN2 CIN01        ; attend le START bit  
              LDI 09         ; initialise le compteur de bits  
              PLO BCNTR      ; RE.0 décompte les bits reçus
              LDI 00         ; initialise caractère reçu.
              STR SP         ; TOP = caractère  
BLOOP                       ; bit loop 
              LDI 5          ; NN=(52-22)/6 
              PLO DCNTR      ; RF compteur de délais 
DLY00                       ; boucle délais de bit
              DEC DCNTR 
              GLO DCNTR
              BNZ DLY00   
              LDX            ; D=C
              SHR            ; décale C à droite 
              B2  DLY02      ; si ~EF2=1 va à DLY02, bit 7 reste à 0  
              ORI 80H       ; met bit 7 à 1  
              BR  DLY02      ; ajustement pour délais
DLY02
              STR SP         ; sauvegarde C dans RF.1
              DEC BCNTR  
              GLO BCNTR      ; si non nul  
              BNZ BLOOP      ;reçoit bit suivant
STOP                        ; attend stop bit 
              LDI 05 
              PLO DCNTR      ; délais STOP bit  
SLOOP      
              DEC DCNTR      ; décrémente RF 
              GLO DCNTR       ; si non nul 
              BNZ SLOOP      ; boucle 
	          LDXA           ; D=caractère,  incrémente SP 
	          BR CIN_EXIT    ; 


;-----------------------------------
; ECHO 
; PC=R7
; paramètre: 
;    D     caractère à envoyer
;------------------------------------
ECHO_EXIT  
			  SEP PC_MAIN 
ECHO
			  MARK
			  SEP  PC_COUT 
			  DEC  SP 
			  BR   ECHO_EXIT 
			 
;-------------------------------
; COUT 
; PC=R5 
; transmet un caractère au 
; terminal. 
; paramètre:
;   caractère à envoyer dans  
;   D 
;--------------------------------
COUT_EXIT		
              INC SP        ; incrémente stack pointer
              DIS           ; sortie de sous-routine  
COUT  					    ; 
                            ; Envoie d'un caractère ASCII sur Q 
							; RE.1 contient le caractère à envoyer.
							; RE.0 compteur de bits 
              SEX SP        ; X= stack pointer
              STR SP        ; TOP = caractère à envoyer
              LDI 9         ; bits count incluant start bit 
              PLO BCNTR     ; dans RE.0
              LDX           ; D=caractère
              SHL           ; shift left 1 bit
              STR SP       
BIT_LOOP
              LDX           ; D=caractère 
              SHRC          ; bit 0 dans DF, DF dans bit 7  
              STR SP        ; RE.1=C>>1
              BNF NUL       ; bit à zéro 
              SEQ           ; bit==1
              BR B_DLY  
NUL                        ; bit==0
              REQ
              BR B_DLY      ; burn 2 more T 
B_DLY 
              LDI 5         ; N=(52-22)/6 
              PLO DCNTR     ; 
BIT_DLY                    ; boucle durée de bit 
              DEC DCNTR        
              GLO DCNTR
              BNZ BIT_DLY 
              DEC BCNTR     ; décrément le compteur de bits 
              GLO BCNTR     ; RE.1=D
              BNZ BIT_LOOP  ; pas terminé l'envoie 
              GLO BCNTR     ; remplissage pour ajouter 
              GLO BCNTR     ; 4T de délais supplémentaire
              LDI 5         ; délais N=(52-22)/6 
              PLO DCNTR     ; sont pour le timing 
              SEQ           ;  STOP bit
STP_DLY                    ; délais du stop BIT 
			  DEC DCNTR
			  GLO DCNTR
			  BNZ STP_DLY  	
              BR COUT_EXIT  ; terminé.  

;-------------------------------------
; PUTS
; PC=R6 
; envoie une chaîne de 
; caractères au terminal
; paramètre:
;    R1 adresse de la chaîne 
;-------------------------------------
PUTS_EXIT  
			  INC SP        ; incrémente stack pointer 
              DIS           ; retouren à l'appellant 
PUTS 
              SEX SP        ; X=stack pointer 
			  LDA  STPTR      ; D=M(R1), R1=R1+1
			  BZ PUTS_EXIT  ; si D nul exit
              MARK          ; T=X,P M(R2)=X,P R2-1 
              SEP PC_COUT   ; PC=R6
			  DEC SP        ; réajuste R2 
              BR  PUTS      ; boucle pour le prochain carractère.
		
;-----------------------
;  SEGMENT CONSTANT DATA
;-----------------------
		ORG 8200H 

PROMPT
		BYTE 1BH,'c'
		TEXT "ELF SELF EEPROG V1.0"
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
	   

		ORG 8240H 
		
BYTE_BUFFER 
		BLK  32				    ; tampon des octets à programmer 

		END
