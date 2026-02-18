.data
movdisk:  .string "Move disk: "  #saves adresses of strings to later print 
to_rod:   .string " to rod: "
newline:  .string "\n"

disknum:  .word 3   #amount of disks we will use

.text
.globl main

main:
    jal  ra, toh #jumps to toh function saving return adress in ra
    li   a0, 10  #syscall to exit code
    ecall #syscall to terminate


toh:
    # max_moves = (1<<n) - 1
    lw   t0, disknum    # loads t0 as num of disks (disknum) to be used later  
    li   t1, 1  #t1= 1 so we can start the process of finding total moves
    sll  t1, t1, t0  # t1 = 1<<n aka 2^n since we shift bits which is the same as multiplying by powers of 2 
    addi t1, t1, -1 # t1 = max_moves, since t1 = 2^3 we minus it by 1 to get total amount of moves 

    li   t2, 1  # this is out counter, we set it to 1 for our current move 

move_loop:
    bgt  t2, t1, done   #checks if our couner is greater than the max moves, if it is it jumps to done

#counts the trailing zeros  finding the disk index 
    mv   t3, t2 # t3 = copy of moves counted
    li   t4, 0  # t4 = disk index

ctz_loop:
    andi t5, t3, 1  #checks the right bit of t3
    bne  t5, x0, ctz_done #if last bit = 1 we found the disk and leave this loop 
    srli t3, t3, 1  #shifts right to check next bit (basically divides by 2) 
    addi t4, t4, 1  #increases disk counter 
    j    ctz_loop #continues the loop

ctz_done:
  #calculates destination rod 
  #deastination= (((m | (m-1)) + 1) % 3) + 1
    addi t6, t2, -1         # t6 = m - 1
    or   a0, t2, t6         # a0 = m | (m-1)
    addi a0, a0, 1          # adds +1

mod3_loop:
    li   t5, 3  #t5 = 3 for mod 3 
    blt  a0, t5, mod3_done #base case to check if a0 < 3, if so to stop and go to mod3_done
    addi a0, a0, -3 #mod math where we minus the value of a0 by 3
    j    mod3_loop #continues the loop until base case is satisfied 

mod3_done:
    addi s1, a0, 1          # s1 = destination of the rod (1,2,3)

    # Print: "Move disk: " <disk> " to rod: " <dst> "\n"

    la   a1, movdisk    #loads address of the string movdisk
    li   a0, 4     #instruction for syscall to print the string 
    ecall 

    mv   a1, t4  #loads disk number into a1 by copying it into a1
    li   a0, 1  #prints disk number (int) 
    ecall

    la   a1, to_rod #loads address of string "to rod"
    li   a0, 4  #prints string 
    ecall

    mv   a1, s1 #copy destination rod to a1
    li   a0, 1  #prints int 
    ecall

    la   a1, newline #loads address of new line
    li   a0, 4 #prints string
    ecall

    addi t2, t2, 1          # increase the move counter by 1 (t2  +=1) where t2= moves 
    j    move_loop #jumps back to the loop to continue the program 

done:
    ret #once move counter becomes greater than total moves allowed, we return to maim and start the system termination 
