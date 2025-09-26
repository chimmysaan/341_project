
;small letter word for variable
;cap for the jump name
;i have set pass len to 5 for easier checking

org 100h

.model small
.stack 100h
.data
 ;*********************************suraiya**************************************** 
; max 2 admin
admin1_user DB 5 DUP('#')
admin1_pass DB 5 DUP('#')

admin2_user DB 5 DUP('#')
admin2_pass DB 5 DUP('#')

admin_count DB 0 

; not changeable password to allow registration
hard_pass DB "12345$"

; Temp store
input_user DB 5 DUP(?)
input_pass DB 5 DUP(?)
temp_username DB 5 DUP(?)

; Messages----
new_line DB 0Dh, 0Ah, "$"

main_menu_msg DB 0Dh,0Ah,0Dh,0Ah, "1. Register",0Dh,0Ah,"2. Login",0Dh,0Ah,"3. Delete Admin",0Dh,0Ah,"4. Shutdown",0Dh,0Ah,"$" 


hard_pass_msg DB 0Dh,0Ah,"Enter Master Password(must be 5): $"  

;reg
register_user_msg DB 0Dh,0Ah,"Create Username(must be 5): $"
register_pass_msg DB 0Dh,0Ah,"Create Password(must be 5): $"

;del
delete_msg      DB 0Dh, 0Ah, "Enter admin number to delete(1 or 2): $"
Noadmintodelete DB 0Dh, 0Ah, "No admin to delete.$"
admin1_slot     DB 0Dh, 0Ah, "Admin 1 slot is already empty.$"
admin2_slot     DB 0Dh, 0Ah, "Admin 2 slot is already empty.$" 

;LOGIN
noadminnexitsg DB 0Dh,0Ah,"No admin exists!$" 
login_user_msg DB 0Dh,0Ah,"Enter Username: $"
login_pass_msg DB 0Dh,0Ah,"Enter Password: $" 
retry          DB 0Dh,0Ah,"Press '0' to retry login or '1' to return to main menu: $"

duplicate_user_msg db 0Dh,0Ah, 'Username already exists. Try a different one.$'


wrong_cred_msg DB 0Dh,0Ah,"wrong credentials. Try again.$"
admin_full_msg DB "Admin slots full.$" 
;*********************************suraiya**************************************** 


;================wash ss======== 

;plates         db 60 dup('$')         ; 10 cars × 6-character plates
slotStatus     db 10 dup(0)           ; 0 = empty, 1 = occupied
washedStatus   db 10 dup(0)           ; 0 = not washed, 1 = washed
plateInput     db 6 dup('$')          ; holds user input plate

msgMenu        db 13,10,'Shop Menu:',13,10,'1. Park car',13,10,'2. Search car & wash',13,10,'3. Exit car',13,10,'4. Exit',13,10,'Enter choice: $'
msgEnterPlate  db 13,10,'Enter license plate (6 characters): $'
msgNotFound    db 13,10,'Car not found!$', 13, 10, '$'
msgWashed      db 13,10,'Car washed. Fee = 100$', 13, 10, '$'
msgAlready     db 13,10,'Already washed!$', 13, 10, '$'
msgInvalid     db 13,10,'Invalid option!',13,10,'$'
msgNoSlot      db 13,10, 'No available slot!', '$'


wash_status  db 10 dup(0)        ; 0 = not washed, 1 = washed
wash_fee     db 20               ; flat fee (example: 20 units)
already_washed_msg db 13,10,'This car is already washed.$'
washed_now_msg     db 13,10,'Car washed successfully. 20 Bucks Fee added.$'
not_found_msg      db 13,10,'License plate not found.$'


;================end wash sssss========


;shop_menu2 DB 0Dh,0Ah,"1. Park Car",0Dh,0Ah,"2. Show Cars",0Dh,0Ah,,"4. View Day Data",0Dh,0Ah,"5. Exit to Main Menu",0Dh,0Ah,"$"

;---------park car--------
shop_menu2  db 0Dh,0Ah,'------ options ------',13,10
            db '1. enter your car',13,10
            db '2. exit your car',13,10
            db '3. show parking status',13,10
            db '4. Search car & wash',13,10,
            db '5. Exit to Main Menu',13,10,'$'
;closr shop

;------------fariha-----------
full        db 0Dh,0Ah,'sorry! parking is full.$'
error       db 0Dh,0Ah,'invalid input. try again.$'
totalcar    db 0Dh,0Ah,'cars parked: $'
freespace   db 0Dh,0Ah,'free slots : $'
asktoken    db 0Dh,0Ah,'enter your token (0-9): $'
thankyou    db 0Dh,0Ah,'car removed successfully.$'
license     db 0Dh,0Ah,'enter your license plate (6 characters): $'  
token_message db 0Dh,0Ah, 'your token is:$'




