.text
addi sp, zero, 2000       #内存堆栈初始化

#############################################################
#走马灯测?,测试addi,andi,slli,srli,srai,or,ori,nor,ecall  LED按走马灯方式来回显示数据
#############################################################

.text
START:

addi s0,zero,1 
slli s3, s0, 31      # s3=0x80000000
srai s3, s3, 31      # s3=0xFFFFFFFF   
add s0,zero,zero   # s0=0         
addi s2,zero,12 

addi s6,zero,8  #走马灯计数
zmd_loop:

addi s0, s0, 1    #计算下一个走马灯的数
andi s0, s0, 15  

#######################################
addi t0,zero,8    
addi t1,zero,1
left:

slli s3, s3, 4   #走马灯左移
or s3, s3, s0

add    a0,zero,s3       # display s3
addi   a7,zero,34         # system call for LED display 
ecall                 # display 

sub t0,t0,t1
bne t0,zero,left
#######################################

addi s0, s0, 1   #计算下一个走马灯的数
addi t6,zero,15
and s0, s0, t6
slli s0, s0, 28     

addi t0,zero,8
addi t1,zero,1

zmd_right:

srli s3, s3, 4  #走马灯右移
or s3, s3, s0

add    a0,zero,s3       # display s3
addi   a7,zero,34         # system call for LED display 
ecall                 # display 

sub t0,t0,t1
bne t0,zero,zmd_right
srli s0, s0, 28  
#######################################

sub s6,s6,t1
beq s6,zero, exit
j zmd_loop

exit:

add t0,zero,zero
xori t0,t0,-1      #test nor  ori
slli t0,t0,16
ori t0,t0,-1

add   a0,zero,t0       # display t0
addi   a7,zero,34         # system call for LED display 
ecall                 # display 

j START   # loop forever

 
#InteruptProgram1:
#############################################################################################
#  exceptoin 1
#  使用?s6? s5?s4?s3?s0?a0?a7
#############################################################################################

################# 保护现场
InteruptProgram1:sw a7, 0(sp)
addi sp, sp, 4
sw a0, 0(sp)
addi sp, sp, 4
sw s0, 0(sp)
addi sp, sp, 4
sw s3, 0(sp)
addi sp, sp, 4
sw s4, 0(sp)
addi sp, sp, 4
sw s5, 0(sp)
addi sp, sp, 4
sw s6, 0(sp)
addi sp, sp, 4

csrrsi s6,0x41,0   #s6=uepc  
sw s6, 0(sp)        #uepc压栈保护
addi sp, sp, 4


################# 开中断
csrrsi zero,0x4,1   #ustatus.MIE=1

################# 中断服务
addi s6,zero,1       #中断?1,2,3   不同中断号显示值不一样
addi s4,zero,3      #循环次数初始值   
addi s5,zero,1        #计数器累加值

IntLoop1:
add s0,zero,s6   

IntLeftShift1:       

slli s0, s0, 4  
or s3,s0,s4
add    a0,zero,s3       #display s0
addi   a7,zero,34         # display hex
ecall               

bne s0, zero, IntLeftShift1
sub s4,s4,s5      #循环次数递减
bne s4, zero, IntLoop1

################# CCAB测试1：LUI（取自 LUI.asm，去掉退出 ecall）
#依次输出 0xfedcffff 0x0ba98000 0x07654000 0x03210000，共循环 8 遍
addi t3,zero,   0x8
CCAB_LUI_LOOP:
lui s1,   0xFEDC0
addi s0,zero, -1
srli  s0,s0,16
or s1,s1,s0
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall
lui s1,   0xBA98
add a0,zero,s1
ecall
lui s1,   0x7654
add a0,zero,s1
ecall
lui s1,   0x3210
add a0,zero,s1
ecall
addi t3,t3, -1
bne t3,zero,CCAB_LUI_LOOP

################# 关中断
csrrci zero,0x4,1  #ustatus.MIE=0

################# 恢复现场
addi sp, sp, -4
lw s6, 0(sp)

csrrw zero,0x41,s6    #uepc=s6

addi sp, sp, -4
lw s6, 0(sp)
addi sp, sp, -4
lw s5, 0(sp)
addi sp, sp, -4
lw s4, 0(sp)
addi sp, sp, -4
lw s3, 0(sp)
addi sp, sp, -4
lw s0, 0(sp)
addi sp, sp, -4
lw a0, 0(sp)
addi sp, sp, -4
lw a7, 0(sp)

################  中断返回
uret              #同步开中断，uepc-->pc


#InteruptProgram2:
#############################################################################################
#  exceptoin 2
#  使用?s6? s5?s4?s3?s0?a0?a7
#############################################################################################

################# 保护现场
InteruptProgram2:sw a7, 0(sp)
addi sp, sp, 4
sw a0, 0(sp)
addi sp, sp, 4
sw s0, 0(sp)
addi sp, sp, 4
sw s3, 0(sp)
addi sp, sp, 4
sw s4, 0(sp)
addi sp, sp, 4
sw s5, 0(sp)
addi sp, sp, 4
sw s6, 0(sp)
addi sp, sp, 4

