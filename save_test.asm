; auto out 
; 2Khz 0 
; 3Khz 1 

	org 8000h

init
      seq 
      ldi low byte_out 
      plo 3 
      ldi high byte_out 
      phi 3 
      ldi 80h 
      phi 10
      ldi 0 
      plo 10 
next       
      ldi 55h 
      sep 3
      br next
      
bo_exit 
	  sep 0
byte_out 
	  shl
	  phi 14 
	  ldi 9
      plo 14
bit_loop
	  req
	  seq 
	  ghi 14
	  shrc
	  phi 14 
	  bnf  b01
	  ldi  40
	  br   delay
b01
	  ldi  30
	  br   delay
delay							; T=250-24+6N 
      plo 15	 
dly_loop      
	  dec 15 
	  glo 15
	  bnz dly_loop
	  dec 14 
	  glo 14 
	  bnz bit_loop 
	  ldi 30
	  plo 15
	  plo 15
	  plo 15
	  req 
	  seq
dly_stop	  
	  dec 15 
	  glo 15 
	  bnz dly_stop
	  br bo_exit 	
	  	

	end
	