inputPlate  db 6 dup(0)  ; buffer for input
plates      db 60 dup(0) ; array to store 10 cars' 6-character plates

slots       db 10 dup(0)
token       db 0,1,2,3,4,5,6,7,8,9
;---------------fariha---------------------



.code
mov ax, @data
mov ds, ax

;*********************************suraiya**************************************** 

MAIN_MENU:
    MOV AH, 09H
    LEA DX, MAIN_MENU_MSG
    INT 21H

    MOV AH, 01H
    INT 21H
    
    CMP AL, '1'
    JE REGISTER
    
    CMP AL, '2'
    JE LOGIN
    
    
    CMP AL, '3' 
    jE DELETE_ADMIN
    
    CMP AL, '4'
    JMP EXIT
    
    JMP MAIN_MENU

    
    

REGISTER:
    CMP ADMIN_COUNT, 2 ; allowing 2 admin max to manage
    JE ADMIN_FULL

    MOV AH, 09H
    LEA DX, hard_pass_msg
    INT 21H 
    
    ;reading main pass to allow registrations
    CALL INPUT 
    
    ;cpoy and compare
    LEA SI, input_user
    LEA DI, hard_pass
    
    MOV CX, 5
    REPE CMPSB
    
    ;JNE MAIN_MENU;wrong pass
    JNE FAIL_LOGIN
    
    
    ;reading main pass to allow registrations
    MOV AH, 09H
    LEA DX, register_user_msg
    INT 21H 
    
    CALL INPUT
    
      
     ;000000000
    ; Check against admin1_user
    LEA SI, input_user
    LEA DI, admin1_user
    MOV CX, 5
    REPE CMPSB
    JE DUPLICATE_USERNAME
    
    ; Check against admin2_user
    LEA SI, input_user
    LEA DI, admin2_user
    MOV CX, 5
    REPE CMPSB
    JE DUPLICATE_USERNAME
     ;00000000000 
     
     
    LEA SI, INPUT_USER
    CMP ADMIN_COUNT, 0
    JNE SET_ADMIN2
    LEA DI, ADMIN1_USER
    MOV CX, 5
    
    REP MOVSB;saving pass
    JMP SET_PASS
    
DUPLICATE_USERNAME:
    MOV AH, 09H
    LEA DX, duplicate_user_msg
    INT 21H
    JMP MAIN_MENU
    

   
SET_ADMIN2:
    lea di, admin2_user
    mov cx, 5
    rep movsb
    
    
SET_PASS:
    mov ah, 09h
    lea dx, register_pass_msg
    int 21h
    call INPUT
    lea si, input_user
    cmp admin_count, 0
    jne SET_PASS2
    lea di, admin1_pass
    mov cx, 5
    rep movsb
    jmp DONE_REG 
    
    
SET_PASS2:
    lea di, admin2_pass
    mov cx, 5
    rep movsb
    
    
DONE_REG:
    inc admin_count
    jmp MAIN_MENU 
    
ADMIN_FULL:
    mov ah, 09h
    lea dx, admin_full_msg
    int 21h
    jmp MAIN_MENU 
    
    
FAIL_LOGIN:
    mov ah, 09h
    lea dx, wrong_cred_msg
    int 21h
    jmp MAIN_MENU
    
;========DELETE PART=====================    
DELETE_ADMIN:

    CMP ADMIN_COUNT, 0
    JE NO_ADMIN_MSG 
    
    ;call master pass
    MOV AH, 09H
    LEA DX, hard_pass_msg
    INT 21H 
    CALL INPUT
    
    ;match pass
    LEA si, input_user
    LEA di, hard_pass
    MOV cx, 5
    REPE CMPSB
    JNE FAIL_LOGIN   
    
    ;ask which one to delete
    mov ah, 09h
    lea dx,delete_msg
    int 21h
    mov ah, 01h
    int 21h
    
    CMP al, '1'
    JE DELETE_ADMIN1
    CMP al, '2'
    JE DELETE_ADMIN2
    JMP SHOP_MENU
    

NO_ADMIN_MSG:
    mov ah, 09h
    lea dx, Noadmintodelete
    int 21h
    jmp MAIN_MENU 
    
;==admin 1 del==    
DELETE_ADMIN1:
    lea si, admin1_user
    mov cx, 5
    mov bx, 0 
    
1EMPTY:
    cmp byte ptr [si+bx], '#'
    jne NOT_EMPTY1
    inc bx
    loop 1EMPTY:

    mov ah, 09h
    lea dx, admin1_slot
    int 21h
    JMP MAIN_MENU 
    
NOT_EMPTY1:
    lea di, admin1_user
    mov cx, 5
    mov al, '#'
    rep stosb
    lea di, admin1_pass
    mov cx, 5
    mov al, '#'
    rep stosb
    dec admin_count
    
    JMP MAIN_MENU
    
