; 128x64 LCD display test 		
; cmd OUT 62 
; dasta OUT 63 
	

PC_MAIN      EQU 3 	
PC_CMD       EQU 7 
PC_DATA      EQU 8 
PC_DELAY     EQU 9 
SP			 EQU 2  ; stack pointer 
N_INSTR      EQU 2 
N_DATA       EQU 3 
DCNTR        EQU 15 
		
		ORG 8400H  
		
	    GHI PC_MAIN    
		PHI PC_CMD  
		PHI PC_DATA 
		PHI PC_DELAY  
		LDI LOW CMD 
		PLO PC_CMD 
		LDI LOW DATA 
		PLO PC_DATA  
		LDI LOW DELAY 
		PLO PC_DELAY
		LDI 0 
		PHI 15      ; met HIGH DCNTR 0     
; délais supplémentaire requis.
	   LDI 67 
	   PLO DCNTR 
	   MARK 
	   SEP PC_DELAY 
	   DEC SP 	
; active le mode graphique 
	   LDI 32H 
	   SEP PC_CMD
; active les instructions étendues 
	   LDI 36H 
	   SEP PC_CMD 
; efface l'écran 
	   LDI 80H 
	   SEP PC_CMD 
	   LDI 80H 
	   SEP PC_CMD 
; RA.0 coordonnée Y
; RB.0 coordonnée X 
; initialize x,y      	   
	   LDI 0 
	   PLO 0AH  
	   LDI 0
	   PLO 0BH
CLS  
	   LDI 0 
	   SEP PC_DATA 
	   LDI 0 
	   SEP PC_DATA 
	   INC 0BH 
	   GLO 0BH 
	   XRI 16
	   BNZ CLS 
	   INC 0AH 
	   GLO 0AH 
	   XRI 20H 
	   BZ DRAW_LOGO 
	   GLO 0AH 
	   ORI 80H 
	   SEP PC_CMD 
	   LDI 80H 
	   SEP PC_CMD 
	   BR CLS  
	   
	   
DRAW_LOGO 
; initialize addresse à Y=0, X= 0 
	   LDI 80H 
	   SEP PC_CMD 
	   LDI 82H 
	   SEP PC_CMD 
; RA.0 coordonnée Y
; RB.0 coordonnée X 
; RC.0 data 
; initialize x,y      	   
	   LDI 0 
	   PLO 0AH  
	   LDI 0
	   PLO 0BH
	   LDI HIGH LOGO_ELF
	   PHI 1 
	   LDI LOW LOGO_ELF 
	   PLO 1 
LOOP 
	   LDA 1  
	   SEP PC_DATA 
	   LDA 1   
	   SEP PC_DATA  	
	   INC 0BH 
	   GLO 0BH  
	   XRI 4     
	   BNZ LOOP
	   INC 0AH 
	   GLO 0AH 
	   XRI 40H 
	   BZ  EXIT
	   GLO 0AH
	   ANI 1FH 
	   ORI 80H
	   SEP PC_CMD 
	   GLO 0AH 
	   SMI 32 
	   BDF LP02
	   LDI 82H 
	   BR LP03
LP02
	   LDI 8AH 
LP03  
	   SEP PC_CMD 
	   LDI 0
	   PLO 0BH 
	   BR LOOP
	      
EXIT	   
	   LDI HIGH EXIT01 
	   PHI 0 
	   LDI LOW EXIT01 
	   PLO 0 
	   SEP 0
EXIT01 	   
	   LDI 1EH 
	   PHI PC_MAIN  
	   LDI 0 
	   PLO PC_MAIN  
	   SEP PC_MAIN     

;-------------------------
; envoie instruction 
; à l'affichage 
; entrée: D 
;--------------------------
CMD_EXIT 
	   SEP PC_MAIN  
CMD 
	  STR SP  
	  OUT N_INSTR   
	  DEC SP  
	  LDI 3 
	  PLO 15 
	  MARK 
	  SEP PC_DELAY  
	  DEC SP  
	  BR CMD_EXIT 

;----------------------------
; envoie donnée à l'affichage 
; entrée: D 
;----------------------------
DATA_EXIT 
      SEP PC_MAIN  
DATA 
	  STR SP  
	  OUT N_DATA  
	  DEC SP  
	  LDI 3 
	  PLO 15 
	  MARK 
	  SEP PC_DELAY  
	  DEC SP 
	  BR DATA_EXIT 
	    	
;--------------------------------
;  délais 
;  RF valeur du délais 
;--------------------------------	    		
DLY_EXIT 
	    INC SP 
	    DIS 