csrrsi s6,0x41,0   #s6=uepc  
sw s6, 0(sp)       #uepc压栈保护
addi sp, sp, 4


################# 开中断
csrrsi zero,0x4,1  #ustatus.MIE=1

################# 中断服务

addi s6,zero,2       #中断?1,2,3   不同中断号显示值不一样

addi s4,zero,3      #循环次数初始值   
addi s5,zero,1        #计数器累加值

IntLoop2:
add s0,zero,s6   

IntLeftShift2:       


slli s0, s0, 4  
or s3,s0,s4
add    a0,zero,s3       #display s0
addi   a7,zero,34         # display hex
ecall            

bne s0, zero, IntLeftShift2
sub s4,s4,s5      #循环次数递减
bne s4, zero, IntLoop2

################# CCAB测试2：AUIPC（取自 AUIPC.asm，去掉退出 ecall）
#输出值 = 该 auipc 指令地址 + 0x00430000，地址随程序位置而定
nop
auipc s1,0x430
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall
auipc s1,0x430
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall
auipc s1,0x430
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall
auipc s1,0x430
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall
auipc s1,0x430
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall
auipc s1,0x430
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall
auipc s1,0x430
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall
auipc s1,0x430
add a0,zero,s1
addi a7,zero,34         # system call for print
ecall

################# 关中断
csrrci zero,0x4,1 #ustatus.MIE=0

################# 恢复现场


addi sp, sp, -4
lw s6, 0(sp)
csrrw zero,0x41,s6  #uepc=s6

addi sp, sp, -4
lw s6, 0(sp)
addi sp, sp, -4
lw s5, 0(sp)
addi sp, sp, -4
lw s4, 0(sp)
addi sp, sp, -4
lw s3, 0(sp)
addi sp, sp, -4
lw s0, 0(sp)
addi sp, sp, -4
lw a0, 0(sp)
addi sp, sp, -4
lw a7, 0(sp)

################  中断返回
uret              #同步开中断，uepc-->pc


#InteruptProgram3:
#############################################################################################
#  exceptoin 3
#  使用?s6? s5?s4?s3?s0?a0?a7
#############################################################################################


################# 保护现场
InteruptProgram3:sw a7, 0(sp)
addi sp, sp, 4
sw a0, 0(sp)
addi sp, sp, 4
sw s0, 0(sp)
addi sp, sp, 4
sw s3, 0(sp)
addi sp, sp, 4
sw s4, 0(sp)
addi sp, sp, 4
sw s5, 0(sp)
addi sp, sp, 4
sw s6, 0(sp)
addi sp, sp, 4

csrrsi s6,0x41,0   #s6=uepc  
sw s6, 0(sp)       #uepc压栈保护
addi sp, sp, 4


################# 开中断
csrrsi zero,0x4,1  #ustatus.MIE=1

################# 中断服务
addi s6,zero,3       #中断?1,2,3   不同中断号显示值不一样
addi s4,zero,3       #循环次数初始值   
addi s5,zero,1       #计数器累加值

IntLoop3:
add s0,zero,s6   

IntLeftShift3:       

slli s0, s0, 4  
or s3,s0,s4
add    a0,zero,s3       #display s0
addi   a7,zero,34         # display hex
ecall                 

bne s0, zero, IntLeftShift3
sub s4,s4,s5      #循环次数递减
bne s4, zero, IntLoop3

################# CCAB测试3：SH（取自 SH.asm，去掉退出 ecall）
#寄存器改为 t2(地址) t4(计数) t5(数据) a1(增量)，避免破坏主程序的 t1
#依次输出 0x00000001 ... 0x00000020，再输出 0x00020001 0x00040003 ... 0x0020001f
addi t2,zero,0     #init_addr
addi t4,zero,32    #counter
addi t5,zero, 0x01
addi a1,zero, 0x01
CCAB_SH_STORE:
sh t5,(t2)
add a0,zero,t5
addi a7,zero,34         # system call for print
ecall
add t5,t5,a1   #data +1
addi t2,t2,2   #addr +2
addi t4,t4,-1  #counter
bne t4,zero,CCAB_SH_STORE
addi t4,zero,16
addi t2,zero,0    # addr
CCAB_SH_LOAD:
lw t5,(t2)
add a0,zero,t5
addi a7,zero,34         # system call for print
ecall
addi t2,t2,4
addi t4,t4, -1
bne t4,zero,CCAB_SH_LOAD

################# 关中断
csrrci zero,0x4,1  #ustatus.MIE=0

################# 恢复现场

addi sp, sp, -4
lw s6, 0(sp)
csrrw zero,0x41,s6  #uepc=s6

addi sp, sp, -4
lw s6, 0(sp)
addi sp, sp, -4
lw s5, 0(sp)
addi sp, sp, -4
lw s4, 0(sp)
addi sp, sp, -4
lw s3, 0(sp)
addi sp, sp, -4
lw s0, 0(sp)
addi sp, sp, -4
lw a0, 0(sp)
addi sp, sp, -4
lw a7, 0(sp)

################  中断返回
uret              #同步开中断，uepc-->pc