;==admin 2 del==    
DELETE_ADMIN2:
    lea si, admin2_user
    mov cx, 5
    mov bx, 0 
    
2EMPTY:
    cmp byte ptr [si+bx], '#';SI point to admin2_user.BX an index to loop over 5 char admin2_user.
    jne NOT_EMPTY2
    inc bx
    loop 2EMPTY
    
    mov ah, 09h
    lea dx, admin2_slot
    int 21h
    JMP MAIN_MENU
 

NOT_EMPTY2:
    lea di, admin2_user
    mov cx, 5
    mov al, '#'
    rep stosb
    lea di, admin2_pass
    mov cx, 5
    mov al, '#'
    rep stosb
    dec admin_count
    JMP MAIN_MENU
;======== END DELETE PART=====================  


    

    
    
    
    
;*****************LOGIN***********************
LOGIN: 

    cmp admin_count, 0
    je loginNO_ADMIN_MSG
    
LOGIN_START:
    ; Ask for username
    mov ah, 09h
    lea dx, login_user_msg
    int 21h 

    call INPUT
    lea si, input_user
    lea di, admin1_user
    mov cx, 5
    repe cmpsb

    jne TRY_ADMIN2  ;matching with admin2

    mov ah, 09h
    lea dx, login_pass_msg
    int 21h

    call INPUT
    lea si, input_user
    lea di, admin1_pass
    mov cx, 5
    repe cmpsb

    jne LOGIN_FAIL

    jmp SHOP_MENU

TRY_ADMIN2:
    lea si, input_user
    lea di, admin2_user
    mov cx, 5
    repe cmpsb
    jne LOGIN_FAIL

    mov ah, 09h
    lea dx, login_pass_msg
    int 21h

    call INPUT
    lea si, input_user
    lea di, admin2_pass
    mov cx, 5
    repe cmpsb
    jne LOGIN_FAIL

    jmp SHOP_MENU

LOGIN_FAIL:
    mov ah, 09h
    lea dx, wrong_cred_msg
    int 21h

    ;retry or go to main menu
    mov ah, 09h
    lea dx, retry
    int 21h

    mov ah, 01h
    int 21h
    cmp al, '0';retry
    je LOGIN_START
    cmp al, '1';mainmenu
    jmp MAIN_MENU

    
loginNO_ADMIN_MSG:
    mov ah, 09h
    lea dx, noadminnexitsg
    int 21h
    jmp MAIN_MENU
    
;*************end login*************    
    
    
;*********************************suraiya end****************************************     
    
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;Fariha 
;-------------shop menu---------
SHOP_MENU:
    mov ah, 09h
    lea dx, shop_menu2
    int 21h

    mov ah, 01h
    int 21h
    sub al, '0'
    
    cmp al, 1
    je enter_car
    
    cmp al, 2
    je exit_car
    
    cmp al, 3
    je show_status 
    
    cmp al, 4
    je car_wash
    
    cmp al, 5
    jmp MAIN_MENU
    ;je quit

    ; invalid option
    lea dx, error
    call print_stringshop
    jmp SHOP_MENU
                               
print_stringshop:
    mov ah, 09h
    int 21h
    ret


;--------------park car code from fariha's part--------- 

; ---------- enter car ----------

enter_car:
    mov si, 0

find_free:
    cmp si, 10
    jge park_full
    mov al, slots[si]
    cmp al, 0
    je give_token
    inc si
    jmp find_free

give_token:  
    mov dx,13
    mov ah,2
    int 21h
    
    
    
    ; output "Your token is: "
    lea dx, token_message
    mov ah, 9h
    int 21h
    
    ;call print_string
    
    ; output token
    mov bx, offset token
    mov al, [bx + si]
    add al, '0'
    mov dl, al
    mov ah, 02h
    int 21h

    ; ask for license plate 
    
    mov dx,10
    mov ah, 2
    int 21h
    mov dx, 13
    mov ah, 2
    int 21h
    ;ret
    lea dx, license
    call print_string
    call ReadPlate
    call StorePlate
    
    mov dx,10
    mov ah, 2
    int 21h
    mov dx, 13
    mov ah, 2
    int 21h

    ; mark slot as filled
    mov slots[si], 1
    jmp shop_menu

park_full:
    lea dx, full
    call print_string
    jmp shop_menu

; ---------- ReadPlate ----------
ReadPlate:
    mov cx, 6  ; Read 6 characters
    xor bx, bx  ; Index for inputPlate
ReadLoop:
    mov ah, 01h ; Read a character from keyboard
    int 21h
    mov inputPlate[bx], al
    inc bx
    loop ReadLoop
    ret