DELAY				; N=(uSEC/2/12)
	    SEX  SP 
DLY01
	    DEC  15       
	    GLO  15 
	    STR  SP 
	    GHI  15 
	    OR 
	    BNZ DLY01  
	    BR  DLY_EXIT 
	    

LOGO_ELF 
        BYTE    000H, 000H, 003H, 0FFH, 0FFH, 0C0H, 000H, 000H  ; Ligne 00
        BYTE    000H, 001H, 0FFH, 0FFH, 0FFH, 0FFH, 080H, 000H  ; Ligne 01
        BYTE    000H, 00FH, 0F0H, 000H, 000H, 00FH, 0F0H, 000H  ; Ligne 02
        BYTE    000H, 03FH, 003H, 0FEH, 07FH, 0C0H, 0FCH, 000H  ; Ligne 03
        BYTE    000H, 0F8H, 01FH, 0FFH, 0FFH, 0F8H, 01FH, 000H  ; Ligne 04
        BYTE    001H, 0E0H, 07CH, 01FH, 0F8H, 03EH, 007H, 080H  ; Ligne 05
        BYTE    007H, 081H, 0F0H, 00FH, 0F0H, 00FH, 081H, 0E0H  ; Ligne 06
        BYTE    00EH, 007H, 0C7H, 087H, 0E1H, 0E3H, 0E0H, 070H  ; Ligne 07
        BYTE    01CH, 01FH, 01FH, 0E3H, 0C7H, 0F8H, 0F8H, 038H  ; Ligne 08
        BYTE    038H, 03CH, 03FH, 0F1H, 08FH, 0FCH, 03CH, 01CH  ; Ligne 09
        BYTE    070H, 078H, 078H, 0F0H, 00FH, 01EH, 01EH, 00EH  ; Ligne 10
        BYTE    060H, 0F0H, 0F0H, 070H, 00EH, 00FH, 00FH, 006H  ; Ligne 11
        BYTE    0C1H, 0E1H, 0E0H, 070H, 00EH, 007H, 087H, 083H  ; Ligne 12
        BYTE    0C3H, 0C3H, 0C0H, 070H, 00EH, 003H, 0C3H, 0C3H  ; Ligne 13
        BYTE    087H, 087H, 083H, 0FFH, 0FFH, 0C1H, 0E1H, 0E1H  ; Ligne 14
        BYTE    087H, 00FH, 00FH, 0FFH, 0FFH, 0F0H, 0F0H, 0E1H  ; Ligne 15
        BYTE    00EH, 01EH, 03FH, 080H, 001H, 0FCH, 078H, 070H  ; Ligne 16
        BYTE    01CH, 03CH, 07CH, 001H, 080H, 03EH, 03CH, 038H  ; Ligne 17
        BYTE    01CH, 078H, 0F0H, 03FH, 0FCH, 00FH, 01EH, 038H  ; Ligne 18
        BYTE    038H, 071H, 0E0H, 0FFH, 0FFH, 007H, 08EH, 01CH  ; Ligne 19
        BYTE    038H, 0E3H, 0C1H, 0F8H, 01FH, 083H, 0C7H, 01CH  ; Ligne 20
        BYTE    070H, 0E3H, 083H, 0E0H, 007H, 0C1H, 0C7H, 00EH  ; Ligne 21
        BYTE    071H, 0C7H, 007H, 080H, 001H, 0E0H, 0E3H, 08EH  ; Ligne 22
        BYTE    071H, 0C7H, 007H, 01FH, 0F8H, 0E0H, 0E3H, 08EH  ; Ligne 23
        BYTE    0E3H, 08EH, 00EH, 03FH, 0FCH, 070H, 071H, 0C7H  ; Ligne 24
        BYTE    0E3H, 08EH, 00EH, 078H, 01EH, 070H, 071H, 0C7H  ; Ligne 25
        BYTE    0E3H, 08CH, 01CH, 073H, 0CEH, 038H, 031H, 0C7H  ; Ligne 26
        BYTE    0E3H, 09CH, 01CH, 0E7H, 0E7H, 038H, 039H, 0C7H  ; Ligne 27
        BYTE    0E3H, 09CH, 01CH, 0E7H, 007H, 038H, 039H, 0C7H  ; Ligne 28
        BYTE    0E3H, 09CH, 01CH, 0E7H, 007H, 038H, 039H, 0C7H  ; Ligne 29
        BYTE    0E3H, 09CH, 01CH, 0E7H, 0E7H, 038H, 039H, 0C7H  ; Ligne 30
        BYTE    0E3H, 09CH, 01CH, 073H, 0CEH, 038H, 039H, 0C7H  ; Ligne 31
        BYTE    0E3H, 08CH, 01CH, 078H, 01EH, 038H, 031H, 0C7H  ; Ligne 32
        BYTE    0E3H, 08EH, 00EH, 03FH, 0FCH, 070H, 071H, 0C7H  ; Ligne 33
        BYTE    0E3H, 08EH, 00EH, 01FH, 0F8H, 070H, 071H, 0C7H  ; Ligne 34
        BYTE    071H, 0C7H, 007H, 080H, 001H, 0E0H, 0E3H, 08EH  ; Ligne 35
        BYTE    071H, 0C7H, 007H, 0C0H, 003H, 0E0H, 0E3H, 08EH  ; Ligne 36
        BYTE    070H, 0E3H, 083H, 0F0H, 00FH, 0C1H, 0C7H, 00EH  ; Ligne 37
        BYTE    038H, 0E3H, 0C1H, 0FCH, 03FH, 083H, 0C7H, 01CH  ; Ligne 38
        BYTE    038H, 071H, 0E0H, 07FH, 0FEH, 007H, 08EH, 01CH  ; Ligne 39
        BYTE    01CH, 078H, 0F0H, 01FH, 0F8H, 00FH, 01EH, 038H  ; Ligne 40
        BYTE    01CH, 03FH, 0FFH, 0FFH, 0FFH, 0FFH, 0FCH, 038H  ; Ligne 41
        BYTE    00EH, 01FH, 0FFH, 0FFH, 0FFH, 0FFH, 0F8H, 070H  ; Ligne 42
        BYTE    087H, 000H, 000H, 000H, 000H, 000H, 000H, 0E1H  ; Ligne 43
        BYTE    087H, 083H, 0F8H, 070H, 00FH, 0E0H, 081H, 0E1H  ; Ligne 44
        BYTE    0C3H, 0C3H, 0F8H, 070H, 00FH, 0E0H, 083H, 0C3H  ; Ligne 45
        BYTE    0C1H, 0E3H, 080H, 070H, 00EH, 001H, 0C7H, 083H  ; Ligne 46
        BYTE    060H, 0F3H, 0F0H, 070H, 00FH, 0C7H, 0FFH, 006H  ; Ligne 47
        BYTE    070H, 07BH, 0F0H, 070H, 00FH, 0C7H, 0FEH, 00EH  ; Ligne 48
        BYTE    038H, 03FH, 080H, 070H, 00EH, 001H, 0FCH, 01CH  ; Ligne 49
        BYTE    01CH, 01FH, 0F8H, 07FH, 0EEH, 000H, 0F8H, 038H  ; Ligne 50
        BYTE    00EH, 007H, 0F8H, 07FH, 0EEH, 000H, 0E0H, 070H  ; Ligne 51
        BYTE    007H, 081H, 0FFH, 0FFH, 0FFH, 0FFH, 081H, 0E0H  ; Ligne 52
        BYTE    001H, 0E0H, 07FH, 0FFH, 0FFH, 0FEH, 007H, 080H  ; Ligne 53
        BYTE    000H, 0F8H, 01FH, 000H, 000H, 0F8H, 01FH, 000H  ; Ligne 54
        BYTE    000H, 03FH, 003H, 0AAH, 0AAH, 0C0H, 0FCH, 000H  ; Ligne 55
        BYTE    000H, 00FH, 0F0H, 0FFH, 0FFH, 00FH, 0F0H, 000H  ; Ligne 56
        BYTE    000H, 001H, 0FFH, 0FFH, 0FFH, 0FFH, 080H, 000H  ; Ligne 57
        BYTE    000H, 000H, 003H, 0FFH, 0FFH, 0C0H, 000H, 000H  ; Ligne 58
        BYTE    000H, 000H, 000H, 000H, 000H, 000H, 000H, 000H  ; Ligne 59
        BYTE    000H, 000H, 000H, 000H, 000H, 000H, 000H, 000H  ; Ligne 60
        BYTE    000H, 000H, 000H, 000H, 000H, 000H, 000H, 000H  ; Ligne 61
        BYTE    000H, 000H, 000H, 000H, 000H, 000H, 000H, 000H  ; Ligne 62
        BYTE    000H, 000H, 000H, 000H, 000H, 000H, 000H, 000H  ; Ligne 63


	    END 
	    