; ---------- StorePlate ----------
StorePlate:
    mov ax, si        ; si = slot number
    mov dx, 6
    mul dx            ; ax = si * 6
    mov di, ax        ; di = base offset into plates
    xor bx, bx        ; Index for inputPlate
    mov cx, 6
CopyLoop:
    mov al, inputPlate[bx]
    mov plates[di], al
    inc bx
    inc di
    loop CopyLoop
    ret
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;FARIHA Start
; ---------- exit car ----------
exit_car:
    lea dx, asktoken
    call print_string

    mov ah, 01h
    int 21h
    sub al, '0'

    ; check if input is within range 0-9
    cmp al, 0
    jl invalid_token
    cmp al, 9
    jg invalid_token

    mov bl, al        ; store token number in bl
    mov si, 0
    mov si, bx        ; si = token number (0 9)

    mov al, slots[si]
    cmp al, 1
    jne invalid_token

    mov slots[si], 0

    lea dx, thankyou
    call print_string
    jmp shop_menu

invalid_token:
    lea dx, error
    call print_string
    jmp shop_menu
                  
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;FARIHA end                  
;******suraiya part for carwash
    ;mov slots[si], 0
    call ClearSlotData
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;FARIHA   start
; ---------- show status ----------
show_status:
    mov cx, 0
    mov si, 0

count_loop:
    cmp si, 10
    jge display_status
    cmp slots[si], 1
    jne next_slot
    inc cx
next_slot:
    inc si
    jmp count_loop

display_status:
    ; show total cars
    lea dx, totalcar
    call print_string
    mov ax, cx
    call print_num

    ; show free slots
    lea dx, freespace
    call print_string
    mov ax, 10
    sub ax, cx
    call print_num
    jmp shop_menu

; ---------- print_string ----------
print_string:
    mov ah, 09h
    int 21h 
    mov dx,10
    mov ah, 2
    int 21h
    mov dx, 13
    mov ah, 2
    int 21h
    ;ret
    ret

; ---------- print_num ----------
print_num:
    ; ax has number to print
    push ax
    push bx
    push cx
    push dx

    mov cx, 0
    mov bx, 10

repeat_div:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne repeat_div

print_loop:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop print_loop

    pop dx
    pop cx
    pop bx
    pop ax
    ret


;quit:
    ;mov ah, 4Ch
    ;int 21h

;end start

;-------------------------
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;; FARiHA


;-------------wash suraiya part--------------
 
car_wash:
    ; ask for license plate
    lea dx, license
    call print_string

    lea di, inputPlate
    mov cx, 6  
    
read_plate:
    mov ah, 01h
    int 21h
    mov [di], al
    inc di
    loop read_plate

    mov bx, 0           ; car index (0 to 9)

search_loop:
    cmp bx, 10
    jge not_found

    ; check if slot is filled
    mov al, slots[bx]
    cmp al, 1
    jne next_car

    ; Calculate address of plates[bx * 6]
    mov ax, bx
    mov dx, 6
    mul dx              ; ax = bx * 6
    mov si, ax          ; si = offset in plates

    ; compare inputPlate to plates[si]
    lea di, inputPlate  ; reset di to start of inputPlate
    mov cx, 6 
    
compare_loop:
    mov al, [di]
    cmp al, plates[si]
    jne next_car
    inc di
    inc si
    loop compare_loop

    ; --- MATCH FOUND at index bx ---
    mov al, wash_status[bx]
    cmp al, 1
    je already_washed

    ; mark as washed
    mov wash_status[bx], 1
    lea dx, washed_now_msg
    call print_string
    jmp back_to_menu

next_car:
    inc bx
    jmp search_loop

not_found:
    lea dx, not_found_msg
    call print_string
    jmp back_to_menu

already_washed:
    lea dx, already_washed_msg
    call print_string
    jmp back_to_menu

back_to_menu:;pausing till press key
    mov ah, 0
    int 16h
    jmp shop_menu

; ---------- ClearSlotData ----------
; Input: SI = slot number (0–9)
ClearSlotData:
    ; Clear license plate (plates[si * 6] to plates[si * 6 + 5])
    mov ax, si
    mov dx, 6
    mul dx            ; ax = si * 6
    mov di, ax
    mov cx, 6
clear_plate_loop:
    mov byte ptr plates[di], 0
    inc di
    loop clear_plate_loop

    ; Clear wash status
    mov wash_status[si], 0
    ret

 
;********not touch***** 
 
EXIT:
    mov ah, 4Ch
    int 21h

; 5 chars max
INPUT:
    mov cx, 5
    lea di, input_user 
    
READ_LOOP:
    mov ah, 01h
    int 21h
    mov [di], al
    inc di
    loop READ_LOOP
    ret
end

;********end not touch***** 




